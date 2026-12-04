import * as admin from "firebase-admin";
import { HttpsError, onCall } from "firebase-functions/v2/https";
import * as logger from "firebase-functions/logger";
import axios from "axios";
import { OPENAI_API_KEY, GOOGLE_API_KEY, PROMPT_IN_BASE64 } from "./secrets";
import { GptModel } from "./enums";
import { getDecodedPrompt } from "./prompt_utils";

admin.initializeApp({
  credential: admin.credential.applicationDefault(),
});

export { parseVoiceEntry } from "./parse_voice_entry";

export const analyzeReceipt = onCall(
  { enforceAppCheck: true, secrets: [OPENAI_API_KEY, PROMPT_IN_BASE64] },
  async (request) => {
    const model = request.data.gptModel ?? GptModel.CHATGPT;

    try {
      const imageBase64 = request.data.imageBase64;

      if (!imageBase64) {
        throw new HttpsError(
          "invalid-argument",
          "Image base64 parameter is required",
        );
      }

      if (model === GptModel.GEMINI) {
        return await callGemini(imageBase64);
      } else if (model === GptModel.CHATGPT) {
        return await callChatGPT(imageBase64);
      }

      throw new HttpsError(
        "invalid-argument",
        `Unsupported GPT model: ${model}`,
      );
    } catch (error) {
      logger.error("Error in analyzeReceipt function:", error);

      throw new HttpsError(
        "internal",
        "An error occurred while analyzing receipt. Error: " + error,
      );
    }
  },
);

const callChatGPT = async (imageBase64: string) => {
  const apiKey = OPENAI_API_KEY.value();

  const prompt = getDecodedPrompt();

  const response = await axios.post(
    "https://api.openai.com/v1/chat/completions",
    {
      model: "gpt-4o-mini",
      messages: [
        {
          role: "system",
          content:
            "You are a receipt analyzer. Always respond with valid JSON.",
        },
        {
          role: "user",
          content: [
            { type: "text", text: prompt },
            {
              type: "image_url",
              image_url: {
                url: `data:image/jpeg;base64,${imageBase64}`,
              },
            },
          ],
        },
      ],
    },
    {
      headers: {
        "Content-Type": "application/json",
        Authorization: `Bearer ${apiKey}`,
      },
    },
  );

  logger.debug("ChatGPT receipt analysis response received");

  return response.data.choices[0].message.content;
};

const callGemini = async (imageBase64: string) => {
  const GOOGLE_API_URL =
    "https://generativelanguage.googleapis.com/v1beta/models/gemini-pro-vision:generateContent";

  const apiKey = GOOGLE_API_KEY.value();
  const url = `${GOOGLE_API_URL}?key=${apiKey}`;

  const prompt = getDecodedPrompt();

  const payload = {
    contents: [
      {
        parts: [
          { text: prompt },
          {
            inline_data: {
              mime_type: "image/jpeg",
              data: imageBase64,
            },
          },
        ],
      },
    ],
  };

  const response = await axios.post(url, payload, {
    headers: {
      "Content-Type": "application/json",
    },
  });

  return response.data.candidates[0].content.parts[0].text;
};
