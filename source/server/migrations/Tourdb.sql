-- MySQL dump 10.13  Distrib 8.0.45, for Win64 (x86_64)
--
-- Host: localhost    Database: tour_db
-- ------------------------------------------------------
-- Server version	8.0.45

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `bookings`
--

DROP TABLE IF EXISTS bookings;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE bookings (
  id bigint unsigned NOT NULL AUTO_INCREMENT,
  booking_code varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  user_id bigint unsigned NOT NULL,
  tour_id bigint unsigned NOT NULL,
  departure_id bigint unsigned NOT NULL,
  customer_name varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  customer_email varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  customer_phone varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  travelers_count int unsigned NOT NULL,
  subtotal_price decimal(12,0) NOT NULL DEFAULT '0',
  discount_amount decimal(12,0) NOT NULL DEFAULT '0',
  promotion_id bigint unsigned DEFAULT NULL,
  promotion_code varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  total_price decimal(12,0) NOT NULL,
  `status` enum('pending','confirmed','completed','cancelled') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  delete_flg tinyint(1) NOT NULL DEFAULT '0',
  payment_status enum('waiting','paid','refunded','failed') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'waiting',
  payment_method varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  notes text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  timeline_json json DEFAULT NULL,
  booked_at datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  created_at datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_booking_code (booking_code),
  KEY idx_bookings_user (user_id),
  KEY idx_bookings_tour (tour_id),
  KEY idx_bookings_departure (departure_id),
  KEY idx_bookings_promotion (promotion_id),
  KEY idx_bookings_promotion_code (promotion_code),
  CONSTRAINT fk_bookings_departure FOREIGN KEY (departure_id) REFERENCES tour_departures (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_bookings_promotion FOREIGN KEY (promotion_id) REFERENCES promotions (id) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT fk_bookings_tour FOREIGN KEY (tour_id) REFERENCES tours (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_bookings_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_bookings_price CHECK (((`subtotal_price` >= 0) and (`discount_amount` >= 0) and (`total_price` >= 0) and (`discount_amount` <= `subtotal_price`)))
) ENGINE=InnoDB AUTO_INCREMENT=42 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `bookings`
--

LOCK TABLES bookings WRITE;
/*!40000 ALTER TABLE bookings DISABLE KEYS */;
INSERT INTO bookings VALUES (33,'BK-2026-43252854',1,12,23,'Minh Nghĩa User','dh52100953@gmail.com','0900000000',1,10000,0,NULL,NULL,10000,'pending',0,'waiting','payos','Không có ghi chú thêm.','[{\"time\": \"2026-07-02 08:20\", \"title\": \"Yêu cầu đặt tour đã được tạo\", \"detail\": \"Hệ thống đã tạm giữ chỗ cho 1 hành khách.\"}, {\"time\": \"2026-07-02 08:20\", \"title\": \"Chờ thanh toán\", \"detail\": \"Cần hoàn tất thanh toán để khóa chỗ chính thức.\"}, {\"time\": \"2026-07-02 08:20\", \"title\": \"Khởi tạo thanh toán PayOS\", \"detail\": \"Hệ thống đã tạo yêu cầu thanh toán PayOS cho booking này.\"}]','2026-07-02 15:20:32','2026-07-02 15:20:32','2026-07-02 15:20:33'),(34,'BK-2026-77899139',1,17,74,'Minh Nghĩa User','dh52100953@gmail.com','0900000000',1,8000,0,NULL,NULL,8000,'pending',0,'waiting','payos','Không có ghi chú thêm.','[{\"time\": \"2026-07-02 09:32\", \"title\": \"Yêu cầu đặt tour đã được tạo\", \"detail\": \"Hệ thống đã tạm giữ chỗ cho 1 hành khách.\"}, {\"time\": \"2026-07-02 09:32\", \"title\": \"Chờ thanh toán\", \"detail\": \"Cần hoàn tất thanh toán để khóa chỗ chính thức.\"}, {\"time\": \"2026-07-02 09:33\", \"title\": \"Khởi tạo thanh toán PayOS\", \"detail\": \"Hệ thống đã tạo yêu cầu thanh toán PayOS cho booking này.\"}]','2026-07-02 16:32:58','2026-07-02 16:32:58','2026-07-02 16:33:03'),(35,'BK-2026-15533840',1,12,23,'Minh Nghĩa User','dh52100953@gmail.com','0900000000',3,30000,900,NULL,'DONG1',29100,'pending',0,'waiting','Chưa thanh toán','Không có ghi chú thêm.','[{\"time\": \"2026-07-05 07:39\", \"title\": \"Yêu cầu đặt tour đã được tạo\", \"detail\": \"Hệ thống đã tạm giữ chỗ cho 3 hành khách.\"}, {\"time\": \"2026-07-05 07:39\", \"title\": \"Chờ thanh toán\", \"detail\": \"Cần hoàn tất thanh toán để khóa chỗ chính thức.\"}]','2026-07-05 14:39:15','2026-07-05 14:39:15','2026-07-05 14:39:15'),(36,'BK-2026-17624281',1,12,23,'Minh Nghĩa User','dh52100953@gmail.com','0900000000',4,40000,1200,NULL,'DONG1',38800,'pending',0,'waiting','Chưa thanh toán','Không có ghi chú thêm.','[{\"time\": \"2026-07-05 07:39\", \"title\": \"Yêu cầu đặt tour đã được tạo\", \"detail\": \"Hệ thống đã tạm giữ chỗ cho 4 hành khách.\"}, {\"time\": \"2026-07-05 07:39\", \"title\": \"Chờ thanh toán\", \"detail\": \"Cần hoàn tất thanh toán để khóa chỗ chính thức.\"}]','2026-07-05 14:39:36','2026-07-05 14:39:36','2026-07-05 14:39:36'),(37,'BK-2026-79678393',1,12,23,'Minh Nghĩa User','dh52100953@gmail.com','0900000000',1,10000,0,NULL,NULL,10000,'pending',0,'waiting','Chưa thanh toán','Không có ghi chú thêm.','[{\"time\": \"2026-07-05 07:49\", \"title\": \"Yêu cầu đặt tour đã được tạo\", \"detail\": \"Hệ thống đã tạm giữ chỗ cho 1 hành khách.\"}, {\"time\": \"2026-07-05 07:49\", \"title\": \"Chờ thanh toán\", \"detail\": \"Cần hoàn tất thanh toán để khóa chỗ chính thức.\"}]','2026-07-05 14:49:56','2026-07-05 14:49:56','2026-07-05 14:49:56'),(38,'BK-2026-64531954',1,12,23,'Minh Nghĩa User','dh52100953@gmail.com','0900000000',3,30000,900,NULL,'DONG1',29100,'pending',0,'waiting','Chưa thanh toán','Không có ghi chú thêm.','[{\"time\": \"2026-07-05 08:20\", \"title\": \"Yêu cầu đặt tour đã được tạo\", \"detail\": \"Hệ thống đã tạm giữ chỗ cho 3 hành khách.\"}, {\"time\": \"2026-07-05 08:20\", \"title\": \"Chờ thanh toán\", \"detail\": \"Cần hoàn tất thanh toán để khóa chỗ chính thức.\"}]','2026-07-05 15:20:45','2026-07-05 15:20:45','2026-07-05 15:20:45'),(39,'BK-2026-55685163',1,17,73,'Minh Nghĩa User','dh52100953@gmail.com','0900000000',1,8000,8000,NULL,'HE2',0,'pending',0,'waiting','Chưa thanh toán','Không có ghi chú thêm.','[{\"time\": \"2026-07-05 08:35\", \"title\": \"Yêu cầu đặt tour đã được tạo\", \"detail\": \"Hệ thống đã tạm giữ chỗ cho 1 hành khách.\"}, {\"time\": \"2026-07-05 08:35\", \"title\": \"Chờ thanh toán\", \"detail\": \"Cần hoàn tất thanh toán để khóa chỗ chính thức.\"}]','2026-07-05 15:35:56','2026-07-05 15:35:56','2026-07-05 15:35:56'),(40,'BK-2026-00548185',1,12,23,'Minh Nghĩa User','dh52100953@gmail.com','0900000000',3,30000,900,NULL,'DONG1',29100,'pending',0,'waiting','Chưa thanh toán','Không có ghi chú thêm.','[{\"time\": \"2026-07-05 08:43\", \"title\": \"Yêu cầu đặt tour đã được tạo\", \"detail\": \"Hệ thống đã tạm giữ chỗ cho 3 hành khách.\"}, {\"time\": \"2026-07-05 08:43\", \"title\": \"Chờ thanh toán\", \"detail\": \"Cần hoàn tất thanh toán để khóa chỗ chính thức.\"}]','2026-07-05 15:43:25','2026-07-05 15:43:25','2026-07-05 15:43:25'),(41,'BK-2026-97259867',1,12,24,'Minh Nghĩa User','dh52100953@gmail.com','0900000000',3,30000,900,NULL,'DONG1',29100,'cancelled',0,'refunded','payos','ăn chay','[{\"time\": \"2026-07-05 08:59\", \"title\": \"Yêu cầu đặt tour đã được tạo\", \"detail\": \"Hệ thống đã tạm giữ chỗ cho 3 hành khách.\"}, {\"time\": \"2026-07-05 08:59\", \"title\": \"Chờ thanh toán\", \"detail\": \"Cần hoàn tất thanh toán để khóa chỗ chính thức.\"}, {\"time\": \"2026-07-05 08:59\", \"title\": \"Khởi tạo thanh toán PayOS\", \"detail\": \"Hệ thống đã tạo yêu cầu thanh toán PayOS cho booking này.\"}, {\"time\": \"2026-07-05 09:00\", \"title\": \"Thanh toán PayOS hoàn tất\", \"detail\": \"PayOS đã xác nhận giao dịch thành công và booking được chuyển sang trạng thái đã xác nhận.\"}, {\"time\": \"2026-07-05 13:45\", \"title\": \"Đã hủy booking\", \"detail\": \"Booking đã được hủy từ phía người dùng.\"}]','2026-07-05 15:59:32','2026-07-05 15:59:32','2026-07-05 20:45:43');
/*!40000 ALTER TABLE bookings ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `password_reset_tokens`
--

DROP TABLE IF EXISTS password_reset_tokens;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE password_reset_tokens (
  id bigint unsigned NOT NULL AUTO_INCREMENT,
  user_id bigint unsigned NOT NULL,
  token_hash char(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  expires_at datetime NOT NULL,
  used_at datetime DEFAULT NULL,
  created_at datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_password_reset_token_hash (token_hash),
  KEY idx_password_reset_user (user_id),
  KEY idx_password_reset_expires (expires_at),
  CONSTRAINT fk_password_reset_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `password_reset_tokens`
--

LOCK TABLES password_reset_tokens WRITE;
/*!40000 ALTER TABLE password_reset_tokens DISABLE KEYS */;
/*!40000 ALTER TABLE password_reset_tokens ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payments`
--

DROP TABLE IF EXISTS payments;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE payments (
  id bigint unsigned NOT NULL AUTO_INCREMENT,
  payment_code varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  booking_id bigint unsigned NOT NULL,
  user_id bigint unsigned NOT NULL,
  amount decimal(12,0) NOT NULL,
  method varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` enum('waiting','paid','refunded','failed') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'waiting',
  card_name varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  card_last4 varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  paid_at datetime DEFAULT NULL,
  provider varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  provider_order_code bigint DEFAULT NULL,
  provider_payment_link_id varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  checkout_url text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  qr_code text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  provider_status varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  created_at datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_payment_code (payment_code),
  UNIQUE KEY uq_payments_booking (booking_id),
  UNIQUE KEY uq_payments_provider_order_code (provider_order_code),
  KEY idx_payments_user (user_id),
  CONSTRAINT fk_payments_booking FOREIGN KEY (booking_id) REFERENCES bookings (id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_payments_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payments`
--

LOCK TABLES payments WRITE;
/*!40000 ALTER TABLE payments DISABLE KEYS */;
INSERT INTO payments VALUES (16,'PAY-2026-43357493',33,1,10000,'payos','waiting',NULL,NULL,NULL,'payos',178298043357424,'06da4f9e99b84180bad45bdd3ce8b1cb','https://pay.payos.vn/web/06da4f9e99b84180bad45bdd3ce8b1cb','00020101021238570010A000000727012700069704220113VQRQAKDQM10040208QRIBFTTA53037045405100005802VN62210817TT BK2026432528546304ACC0','PENDING','2026-07-02 15:20:33','2026-07-02 15:20:34'),(17,'PAY-2026-78315152',34,1,8000,'payos','waiting',NULL,NULL,NULL,'payos',178298478315171,'e1d3b48388cd4c66a05deb3e175c0b12','https://pay.payos.vn/web/e1d3b48388cd4c66a05deb3e175c0b12','00020101021238570010A000000727012700069704220113VQRQAKDRM93140208QRIBFTTA5303704540480005802VN62210817TT BK20267789913963044848','PENDING','2026-07-02 16:33:03','2026-07-02 16:33:03'),(18,'PAY-2026-97925475',41,1,29100,'payos','paid',NULL,NULL,'2026-07-05 09:00:14','payos',178324197925422,'87aa4838780b4aacbf0133d25b5e1f9f','https://pay.payos.vn/web/87aa4838780b4aacbf0133d25b5e1f9f','00020101021238570010A000000727012700069704220113VQRQAKFOH88780208QRIBFTTA53037045405291005802VN62210817TT BK2026972598676304A184','PAID','2026-07-05 15:59:39','2026-07-05 16:00:14');
/*!40000 ALTER TABLE payments ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `promotion_tours`
--

DROP TABLE IF EXISTS promotion_tours;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE promotion_tours (
  promotion_id bigint unsigned NOT NULL,
  tour_id bigint unsigned NOT NULL,
  PRIMARY KEY (promotion_id,tour_id),
  KEY fk_promotion_tours_tour (tour_id),
  CONSTRAINT fk_promotion_tours_promotion FOREIGN KEY (promotion_id) REFERENCES promotions (id) ON DELETE CASCADE,
  CONSTRAINT fk_promotion_tours_tour FOREIGN KEY (tour_id) REFERENCES tours (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `promotion_tours`
--

LOCK TABLES promotion_tours WRITE;
/*!40000 ALTER TABLE promotion_tours DISABLE KEYS */;
INSERT INTO promotion_tours VALUES (4,1),(5,1),(6,12),(7,17);
/*!40000 ALTER TABLE promotion_tours ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `promotions`
--

DROP TABLE IF EXISTS promotions;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE promotions (
  id bigint unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  discount_type enum('percent','fixed') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'percent',
  discount_value decimal(12,0) NOT NULL,
  min_travelers int unsigned NOT NULL DEFAULT '1',
  `status` enum('active','inactive') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'active',
  starts_at datetime DEFAULT NULL,
  ends_at datetime DEFAULT NULL,
  created_at datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_promotions_code (`code`),
  KEY idx_promotions_status (`status`),
  CONSTRAINT chk_promotions_code_length CHECK ((char_length(trim(`code`)) >= 3)),
  CONSTRAINT chk_promotions_date_range CHECK (((`starts_at` is null) or (`ends_at` is null) or (`starts_at` <= `ends_at`))),
  CONSTRAINT chk_promotions_discount_value CHECK ((`discount_value` > 0)),
  CONSTRAINT chk_promotions_min_travelers CHECK ((`min_travelers` >= 1)),
  CONSTRAINT chk_promotions_name_length CHECK ((char_length(trim(`name`)) >= 5)),
  CONSTRAINT chk_promotions_percent_limit CHECK ((((`discount_type` = _utf8mb4'percent') and (`discount_value` <= 100)) or (`discount_type` = _utf8mb4'fixed')))
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `promotions`
--

LOCK TABLES promotions WRITE;
/*!40000 ALTER TABLE promotions DISABLE KEYS */;
INSERT INTO promotions VALUES (1,'TOURGROUP10','Giam 10% cho nhom tu 3 khach','percent',10,3,'active',NULL,NULL,'2026-06-05 13:56:24','2026-06-05 13:56:24'),(3,'DDDD','Mùa hè','percent',2,1,'active','2026-07-02 22:19:00','2026-07-04 22:19:00','2026-07-02 22:21:30','2026-07-02 22:21:30'),(4,'ĐÔNG','Mùa Đông','percent',2,3,'active','2026-07-02 15:36:00','2026-07-08 15:36:00','2026-07-02 22:36:57','2026-07-02 22:37:07'),(5,'XUAN','Mùa Xuân','percent',5,3,'active','2026-07-04 08:24:00','2026-07-07 08:24:00','2026-07-04 15:24:38','2026-07-04 15:24:50'),(6,'DONG1','Đông 1','percent',3,3,'active','2026-07-04 15:34:00','2026-07-09 15:34:00','2026-07-04 15:34:17','2026-07-04 15:34:17'),(7,'HE2','Mùa Hè','fixed',10000,1,'active','2026-07-05 15:34:00','2026-07-06 15:34:00','2026-07-05 15:35:01','2026-07-05 15:35:01');
/*!40000 ALTER TABLE promotions ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `reviews`
--

DROP TABLE IF EXISTS reviews;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE reviews (
  id bigint unsigned NOT NULL AUTO_INCREMENT,
  tour_id bigint unsigned NOT NULL,
  user_id bigint unsigned NOT NULL,
  rating tinyint unsigned NOT NULL,
  title varchar(180) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  content text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  is_featured tinyint(1) NOT NULL DEFAULT '0',
  created_at datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_reviews_tour (tour_id),
  KEY idx_reviews_user (user_id),
  CONSTRAINT fk_reviews_tour FOREIGN KEY (tour_id) REFERENCES tours (id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_reviews_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `reviews`
--

LOCK TABLES reviews WRITE;
/*!40000 ALTER TABLE reviews DISABLE KEYS */;
INSERT INTO reviews VALUES (1,2,1,5,'Chuyến đi rất trọn vẹn','Lịch trình rõ ràng, biển đẹp, khách sạn ổn và đặt tour rất nhanh.',1,'2026-03-20 09:00:00'),(2,1,2,5,'Sa Pa đáng để quay lại','Thời tiết dễ chịu, cảnh đẹp và hướng dẫn viên hỗ trợ rất nhiệt tình.',1,'2026-03-21 08:15:00'),(3,3,1,4,'Phù hợp cho nghỉ dưỡng','Resort đẹp, tour cano vui và lịch trình vừa phải cho gia đình.',0,'2026-04-11 10:30:00'),(4,15,2,5,'Pù Luông rất thư giãn','Không khí trong lành, phòng đẹp và khung cảnh xanh mát đúng kiểu nghỉ ngơi.',1,'2026-03-26 17:45:00');
/*!40000 ALTER TABLE reviews ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `tour_departures`
--

DROP TABLE IF EXISTS tour_departures;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE tour_departures (
  id bigint unsigned NOT NULL AUTO_INCREMENT,
  tour_id bigint unsigned NOT NULL,
  departure_code varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  departure_date date NOT NULL,
  slots_total int unsigned NOT NULL,
  slots_booked int unsigned NOT NULL DEFAULT '0',
  price decimal(12,0) NOT NULL,
  label_text varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` enum('open','nearly_full','closed','completed') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'open',
  created_at datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_departure_code (departure_code),
  KEY idx_departures_tour_date (tour_id,departure_date),
  CONSTRAINT fk_departures_tour FOREIGN KEY (tour_id) REFERENCES tours (id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=75 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tour_departures`
--

LOCK TABLES tour_departures WRITE;
/*!40000 ALTER TABLE tour_departures DISABLE KEYS */;
INSERT INTO tour_departures VALUES (3,2,'DEP-DANANG-0411','2026-04-11',24,6,5000,'Phổ biến','open','2026-06-05 13:55:58','2026-07-02 15:16:25'),(4,2,'DEP-DANANG-0425','2026-04-25',24,14,5000,'Nhóm nhỏ','open','2026-06-05 13:55:58','2026-07-02 15:03:51'),(5,3,'DEP-PHUQUOC-0408','2026-04-08',20,14,6000,'Sắp hết chỗ','open','2026-06-05 13:55:58','2026-07-02 15:04:19'),(6,3,'DEP-PHUQUOC-0502','2026-05-02',24,10,6000,'Dịp lễ','open','2026-06-05 13:55:58','2026-07-02 15:04:19'),(7,4,'DEP-HAGIANG-0414','2026-04-14',20,11,7000,'Bán chạy','open','2026-06-05 13:55:58','2026-07-02 15:04:45'),(8,4,'DEP-HAGIANG-0509','2026-05-09',24,6,7000,'Có nhóm ghép','open','2026-06-05 13:55:58','2026-07-02 15:04:45'),(9,5,'DEP-HALONG-0418','2026-04-18',16,8,3000,'Cao cấp','open','2026-06-05 13:55:58','2026-07-02 15:05:16'),(10,5,'DEP-HALONG-0515','2026-05-15',16,4,3000,'Sunset cruise','open','2026-06-05 13:55:58','2026-07-02 15:05:16'),(11,6,'DEP-DALAT-0410','2026-04-10',24,9,2000,'Khí hậu đẹp','open','2026-06-05 13:55:58','2026-07-02 15:09:26'),(12,6,'DEP-DALAT-0424','2026-04-24',24,13,2000,'Cuối tuần đẹp trời','open','2026-06-05 13:55:58','2026-07-02 15:09:26'),(13,7,'DEP-NHATRANG-0416','2026-04-16',24,7,4000,'Gia đình yêu thích','open','2026-06-05 13:55:58','2026-07-02 15:09:26'),(14,7,'DEP-NHATRANG-0507','2026-05-07',24,11,4000,'Có show biển đêm','open','2026-06-05 13:55:58','2026-07-02 15:09:26'),(15,8,'DEP-NINHBINH-0412','2026-04-12',30,12,2000,'Đi ngắn ngày','open','2026-06-05 13:55:58','2026-07-02 15:09:26'),(16,8,'DEP-NINHBINH-0503','2026-05-03',30,8,2000,'Phong cảnh mùa lúa','open','2026-06-05 13:55:58','2026-07-02 15:09:26'),(17,9,'DEP-QUYNHON-0417','2026-04-17',22,10,6000,'Biển đẹp','open','2026-06-05 13:55:58','2026-07-02 15:09:26'),(18,9,'DEP-QUYNHON-0508','2026-05-08',22,7,6000,'Khởi hành sáng','open','2026-06-05 13:55:58','2026-07-02 15:09:26'),(19,10,'DEP-MOCCHAU-0418','2026-04-18',20,9,8000,'Đồi chè xanh','open','2026-06-05 13:55:58','2026-07-02 15:09:26'),(20,10,'DEP-MOCCHAU-0509','2026-05-09',20,6,8000,'Cuối tuần thư giãn','open','2026-06-05 13:55:58','2026-07-02 15:09:26'),(21,11,'DEP-HUE-0420','2026-04-20',24,10,5500,'Ẩm thực cố đô','open','2026-06-05 13:55:58','2026-07-02 15:09:26'),(22,11,'DEP-HUE-0511','2026-05-11',24,5,5500,'Di sản nổi bật','open','2026-06-05 13:55:58','2026-07-02 15:09:26'),(23,12,'DEP-MUINE-0413','2026-04-13',26,24,10000,'Nắng gió đẹp','open','2026-06-05 13:55:58','2026-07-05 15:43:25'),(24,12,'DEP-MUINE-0504','2026-05-04',26,12,10000,'Jeep bình minh','open','2026-06-05 13:55:58','2026-07-05 20:45:43'),(25,13,'DEP-CANTHO-0415','2026-04-15',28,9,7500,'Chợ nổi sớm','open','2026-06-05 13:55:58','2026-07-02 15:09:26'),(26,13,'DEP-CANTHO-0506','2026-05-06',28,6,7500,'Đi cuối tuần','open','2026-06-05 13:55:58','2026-07-02 15:09:26'),(27,14,'DEP-CATBA-0419','2026-04-19',20,11,3500,'Lan Hạ xanh','open','2026-06-05 13:55:58','2026-07-02 15:09:26'),(28,14,'DEP-CATBA-0517','2026-05-17',20,5,3500,'Kayak đẹp','open','2026-06-05 13:55:58','2026-07-02 15:09:26'),(29,15,'DEP-PULUONG-0422','2026-04-22',18,7,4000,'Nghỉ dưỡng xanh','open','2026-06-05 13:55:58','2026-07-02 15:16:51'),(30,15,'DEP-PULUONG-0513','2026-05-13',18,4,4000,'Ruộng bậc thang','open','2026-06-05 13:55:58','2026-07-02 15:09:26'),(49,16,'DEP-PLEIKU-0426','2026-04-26',20,8,9000,'Đại ngàn gọi','open','2026-07-02 14:55:17','2026-07-02 14:55:17'),(50,16,'DEP-PLEIKU-0518','2026-05-18',20,6,9000,'Không gian cồng chiêng','open','2026-07-02 14:55:17','2026-07-02 14:55:17'),(57,1,'DEP-SAPA-0405','2026-04-05',20,8,5000,'Cuối tuần','open','2026-07-02 15:37:43','2026-07-02 15:37:43'),(58,1,'DEP-SAPA-0419','2026-04-19',20,9,5000,'Lễ 30/4 sớm','open','2026-07-02 15:37:43','2026-07-02 15:37:43'),(73,17,'DEP-CONDAO-0428','2026-04-28',18,10,8000,'Biển xanh tĩnh lặng','open','2026-07-02 16:21:24','2026-07-05 15:35:56'),(74,17,'DEP-CONDAO-0520','2026-05-20',18,6,8000,'Resort đẹp','open','2026-07-02 16:21:24','2026-07-02 16:32:58');
/*!40000 ALTER TABLE tour_departures ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `tour_itineraries`
--

DROP TABLE IF EXISTS tour_itineraries;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE tour_itineraries (
  id bigint unsigned NOT NULL AUTO_INCREMENT,
  tour_id bigint unsigned NOT NULL,
  day_number smallint unsigned NOT NULL,
  title varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  created_at datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_tour_day (tour_id,day_number),
  CONSTRAINT fk_itineraries_tour FOREIGN KEY (tour_id) REFERENCES tours (id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=296 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tour_itineraries`
--

LOCK TABLES tour_itineraries WRITE;
/*!40000 ALTER TABLE tour_itineraries DISABLE KEYS */;
INSERT INTO tour_itineraries VALUES (4,2,1,'Đến Đà Nẵng - biển Mỹ Khê','Đón sân bay, nhận phòng và tự do nghỉ ngơi bên bãi biển Mỹ Khê.','2026-06-05 13:55:58'),(5,2,2,'Bà Nà Hills - Cầu Vàng','Trọn ngày vui chơi ở Bà Nà Hills và check-in Cầu Vàng.','2026-06-05 13:55:58'),(6,2,3,'Ngũ Hành Sơn - Hội An','Tham quan Ngũ Hành Sơn, ăn tối và dạo phố cổ Hội An lung linh đèn lồng.','2026-06-05 13:55:58'),(7,2,4,'Mua sắm đặc sản - kết thúc','Mua quà, trả phòng và ra sân bay trở về.','2026-06-05 13:55:58'),(8,3,1,'Check-in resort - Sunset Town','Bay đến Phú Quốc, nghỉ ngơi và ngắm hoàng hôn tại Sunset Town.','2026-06-05 13:55:58'),(9,3,2,'Cano 4 đảo - lặn san hô','Di chuyển bằng cano đến 4 đảo nổi bật, lặn ngắm san hô và ăn trưa trên đảo.','2026-06-05 13:55:58'),(10,3,3,'Chợ đêm Dương Đông - kết thúc','Tự do mua sắm đặc sản, quà lưu niệm trước khi ra sân bay.','2026-06-05 13:55:58'),(11,4,1,'Hà Nội - Quản Bạ','Khởi hành bằng limousine, dừng chụp ảnh tại dốc Bắc Sum và cổng trời Quản Bạ.','2026-06-05 13:55:58'),(12,4,2,'Yên Minh - Lũng Cú','Khám phá cao nguyên đá, cột cờ Lũng Cú và bản làng người Lô Lô.','2026-06-05 13:55:58'),(13,4,3,'Mã Pí Lèng - sông Nho Quế','Đi thuyền trên sông Nho Quế và ngắm cung đường Mã Pí Lèng hùng vĩ.','2026-06-05 13:55:58'),(14,4,4,'Mèo Vạc - trở về Hà Nội','Dùng bữa sáng, mua quà địa phương và lên xe về lại Hà Nội.','2026-06-05 13:55:58'),(15,5,1,'Hà Nội - Hạ Long - lên du thuyền','Di chuyển tới Hạ Long, lên du thuyền, dùng bữa trưa và ngắm vịnh buổi chiều.','2026-06-05 13:55:58'),(16,5,2,'Hang động - kayak - tiệc tối','Khám phá hang động, chèo kayak và thưởng thức tiệc tối sang trọng trên du thuyền.','2026-06-05 13:55:58'),(17,5,3,'Bình minh trên vịnh - trở về','Tập thái cực quyền sáng sớm, brunch trên tàu và quay về Hà Nội.','2026-06-05 13:55:58'),(18,6,1,'Đến Đà Lạt - quảng trường trung tâm','Nhận phòng, dạo hồ Xuân Hương và check-in quảng trường Lâm Viên.','2026-06-05 13:55:58'),(19,6,2,'Cầu Đất - săn mây - hồ Tuyền Lâm','Thức dậy sớm săn mây, ghé đồi chè Cầu Đất và chèo sup ở hồ Tuyền Lâm.','2026-06-05 13:55:58'),(20,6,3,'Mua đặc sản - trở về','Tham quan chợ Đà Lạt, mua quà và kết thúc hành trình.','2026-06-05 13:55:58'),(21,7,1,'Đến Nha Trang - tắm biển','Đón khách, nhận phòng khách sạn và tự do tắm biển chiều đầu tiên.','2026-06-05 13:55:58'),(22,7,2,'VinWonders Nha Trang','Vui chơi trọn ngày tại VinWonders với cáp treo, công viên nước và show diễn.','2026-06-05 13:55:58'),(23,7,3,'Tắm bùn khoáng - dạo chợ đêm','Thư giãn với tắm bùn khoáng và khám phá khu phố biển về đêm.','2026-06-05 13:55:58'),(24,7,4,'Mua quà - ra sân bay','Dùng bữa sáng, thu xếp hành lý và trở về.','2026-06-05 13:55:58'),(25,8,1,'Hà Nội - Tràng An - Hang Múa','Khởi hành từ Hà Nội, đi thuyền Tràng An và leo Hang Múa ngắm toàn cảnh.','2026-06-05 13:55:58'),(26,8,2,'Bái Đính - trở về','Tham quan chùa Bái Đính, dùng bữa trưa và về lại Hà Nội.','2026-06-05 13:55:58'),(27,9,1,'Bay đến Quy Nhơn - Nhơn Lý','Nhận phòng, ghé làng chài Nhơn Lý và thưởng thức hải sản địa phương.','2026-06-05 13:55:58'),(28,9,2,'Kỳ Co - Eo Gió','Đi cano ra Kỳ Co, chụp ảnh Eo Gió và tắm biển trong xanh.','2026-06-05 13:55:58'),(29,9,3,'Mua sắm - kết thúc','Dạo phố biển, mua quà và ra sân bay trở về.','2026-06-05 13:55:58'),(30,10,1,'Hà Nội - Mộc Châu','Khởi hành sáng sớm, check-in đồi chè và nghỉ tại homestay giữa cao nguyên.','2026-06-05 13:55:58'),(31,10,2,'Thác Dải Yếm - cầu kính','Tham quan thác Dải Yếm và trải nghiệm cầu kính Bạch Long.','2026-06-05 13:55:58'),(32,10,3,'Bản làng - trở về Hà Nội','Thưởng thức đặc sản, mua nông sản địa phương và lên xe về Hà Nội.','2026-06-05 13:55:58'),(33,11,1,'Đến Huế - Đại Nội','Nhận phòng khách sạn và tham quan quần thể Đại Nội.','2026-06-05 13:55:58'),(34,11,2,'Lăng tẩm - chùa Thiên Mụ - sông Hương','Khám phá lăng Khải Định, chùa Thiên Mụ và du thuyền sông Hương buổi tối.','2026-06-05 13:55:58'),(35,11,3,'Chợ Đông Ba - trở về','Mua đặc sản Huế, trả phòng và ra sân bay.','2026-06-05 13:55:58'),(36,12,1,'TP. Hồ Chí Minh - Mũi Né','Di chuyển đến Mũi Né, nhận phòng resort và thư giãn bên biển.','2026-06-05 13:55:58'),(37,12,2,'Đồi cát - Suối Tiên - làng chài','Đi jeep ngắm bình minh trên đồi cát, ghé Suối Tiên và thưởng thức hải sản.','2026-06-05 13:55:58'),(38,12,3,'Tắm biển - trở về','Tự do tắm biển buổi sáng rồi khởi hành về TP. Hồ Chí Minh.','2026-06-05 13:55:58'),(39,13,1,'TP. Hồ Chí Minh - Cần Thơ','Di chuyển về miền Tây, nhận phòng và dạo bến Ninh Kiều buổi tối.','2026-06-05 13:55:58'),(40,13,2,'Chợ nổi Cái Răng - nhà cổ Bình Thủy','Đi thuyền thăm chợ nổi lúc bình minh, ăn sáng trên thuyền và trở về.','2026-06-05 13:55:58'),(41,14,1,'Hà Nội - Cát Bà','Di chuyển bằng ô tô và tàu cao tốc, nhận phòng khách sạn trung tâm đảo.','2026-06-05 13:55:58'),(42,14,2,'Vịnh Lan Hạ - kayak - làng chài','Du ngoạn Vịnh Lan Hạ, chèo kayak và ghé làng chài Cái Bèo.','2026-06-05 13:55:58'),(43,14,3,'Pháo đài Thần Công - trở về','Ngắm toàn cảnh vịnh từ pháo đài Thần Công rồi lên xe về Hà Nội.','2026-06-05 13:55:58'),(44,15,1,'Hà Nội - Pù Luông','Di chuyển đến khu nghỉ dưỡng sinh thái và thư giãn giữa ruộng bậc thang.','2026-06-05 13:55:58'),(45,15,2,'Bản làng - guồng nước - trekking nhẹ','Đi bộ khám phá bản Đôn, guồng nước và cảnh quan xanh mát.','2026-06-05 13:55:58'),(46,15,3,'Ăn sáng giữa núi rừng - trở về','Thưởng thức bữa sáng, nghỉ ngơi và lên xe về lại Hà Nội.','2026-06-05 13:55:58'),(117,16,1,'Đến Pleiku - Biển Hồ','Đón sân bay và bắt đầu hành trình với Biển Hồ T’Nưng.','2026-07-02 14:55:17'),(118,16,2,'Kon Tum - nhà thờ gỗ - nhà rông','Khám phá Kon Tum với nhà thờ gỗ, cầu treo và nhà rông Kon Klor.','2026-07-02 14:55:17'),(119,16,3,'Làng cà phê - ẩm thực Tây Nguyên','Trải nghiệm cà phê Pleiku và các món ăn đặc trưng vùng cao nguyên.','2026-07-02 14:55:17'),(120,16,4,'Mua quà - kết thúc','Tự do mua đặc sản rồi ra sân bay trở về.','2026-07-02 14:55:17'),(224,1,1,'Hà Nội - Sa Pa - Bản Cát Cát','Khởi hành buổi sáng, nhận phòng khách sạn và dạo bản Cát Cát vào buổi chiều.','2026-07-02 15:37:43'),(225,1,2,'Fansipan - Núi Hàm Rồng','Đi cáp treo chinh phục Fansipan và ngắm mây chiều trên núi Hàm Rồng.','2026-07-02 15:37:43'),(226,1,3,'Chợ Sa Pa - trở về Hà Nội','Mua đặc sản vùng cao, dùng bữa trưa và lên xe về Hà Nội cuối ngày.','2026-07-02 15:37:43'),(284,17,1,'Đến Côn Đảo - nghỉ dưỡng','Nhận phòng, tham quan bãi biển đẹp và tận hưởng không gian yên tĩnh của đảo.','2026-07-02 16:21:24'),(285,17,2,'Đầm Trầu - lặn ngắm san hô','Dành thời gian cho các hoạt động biển, bơi lặn và khám phá thiên nhiên nguyên sơ.','2026-07-02 16:21:24'),(286,17,3,'Di tích lịch sử - trở về','Tham quan các điểm di tích nổi bật trước khi kết thúc chuyến đi.','2026-07-02 16:21:24');
/*!40000 ALTER TABLE tour_itineraries ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `tours`
--

DROP TABLE IF EXISTS tours;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE tours (
  id bigint unsigned NOT NULL AUTO_INCREMENT,
  slug varchar(180) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  title varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  location varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  region varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  departure_point varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  category varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  duration_days smallint unsigned NOT NULL,
  duration_label varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  price decimal(12,0) NOT NULL,
  rating decimal(2,1) NOT NULL DEFAULT '0.0',
  review_count int unsigned NOT NULL DEFAULT '0',
  image_url text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  highlights_json json DEFAULT NULL,
  inclusions_json json DEFAULT NULL,
  `status` enum('draft','published','archived') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'published',
  delete_flg tinyint(1) NOT NULL DEFAULT '0',
  created_at datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_tours_slug (slug),
  KEY idx_tours_location (location),
  KEY idx_tours_category (category),
  KEY idx_tours_price (price)
) ENGINE=InnoDB AUTO_INCREMENT=25 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tours`
--

LOCK TABLES tours WRITE;
/*!40000 ALTER TABLE tours DISABLE KEYS */;
INSERT INTO tours VALUES (1,'sa-pa-san-may-va-ban-lang-1','Sa Pa Săn Mây Và Bản Làng','Lào Cai','Miền Bắc','Hà Nội','Núi rừng',3,'3 ngày 2 đêm',5000,4.9,148,'https://images.unsplash.com/photo-1528127269322-539801943592?auto=format&fit=crop&w=1200&q=80','Hành trình lên Sa Pa để săn mây, ghé bản Cát Cát, chinh phục Fansipan và tận hưởng nhịp sống vùng cao trong lành.','[\"Bản Cát Cát\", \"Fansipan Legend\", \"Núi Hàm Rồng\"]','[\"Xe du lịch khứ hồi\", \"Khách sạn 3 sao\", \"3 bữa chính\", \"Hướng dẫn viên\"]','published',0,'2026-03-01 09:00:00','2026-07-05 21:13:45'),(2,'da-nang-hoi-an-ruc-nang','Đà Nẵng - Hội An Rực Nắng','Miền Trung','Miền Trung','TP. Hồ Chí Minh','Biển phố',4,'4 ngày 3 đêm',5000,4.8,203,'https://images.unsplash.com/photo-1518548419970-58e3b4079ab2?auto=format&fit=crop&w=1200&q=80','Kết hợp nghỉ biển Mỹ Khê, vui chơi ở Bà Nà Hills, dạo phố cổ Hội An và thưởng thức hải sản miền Trung.','[\"Biển Mỹ Khê\", \"Bà Nà Hills\", \"Phố cổ Hội An\"]','[\"Vé máy bay khứ hồi\", \"Khách sạn 4 sao\", \"Buffet hải sản\", \"Vé tham quan\"]','published',0,'2026-03-01 09:10:00','2026-07-05 21:13:45'),(3,'phu-quoc-sunset-escape','Phú Quốc Sunset Escape','Kiên Giang','Miền Nam','Cần Thơ','Nghỉ dưỡng',3,'3 ngày 2 đêm',6000,4.9,187,'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=1200&q=80','Chuyến nghỉ dưỡng trọn vẹn với cano 4 đảo, lặn ngắm san hô, Sunset Town và những buổi tối thư giãn bên biển.','[\"Cano 4 đảo\", \"Sunset Town\", \"Chợ đêm Dương Đông\"]','[\"Resort 4 sao\", \"Ăn sáng buffet\", \"Tour cano\", \"Xe đưa đón\"]','published',0,'2026-03-01 09:20:00','2026-07-05 21:13:45'),(4,'ha-giang-loop-ban-do-xanh','Hà Giang Loop Bản Đồ Xanh','Hà Giang','Miền Bắc','Hà Nội','Phiêu lưu',4,'4 ngày 3 đêm',7000,4.7,96,'https://images.unsplash.com/photo-1527631746610-bca00a040d60?auto=format&fit=crop&w=1200&q=80','Cung đường đèo hùng vĩ qua Quản Bạ, Yên Minh, Mèo Vạc và sông Nho Quế dành cho những ai mê khám phá.','[\"Cổng trời Quản Bạ\", \"Sông Nho Quế\", \"Đèo Mã Pí Lèng\"]','[\"Xe limousine\", \"Homestay\", \"3 bữa chính mỗi ngày\", \"Bảo hiểm du lịch\"]','published',0,'2026-03-01 09:30:00','2026-07-05 21:13:45'),(5,'ha-long-du-thuyen-giua-ky-quan','Hạ Long Du Thuyền Giữa Kỳ Quan','Quảng Ninh','Miền Bắc','Hà Nội','Du thuyền cao cấp',3,'3 ngày 2 đêm',3000,4.9,236,'https://images.unsplash.com/photo-1519046904884-53103b34b206?auto=format&fit=crop&w=1200&q=80','Nghỉ đêm trên du thuyền sang trọng, chèo kayak, ngắm bình minh trên vịnh và thưởng thức ẩm thực hải sản cao cấp.','[\"Du thuyền ngủ đêm\", \"Hang Sửng Sốt\", \"Kayak trên vịnh\"]','[\"Xe limousine\", \"Cabin du thuyền\", \"Ăn uống theo chương trình\", \"Kayak\"]','published',0,'2026-03-01 09:40:00','2026-07-05 21:13:45'),(6,'da-lat-suong-som-rung-thong','Đà Lạt Sương Sớm Và Rừng Thông','Lâm Đồng','Tây Nguyên','TP. Hồ Chí Minh','Nghỉ dưỡng',3,'3 ngày 2 đêm',2000,4.8,164,'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?auto=format&fit=crop&w=1200&q=80','Thưởng thức không khí cao nguyên, check-in đồi chè Cầu Đất, săn mây và khám phá những quán cà phê view đồi thông.','[\"Đồi chè Cầu Đất\", \"Hồ Tuyền Lâm\", \"Quảng trường Lâm Viên\"]','[\"Xe khứ hồi\", \"Khách sạn trung tâm\", \"Bữa sáng\", \"Vé tham quan cơ bản\"]','published',0,'2026-03-01 09:50:00','2026-07-05 21:15:52'),(7,'nha-trang-bien-xanh-vinwonders','Nha Trang Biển Xanh Và VinWonders','Khánh Hòa','Miền Trung','TP. Hồ Chí Minh','Biển đảo',4,'4 ngày 3 đêm',4000,4.7,132,'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=1200&q=80','Một kỳ nghỉ năng động với biển xanh Nha Trang, VinWonders, tắm bùn thư giãn và bữa tối hải sản ven biển.','[\"VinWonders\", \"Tắm bùn khoáng\", \"Vịnh Nha Trang\"]','[\"Khách sạn 4 sao\", \"Ăn sáng buffet\", \"Xe đưa đón\", \"Vé VinWonders\"]','published',0,'2026-03-01 10:00:00','2026-07-05 21:13:45'),(8,'ninh-binh-non-nuoc-di-san','Ninh Bình Non Nước Di Sản','Ninh Bình','Miền Bắc','Hà Nội','Di sản',2,'2 ngày 1 đêm',2000,4.8,118,'https://images.unsplash.com/photo-1500534314209-a25ddb2bd429?auto=format&fit=crop&w=1200&q=80','Khám phá Tràng An, chùa Bái Đính, Hang Múa và khung cảnh non nước đặc trưng của vùng đất cố đô.','[\"Tràng An\", \"Hang Múa\", \"Chùa Bái Đính\"]','[\"Xe du lịch\", \"Khách sạn 3 sao\", \"2 bữa chính\", \"Vé thắng cảnh\"]','published',0,'2026-03-01 10:10:00','2026-07-05 21:13:45'),(9,'quy-nhon-ky-co-eo-gio','Quy Nhơn Kỳ Co - Eo Gió','Bình Định','Miền Trung','TP. Hồ Chí Minh','Biển đảo',3,'3 ngày 2 đêm',6000,4.7,109,'https://images.unsplash.com/photo-1500375592092-40eb2168fd21?auto=format&fit=crop&w=1200&q=80','Kỳ nghỉ biển nhẹ nhàng với Kỳ Co, Eo Gió, làng chài Nhơn Lý và ẩm thực đậm chất miền Trung.','[\"Kỳ Co\", \"Eo Gió\", \"Nhơn Lý\"]','[\"Vé máy bay khứ hồi\", \"Khách sạn ven biển\", \"Ăn sáng\", \"Xe trung chuyển\"]','published',0,'2026-03-01 10:20:00','2026-07-05 21:13:45'),(10,'moc-chau-mua-hoa-doi-che','Mộc Châu Mùa Hoa Và Đồi Chè','Sơn La','Miền Bắc','Hà Nội','Núi rừng',3,'3 ngày 2 đêm',8000,4.8,94,'https://images.unsplash.com/photo-1493558103817-58b2924bce98?auto=format&fit=crop&w=1200&q=80','Thích hợp cho những chuyến đi thư giãn cuối tuần với đồi chè trái tim, thác Dải Yếm và không khí cao nguyên dễ chịu.','[\"Đồi chè trái tim\", \"Thác Dải Yếm\", \"Cầu kính Bạch Long\"]','[\"Xe limousine\", \"Homestay đẹp\", \"2 bữa sáng\", \"Vé tham quan\"]','published',0,'2026-03-01 10:30:00','2026-07-05 21:13:45'),(11,'hue-di-san-am-thuc-co-do','Huế Di Sản Và Ẩm Thực Cố Đô','Thừa Thiên Huế','Miền Trung','Hà Nội','Di sản',3,'3 ngày 2 đêm',5500,4.8,122,'https://images.unsplash.com/photo-1524492412937-b28074a5d7da?auto=format&fit=crop&w=1200&q=80','Đi qua Đại Nội, chùa Thiên Mụ, lăng Khải Định và thưởng thức tinh hoa ẩm thực cung đình xứ Huế.','[\"Đại Nội\", \"Lăng Khải Định\", \"Du thuyền sông Hương\"]','[\"Vé máy bay khứ hồi\", \"Khách sạn 4 sao\", \"Bữa tối cung đình\", \"Vé tham quan\"]','published',0,'2026-03-01 10:40:00','2026-07-05 21:13:45'),(12,'phan-thiet-mui-ne-nang-gio','Phan Thiết - Mũi Né Nắng Gió','Bình Thuận','Miền Trung','TP. Hồ Chí Minh','Biển nghỉ dưỡng',3,'3 ngày 2 đêm',10000,4.6,91,'https://images.unsplash.com/photo-1473116763249-2faaef81ccda?auto=format&fit=crop&w=1200&q=80','Trải nghiệm đồi cát bay, làng chài Mũi Né, resort ven biển và các hoạt động vui chơi phù hợp gia đình.','[\"Đồi cát trắng\", \"Suối Tiên\", \"Làng chài Mũi Né\"]','[\"Xe khứ hồi\", \"Resort 3 sao\", \"Ăn sáng\", \"Jeep đồi cát\"]','published',0,'2026-03-01 10:50:00','2026-07-05 21:13:45'),(13,'can-tho-cho-noi-mien-tay','Cần Thơ Chợ Nổi Miền Tây','Cần Thơ','Miền Tây','TP. Hồ Chí Minh','Văn hóa bản địa',2,'2 ngày 1 đêm',7500,4.7,88,'https://images.unsplash.com/photo-1500534623283-312aade485b7?auto=format&fit=crop&w=1200&q=80','Đi chợ nổi Cái Răng buổi sớm, ghé nhà cổ Bình Thủy và thưởng thức những món ngon miền Tây sông nước.','[\"Chợ nổi Cái Răng\", \"Nhà cổ Bình Thủy\", \"Lò hủ tiếu truyền thống\"]','[\"Xe du lịch\", \"Khách sạn 3 sao\", \"Ăn sáng trên thuyền\", \"Vé tàu tham quan\"]','published',0,'2026-03-01 11:00:00','2026-07-05 21:15:52'),(14,'cat-ba-nghi-duong-vinh-lan-ha','Cát Bà Nghỉ Dưỡng Vịnh Lan Hạ','Hải Phòng','Miền Bắc','Hà Nội','Biển nghỉ dưỡng',3,'3 ngày 2 đêm',3500,4.8,116,'https://images.unsplash.com/photo-1506744038136-46273834b3fb?auto=format&fit=crop&w=1200&q=80','Vịnh Lan Hạ trong xanh, bãi tắm đẹp, hải sản tươi ngon và nhịp nghỉ dưỡng nhẹ nhàng phù hợp cặp đôi, gia đình.','[\"Vịnh Lan Hạ\", \"Làng chài Cái Bèo\", \"Pháo đài Thần Công\"]','[\"Xe khứ hồi\", \"Khách sạn 4 sao\", \"Bữa tối hải sản\", \"Kayak\"]','published',0,'2026-03-01 11:10:00','2026-07-05 21:13:45'),(15,'pu-luong-retreat-xanh-mat','Pù Luông Retreat Xanh Mát','Thanh Hóa','Miền Bắc','Hà Nội','Nghỉ dưỡng thiên nhiên',3,'3 ngày 2 đêm',4000,4.9,103,'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?auto=format&fit=crop&w=1200&q=80','Chạm vào ruộng bậc thang, guồng nước, bản làng yên bình và những khu nghỉ xanh giữa thiên nhiên nguyên sơ.','[\"Bản Đôn\", \"Guồng nước Pù Luông\", \"Ruộng bậc thang\"]','[\"Xe đưa đón\", \"Resort sinh thái\", \"3 bữa chính\", \"Hướng dẫn viên địa phương\"]','published',0,'2026-03-01 11:20:00','2026-07-05 21:13:45'),(16,'pleiku-kon-tum-ai-ngan-16','Pleiku - Kon Tum Đại Ngàn','Gia Lai - Kon Tum','Tây Nguyên','TP. Hồ Chí Minh','Văn hóa bản địa',4,'4 ngày 3 đêm',9000,4.7,74,'https://images.unsplash.com/photo-1501785888041-af3ef285b470?auto=format&fit=crop&w=1200&q=80','Hành trình về Tây Nguyên với Biển Hồ Pleiku, nhà rông Kon Klor, nhà thờ gỗ và không gian văn hóa cồng chiêng.','[\"Biển Hồ T’Nưng\", \"Nhà thờ gỗ Kon Tum\", \"Cầu treo Kon Klor\"]','[\"Vé máy bay khứ hồi\", \"Khách sạn 3 sao\", \"Ăn sáng\", \"Xe đưa đón\"]','published',0,'2026-03-01 11:30:00','2026-07-05 21:13:45'),(17,'con-ao-dau-an-thien-nhien-17','Côn Đảo Dấu Ấn Thiên Nhiên','Bà Rịa - Vũng Tàu','Miền Nam','TP. Hồ Chí Minh','Biển đảo',3,'3 ngày 2 đêm',8000,4.9,95,'https://images.unsplash.com/photo-1500375592092-40eb2168fd21?auto=format&fit=crop&w=1200&q=80','Biển trong xanh, không gian tĩnh lặng, hoạt động lặn ngắm san hô và những điểm đến giàu dấu ấn lịch sử.','[\"Bãi Đầm Trầu\", \"Hòn Bảy Cạnh\", \"Nghĩa trang Hàng Dương\"]','[\"Vé máy bay khứ hồi\", \"Resort 4 sao\", \"Ăn sáng\", \"Xe đưa đón sân bay\"]','published',0,'2026-03-01 11:40:00','2026-07-05 21:13:45');
/*!40000 ALTER TABLE tours ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS users;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE users (
  id bigint unsigned NOT NULL AUTO_INCREMENT,
  full_name varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  username varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  email varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  phone varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  password_hash varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `role` enum('user','admin','staff') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'user',
  `status` enum('active','inactive','blocked') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'active',
  delete_flg tinyint(1) NOT NULL DEFAULT '0',
  created_at datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_users_username (username),
  UNIQUE KEY uq_users_email (email),
  UNIQUE KEY uq_users_phone (phone)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES users WRITE;
/*!40000 ALTER TABLE users DISABLE KEYS */;
INSERT INTO users VALUES (1,'Minh Nghĩa User','dh52100953user','dh52100953@gmail.com','0900000000','$2b$10$cuf3hTtRXx7ALPTzgbKr2ORzWokA2VOq7Zy1a877mke/2DGOXkr9S','user','active',0,'2026-03-23 09:00:00','2026-03-23 09:00:00'),(2,'Minh Nghĩa Quản Trị','dh52100953admin01','admin01@gmail.com','0908111222','$2b$10$cuf3hTtRXx7ALPTzgbKr2ORzWokA2VOq7Zy1a877mke/2DGOXkr9S','admin','active',0,'2026-03-19 08:00:00','2026-03-19 08:00:00'),(3,'Minh Nghĩa Nhân Viên','dh52100953staff01','staff01@gmail.com','0908333444','$2b$10$cuf3hTtRXx7ALPTzgbKr2ORzWokA2VOq7Zy1a877mke/2DGOXkr9S','staff','active',0,'2026-03-19 08:15:00','2026-03-19 08:15:00');
/*!40000 ALTER TABLE users ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-07-09 12:20:53
