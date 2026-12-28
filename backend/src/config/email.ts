import 'dotenv/config';
import nodemailer from 'nodemailer';
import { AppError } from '../middleware/error.js';

export async function sendEmailOtp(email: string, code: string) {
  if (process.env.EMAIL_ENABLED !== 'true') {
    console.log(`OTP for ${email}: ${code}`);
    return;
  }
  try {
    const mailer = nodemailer.createTransport({
      service: 'gmail',
      auth: { user: process.env.EMAIL_USER, pass: process.env.EMAIL_PASS },
    });
    await mailer.sendMail({
      from: `EatUnity <${process.env.EMAIL_USER}>`,
      to: email,
      subject: 'Your EatUnity OTP',
      text: `Your OTP is ${code}. It is valid for 5 minutes. Do not share it.`,
    });
  } catch (error) {
    console.error('Email error:', error);
    throw new AppError(502, 'Could not send OTP. Please try again later.');
  }
}