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
  previewGated?: boolean;
}

export interface ParseVoiceEntryResponse {
  transcript: string;
  entries: ParsedVoiceEntry[];
  quota: AiQuotaStatus;
}

export interface ReceiptItemResult {
  name: string;
  price: number;
}

export interface AnalyzeReceiptResponse {
  merchant: string;
  location: string;
  date: string;
  category: {
    id: number;
    name: string;
  };
  currencyCode: string;
  items: ReceiptItemResult[];
  total: number;
  quota: AiQuotaStatus;
}
