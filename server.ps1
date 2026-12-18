param(
    [int]$Port = 8787,
    [switch]$OpenBrowser
)

$ErrorActionPreference = "Stop"
[System.Net.ServicePointManager]::SecurityProtocol = [System.Net.SecurityProtocolType]::Tls12

$RootDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$IndexPath = Join-Path $RootDir "index.html"
$ConfigPath = Join-Path $RootDir "config.json"

function Get-AppConfig {
    if (Test-Path $ConfigPath) {
        try {
            $raw = [System.IO.File]::ReadAllText($ConfigPath, [System.Text.Encoding]::UTF8)
            $cfg = $raw | ConvertFrom-Json
            return @{
                apiKey  = if ($cfg.apiKey) { [string]$cfg.apiKey } else { "" }
                apiBase = if ($cfg.apiBase) { [string]$cfg.apiBase } else { "https://api.dify.ai/v1" }
            }
        } catch {}
    }
    return @{
        apiKey  = ""
        apiBase = "https://api.dify.ai/v1"
    }
}

function Save-AppConfig([string]$apiKey, [string]$apiBase) {
    if (-not $apiBase) { $apiBase = "https://api.dify.ai/v1" }
    $apiBase = $apiBase.TrimEnd("/")
    $json = @{
        apiKey  = $apiKey.Trim()
        apiBase = $apiBase
    } | ConvertTo-Json -Depth 4
    [System.IO.File]::WriteAllText($ConfigPath, $json, (New-Object System.Text.UTF8Encoding($false)))
}

function Send-Bytes($Response, [byte[]]$Bytes, [string]$ContentType, [int]$StatusCode = 200) {
    $Response.StatusCode = $StatusCode
    $Response.ContentType = $ContentType
    $Response.ContentLength64 = $Bytes.Length
    $Response.OutputStream.Write($Bytes, 0, $Bytes.Length)
    $Response.OutputStream.Close()
}

function Send-Json($Response, $Obj, [int]$StatusCode = 200) {
    $json = if ($Obj -is [string]) { $Obj } else { $Obj | ConvertTo-Json -Depth 10 -Compress }
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($json)
    Send-Bytes $Response $bytes "application/json; charset=utf-8" $StatusCode
}

$Listener = New-Object System.Net.HttpListener
$Prefix = "http://localhost:$Port/"
$Listener.Prefixes.Add($Prefix)
$Listener.Start()

if ($OpenBrowser) {
    Start-Process $Prefix
}

Write-Host "==================================================" -ForegroundColor Cyan
Write-Host "  Campus SOS Server is running!" -ForegroundColor Green
Write-Host "  URL: $Prefix" -ForegroundColor Yellow
Write-Host "  (Keep this window open while using the app)" -ForegroundColor Gray
Write-Host "==================================================" -ForegroundColor Cyan

