import { GoogleGenAI } from "@google/genai";
import { env } from "../config/env.js";

const ai = new GoogleGenAI({
  apiKey: env.geminiApiKey,
});

export async function askGemini(prompt) {
  try {
    const response = await ai.models.generateContent({
      model: "gemini-2.5-flash",
      contents: prompt,
    });

    console.log("Gemini response:", response.text);

    return response.text;
  } catch (err) {
    console.error("===== GEMINI ERROR =====");
    console.error(err);
    throw err;
  }
}