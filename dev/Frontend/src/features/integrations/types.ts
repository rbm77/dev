// Features/EmailAccounts, EmailSenders, WhatsAppAccounts and SmsDevices contract.
// There is no GET by id: records are edited from the list data.

/** GET /email-accounts item (EmailAccountSummary: the app password is never returned). */
export type EmailAccount = {
  companyId: number;
  id: number;
  emailAddress?: string;
  imapHost?: string;
  imapPort: number;
  isActive: boolean;
  lastCheckedAt?: string;
};

/** GET /email-senders item */
export type EmailSender = {
  companyId: number;
  id: number;
  senderAddress?: string;
  description?: string;
  isActive: boolean;
};

/** GET /whatsapp-accounts item (WhatsAppAccountSummary: the access token is never returned). */
export type WhatsAppAccount = {
  companyId: number;
  id: number;
  phoneNumberId?: string;
  isActive: boolean;
};

/** GET /sms-devices item (SmsDeviceSummary: the link code and the token are never returned). */
export type SmsDevice = {
  id: number;
  description?: string;
  /** False until a phone uses the first link code. */
  isLinked: boolean;
  isEnabled: boolean;
  /** "yyyy-MM-ddTHH:mm:ss" */
  lastSmsAt?: string;
};

/** POST /sms-devices and POST /sms-devices/{id}/link-code response: single-use code for the phone. */
export type SmsDeviceLinkCode = {
  id: number;
  linkCode: string;
  expiresInSeconds: number;
  apiUrl: string;
  /** PNG in base64 with the address and the code. */
  qrCodeBase64: string;
};