while ($Listener.IsListening) {
    $Context = $null
    try {
        $Context = $Listener.GetContext()
        $Req = $Context.Request
        $Res = $Context.Response
        $Path = $Req.Url.AbsolutePath

        if ($Req.HttpMethod -eq "GET" -and ($Path -eq "/" -or $Path -eq "/index.html")) {
            $htmlBytes = [System.IO.File]::ReadAllBytes($IndexPath)
            Send-Bytes $Res $htmlBytes "text/html; charset=utf-8" 200
            continue
        }

        if ($Req.HttpMethod -eq "GET" -and $Path -eq "/api/health") {
            Send-Json $Res @{ ok = $true } 200
            continue
        }

        if ($Req.HttpMethod -eq "GET" -and $Path -eq "/api/config") {
            $cfg = Get-AppConfig
            $hasKey = -not [string]::IsNullOrWhiteSpace($cfg.apiKey)
            $masked = ""
            if ($hasKey -and $cfg.apiKey.Length -gt 8) {
                $masked = $cfg.apiKey.Substring(0, 6) + "..." + $cfg.apiKey.Substring($cfg.apiKey.Length - 4)
            } elseif ($hasKey) {
                $masked = "SET"
            }
            Send-Json $Res @{
                hasKey    = $hasKey
                maskedKey = $masked
                apiBase   = $cfg.apiBase
            } 200
            continue
        }

        if ($Req.HttpMethod -eq "POST" -and $Path -eq "/api/config") {
            $reader = New-Object System.IO.StreamReader($Req.InputStream, [System.Text.Encoding]::UTF8)
            $bodyText = $reader.ReadToEnd()
            $payload = $bodyText | ConvertFrom-Json
            $existing = Get-AppConfig
            $newKey = if ($payload.apiKey -and $payload.apiKey.Trim() -ne "") { [string]$payload.apiKey } else { $existing.apiKey }
            $newBase = if ($payload.apiBase -and $payload.apiBase.Trim() -ne "") { [string]$payload.apiBase } else { $existing.apiBase }
            Save-AppConfig $newKey $newBase
            Send-Json $Res @{ ok = $true; hasKey = (-not [string]::IsNullOrWhiteSpace($newKey)) } 200
            continue
        }

        if ($Req.HttpMethod -eq "GET" -and $Path -eq "/api/weather") {
            try {
                $wUrl = "https://api.open-meteo.com/v1/forecast?latitude=25.024&longitude=121.544&current=temperature_2m,weather_code&daily=temperature_2m_max,temperature_2m_min,precipitation_probability_max&timezone=Asia%2FTaipei&forecast_days=1"
                $wc = New-Object System.Net.WebClient
                $wc.Encoding = [System.Text.Encoding]::UTF8
                $wRaw = $wc.DownloadString($wUrl)
                Send-Json $Res $wRaw 200
            } catch {
                Send-Json $Res @{ error = $_.Exception.Message } 502
            }
            continue
        }

        if ($Req.HttpMethod -eq "POST" -and $Path -eq "/api/run") {
            $cfg = Get-AppConfig
            if ([string]::IsNullOrWhiteSpace($cfg.apiKey)) {
                Send-Json $Res @{ error = "MISSING_API_KEY" } 400
                continue
            }

            $reader = New-Object System.IO.StreamReader($Req.InputStream, [System.Text.Encoding]::UTF8)
            $bodyText = $reader.ReadToEnd()
            $clientInput = $bodyText | ConvertFrom-Json

            $difyBodyObj = @{
                inputs = @{
                    mode      = [string]$clientInput.mode
                    ics_url   = if ($clientInput.ics_url) { [string]$clientInput.ics_url } else { "" }
                    energy    = [string]$clientInput.energy
                    mood_note = if ($clientInput.mood_note) { [string]$clientInput.mood_note } else { "" }
                }
                response_mode = "blocking"
                user          = "ntue-student"
            }
            $difyBodyJson = $difyBodyObj | ConvertTo-Json -Depth 6
            $difyBodyBytes = [System.Text.Encoding]::UTF8.GetBytes($difyBodyJson)
            $targetUrl = "$($cfg.apiBase)/workflows/run"

            $httpReq = [System.Net.HttpWebRequest]::Create($targetUrl)
            $httpReq.Method = "POST"
            $httpReq.ContentType = "application/json; charset=utf-8"
            $httpReq.Headers.Add("Authorization", "Bearer $($cfg.apiKey)")
            $httpReq.Timeout = 90000
            $reqStream = $httpReq.GetRequestStream()
            $reqStream.Write($difyBodyBytes, 0, $difyBodyBytes.Length)
            $reqStream.Close()

            try {
                $httpRes = $httpReq.GetResponse()
                $resReader = New-Object System.IO.StreamReader($httpRes.GetResponseStream(), [System.Text.Encoding]::UTF8)
                $resText = $resReader.ReadToEnd()
                $resReader.Close()
                $httpRes.Close()
                Send-Json $Res $resText 200
            } catch [System.Net.WebException] {
                $errBody = ""
                if ($_.Exception.Response) {
                    $errReader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream(), [System.Text.Encoding]::UTF8)
                    $errBody = $errReader.ReadToEnd()
                    $errReader.Close()
                }
                if (-not $errBody) { $errBody = (@{ error = $_.Exception.Message } | ConvertTo-Json) }
                Send-Json $Res $errBody 502
            }
            continue
        }

        Send-Json $Res @{ error = "Not Found" } 404
    } catch {
        try {
            if ($Context -and $Context.Response) {
                Send-Json $Context.Response @{ error = $_.Exception.Message } 500
            }
        } catch {}
    }
}
