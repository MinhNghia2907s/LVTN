import { GoogleGenAI } from '@google/genai';
import { env } from '../config/env.js';
import { ApiError } from '../utils/apiError.js';

let aiClient = null;
const AI_UNAVAILABLE_MESSAGE = 'Trợ lý AI đang tạm gián đoạn. Vui lòng thử lại sau ít phút.';
const EMPTY_AI_REPLY = 'Hiện website chưa có thông tin phù hợp để trả lời câu hỏi này.';
const DEFAULT_GEMINI_TIMEOUT_MS = 20000;

function getAiClient() {
  if (!env.geminiApiKey) {
    throw new ApiError(503, AI_UNAVAILABLE_MESSAGE);
  }

  if (!aiClient) {
    aiClient = new GoogleGenAI({
      apiKey: env.geminiApiKey,
    });
  }

  return aiClient;
}

function getGeminiTimeoutMs() {
  const timeoutMs = Number(env.geminiTimeoutMs);

  return Number.isFinite(timeoutMs) && timeoutMs > 0 ? timeoutMs : DEFAULT_GEMINI_TIMEOUT_MS;
}

export async function askGemini(prompt) {
  const ai = getAiClient();
  const model = env.geminiModel || 'gemini-2.5-flash';
  let timeoutId;

  try {
    const response = await Promise.race([
      ai.models.generateContent({
        contents: prompt,
        model,
      }),
      new Promise((_, reject) => {
        timeoutId = setTimeout(() => reject(new Error('Gemini request timeout.')), getGeminiTimeoutMs());
      }),
    ]);

    return response.text || EMPTY_AI_REPLY;
  } catch (error) {
    throw new ApiError(503, AI_UNAVAILABLE_MESSAGE);
  } finally {
    if (timeoutId) {
      clearTimeout(timeoutId);
    }
  }
}
