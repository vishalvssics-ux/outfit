const nodemailer = require('nodemailer');

const createTransporter = () => {
  if (!process.env.SMTP_HOST || !process.env.SMTP_USER || !process.env.SMTP_PASS) {
    return null;
  }

  return nodemailer.createTransport({
    host: process.env.SMTP_HOST,
    port: Number(process.env.SMTP_PORT) || 587,
    secure: Number(process.env.SMTP_PORT) === 465,
    auth: {
      user: process.env.SMTP_USER,
      pass: process.env.SMTP_PASS,
    },
  });
};

const sendOtpEmail = async ({ to, code, expiresMinutes = 10 }) => {
  const transporter = createTransporter();

  if (!transporter) {
    console.log(
      `[Looma Mailer - Dev Mode] Password reset OTP for ${to}: ${code} (expires in ${expiresMinutes} mins)`
    );
    return { delivered: false, mode: 'console' };
  }

  await transporter.sendMail({
    from: process.env.SMTP_FROM || 'Looma Stylist <noreply@looma.style>',
    to,
    subject: 'Your Looma verification code',
    text: `Your 6-digit Looma verification code is: ${code}. It expires in ${expiresMinutes} minutes.`,
    html: `
      <div style="font-family: Arial, sans-serif; color: #1A1A1A; max-width: 480px; margin: 0 auto;">
        <h2 style="color: #104B37;">Looma Verification Code</h2>
        <p>Use the 6-digit code below to reset your password:</p>
        <div style="font-size: 28px; font-weight: bold; letter-spacing: 6px; padding: 14px 20px; background: #F3F5F2; border-radius: 10px; text-align: center; color: #104B37;">
          ${code}
        </div>
        <p style="font-size: 12px; color: #53605A; margin-top: 16px;">
          This code expires in ${expiresMinutes} minutes. If you didn't request this, you can safely ignore this email.
        </p>
      </div>
    `,
  });

  return { delivered: true, mode: 'smtp' };
};

module.exports = { sendOtpEmail };
