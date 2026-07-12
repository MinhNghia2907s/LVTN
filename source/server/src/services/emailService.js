import { env } from '../config/env.js';

let transporterPromise = null;

function hasMailConfig() {
  return Boolean(env.mailHost && env.mailPort && env.mailUser && env.mailPass && env.mailFrom);
}

async function createTransporter() {
  const nodemailer = await import('nodemailer');

  return nodemailer.default.createTransport({
    auth: {
      pass: env.mailPass,
      user: env.mailUser,
    },
    connectionTimeout: 10000,
    greetingTimeout: 10000,
    host: env.mailHost,
    port: env.mailPort,
    secure: env.mailPort === 465,
    socketTimeout: 15000,
  });
}

async function getTransporter() {
  if (!transporterPromise) {
    transporterPromise = createTransporter();
  }

  return transporterPromise;
}

export function isMailEnabled() {
  return hasMailConfig();
}

export async function sendEmail({ html, subject, text, to }) {
  if (!hasMailConfig()) {
    return {
      sent: false,
      skipped: true,
      reason: 'missing_mail_config',
    };
  }

  const transporter = await getTransporter();

  await transporter.sendMail({
    from: env.mailFrom,
    html,
    subject,
    text,
    to,
  });

  return {
    sent: true,
    skipped: false,
  };
}
