/**
 * هوية الجهاز: رمز عشوائي يُسلَّم مرة واحدة عند التسجيل، ويُخزَّن على الخادم كبصمة SHA-256 فقط.
 * لا تُسجَّل الرموز ولا تُطبع في أي log.
 */
import crypto from 'node:crypto';

export const DEVICE_TOKEN_BYTES = 32;

export function createDeviceToken(): string {
  return crypto.randomBytes(DEVICE_TOKEN_BYTES).toString('base64url');
}

export function hashDeviceToken(token: string): string {
  return crypto.createHash('sha256').update(token, 'utf8').digest('hex');
}

export function readBearerToken(headerValue: string | undefined): string | null {
  if (!headerValue) return null;
  const match = /^Bearer\s+(.+)$/i.exec(headerValue.trim());
  if (!match) return null;
  const token = match[1].trim();
  return token.length >= 16 ? token : null;
}

/** مفتاح تحديد المعدل: الجهاز إن وُجد، وإلا عنوان الـ IP. */
export function clientKey(ip: string | undefined, deviceId?: string | null): string {
  return deviceId ? `device:${deviceId}` : `ip:${ip ?? 'unknown'}`;
}
