import * as admin from "firebase-admin";

admin.initializeApp({
  credential: admin.credential.applicationDefault(),
});

export { analyzeReceipt } from "./analyze_receipt";
export { parseVoiceEntry } from "./parse_voice_entry";
