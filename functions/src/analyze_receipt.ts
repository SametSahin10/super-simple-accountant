import axios from "axios";
import * as logger from "firebase-functions/logger";
import { HttpsError, onCall } from "firebase-functions/v2/https";
import { consumeAiQuota, verifyPlusEntitlement } from "./ai_quota";
import { GOOGLE_API_KEY } from "./secrets";
import { AnalyzeReceiptResponse, ReceiptItemResult } from "./types";

const MAX_IMAGE_BASE64_LENGTH = 8 * 1024 * 1024;

const CATEGORY_MAP: Record<number, string> = {
  1: "Food & Drinks",
  2: "Shopping",
  3: "Transport",
  4: "Home",
  5: "Entertainment",
  6: "Health",
  7: "Other",
};

const RECEIPT_RESPONSE_SCHEMA = {
  type: "OBJECT",
  properties: {
    merchant: { type: "STRING" },
    location: { type: "STRING" },
    date: { type: "STRING" },
    categoryId: { type: "INTEGER" },
    currencyCode: { type: "STRING" },
    items: {
      type: "ARRAY",
      items: {
        type: "OBJECT",
        properties: {
          name: { type: "STRING" },
          price: { type: "NUMBER" },
        },
        required: ["name", "price"],
      },
    },
    total: { type: "NUMBER" },
  },
  required: [
    "merchant",
    "date",
    "categoryId",
    "currencyCode",
    "items",
    "total",
  ],
};

export const analyzeReceipt = onCall(
  {
    enforceAppCheck: true,
    secrets: [GOOGLE_API_KEY],
  },
  async (request): Promise<AnalyzeReceiptResponse> => {
    const uid = request.auth?.uid;

    if (!uid) {
      throw new HttpsError("unauthenticated", "Authentication is required.");
    }

    const imageBase64 = request.data?.imageBase64;

    if (typeof imageBase64 !== "string" || imageBase64.trim().length === 0) {
      throw new HttpsError("invalid-argument", "imageBase64 is required.");
    }

    if (imageBase64.length > MAX_IMAGE_BASE64_LENGTH) {
      throw new HttpsError("invalid-argument", "Receipt image is too large.");
    }

    const localDate =
      typeof request.data?.localDate === "string" &&
      request.data.localDate.length > 0
        ? request.data.localDate
        : new Date().toISOString().slice(0, 10);

    const isPlus = await verifyPlusEntitlement(
      uid,
      Boolean(request.data?.isPlus),
    );

    const quota = await consumeAiQuota(uid, isPlus);

    try {
      const parsed = await callGeminiReceiptParser({
        imageBase64,
        localDate,
      });

      return {
        ...parsed,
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

      logger.error("Failed to analyze receipt", {
        uid,
        ...errorDetails,
      });
      throw new HttpsError("internal", "Could not analyze receipt image.");
    }
  },
);

async function callGeminiReceiptParser(params: {
  imageBase64: string;
  localDate: string;
}): Promise<Omit<AnalyzeReceiptResponse, "quota">> {
  const apiKey = GOOGLE_API_KEY.value().trim();
  const url = `https://generativelanguage.googleapis.com/v1beta/models/gemini-3.8-flash:generateContent?key=${apiKey}`;

  const prompt = [
    "Analyze this receipt image and extract structured transaction data.",
    "Return merchant name, city/location (or empty string if absent), date in YYYY-MM-DD format",
    `(default to ${params.localDate} if unreadable), 3-letter ISO currencyCode (default USD),`,
    "line items with name and positive numeric price, and final total amount.",
    "Choose the closest categoryId from:",
    "1 = Food & Drinks, 2 = Shopping, 3 = Transport, 4 = Home, 5 = Entertainment, 6 = Health, 7 = Other.",
  ].join("\n");

  const payload = {
    contents: [
      {
        parts: [
          { text: prompt },
          {
            inlineData: {
              mimeType: "image/jpeg",
              data: params.imageBase64,
            },
          },
        ],
      },
    ],
    generationConfig: {
      responseMimeType: "application/json",
      responseSchema: RECEIPT_RESPONSE_SCHEMA,
      temperature: 0.1,
    },
  };

  const response = await axios.post(url, payload, {
    headers: { "Content-Type": "application/json" },
    timeout: 25_000,
  });

  const rawText = response.data?.candidates?.[0]?.content?.parts?.[0]?.text;

  if (typeof rawText !== "string" || rawText.trim().length === 0) {
    throw new HttpsError("internal", "Empty response from receipt AI model.");
  }

  const parsed = JSON.parse(rawText) as Record<string, unknown>;

  return sanitizeReceiptResponse(parsed, params.localDate);
}

function sanitizeReceiptResponse(
  raw: Record<string, unknown>,
  fallbackDate: string,
): Omit<AnalyzeReceiptResponse, "quota"> {
  const merchant =
    typeof raw.merchant === "string" && raw.merchant.trim().length > 0
      ? raw.merchant.trim()
      : "Receipt";

  const location = typeof raw.location === "string" ? raw.location.trim() : "";

  const rawDate = typeof raw.date === "string" ? raw.date.trim() : "";
  const date = /^\d{4}-\d{2}-\d{2}$/.test(rawDate) ? rawDate : fallbackDate;

  const rawCategoryId =
    typeof raw.categoryId === "number" ? Math.trunc(raw.categoryId) : 7;
  const categoryId =
    rawCategoryId >= 1 && rawCategoryId <= 7 ? rawCategoryId : 7;

  const rawCurrency =
    typeof raw.currencyCode === "string" ? raw.currencyCode.trim() : "";
  const currencyCode = /^[A-Z]{3}$/.test(rawCurrency) ? rawCurrency : "USD";

  const rawItems = Array.isArray(raw.items) ? raw.items : [];
  const items: ReceiptItemResult[] = rawItems
    .map((item) => sanitizeReceiptItem(item))
    .filter((item): item is ReceiptItemResult => item !== null);

  const rawTotal = typeof raw.total === "number" ? Math.abs(raw.total) : NaN;
  const itemsSum = items.reduce((sum, item) => sum + item.price, 0);
  const total =
    Number.isFinite(rawTotal) && rawTotal > 0
      ? Math.round(rawTotal * 100) / 100
      : Math.round(itemsSum * 100) / 100;

  return {
    merchant,
    location,
    date,
    category: {
      id: categoryId,
      name: CATEGORY_MAP[categoryId] ?? "Other",
    },
    currencyCode,
    items,
    total,
  };
}

function sanitizeReceiptItem(raw: unknown): ReceiptItemResult | null {
  if (!raw || typeof raw !== "object") return null;

  const record = raw as Record<string, unknown>;
  const name = typeof record.name === "string" ? record.name.trim() : "";
  const price = typeof record.price === "number" ? Math.abs(record.price) : NaN;

  if (!name || !Number.isFinite(price)) return null;

  return {
    name,
    price: Math.round(price * 100) / 100,
  };
}
