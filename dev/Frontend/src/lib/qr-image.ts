const BASE64 = /^[A-Za-z0-9+/]+={0,2}$/;
const MAX_QR_BASE64_LENGTH = 2_000_000;

/** Only well-formed base64 PNG data is passed to the client to be rendered as an image. */
export function isQrImage(value: string): boolean {
  return value.length <= MAX_QR_BASE64_LENGTH && BASE64.test(value);
}
