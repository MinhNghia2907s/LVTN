import { chat } from "../services/chatService.js";
import { ApiError } from "../utils/apiError.js";
import { sendSuccess } from "../utils/apiResponse.js";

export async function chatWithAI(req, res, next) {
  try {
    const { message } = req.body;

    if (!message || typeof message !== "string" || !message.trim()) {
      throw new ApiError(400, "Message is required.");
    }

    const reply = await chat(message);

    return sendSuccess(res, { reply }, "Chat response generated.");
  } catch (error) {
    return next(error);
  }
}
