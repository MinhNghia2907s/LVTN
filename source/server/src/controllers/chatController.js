import { chat } from "../services/chatService.js";

export async function chatWithAI(req, res) {
  try {
    console.log("Body:", req.body);

    const { message } = req.body;

    const reply = await chat(message);

    console.log("Reply:", reply);

    return res.json({
      success: true,
      data: {
        reply,
      },
    });
  } catch (err) {
    console.error("===== CHAT ERROR =====");
    console.error(err);

    return res.status(500).json({
      success: false,
      message: err.message,
      stack: err.stack,
    });
  }
}