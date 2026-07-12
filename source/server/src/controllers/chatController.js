import { chat } from '../services/chatService.js';
import { ApiError } from '../utils/apiError.js';
import { sendSuccess } from '../utils/apiResponse.js';

export async function chatWithAI(req, res, next) {
  try {
    const { message } = req.body;

    if (!message || typeof message !== 'string' || !message.trim()) {
      throw new ApiError(400, 'Vui lòng nhập câu hỏi.');
    }

    const reply = await chat(message);

    return sendSuccess(res, { reply }, 'Trợ lý AI đã phản hồi.');
  } catch (error) {
    return next(error);
  }
}
