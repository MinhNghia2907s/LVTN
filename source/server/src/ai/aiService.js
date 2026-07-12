import { GoogleGenAI } from "@google/genai";
import { env } from "../config/env.js";
import { ApiError } from "../utils/apiError.js";

let aiClient = null;

function getAiClient() {
  if (!env.geminiApiKey) {
    throw new ApiError(503, "GEMINI_API_KEY is not configured.");
  }

  if (!aiClient) {
    aiClient = new GoogleGenAI({
      apiKey: env.geminiApiKey,
    });
  }

  return aiClient;
}

export async function askGemini(prompt) {
  const ai = getAiClient();
  const response = await ai.models.generateContent({
    model: "gemini-2.5-flash",
    contents: prompt,
  });

  return response.text;
}
