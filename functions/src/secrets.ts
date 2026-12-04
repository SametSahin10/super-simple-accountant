import { defineSecret } from "firebase-functions/params";

export const OPENAI_API_KEY = defineSecret("OPENAI_API_KEY");
export const GOOGLE_API_KEY = defineSecret("GOOGLE_API_KEY");
export const PROMPT_IN_BASE64 = defineSecret("PROMPT_IN_BASE64");
export const REVENUECAT_SECRET_API_KEY = defineSecret(
  "REVENUECAT_SECRET_API_KEY",
);
