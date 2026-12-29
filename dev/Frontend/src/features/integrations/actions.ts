"use server";

import { revalidatePath } from "next/cache";
import type { ActionResult } from "@/lib/action-result";
import { invalidInput, runAction } from "@/lib/actions";
import { ApiError } from "@/lib/api";
import { authorize } from "@/lib/authorize";
import { isQrImage } from "@/lib/qr-image";
import { parseId } from "@/lib/validation";
import * as api from "./api";
import {
  emailAccountSchema,
  emailSenderSchema,
  smsDeviceSchema,
  smsDeviceUpdateSchema,
  whatsAppAccountSchema,
} from "./schema";
import type { SmsDeviceLinkCode } from "./types";

const INVALID_ID: ActionResult<never> = { ok: false, error: "Registro no válido." };
const PATH = "/settings/integrations";
const PHONE_NUMBER_IN_USE = "Ese número de WhatsApp ya está registrado.";
const API_URL_NOT_CONFIGURED = "Falta configurar la dirección del API.";
const LINK_CODE_NOT_GENERATED = "No se pudo generar el código. Inténtalo de nuevo.";

// Secrets received here are forwarded to the API only; they are never logged or returned.

export async function saveEmailAccount(id: unknown, input: unknown): Promise<ActionResult> {
  const accountId = id === null ? null : parseId(id);
  if (id !== null && !accountId) return INVALID_ID;
  const parsed = emailAccountSchema.safeParse(input);
  if (!parsed.success) return invalidInput(parsed.error);

  return runAction(async () => {
    await authorize("EMAIL_ACCOUNT", "WRITE");
    if (accountId) {
      await api.updateEmailAccount(accountId, parsed.data);
    } else {
      await api.createEmailAccount(parsed.data);
    }
    revalidatePath(PATH);
  });
}

export async function deleteEmailAccount(id: unknown): Promise<ActionResult> {
  const accountId = parseId(id);
  if (!accountId) return INVALID_ID;

  return runAction(async () => {
    await authorize("EMAIL_ACCOUNT", "WRITE");
    await api.deleteEmailAccount(accountId);
    revalidatePath(PATH);
  });
}

export async function saveEmailSender(id: unknown, input: unknown): Promise<ActionResult> {
  const senderId = id === null ? null : parseId(id);
  if (id !== null && !senderId) return INVALID_ID;
  const parsed = emailSenderSchema.safeParse(input);
  if (!parsed.success) return invalidInput(parsed.error);

  return runAction(async () => {
    await authorize("EMAIL_SENDER", "WRITE");
    if (senderId) {
      await api.updateEmailSender(senderId, parsed.data);
    } else {
      await api.createEmailSender(parsed.data);
    }
    revalidatePath(PATH);
  });
}

export async function deleteEmailSender(id: unknown): Promise<ActionResult> {
  const senderId = parseId(id);
  if (!senderId) return INVALID_ID;

  return runAction(async () => {
    await authorize("EMAIL_SENDER", "WRITE");
    await api.deleteEmailSender(senderId);
    revalidatePath(PATH);
  });
}

export async function saveWhatsAppAccount(id: unknown, input: unknown): Promise<ActionResult> {
  const accountId = id === null ? null : parseId(id);
  if (id !== null && !accountId) return INVALID_ID;
  const parsed = whatsAppAccountSchema.safeParse(input);
  if (!parsed.success) return invalidInput(parsed.error);

  return runAction(async () => {
    await authorize("WHATSAPP_ACCOUNT", "WRITE");
    try {
      if (accountId) {
        await api.updateWhatsAppAccount(accountId, parsed.data);
      } else {
        await api.createWhatsAppAccount(parsed.data);
      }
    } catch (error) {
      // The API answers 409 when the phone number id already belongs to another account.
      if (error instanceof ApiError && error.status === 409) {
        throw new ApiError(409, PHONE_NUMBER_IN_USE, error.detail, { phoneNumberId: [PHONE_NUMBER_IN_USE] });
      }
      throw error;
    }
    revalidatePath(PATH);
  });
}

export async function deleteWhatsAppAccount(id: unknown): Promise<ActionResult> {
  const accountId = parseId(id);
  if (!accountId) return INVALID_ID;

  return runAction(async () => {
    await authorize("WHATSAPP_ACCOUNT", "WRITE");
    await api.deleteWhatsAppAccount(accountId);
    revalidatePath(PATH);
  });
}

/** Creating and generating a code answer 409 without the API address, and 503 when every generated code was taken. */
function explainLinkCodeError(error: unknown): never {
  if (error instanceof ApiError && error.status === 409) {
    throw new ApiError(409, API_URL_NOT_CONFIGURED, error.detail);
  }
  if (error instanceof ApiError && error.status === 503) {
    throw new ApiError(503, LINK_CODE_NOT_GENERATED, error.detail);
  }
  throw error;
}

// Picks the known fields, so nothing else the API could return reaches the browser.
// A malformed image is dropped: the code and the address can still be typed by hand.
function toLinkCode({ id, linkCode, expiresInSeconds, apiUrl, qrCodeBase64 }: SmsDeviceLinkCode): SmsDeviceLinkCode {
  return { id, linkCode, expiresInSeconds, apiUrl, qrCodeBase64: isQrImage(qrCodeBase64) ? qrCodeBase64 : "" };
}

/** The list is not revalidated here: it reloads when the user closes the code dialog. */
export async function createSmsDevice(input: unknown): Promise<ActionResult<SmsDeviceLinkCode>> {
  const parsed = smsDeviceSchema.safeParse(input);
  if (!parsed.success) return invalidInput(parsed.error);

  return runAction(async () => {
    await authorize("SMS_DEVICE", "WRITE");
    return toLinkCode(await api.createSmsDevice(parsed.data).catch(explainLinkCodeError));
  });
}

export async function updateSmsDevice(id: unknown, input: unknown): Promise<ActionResult> {
  const deviceId = parseId(id);
  if (!deviceId) return INVALID_ID;
  const parsed = smsDeviceUpdateSchema.safeParse(input);
  if (!parsed.success) return invalidInput(parsed.error);

  return runAction(async () => {
    await authorize("SMS_DEVICE", "WRITE");
    await api.updateSmsDevice(deviceId, parsed.data);
    revalidatePath(PATH);
  });
}

/** Code for a device that already exists: links it the first time and later opens the settings of the app. */
export async function generateSmsDeviceLinkCode(id: unknown): Promise<ActionResult<SmsDeviceLinkCode>> {
  const deviceId = parseId(id);
  if (!deviceId) return INVALID_ID;

  return runAction(async () => {
    await authorize("SMS_DEVICE", "WRITE");
    return toLinkCode(await api.generateSmsDeviceLinkCode(deviceId).catch(explainLinkCodeError));
  });
}

export async function deleteSmsDevice(id: unknown): Promise<ActionResult> {
  const deviceId = parseId(id);
  if (!deviceId) return INVALID_ID;

  return runAction(async () => {
    await authorize("SMS_DEVICE", "WRITE");
    await api.deleteSmsDevice(deviceId);
    revalidatePath(PATH);
  });
}
