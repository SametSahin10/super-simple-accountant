export type EntryType = "expense" | "income";

export interface ParsedVoiceEntry {
  amount: number;
  type: EntryType;
  description: string;
  categoryId: number;
  date: string;
}

export interface AiQuotaStatus {
  remaining: number;
  limit: number;
  isPlus: boolean;
}

export interface ParseVoiceEntryResponse {
  transcript: string;
  entries: ParsedVoiceEntry[];
  quota: AiQuotaStatus;
}
