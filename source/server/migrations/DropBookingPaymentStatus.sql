USE `tour_db`;

ALTER TABLE `payments`
  MODIFY COLUMN `status` enum('waiting','paid','refunded','failed','cancelled') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'waiting';

SET @booking_payment_status_exists := (
  SELECT COUNT(*)
  FROM INFORMATION_SCHEMA.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE()
    AND TABLE_NAME = 'bookings'
    AND COLUMN_NAME = 'payment_status'
);

SET @sync_missing_payments_sql := IF(
  @booking_payment_status_exists = 1,
  "INSERT INTO `payments` (
    payment_code,
    booking_id,
    user_id,
    amount,
    method,
    status,
    provider_status,
    created_at,
    updated_at
  )
  SELECT
    CONCAT('PAY-MIG-', b.id),
    b.id,
    b.user_id,
    b.total_price,
    COALESCE(NULLIF(b.payment_method, ''), 'manual'),
    CASE
      WHEN b.payment_status IN ('waiting', 'paid', 'refunded', 'failed') THEN b.payment_status
      WHEN b.status = 'cancelled' THEN 'cancelled'
      ELSE 'waiting'
    END,
    CASE
      WHEN b.payment_status = 'paid' THEN 'PAID'
      WHEN b.payment_status = 'refunded' THEN 'REFUNDED'
      WHEN b.payment_status = 'failed' THEN 'FAILED'
      WHEN b.status = 'cancelled' THEN 'CANCELLED'
      ELSE 'PENDING'
    END,
    b.created_at,
    b.updated_at
  FROM `bookings` b
  LEFT JOIN `payments` p ON p.booking_id = b.id
  WHERE p.id IS NULL",
  'SELECT 1'
);

PREPARE sync_missing_payments_stmt FROM @sync_missing_payments_sql;
EXECUTE sync_missing_payments_stmt;
DEALLOCATE PREPARE sync_missing_payments_stmt;

INSERT INTO `payments` (
  payment_code,
  booking_id,
  user_id,
  amount,
  method,
  status,
  provider_status,
  created_at,
  updated_at
)
SELECT
  CONCAT('PAY-MIG-', b.id),
  b.id,
  b.user_id,
  b.total_price,
  COALESCE(NULLIF(b.payment_method, ''), 'manual'),
  CASE WHEN b.status = 'cancelled' THEN 'cancelled' ELSE 'waiting' END,
  CASE WHEN b.status = 'cancelled' THEN 'CANCELLED' ELSE 'PENDING' END,
  b.created_at,
  b.updated_at
FROM `bookings` b
LEFT JOIN `payments` p ON p.booking_id = b.id
WHERE p.id IS NULL;

SET @drop_booking_payment_status_sql := IF(
  @booking_payment_status_exists = 1,
  'ALTER TABLE `bookings` DROP COLUMN `payment_status`',
  'SELECT 1'
);

PREPARE drop_booking_payment_status_stmt FROM @drop_booking_payment_status_sql;
EXECUTE drop_booking_payment_status_stmt;
DEALLOCATE PREPARE drop_booking_payment_status_stmt;
