import 'dotenv/config';
import { AppError } from '../middleware/error.js';

export async function sendSms(phone: string, code: string) {
  if (process.env.SMS_ENABLED !== 'true') {
    console.log(`OTP for ${phone}: ${code}`);
    return;
  }

  const query = new URLSearchParams({
    template_id: process.env.MSG91_TEMPLATE_ID!,
    mobile: `91${phone}`,
    otp: code,
    otp_expiry: '5',
  });

  const res = await fetch(`https://control.msg91.com/api/v5/otp?${query}`, {
    method: 'POST',
    headers: { authkey: process.env.MSG91_API_KEY! },
    signal: AbortSignal.timeout(10_000),
  });
  const data = (await res.json()) as { type?: string; message?: string };

  if (!res.ok || data.type !== 'success') {
    console.error('MSG91 error:', data.message);
    throw new AppError(502, 'OTP nahi bhej paye, thodi der baad try karo');
  }
}