import axios from "axios";
import * as admin from "firebase-admin";
import * as logger from "firebase-functions/logger";
import { HttpsError } from "firebase-functions/v2/https";
import { AiQuotaStatus } from "./types";

export const FREE_AI_QUOTA_LIMIT = 5;
const PREVIEW_COOLDOWN_MS = 60 * 60 * 1000;
const RATE_LIMIT_WINDOW_MS = 60_000;
const RATE_LIMIT_MAX_REQUESTS = 10;
const PLUS_ENTITLEMENT_ID = "plus";

export async function verifyPlusEntitlement(
  uid: string,
  clientIsPlus: boolean,
  revenueCatSecretKey?: string,
): Promise<boolean> {
  const apiKey = revenueCatSecretKey?.trim() ?? "";

  if (!apiKey) {
    return Boolean(clientIsPlus);
  }

  try {
    const response = await axios.get(
      `https://api.revenuecat.com/v1/subscribers/${encodeURIComponent(uid)}`,
      {
        headers: {
          Authorization: `Bearer ${apiKey}`,
          "Content-Type": "application/json",
        },
        timeout: 4000,
      },
    );

    const entitlements = response.data?.subscriber?.entitlements as
      Record<string, { expires_date?: string | null }> | undefined;
    const plusEntitlement = entitlements?.[PLUS_ENTITLEMENT_ID];

    if (!plusEntitlement) {
      return false;
    }

    const expiresDate = plusEntitlement.expires_date;

    if (!expiresDate) {
      return true;
    }

    return Date.parse(expiresDate) > Date.now();
  } catch (error) {
    logger.warn("RevenueCat verification failed; falling back to client flag", {
      uid,
      error: String(error),
    });
    return Boolean(clientIsPlus);
  }
}

export async function consumeAiQuota(
  uid: string,
  isPlus: boolean,
): Promise<AiQuotaStatus> {
  const firestore = admin.firestore();
  const docRef = firestore.collection("ai_usage").doc(uid);
  const nowMs = Date.now();
  const windowStartMs = nowMs - RATE_LIMIT_WINDOW_MS;

  return firestore.runTransaction(async (txn) => {
    const snapshot = await txn.get(docRef);
    const data = snapshot.data() ?? {};

    const usedCount = typeof data.usedCount === "number" ? data.usedCount : 0;

    const rawTimestamps = Array.isArray(data.recentTimestamps)
      ? data.recentTimestamps
      : [];

    const recentTimestamps = rawTimestamps
      .filter((value): value is number => typeof value === "number")
      .filter((ts) => ts >= windowStartMs);

    if (recentTimestamps.length >= RATE_LIMIT_MAX_REQUESTS) {
      throw new HttpsError("resource-exhausted", "rate_limited");
    }

    if (!isPlus && usedCount >= FREE_AI_QUOTA_LIMIT) {
      const lastGatedPreviewAt =
        typeof data.lastGatedPreviewAt === "number"
          ? data.lastGatedPreviewAt
          : 0;

      if (nowMs - lastGatedPreviewAt < PREVIEW_COOLDOWN_MS) {
        throw new HttpsError("resource-exhausted", "free_quota_exceeded");
      }

      const nextTimestamps = [...recentTimestamps, nowMs];

      txn.set(
        docRef,
        {
          lastGatedPreviewAt: nowMs,
          recentTimestamps: nextTimestamps,
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        },
        { merge: true },
      );

      return {
        remaining: 0,
        limit: FREE_AI_QUOTA_LIMIT,
        isPlus: false,
        previewGated: true,
      };
    }

    const nextUsedCount = isPlus ? usedCount : usedCount + 1;
    const nextTimestamps = [...recentTimestamps, nowMs];

    txn.set(
      docRef,
      {
        usedCount: nextUsedCount,
        recentTimestamps: nextTimestamps,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      },
      { merge: true },
    );

    return {
      remaining: isPlus
        ? FREE_AI_QUOTA_LIMIT
        : Math.max(0, FREE_AI_QUOTA_LIMIT - nextUsedCount),
      limit: FREE_AI_QUOTA_LIMIT,
      isPlus,
      previewGated: false,
    };
  });
}
