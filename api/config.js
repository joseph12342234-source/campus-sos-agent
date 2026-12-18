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
