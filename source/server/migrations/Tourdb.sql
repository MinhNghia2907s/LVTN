-- MySQL seed for tour_db
-- Mock data covers North/Central/South tour regions and related tables.

CREATE DATABASE IF NOT EXISTS `tour_db` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `tour_db`;

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

DROP TABLE IF EXISTS `payments`;
DROP TABLE IF EXISTS `bookings`;
DROP TABLE IF EXISTS `password_reset_tokens`;
DROP TABLE IF EXISTS `promotion_tours`;
DROP TABLE IF EXISTS `promotions`;
DROP TABLE IF EXISTS `reviews`;
DROP TABLE IF EXISTS `testimonials`;
DROP TABLE IF EXISTS `tour_departures`;
DROP TABLE IF EXISTS `tour_itineraries`;
DROP TABLE IF EXISTS `tours`;
DROP TABLE IF EXISTS `users`;

CREATE TABLE `users` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `full_name` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `username` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `password_hash` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `role` enum('user','admin','staff') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'user',
  `status` enum('active','inactive','blocked') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'active',
  `delete_flg` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_users_username` (`username`),
  UNIQUE KEY `uq_users_email` (`email`),
  UNIQUE KEY `uq_users_phone` (`phone`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `tours` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `slug` varchar(180) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `location` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `region` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `departure_point` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `category` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `duration_days` smallint unsigned NOT NULL,
  `duration_label` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `price` decimal(12,0) NOT NULL,
  `rating` decimal(2,1) NOT NULL DEFAULT '0.0',
  `review_count` int unsigned NOT NULL DEFAULT '0',
  `image_url` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `highlights_json` json DEFAULT NULL,
  `inclusions_json` json DEFAULT NULL,
  `status` enum('draft','published','archived') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'published',
  `delete_flg` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_tours_slug` (`slug`),
  KEY `idx_tours_location` (`location`),
  KEY `idx_tours_category` (`category`),
  KEY `idx_tours_price` (`price`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `testimonials` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_name` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `role_label` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `sort_order` int unsigned NOT NULL DEFAULT '0',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_testimonials_sort` (`sort_order`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `promotions` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `discount_type` enum('percent','fixed') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'percent',
  `discount_value` decimal(12,0) NOT NULL,
  `min_travelers` int unsigned NOT NULL DEFAULT '1',
  `status` enum('active','inactive') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'active',
  `starts_at` datetime DEFAULT NULL,
  `ends_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_promotions_code` (`code`),
  KEY `idx_promotions_status` (`status`),
  CONSTRAINT `chk_promotions_code_length` CHECK ((char_length(trim(`code`)) >= 3)),
  CONSTRAINT `chk_promotions_date_range` CHECK (((`starts_at` is null) or (`ends_at` is null) or (`starts_at` <= `ends_at`))),
  CONSTRAINT `chk_promotions_discount_value` CHECK ((`discount_value` > 0)),
  CONSTRAINT `chk_promotions_min_travelers` CHECK ((`min_travelers` >= 1)),
  CONSTRAINT `chk_promotions_name_length` CHECK ((char_length(trim(`name`)) >= 5)),
  CONSTRAINT `chk_promotions_percent_limit` CHECK ((((`discount_type` = _utf8mb4'percent') and (`discount_value` <= 100)) or (`discount_type` = _utf8mb4'fixed')))
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `tour_departures` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `tour_id` bigint unsigned NOT NULL,
  `departure_code` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `departure_date` date NOT NULL,
  `slots_total` int unsigned NOT NULL,
  `slots_booked` int unsigned NOT NULL DEFAULT '0',
  `price` decimal(12,0) NOT NULL,
  `label_text` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` enum('open','nearly_full','closed','completed') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'open',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_departure_code` (`departure_code`),
  KEY `idx_departures_tour_date` (`tour_id`,`departure_date`),
  CONSTRAINT `fk_departures_tour` FOREIGN KEY (`tour_id`) REFERENCES `tours` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=25 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `tour_itineraries` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `tour_id` bigint unsigned NOT NULL,
  `day_number` smallint unsigned NOT NULL,
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_tour_day` (`tour_id`,`day_number`),
  CONSTRAINT `fk_itineraries_tour` FOREIGN KEY (`tour_id`) REFERENCES `tours` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=36 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `reviews` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `tour_id` bigint unsigned NOT NULL,
  `user_id` bigint unsigned NOT NULL,
  `rating` tinyint unsigned NOT NULL,
  `title` varchar(180) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_featured` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_reviews_tour` (`tour_id`),
  KEY `idx_reviews_user` (`user_id`),
  CONSTRAINT `fk_reviews_tour` FOREIGN KEY (`tour_id`) REFERENCES `tours` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_reviews_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `promotion_tours` (
  `promotion_id` bigint unsigned NOT NULL,
  `tour_id` bigint unsigned NOT NULL,
  PRIMARY KEY (`promotion_id`,`tour_id`),
  KEY `fk_promotion_tours_tour` (`tour_id`),
  CONSTRAINT `fk_promotion_tours_promotion` FOREIGN KEY (`promotion_id`) REFERENCES `promotions` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_promotion_tours_tour` FOREIGN KEY (`tour_id`) REFERENCES `tours` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `bookings` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `booking_code` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` bigint unsigned NOT NULL,
  `tour_id` bigint unsigned NOT NULL,
  `departure_id` bigint unsigned NOT NULL,
  `customer_name` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `customer_email` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `customer_phone` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `travelers_count` int unsigned NOT NULL,
  `subtotal_price` decimal(12,0) NOT NULL DEFAULT '0',
  `discount_amount` decimal(12,0) NOT NULL DEFAULT '0',
  `promotion_id` bigint unsigned DEFAULT NULL,
  `promotion_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `total_price` decimal(12,0) NOT NULL,
  `status` enum('pending','confirmed','completed','cancelled') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `delete_flg` tinyint(1) NOT NULL DEFAULT '0',
  `payment_status` enum('waiting','paid','refunded','failed') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'waiting',
  `payment_method` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `notes` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `timeline_json` json DEFAULT NULL,
  `booked_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_booking_code` (`booking_code`),
  KEY `idx_bookings_user` (`user_id`),
  KEY `idx_bookings_tour` (`tour_id`),
  KEY `idx_bookings_departure` (`departure_id`),
  KEY `idx_bookings_promotion` (`promotion_id`),
  KEY `idx_bookings_promotion_code` (`promotion_code`),
  CONSTRAINT `fk_bookings_departure` FOREIGN KEY (`departure_id`) REFERENCES `tour_departures` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_bookings_promotion` FOREIGN KEY (`promotion_id`) REFERENCES `promotions` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_bookings_tour` FOREIGN KEY (`tour_id`) REFERENCES `tours` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_bookings_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_bookings_price` CHECK (((`subtotal_price` >= 0) and (`discount_amount` >= 0) and (`total_price` >= 0) and (`discount_amount` <= `subtotal_price`)))
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `payments` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `payment_code` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `booking_id` bigint unsigned NOT NULL,
  `user_id` bigint unsigned NOT NULL,
  `amount` decimal(12,0) NOT NULL,
  `method` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` enum('waiting','paid','refunded','failed') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'waiting',
  `card_name` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `card_last4` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `paid_at` datetime DEFAULT NULL,
  `provider` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `provider_order_code` bigint DEFAULT NULL,
  `provider_payment_link_id` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `checkout_url` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `qr_code` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `provider_status` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_payment_code` (`payment_code`),
  UNIQUE KEY `uq_payments_booking` (`booking_id`),
  UNIQUE KEY `uq_payments_provider_order_code` (`provider_order_code`),
  KEY `idx_payments_user` (`user_id`),
  CONSTRAINT `fk_payments_booking` FOREIGN KEY (`booking_id`) REFERENCES `bookings` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_payments_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `password_reset_tokens` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint unsigned NOT NULL,
  `token_hash` char(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `expires_at` datetime NOT NULL,
  `used_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_password_reset_token_hash` (`token_hash`),
  KEY `idx_password_reset_user` (`user_id`),
  KEY `idx_password_reset_expires` (`expires_at`),
  CONSTRAINT `fk_password_reset_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `users` (`id`, `full_name`, `username`, `email`, `phone`, `password_hash`, `role`, `status`, `delete_flg`, `created_at`, `updated_at`) VALUES
(1,'Minh Nghĩa User','dh52100953user','dh52100953@gmail.com','0900000000','$2b$10$cuf3hTtRXx7ALPTzgbKr2ORzWokA2VOq7Zy1a877mke/2DGOXkr9S','user','active',0,'2026-03-23 09:00:00','2026-03-23 09:00:00'),
(2,'Minh Nghĩa Quản Trị','dh52100953admin01','admin01@gmail.com','0908111222','$2b$10$cuf3hTtRXx7ALPTzgbKr2ORzWokA2VOq7Zy1a877mke/2DGOXkr9S','admin','active',0,'2026-03-19 08:00:00','2026-03-19 08:00:00'),
(3,'Minh Nghĩa Nhân Viên','dh52100953staff01','staff01@gmail.com','0908333444','$2b$10$cuf3hTtRXx7ALPTzgbKr2ORzWokA2VOq7Zy1a877mke/2DGOXkr9S','staff','active',0,'2026-03-19 08:15:00','2026-03-19 08:15:00'),
(4,'Lan Anh','lananh.mock','lananh@example.com','0912000001','$2b$10$cuf3hTtRXx7ALPTzgbKr2ORzWokA2VOq7Zy1a877mke/2DGOXkr9S','user','active',0,'2026-04-02 10:20:00','2026-04-02 10:20:00'),
(5,'Hoàng Nam','hoangnam.mock','hoangnam@example.com','0912000002','$2b$10$cuf3hTtRXx7ALPTzgbKr2ORzWokA2VOq7Zy1a877mke/2DGOXkr9S','user','active',0,'2026-04-05 14:10:00','2026-04-05 14:10:00');

INSERT INTO `tours` (`id`, `slug`, `title`, `location`, `region`, `departure_point`, `category`, `duration_days`, `duration_label`, `price`, `rating`, `review_count`, `image_url`, `description`, `highlights_json`, `inclusions_json`, `status`, `delete_flg`, `created_at`, `updated_at`) VALUES
(1,'mien-bac-sa-pa-san-may-ban-lang','Sa Pa Săn Mây Và Bản Làng','Lào Cai','Miền Bắc','Hà Nội','Núi rừng',3,'3 ngày 2 đêm',3690000,4.9,148,'https://images.unsplash.com/photo-1528127269322-539801943592?auto=format&fit=crop&w=1200&q=80','Hành trình lên Sa Pa săn mây, ghé bản Cát Cát, chinh phục Fansipan và tận hưởng nhịp sống vùng cao trong lành.','["Bản Cát Cát", "Fansipan Legend", "Núi Hàm Rồng"]','["Xe du lịch khứ hồi", "Khách sạn 3 sao", "3 bữa chính", "Hướng dẫn viên"]','published',0,'2026-03-01 09:00:00','2026-07-12 09:00:00'),
(2,'mien-bac-ha-giang-loop-cao-nguyen-da','Hà Giang Loop Cao Nguyên Đá','Hà Giang','Miền Bắc','Hà Nội','Phiêu lưu',4,'4 ngày 3 đêm',4290000,4.8,126,'https://images.unsplash.com/photo-1527631746610-bca00a040d60?auto=format&fit=crop&w=1200&q=80','Cung đường đèo hùng vĩ qua Quản Bạ, Yên Minh, Đồng Văn, Mèo Vạc và dòng Nho Quế xanh ngọc.','["Cổng trời Quản Bạ", "Sông Nho Quế", "Đèo Mã Pí Lèng"]','["Xe limousine", "Homestay bản địa", "Bữa ăn theo chương trình", "Bảo hiểm du lịch"]','published',0,'2026-03-01 09:10:00','2026-07-12 09:00:00'),
(3,'mien-bac-ha-long-du-thuyen-ky-quan','Hạ Long Du Thuyền Giữa Kỳ Quan','Quảng Ninh','Miền Bắc','Hà Nội','Du thuyền',3,'3 ngày 2 đêm',4990000,4.9,236,'https://images.unsplash.com/photo-1519046904884-53103b34b206?auto=format&fit=crop&w=1200&q=80','Nghỉ đêm trên du thuyền, chèo kayak, ngắm bình minh trên vịnh và thưởng thức hải sản tươi.','["Du thuyền ngủ đêm", "Hang Sửng Sốt", "Kayak trên vịnh"]','["Xe limousine", "Cabin du thuyền", "Ăn uống theo chương trình", "Kayak"]','published',0,'2026-03-01 09:20:00','2026-07-12 09:00:00'),
(4,'mien-bac-ninh-binh-non-nuoc-di-san','Ninh Bình Non Nước Di Sản','Ninh Bình','Miền Bắc','Hà Nội','Di sản',2,'2 ngày 1 đêm',2490000,4.7,118,'https://images.unsplash.com/photo-1500534314209-a25ddb2bd429?auto=format&fit=crop&w=1200&q=80','Khám phá Tràng An, Hang Múa, Bái Đính và khung cảnh non nước đặc trưng vùng cố đô.','["Tràng An", "Hang Múa", "Chùa Bái Đính"]','["Xe du lịch", "Khách sạn 3 sao", "2 bữa chính", "Vé thắng cảnh"]','published',0,'2026-03-01 09:30:00','2026-07-12 09:00:00'),
(5,'mien-trung-da-nang-hoi-an-ruc-nang','Đà Nẵng - Hội An Rực Nắng','Đà Nẵng - Quảng Nam','Miền Trung','TP. Hồ Chí Minh','Biển phố',4,'4 ngày 3 đêm',5590000,4.8,203,'https://images.unsplash.com/photo-1518548419970-58e3b4079ab2?auto=format&fit=crop&w=1200&q=80','Kết hợp nghỉ biển Mỹ Khê, vui chơi Bà Nà Hills, dạo phố cổ Hội An và thưởng thức hải sản miền Trung.','["Biển Mỹ Khê", "Bà Nà Hills", "Phố cổ Hội An"]','["Vé máy bay khứ hồi", "Khách sạn 4 sao", "Buffet hải sản", "Vé tham quan"]','published',0,'2026-03-01 09:40:00','2026-07-12 09:00:00'),
(6,'mien-trung-hue-di-san-am-thuc-co-do','Huế Di Sản Và Ẩm Thực Cố Đô','Thừa Thiên Huế','Miền Trung','Hà Nội','Di sản',3,'3 ngày 2 đêm',4890000,4.8,122,'https://images.unsplash.com/photo-1524492412937-b28074a5d7da?auto=format&fit=crop&w=1200&q=80','Đi qua Đại Nội, chùa Thiên Mụ, lăng Khải Định và thưởng thức tinh hoa ẩm thực xứ Huế.','["Đại Nội", "Lăng Khải Định", "Du thuyền sông Hương"]','["Vé máy bay khứ hồi", "Khách sạn 4 sao", "Bữa tối cung đình", "Vé tham quan"]','published',0,'2026-03-01 09:50:00','2026-07-12 09:00:00'),
(7,'mien-trung-quy-nhon-ky-co-eo-gio','Quy Nhơn Kỳ Co - Eo Gió','Bình Định','Miền Trung','TP. Hồ Chí Minh','Biển đảo',3,'3 ngày 2 đêm',5290000,4.7,109,'https://images.unsplash.com/photo-1500375592092-40eb2168fd21?auto=format&fit=crop&w=1200&q=80','Kỳ nghỉ biển nhẹ nhàng với Kỳ Co, Eo Gió, làng chài Nhơn Lý và ẩm thực miền Trung.','["Kỳ Co", "Eo Gió", "Nhơn Lý"]','["Vé máy bay khứ hồi", "Khách sạn ven biển", "Ăn sáng", "Xe trung chuyển"]','published',0,'2026-03-01 10:00:00','2026-07-12 09:00:00'),
(8,'mien-trung-phong-nha-ke-bang-hang-dong','Phong Nha - Kẻ Bàng Hang Động','Quảng Bình','Miền Trung','Hà Nội','Khám phá thiên nhiên',3,'3 ngày 2 đêm',4590000,4.8,97,'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?auto=format&fit=crop&w=1200&q=80','Khám phá hệ thống hang động, sông Chày - hang Tối và nhịp sống yên bình bên di sản thiên nhiên.','["Động Phong Nha", "Sông Chày", "Hang Tối"]','["Vé máy bay khứ hồi", "Khách sạn 3 sao", "Vé tham quan", "Hướng dẫn viên"]','published',0,'2026-03-01 10:10:00','2026-07-12 09:00:00'),
(9,'mien-nam-phu-quoc-sunset-escape','Phú Quốc Sunset Escape','Kiên Giang','Miền Nam','TP. Hồ Chí Minh','Nghỉ dưỡng biển',3,'3 ngày 2 đêm',6990000,4.9,187,'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=1200&q=80','Chuyến nghỉ dưỡng với cano 4 đảo, lặn ngắm san hô, Sunset Town và những tối thư giãn bên biển.','["Cano 4 đảo", "Sunset Town", "Chợ đêm Dương Đông"]','["Resort 4 sao", "Ăn sáng buffet", "Tour cano", "Xe đưa đón"]','published',0,'2026-03-01 10:20:00','2026-07-12 09:00:00'),
(10,'mien-nam-can-tho-cho-noi-mien-tay','Cần Thơ Chợ Nổi Miền Tây','Cần Thơ','Miền Nam','TP. Hồ Chí Minh','Văn hóa bản địa',2,'2 ngày 1 đêm',2390000,4.7,88,'https://images.unsplash.com/photo-1500534623283-312aade485b7?auto=format&fit=crop&w=1200&q=80','Đi chợ nổi Cái Răng buổi sớm, ghé nhà cổ Bình Thủy và thưởng thức món ngon miền Tây sông nước.','["Chợ nổi Cái Răng", "Nhà cổ Bình Thủy", "Bến Ninh Kiều"]','["Xe du lịch", "Khách sạn 3 sao", "Ăn sáng trên thuyền", "Vé tàu tham quan"]','published',0,'2026-03-01 10:30:00','2026-07-12 09:00:00'),
(11,'mien-nam-con-dao-dau-an-thien-nhien','Côn Đảo Dấu Ấn Thiên Nhiên','Bà Rịa - Vũng Tàu','Miền Nam','TP. Hồ Chí Minh','Biển đảo',3,'3 ngày 2 đêm',8290000,4.9,95,'https://images.unsplash.com/photo-1500375592092-40eb2168fd21?auto=format&fit=crop&w=1200&q=80','Biển trong xanh, không gian tĩnh lặng, hoạt động lặn ngắm san hô và các điểm đến giàu dấu ấn lịch sử.','["Bãi Đầm Trầu", "Hòn Bảy Cạnh", "Nghĩa trang Hàng Dương"]','["Vé máy bay khứ hồi", "Resort 4 sao", "Ăn sáng", "Xe đưa đón sân bay"]','published',0,'2026-03-01 10:40:00','2026-07-12 09:00:00'),
(12,'mien-nam-vung-tau-nghi-duong-cuoi-tuan','Vũng Tàu Nghỉ Dưỡng Cuối Tuần','Bà Rịa - Vũng Tàu','Miền Nam','TP. Hồ Chí Minh','Biển nghỉ dưỡng',2,'2 ngày 1 đêm',2190000,4.6,84,'https://images.unsplash.com/photo-1473116763249-2faaef81ccda?auto=format&fit=crop&w=1200&q=80','Lịch trình ngắn ngày với biển Bãi Sau, hải sản tươi, ngọn hải đăng và thời gian nghỉ dưỡng vừa đủ.','["Bãi Sau", "Ngọn hải đăng", "Hải sản ven biển"]','["Xe khứ hồi", "Khách sạn 3 sao", "Ăn sáng", "Hướng dẫn viên"]','published',0,'2026-03-01 10:50:00','2026-07-12 09:00:00');

INSERT INTO `testimonials` (`id`, `user_name`, `role_label`, `content`, `sort_order`, `created_at`) VALUES
(1,'Lan Anh','Khách gia đình','Tư vấn nhanh, lịch trình rõ và khách sạn đúng như mô tả. Gia đình mình đi miền Trung rất nhẹ nhàng.',1,'2026-04-10 09:00:00'),
(2,'Hoàng Nam','Khách doanh nghiệp','Đặt tour cho nhóm công ty khá gấp nhưng team xử lý mượt, báo giá minh bạch và hỗ trợ tốt.',2,'2026-04-12 11:30:00'),
(3,'Minh Nghĩa','Khách cá nhân','Tour Sa Pa có lịch trình vừa sức, hướng dẫn viên nhiệt tình và các điểm check-in rất đẹp.',3,'2026-04-15 16:45:00'),
(4,'Thu Hà','Khách nghỉ dưỡng','Phú Quốc hợp cho kỳ nghỉ ngắn, resort sạch, xe đón đúng giờ và trải nghiệm cano rất vui.',4,'2026-04-18 13:20:00');

INSERT INTO `promotions` (`id`, `code`, `name`, `discount_type`, `discount_value`, `min_travelers`, `status`, `starts_at`, `ends_at`, `created_at`, `updated_at`) VALUES
(1,'NHOM3G10','Giảm 10% cho nhóm từ 3 khách','percent',10,3,'active',NULL,NULL,'2026-06-01 08:00:00','2026-06-01 08:00:00'),
(2,'MIENBAC15','Ưu đãi 15% tour miền Bắc','percent',15,1,'active','2026-07-01 00:00:00','2026-09-30 23:59:59','2026-06-20 08:00:00','2026-06-20 08:00:00'),
(3,'BIENHE500K','Giảm 500K tour biển hè','fixed',500000,2,'active','2026-07-01 00:00:00','2026-08-31 23:59:59','2026-06-20 08:10:00','2026-06-20 08:10:00'),
(4,'NAMDU15','Ưu đãi nội bộ miền Nam','percent',15,2,'inactive','2026-06-01 00:00:00','2026-06-30 23:59:59','2026-06-01 08:20:00','2026-07-01 08:20:00');

INSERT INTO `tour_departures` (`id`, `tour_id`, `departure_code`, `departure_date`, `slots_total`, `slots_booked`, `price`, `label_text`, `status`, `created_at`, `updated_at`) VALUES
(1,1,'DEP-SAPA-20260808','2026-08-08',24,2,3690000,'Cuối tuần săn mây','open','2026-07-12 09:10:00','2026-07-12 09:10:00'),
(2,1,'DEP-SAPA-20260905','2026-09-05',24,8,3690000,'Mùa lúa chín','open','2026-07-12 09:10:00','2026-07-12 09:10:00'),
(3,2,'DEP-HAGIANG-20260815','2026-08-15',20,1,4290000,'Có nhóm ghép','open','2026-07-12 09:10:00','2026-07-12 09:10:00'),
(4,2,'DEP-HAGIANG-20260912','2026-09-12',20,15,4290000,'Gần đủ đoàn','nearly_full','2026-07-12 09:10:00','2026-07-12 09:10:00'),
(5,3,'DEP-HALONG-20260809','2026-08-09',18,6,4990000,'Du thuyền 5 sao','open','2026-07-12 09:10:00','2026-07-12 09:10:00'),
(6,3,'DEP-HALONG-20260906','2026-09-06',18,10,4990000,'Sunset cruise','open','2026-07-12 09:10:00','2026-07-12 09:10:00'),
(7,4,'DEP-NINHBINH-20260816','2026-08-16',30,12,2490000,'Đi ngắn ngày','open','2026-07-12 09:10:00','2026-07-12 09:10:00'),
(8,4,'DEP-NINHBINH-20260913','2026-09-13',30,26,2490000,'Sắp hết chỗ','nearly_full','2026-07-12 09:10:00','2026-07-12 09:10:00'),
(9,5,'DEP-DANANG-20260812','2026-08-12',26,3,5590000,'Biển hè','open','2026-07-12 09:10:00','2026-07-12 09:10:00'),
(10,5,'DEP-DANANG-20260909','2026-09-09',26,14,5590000,'Nhóm nhỏ','open','2026-07-12 09:10:00','2026-07-12 09:10:00'),
(11,6,'DEP-HUE-20260818','2026-08-18',24,9,4890000,'Ẩm thực cố đô','open','2026-07-12 09:10:00','2026-07-12 09:10:00'),
(12,6,'DEP-HUE-20260915','2026-09-15',24,18,4890000,'Di sản nổi bật','nearly_full','2026-07-12 09:10:00','2026-07-12 09:10:00'),
(13,7,'DEP-QUYNHON-20260820','2026-08-20',22,7,5290000,'Biển đẹp','open','2026-07-12 09:10:00','2026-07-12 09:10:00'),
(14,7,'DEP-QUYNHON-20260917','2026-09-17',22,11,5290000,'Khởi hành sáng','open','2026-07-12 09:10:00','2026-07-12 09:10:00'),
(15,8,'DEP-PHONGNHA-20260822','2026-08-22',20,6,4590000,'Khám phá hang động','open','2026-07-12 09:10:00','2026-07-12 09:10:00'),
(16,8,'DEP-PHONGNHA-20260919','2026-09-19',20,5,4590000,'Thiên nhiên xanh','open','2026-07-12 09:10:00','2026-07-12 09:10:00'),
(17,9,'DEP-PHUQUOC-20260810','2026-08-10',24,2,6990000,'Cano 4 đảo','open','2026-07-12 09:10:00','2026-07-12 09:10:00'),
(18,9,'DEP-PHUQUOC-20260907','2026-09-07',24,12,6990000,'Sunset Town','open','2026-07-12 09:10:00','2026-07-12 09:10:00'),
(19,10,'DEP-CANTHO-20260814','2026-08-14',28,4,2390000,'Chợ nổi sớm','open','2026-07-12 09:10:00','2026-07-12 09:10:00'),
(20,10,'DEP-CANTHO-20260911','2026-09-11',28,6,2390000,'Đi cuối tuần','open','2026-07-12 09:10:00','2026-07-12 09:10:00'),
(21,11,'DEP-CONDAO-20260824','2026-08-24',18,2,8290000,'Biển xanh tĩnh lặng','open','2026-07-12 09:10:00','2026-07-12 09:10:00'),
(22,11,'DEP-CONDAO-20260921','2026-09-21',18,14,8290000,'Resort đẹp','nearly_full','2026-07-12 09:10:00','2026-07-12 09:10:00'),
(23,12,'DEP-VUNGTAU-20260807','2026-08-07',32,10,2190000,'Cuối tuần gần Sài Gòn','open','2026-07-12 09:10:00','2026-07-12 09:10:00'),
(24,12,'DEP-VUNGTAU-20260904','2026-09-04',32,20,2190000,'Gia đình yêu thích','open','2026-07-12 09:10:00','2026-07-12 09:10:00');

INSERT INTO `tour_itineraries` (`id`, `tour_id`, `day_number`, `title`, `description`, `created_at`) VALUES
(1,1,1,'Hà Nội - Sa Pa - Bản Cát Cát','Khởi hành buổi sáng, nhận phòng và dạo bản Cát Cát vào buổi chiều.','2026-07-12 09:20:00'),
(2,1,2,'Fansipan - Núi Hàm Rồng','Đi cáp treo Fansipan, ngắm mây chiều và thưởng thức đặc sản vùng cao.','2026-07-12 09:20:00'),
(3,1,3,'Chợ Sa Pa - trở về Hà Nội','Mua đặc sản địa phương, dùng bữa trưa và lên xe về Hà Nội.','2026-07-12 09:20:00'),
(4,2,1,'Hà Nội - Quản Bạ','Dừng chụp ảnh tại dốc Bắc Sum và cổng trời Quản Bạ.','2026-07-12 09:20:00'),
(5,2,2,'Yên Minh - Đồng Văn - Lũng Cú','Khám phá cao nguyên đá, phố cổ Đồng Văn và cột cờ Lũng Cú.','2026-07-12 09:20:00'),
(6,2,3,'Mã Pí Lèng - sông Nho Quế','Đi thuyền trên sông Nho Quế và ngắm cung đường đèo hùng vĩ.','2026-07-12 09:20:00'),
(7,2,4,'Mèo Vạc - trở về Hà Nội','Ăn sáng, mua quà địa phương và lên xe về lại Hà Nội.','2026-07-12 09:20:00'),
(8,3,1,'Hà Nội - Hạ Long - lên du thuyền','Di chuyển tới Hạ Long, lên tàu, dùng bữa trưa và ngắm vịnh.','2026-07-12 09:20:00'),
(9,3,2,'Hang động - kayak - tiệc tối','Khám phá hang động, chèo kayak và thưởng thức bữa tối trên du thuyền.','2026-07-12 09:20:00'),
(10,3,3,'Bình minh trên vịnh - trở về','Tập thái cực quyền, brunch trên tàu và quay về Hà Nội.','2026-07-12 09:20:00'),
(11,4,1,'Hà Nội - Tràng An - Hang Múa','Đi thuyền Tràng An và leo Hang Múa ngắm toàn cảnh.','2026-07-12 09:20:00'),
(12,4,2,'Bái Đính - trở về','Tham quan chùa Bái Đính, dùng bữa trưa và về lại Hà Nội.','2026-07-12 09:20:00'),
(13,5,1,'Đến Đà Nẵng - biển Mỹ Khê','Đón sân bay, nhận phòng và tự do nghỉ ngơi bên biển Mỹ Khê.','2026-07-12 09:20:00'),
(14,5,2,'Bà Nà Hills - Cầu Vàng','Vui chơi trọn ngày ở Bà Nà Hills và check-in Cầu Vàng.','2026-07-12 09:20:00'),
(15,5,3,'Ngũ Hành Sơn - Hội An','Tham quan Ngũ Hành Sơn, ăn tối và dạo phố cổ Hội An.','2026-07-12 09:20:00'),
(16,5,4,'Mua đặc sản - kết thúc','Mua quà, trả phòng và ra sân bay trở về.','2026-07-12 09:20:00'),
(17,6,1,'Đến Huế - Đại Nội','Nhận phòng khách sạn và tham quan quần thể Đại Nội.','2026-07-12 09:20:00'),
(18,6,2,'Lăng tẩm - chùa Thiên Mụ','Khám phá lăng Khải Định, chùa Thiên Mụ và du thuyền sông Hương.','2026-07-12 09:20:00'),
(19,6,3,'Chợ Đông Ba - trở về','Mua đặc sản Huế, trả phòng và ra sân bay.','2026-07-12 09:20:00'),
(20,7,1,'Bay đến Quy Nhơn - Nhơn Lý','Nhận phòng, ghé làng chài Nhơn Lý và thưởng thức hải sản.','2026-07-12 09:20:00'),
(21,7,2,'Kỳ Co - Eo Gió','Đi cano ra Kỳ Co, chụp ảnh Eo Gió và tắm biển.','2026-07-12 09:20:00'),
(22,7,3,'Mua sắm - kết thúc','Dạo phố biển, mua quà và ra sân bay trở về.','2026-07-12 09:20:00'),
(23,8,1,'Đến Đồng Hới - động Phong Nha','Nhận phòng, tham quan động Phong Nha và nghỉ đêm tại Đồng Hới.','2026-07-12 09:20:00'),
(24,8,2,'Sông Chày - hang Tối','Vui chơi zipline, chèo kayak và khám phá hang Tối.','2026-07-12 09:20:00'),
(25,8,3,'Biển Nhật Lệ - trở về','Tự do tắm biển, mua đặc sản và ra sân bay.','2026-07-12 09:20:00'),
(26,9,1,'Đến Phú Quốc - Sunset Town','Nhận phòng resort và ngắm hoàng hôn tại Sunset Town.','2026-07-12 09:20:00'),
(27,9,2,'Cano 4 đảo - lặn san hô','Di chuyển bằng cano đến các đảo nổi bật và lặn ngắm san hô.','2026-07-12 09:20:00'),
(28,9,3,'Chợ đêm Dương Đông - kết thúc','Tự do mua sắm đặc sản trước khi ra sân bay.','2026-07-12 09:20:00'),
(29,10,1,'TP. Hồ Chí Minh - Cần Thơ','Di chuyển về miền Tây, nhận phòng và dạo bến Ninh Kiều.','2026-07-12 09:20:00'),
(30,10,2,'Chợ nổi Cái Răng - trở về','Đi thuyền thăm chợ nổi lúc bình minh, ăn sáng trên thuyền và trở về.','2026-07-12 09:20:00'),
(31,11,1,'Đến Côn Đảo - nghỉ dưỡng','Nhận phòng, tham quan bãi biển và tận hưởng không gian yên tĩnh.','2026-07-12 09:20:00'),
(32,11,2,'Đầm Trầu - lặn ngắm san hô','Dành thời gian cho hoạt động biển, bơi lặn và khám phá thiên nhiên.','2026-07-12 09:20:00'),
(33,11,3,'Di tích lịch sử - trở về','Tham quan các điểm di tích nổi bật trước khi kết thúc chuyến đi.','2026-07-12 09:20:00'),
(34,12,1,'TP. Hồ Chí Minh - Vũng Tàu','Di chuyển đến Vũng Tàu, nhận phòng và tự do tắm biển Bãi Sau.','2026-07-12 09:20:00'),
(35,12,2,'Hải đăng - hải sản - trở về','Tham quan ngọn hải đăng, dùng bữa hải sản và về lại TP. Hồ Chí Minh.','2026-07-12 09:20:00');

INSERT INTO `reviews` (`id`, `tour_id`, `user_id`, `rating`, `title`, `content`, `is_featured`, `created_at`) VALUES
(1,1,4,5,'Sa Pa rất đáng đi','Lịch trình vừa sức, khách sạn sạch và hướng dẫn viên hỗ trợ nhiệt tình.',1,'2026-07-01 10:00:00'),
(2,2,5,5,'Hà Giang cảnh quá đẹp','Đường đèo hùng vĩ, homestay thân thiện và trải nghiệm thuyền sông Nho Quế rất ấn tượng.',1,'2026-07-02 11:20:00'),
(3,5,1,5,'Miền Trung trọn vẹn','Đà Nẵng - Hội An có lịch trình hợp lý, thời gian tự do đủ thoải mái.',1,'2026-07-03 14:40:00'),
(4,6,4,4,'Huế nhẹ nhàng','Ẩm thực ngon, điểm tham quan đẹp, phù hợp gia đình thích văn hóa.',0,'2026-07-04 09:15:00'),
(5,9,5,5,'Phú Quốc nghỉ dưỡng tốt','Resort đẹp, cano 4 đảo vui và hỗ trợ check-in nhanh.',1,'2026-07-05 15:30:00'),
(6,10,1,4,'Cần Thơ gần gũi','Chợ nổi buổi sáng rất thú vị, lịch trình ngắn nhưng đủ điểm chính.',0,'2026-07-06 08:10:00'),
(7,11,4,5,'Côn Đảo yên bình','Biển trong, không gian tĩnh và dịch vụ đưa đón đúng giờ.',1,'2026-07-07 13:25:00'),
(8,12,5,4,'Vũng Tàu hợp cuối tuần','Di chuyển nhanh, khách sạn ổn và đồ ăn hải sản ngon.',0,'2026-07-08 18:00:00');

INSERT INTO `promotion_tours` (`promotion_id`, `tour_id`) VALUES
(1,5),(1,8),(1,10),(2,1),(2,2),(2,3),(2,4),(3,5),(3,7),(3,9),(3,11),(3,12),(4,9),(4,10),(4,11),(4,12);

INSERT INTO `bookings` (`id`, `booking_code`, `user_id`, `tour_id`, `departure_id`, `customer_name`, `customer_email`, `customer_phone`, `travelers_count`, `subtotal_price`, `discount_amount`, `promotion_id`, `promotion_code`, `total_price`, `status`, `delete_flg`, `payment_status`, `payment_method`, `notes`, `timeline_json`, `booked_at`, `created_at`, `updated_at`) VALUES
(1,'BK-2026-000001',1,1,1,'Minh Nghĩa User','dh52100953@gmail.com','0900000000',2,7380000,0,NULL,NULL,7380000,'confirmed',0,'paid','payos','Yêu cầu phòng view núi.','[{"time":"2026-07-12 08:30","title":"Yêu cầu đặt tour đã được tạo","detail":"Hệ thống đã tạm giữ chỗ cho 2 hành khách."},{"time":"2026-07-12 08:35","title":"Thanh toán thành công","detail":"Booking được chuyển sang trạng thái đã xác nhận."}]','2026-07-12 08:30:00','2026-07-12 08:30:00','2026-07-12 08:35:00'),
(2,'BK-2026-000002',4,5,9,'Lan Anh','lananh@example.com','0912000001',3,16770000,1677000,1,'NHOM3G10',15093000,'pending',0,'waiting','payos','Gia đình có trẻ nhỏ.','[{"time":"2026-07-12 09:05","title":"Yêu cầu đặt tour đã được tạo","detail":"Hệ thống đã tạm giữ chỗ cho 3 hành khách."},{"time":"2026-07-12 09:06","title":"Chờ thanh toán","detail":"Cần hoàn tất thanh toán để khóa chỗ chính thức."}]','2026-07-12 09:05:00','2026-07-12 09:05:00','2026-07-12 09:06:00'),
(3,'BK-2026-000003',5,9,17,'Hoàng Nam','hoangnam@example.com','0912000002',2,13980000,500000,3,'BIENHE500K',13480000,'completed',0,'paid','credit_card','Ưu tiên phòng yên tĩnh.','[{"time":"2026-07-10 14:00","title":"Yêu cầu đặt tour đã được tạo","detail":"Hệ thống đã tạm giữ chỗ cho 2 hành khách."},{"time":"2026-07-10 14:10","title":"Thanh toán thành công","detail":"Booking đã được xác nhận."},{"time":"2026-08-13 18:00","title":"Hoàn tất chuyến đi","detail":"Tour đã kết thúc và booking được đánh dấu hoàn tất."}]','2026-07-10 14:00:00','2026-07-10 14:00:00','2026-08-13 18:00:00'),
(4,'BK-2026-000004',1,10,19,'Minh Nghĩa User','dh52100953@gmail.com','0900000000',4,9560000,956000,1,'NHOM3G10',8604000,'cancelled',0,'refunded','bank_transfer','Hủy do đổi lịch cá nhân.','[{"time":"2026-07-09 10:00","title":"Yêu cầu đặt tour đã được tạo","detail":"Hệ thống đã tạm giữ chỗ cho 4 hành khách."},{"time":"2026-07-09 10:20","title":"Thanh toán thành công","detail":"Booking đã được xác nhận."},{"time":"2026-07-11 16:30","title":"Đã hủy booking","detail":"Hoàn tiền đã được ghi nhận."}]','2026-07-09 10:00:00','2026-07-09 10:00:00','2026-07-11 16:30:00'),
(5,'BK-2026-000005',4,2,3,'Lan Anh','lananh@example.com','0912000001',1,4290000,0,NULL,NULL,4290000,'pending',0,'waiting','Chưa thanh toán','Cần tư vấn thêm về hành lý.','[{"time":"2026-07-12 10:15","title":"Yêu cầu đặt tour đã được tạo","detail":"Hệ thống đã tạm giữ chỗ cho 1 hành khách."}]','2026-07-12 10:15:00','2026-07-12 10:15:00','2026-07-12 10:15:00'),
(6,'BK-2026-000006',5,11,21,'Hoàng Nam','hoangnam@example.com','0912000002',2,16580000,500000,3,'BIENHE500K',16080000,'confirmed',0,'paid','payos','Không có ghi chú thêm.','[{"time":"2026-07-12 11:00","title":"Yêu cầu đặt tour đã được tạo","detail":"Hệ thống đã tạm giữ chỗ cho 2 hành khách."},{"time":"2026-07-12 11:04","title":"Thanh toán PayOS hoàn tất","detail":"PayOS đã xác nhận giao dịch thành công."}]','2026-07-12 11:00:00','2026-07-12 11:00:00','2026-07-12 11:04:00');

INSERT INTO `payments` (`id`, `payment_code`, `booking_id`, `user_id`, `amount`, `method`, `status`, `card_name`, `card_last4`, `paid_at`, `provider`, `provider_order_code`, `provider_payment_link_id`, `checkout_url`, `qr_code`, `provider_status`, `created_at`, `updated_at`) VALUES
(1,'PAY-2026-000001',1,1,7380000,'payos','paid',NULL,NULL,'2026-07-12 08:35:00','payos',202607120001,'mock-link-000001','https://pay.payos.vn/web/mock-link-000001','MOCK_QR_BK_2026_000001','PAID','2026-07-12 08:31:00','2026-07-12 08:35:00'),
(2,'PAY-2026-000002',2,4,15093000,'payos','waiting',NULL,NULL,NULL,'payos',202607120002,'mock-link-000002','https://pay.payos.vn/web/mock-link-000002','MOCK_QR_BK_2026_000002','PENDING','2026-07-12 09:06:00','2026-07-12 09:06:00'),
(3,'PAY-2026-000003',3,5,13480000,'credit_card','paid','HOANG NAM','4242','2026-07-10 14:10:00','stripe',202607100003,'mock-card-000003','https://checkout.example.com/mock-card-000003',NULL,'PAID','2026-07-10 14:02:00','2026-07-10 14:10:00'),
(4,'PAY-2026-000004',4,1,8604000,'bank_transfer','refunded',NULL,NULL,'2026-07-09 10:20:00','manual',202607090004,'mock-bank-000004',NULL,NULL,'REFUNDED','2026-07-09 10:05:00','2026-07-11 16:30:00'),
(5,'PAY-2026-000006',6,5,16080000,'payos','paid',NULL,NULL,'2026-07-12 11:04:00','payos',202607120006,'mock-link-000006','https://pay.payos.vn/web/mock-link-000006','MOCK_QR_BK_2026_000006','PAID','2026-07-12 11:01:00','2026-07-12 11:04:00');

INSERT INTO `password_reset_tokens` (`id`, `user_id`, `token_hash`, `expires_at`, `used_at`, `created_at`) VALUES
(1,4,'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa','2026-07-01 23:59:59','2026-07-01 10:15:00','2026-07-01 10:00:00');

/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;
/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;
