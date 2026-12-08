import axios from "axios";
import * as logger from "firebase-functions/logger";
import { HttpsError, onCall } from "firebase-functions/v2/https";
import { consumeAiQuota, verifyPlusEntitlement } from "./ai_quota";
import { GOOGLE_API_KEY } from "./secrets";
import { ParsedVoiceEntry, ParseVoiceEntryResponse } from "./types";

const MAX_AUDIO_BASE64_LENGTH = 8 * 1024 * 1024;
const ALLOWED_MIME_TYPES = new Set([
  "audio/mp4",
  "audio/m4a",
  "audio/aac",
  "audio/wav",
  "audio/webm",
  "audio/ogg",
  "audio/mpeg",
]);

const VOICE_RESPONSE_SCHEMA = {
  type: "OBJECT",
  properties: {
    transcript: { type: "STRING" },
    entries: {
      type: "ARRAY",
      items: {
        type: "OBJECT",
        properties: {
          amount: { type: "NUMBER" },
          type: { type: "STRING", enum: ["expense", "income"] },
          description: { type: "STRING" },
          categoryId: { type: "INTEGER" },
          date: { type: "STRING" },
        },
        required: ["amount", "type", "description", "categoryId", "date"],
      },
    },
  },
  required: ["transcript", "entries"],
};

export const parseVoiceEntry = onCall(
  {
    enforceAppCheck: true,
    secrets: [GOOGLE_API_KEY],
  },
  async (request): Promise<ParseVoiceEntryResponse> => {
    const uid = request.auth?.uid;

    if (!uid) {
      throw new HttpsError("unauthenticated", "Authentication is required.");
    }

    const audioBase64 = request.data?.audioBase64;

    if (typeof audioBase64 !== "string" || audioBase64.trim().length === 0) {
      throw new HttpsError("invalid-argument", "audioBase64 is required.");
    }

    if (audioBase64.length > MAX_AUDIO_BASE64_LENGTH) {
      throw new HttpsError("invalid-argument", "Audio payload is too large.");
    }

    const rawMimeType = request.data?.mimeType;
    const mimeType =
      typeof rawMimeType === "string" && ALLOWED_MIME_TYPES.has(rawMimeType)
        ? rawMimeType
        : "audio/mp4";

    const localDate =
      typeof request.data?.localDate === "string" &&
      request.data.localDate.length > 0
        ? request.data.localDate
        : new Date().toISOString().slice(0, 10);

    const timezone =
      typeof request.data?.timezone === "string" &&
      request.data.timezone.length > 0
        ? request.data.timezone
        : "UTC";

    const defaultCurrency =
      typeof request.data?.defaultCurrency === "string" &&
      request.data.defaultCurrency.length > 0
        ? request.data.defaultCurrency
        : "USD";

    const isPlus = await verifyPlusEntitlement(
      uid,
      Boolean(request.data?.isPlus),
    );

    const quota = await consumeAiQuota(uid, isPlus);

    try {
      const parsed = await callGeminiVoiceParser({
        audioBase64,
        mimeType,
        localDate,
        timezone,
        defaultCurrency,
      });

      return {
        transcript: parsed.transcript,
        entries: parsed.entries,
        quota,
      };
    } catch (error) {
      if (error instanceof HttpsError) {
        throw error;
      }

      const errorDetails = axios.isAxiosError(error)
        ? {
            status: error.response?.status,
            data: error.response?.data,
            message: error.message,
          }
        : { message: String(error) };

      logger.error("Failed to parse voice entry", {
        uid,
        ...errorDetails,
      });
      throw new HttpsError(
        "internal",
        "Could not transcribe and parse voice recording.",
      );
    }
  },
);

async function callGeminiVoiceParser(params: {
  audioBase64: string;
  mimeType: string;
  localDate: string;
  timezone: string;
  defaultCurrency: string;
}): Promise<{ transcript: string; entries: ParsedVoiceEntry[] }> {
  const apiKey = GOOGLE_API_KEY.value().trim();
  const url = `https://generativelanguage.googleapis.com/v1beta/models/gemini-3.8-flash:generateContent?key=${apiKey}`;

  const prompt = [
    "Transcribe this audio and extract all financial transactions mentioned.",
    "The speaker may speak in any language.",
    `Client local date: ${params.localDate} (timezone: ${params.timezone}).`,
    `Default currency context: ${params.defaultCurrency}.`,
    "Resolve relative dates like 'yesterday' or 'last Friday' to YYYY-MM-DD using the client local date. Default to the client local date when no date is stated.",
    "Map each transaction to one of these category IDs:",
    "1 = Food & Drinks, 2 = Shopping, 3 = Transport, 4 = Home, 5 = Entertainment, 6 = Health, 7 = Other.",
    "Return positive numbers for amount and set type to 'expense' or 'income'.",
    "Keep descriptions concise and clean (e.g., merchant or item name).",
  ].join("\n");

  const payload = {
    contents: [
      {
        parts: [
          { text: prompt },
          {
            inlineData: {
              mimeType: params.mimeType,
              data: params.audioBase64,
            },
          },
        ],
      },
    ],
    generationConfig: {
      responseMimeType: "application/json",
      responseSchema: VOICE_RESPONSE_SCHEMA,
      temperature: 0.1,
    },
  };

  const response = await axios.post(url, payload, {
    headers: { "Content-Type": "application/json" },
    timeout: 25_000,
  });

  const rawText = response.data?.candidates?.[0]?.content?.parts?.[0]?.text;

  if (typeof rawText !== "string" || rawText.trim().length === 0) {
    throw new HttpsError("internal", "Empty response from voice AI model.");
  }

  const parsedJson = JSON.parse(rawText) as {
    transcript?: unknown;
    entries?: unknown;
  };

  const transcript =
    typeof parsedJson.transcript === "string"
      ? parsedJson.transcript.trim()
      : "";

  const rawEntries = Array.isArray(parsedJson.entries)
    ? parsedJson.entries
    : [];

  const sanitizedEntries = rawEntries
    .map((item) => sanitizeEntry(item, params.localDate))
    .filter((entry): entry is ParsedVoiceEntry => entry !== null);

  return {
    transcript,
    entries: sanitizedEntries,
  };
}

function sanitizeEntry(
  raw: unknown,
  fallbackDate: string,
): ParsedVoiceEntry | null {
  if (!raw || typeof raw !== "object") return null;

  const record = raw as Record<string, unknown>;
  const amount =
    typeof record.amount === "number" ? Math.abs(record.amount) : NaN;

  if (!Number.isFinite(amount) || amount <= 0) return null;

  const type = record.type === "income" ? "income" : "expense";
  const description =
    typeof record.description === "string" &&
    record.description.trim().length > 0
      ? record.description.trim()
      : "Voice entry";

  const rawCategoryId =
    typeof record.categoryId === "number" ? Math.trunc(record.categoryId) : 7;

  const categoryId =
    rawCategoryId >= 1 && rawCategoryId <= 7 ? rawCategoryId : 7;

  const rawDate = typeof record.date === "string" ? record.date.trim() : "";
  const date = /^\d{4}-\d{2}-\d{2}$/.test(rawDate) ? rawDate : fallbackDate;

  return {
    amount: Math.round(amount * 100) / 100,
    type,
    description,
    categoryId,
    date,
  };
}
