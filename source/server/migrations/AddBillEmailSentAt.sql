USE `tour_db`;

SET @bill_email_column_exists := (
  SELECT COUNT(*)
  FROM INFORMATION_SCHEMA.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE()
    AND TABLE_NAME = 'payments'
    AND COLUMN_NAME = 'bill_email_sent_at'
);

SET @bill_email_sql := IF(
  @bill_email_column_exists = 0,
  'ALTER TABLE `payments` ADD COLUMN `bill_email_sent_at` datetime DEFAULT NULL AFTER `provider_status`',
  'SELECT 1'
);

PREPARE bill_email_stmt FROM @bill_email_sql;
EXECUTE bill_email_stmt;
DEALLOCATE PREPARE bill_email_stmt;
