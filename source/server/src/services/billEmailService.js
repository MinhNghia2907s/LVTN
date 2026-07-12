import {
  clearPaymentBillEmailReservation,
  findBillEmailDataByPaymentId,
  reservePaymentBillEmail,
  updatePayment,
} from '../models/paymentModel.js';
import { buildBillEmailTemplate } from '../utils/emailTemplates.js';
import { isMailEnabled, sendEmail } from './emailService.js';

function createSqlDateTime() {
  return new Date().toISOString().slice(0, 19).replace('T', ' ');
}

function logBillEmailError(error, billData) {
  console.error('Bill email failed', {
    bookingCode: billData?.booking?.id,
    message: error?.message || 'Unknown email error',
    paymentCode: billData?.payment?.id,
  });
}

export async function sendBillEmailForPaidPayment(payment, options = {}) {
  if (payment?.status !== 'paid' || !payment?._paymentDbId) {
    return {
      sent: false,
      skipped: true,
      reason: 'payment_not_paid',
    };
  }

  if (!isMailEnabled()) {
    console.warn('Bill email skipped: missing mail config.');
    return {
      sent: false,
      skipped: true,
      reason: 'missing_mail_config',
    };
  }

  const sentAt = createSqlDateTime();
  const forceResend = Boolean(options.force);

  if (forceResend) {
    const billData = await findBillEmailDataByPaymentId(payment._paymentDbId);

    try {
      if (!billData?.booking?.customerEmail) {
        throw new Error('Booking is missing customer email.');
      }

      const template = buildBillEmailTemplate(billData);

      await sendEmail({
        html: template.html,
        subject: template.subject,
        text: template.text,
        to: billData.booking.customerEmail,
      });
      await updatePayment(payment._paymentDbId, { billEmailSentAt: sentAt });

      return {
        sent: true,
        skipped: false,
      };
    } catch (error) {
      logBillEmailError(error, billData);

      return {
        error,
        sent: false,
        skipped: false,
      };
    }
  }

  const reserved = await reservePaymentBillEmail(payment._paymentDbId, sentAt);

  if (!reserved) {
    return {
      sent: false,
      skipped: true,
      reason: 'already_sent_or_not_paid',
    };
  }

  const billData = await findBillEmailDataByPaymentId(payment._paymentDbId);

  try {
    if (!billData?.booking?.customerEmail) {
      throw new Error('Booking is missing customer email.');
    }

    const template = buildBillEmailTemplate(billData);

    await sendEmail({
      html: template.html,
      subject: template.subject,
      text: template.text,
      to: billData.booking.customerEmail,
    });

    return {
      sent: true,
      skipped: false,
    };
  } catch (error) {
    await clearPaymentBillEmailReservation(payment._paymentDbId, sentAt);
    logBillEmailError(error, billData);

    return {
      error,
      sent: false,
      skipped: false,
    };
  }
}
