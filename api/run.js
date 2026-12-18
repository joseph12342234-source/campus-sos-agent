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
