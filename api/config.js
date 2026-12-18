module.exports = async (req, res) => {
  const apiKey = (process.env.DIFY_API_KEY || "").trim();
  const apiBase = (process.env.DIFY_API_BASE || "https://api.dify.ai/v1").trim().replace(/\/+$/, "");

  if (req.method === "GET") {
    const hasKey = apiKey.length > 0;
    const maskedKey = hasKey
      ? apiKey.length > 8
        ? apiKey.slice(0, 6) + "..." + apiKey.slice(-4)
        : "已設定"
      : "";
    return res.status(200).json({
      hasKey,
      maskedKey,
      apiBase,
      isCloud: true
    });
  }

  if (req.method === "POST") {
    return res.status(400).json({
      ok: false,
      error: "雲端版請在 Vercel 後台的 Environment Variables 設定 DIFY_API_KEY（設好後需重新部署一次）。"
    });
  }

  return res.status(405).json({ error: "Method not allowed" });
};

module.exports = async (req, res) => {
  if (req.method !== "POST") {
    return res.status(405).json({ error: "Method not allowed" });
  }

  const apiKey = (process.env.DIFY_API_KEY || "").trim();
  const apiBase = (process.env.DIFY_API_BASE || "https://api.dify.ai/v1").trim().replace(/\/+$/, "");

  if (!apiKey) {
    return res.status(400).json({
      error: "尚未在 Vercel 設定 DIFY_API_KEY 環境變數，請到 Vercel 專案 Settings → Environment Variables 新增後按 Redeploy。"
    });
  }

  try {
    let body = req.body;
    if (typeof body === "string") {
      body = JSON.parse(body || "{}");
    }
    body = body || {};

    const payload = {
      inputs: {
        mode: String(body.mode || ""),
        ics_url: body.ics_url ? String(body.ics_url) : "",
        energy: String(body.energy || ""),
        mood_note: body.mood_note ? String(body.mood_note) : ""
      },
      response_mode: "blocking",
      user: "ntue-student"
    };

    const difyRes = await fetch(`${apiBase}/workflows/run`, {
      method: "POST",
      headers: {
        Authorization: `Bearer ${apiKey}`,
        "Content-Type": "application/json"
      },
      body: JSON.stringify(payload)
    });

    const text = await difyRes.text();
    let data;
    try {
      data = JSON.parse(text);
    } catch {
      data = { raw: text };
    }

    return res.status(difyRes.ok ? 200 : difyRes.status).json(data);
  } catch (err) {
    return res.status(502).json({ error: err.message || "Failed to call Dify" });
  }
};

module.exports = async (req, res) => {
  if (req.method !== "GET") {
    return res.status(405).json({ error: "Method not allowed" });
  }

  const url =
    "https://api.open-meteo.com/v1/forecast?latitude=25.024&longitude=121.544&current=temperature_2m,weather_code&daily=temperature_2m_max,temperature_2m_min,precipitation_probability_max&timezone=Asia%2FTaipei&forecast_days=1";

  try {
    const response = await fetch(url);
    const data = await response.json();
    return res.status(response.status).json(data);
  } catch (err) {
    return res.status(502).json({ error: err.message || "Failed to fetch weather" });
  }
};
