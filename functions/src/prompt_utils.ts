import { PROMPT_IN_BASE64 } from "./secrets";

export function getDecodedPrompt() {
  const prompt = PROMPT_IN_BASE64.value();
  return Buffer.from(prompt, "base64").toString("utf-8");
}
