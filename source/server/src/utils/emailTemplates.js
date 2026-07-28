import { env } from '../config/env.js';

function escapeHtml(value) {
  return String(value ?? '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#039;');
}

function formatCurrency(value) {
  return new Intl.NumberFormat('vi-VN', {
    currency: 'VND',
    maximumFractionDigits: 0,
    style: 'currency',
  }).format(Number(value) || 0);
}

function formatDate(value) {
  if (!value) {
    return 'Chưa cập nhật';
  }

  const date = new Date(value);

  if (Number.isNaN(date.getTime())) {
    return String(value).slice(0, 10);
  }

  return new Intl.DateTimeFormat('vi-VN', {
    day: '2-digit',
    month: '2-digit',
    year: 'numeric',
  }).format(date);
}

function formatPaymentMethod(value) {
  const methodMap = {
    bank_transfer: 'Chuyển khoản',
    card: 'Thẻ nội địa / quốc tế',
    cash: 'Tiền mặt',
    credit_card: 'Thẻ tín dụng',
    ewallet: 'Ví điện tử',
    payos: 'PayOS',
  };

  return methodMap[value] || value || 'Chưa cập nhật';
}

function buildClientUrl(path) {
  const baseUrl = String(env.clientBaseUrl || env.appUrl).replace(/\/+$/, '');
  return `${baseUrl}${path}`;
}

function createInfoRow(label, value) {
  return `
    <tr>
      <td style="padding: 10px 0; color: #667085; font-size: 14px;">${escapeHtml(label)}</td>
      <td style="padding: 10px 0; color: #101828; font-size: 14px; font-weight: 700; text-align: right;">${escapeHtml(value)}</td>
    </tr>
  `;
}

export function buildBillEmailTemplate({ booking, payment, tour }) {
  const bookingHistoryUrl = buildClientUrl('/bookings');
  const tourDetailUrl = buildClientUrl(`/tours/${encodeURIComponent(tour.id)}`);
  const subject = `Bill thanh toán tour ${tour.title} - ${booking.id}`;
  const discountLabel = booking.promotionCode
    ? `${formatCurrency(booking.discountAmount)} (${booking.promotionCode})`
    : formatCurrency(booking.discountAmount);

  const text = [
    `Bill thanh toán tour: ${tour.title}`,
    `Mã booking: ${booking.id}`,
    `Khách hàng: ${booking.customerName}`,
    `Số khách: ${booking.travelers}`,
    `Ngày khởi hành: ${formatDate(booking.departureDate)}`,
    `Phương thức thanh toán: ${formatPaymentMethod(payment.method || booking.paymentMethod)}`,
    `Tạm tính: ${formatCurrency(booking.subtotalPrice)}`,
    `Khuyến mãi: ${discountLabel}`,
    `Tổng thanh toán: ${formatCurrency(booking.totalPrice)}`,
    `Lịch sử booking: ${bookingHistoryUrl}`,
    `Chi tiết tour: ${tourDetailUrl}`,
  ].join('\n');

  const html = `
    <!doctype html>
    <html lang="vi">
      <head>
        <meta charset="utf-8" />
        <meta name="viewport" content="width=device-width, initial-scale=1" />
        <title>${escapeHtml(subject)}</title>
      </head>
      <body style="margin: 0; padding: 0; background: #f5f7fb; font-family: Arial, sans-serif; color: #101828;">
        <div style="display: none; max-height: 0; overflow: hidden;">
          Bill thanh toán ${escapeHtml(tour.title)} - ${escapeHtml(booking.id)}
        </div>
        <table role="presentation" width="100%" cellspacing="0" cellpadding="0" style="background: #f5f7fb; padding: 24px 12px;">
          <tr>
            <td align="center">
              <table role="presentation" width="100%" cellspacing="0" cellpadding="0" style="max-width: 640px; background: #ffffff; border-radius: 8px; overflow: hidden; border: 1px solid #e4e7ec;">
                <tr>
                  <td style="padding: 28px 28px 20px; background: #dc5d21;">
                    <div style="color: #ffffff; font-size: 13px; font-weight: 700; text-transform: uppercase;">Đơn hàng tour</div>
                    <h1 style="margin: 8px 0 0; color: #ffffff; font-size: 24px; line-height: 1.3;">${escapeHtml(tour.title)}</h1>
                    <div style="margin-top: 14px; display: inline-block; padding: 6px 10px; border-radius: 999px; background: #ecfdf3; color: #02aa64; font-size: 13px; font-weight: 700;">
                      Đã thanh toán
                    </div>
                  </td>
                </tr>
                <tr>
                  <td style="padding: 24px 28px;">
                    <table role="presentation" width="100%" cellspacing="0" cellpadding="0">
                      ${createInfoRow('Mã booking', booking.id)}
                      ${createInfoRow('Khách hàng', booking.customerName)}
                      ${createInfoRow('Email', booking.customerEmail)}
                      ${createInfoRow('Số điện thoại', booking.customerPhone)}
                      ${createInfoRow('Số khách', `${booking.travelers} khách`)}
                      ${createInfoRow('Ngày khởi hành', formatDate(booking.departureDate))}
                      ${createInfoRow('Phương thức thanh toán', formatPaymentMethod(payment.method || booking.paymentMethod))}
                      ${createInfoRow('Tạm tính', formatCurrency(booking.subtotalPrice))}
                      ${createInfoRow('Khuyến mãi', discountLabel)}
                    </table>
                    <div style="margin-top: 18px; padding: 18px; background: #f9fafb; border-radius: 8px; border: 1px solid #eaecf0;">
                      <div style="color: #667085; font-size: 13px;">Tổng thanh toán</div>
                      <div style="margin-top: 4px; color: #dc5d21; font-size: 28px; font-weight: 800;">${escapeHtml(formatCurrency(booking.totalPrice))}</div>
                    </div>
                    <p style="margin: 22px 0 0; color: #475467; font-size: 14px; line-height: 1.7;">
                      Bạn có thể xem lại lịch sử booking hoặc quay lại trang chi tiết tour bằng các liên kết bên dưới.
                    </p>
                    <table role="presentation" cellspacing="0" cellpadding="0" style="margin-top: 18px;">
                      <tr>
                        <td>
                          <a href="${escapeHtml(bookingHistoryUrl)}" style="display: inline-block; padding: 11px 16px; background: #dc5d21; color: #ffffff; text-decoration: none; border-radius: 6px; font-weight: 700; font-size: 14px;">Xem lịch sử booking</a>
                        </td>
                        <td style="width: 10px;"></td>
                        <td>
                          <a href="${escapeHtml(tourDetailUrl)}" style="display: inline-block; padding: 11px 16px; background: #ffffff; color: #dc5d21; text-decoration: none; border-radius: 6px; border: 1px solid #ef7b45; font-weight: 700; font-size: 14px;">Chi tiết tour</a>
                        </td>
                      </tr>
                    </table>
                  </td>
                </tr>
              </table>
            </td>
          </tr>
        </table>
      </body>
    </html>
  `;

  return {
    html,
    subject,
    text,
  };
}
