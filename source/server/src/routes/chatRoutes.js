import { Router } from "express";
import { chatWithAI } from "../controllers/chatController.js";

const chatRouter = Router();

chatRouter.post("/", chatWithAI);

export default chatRouter;