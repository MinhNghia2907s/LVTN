import { askGemini } from "./src/ai/aiService.js";

const run = async () => {

    const reply = await askGemini("Xin chào");

    console.log(reply);

}

run();