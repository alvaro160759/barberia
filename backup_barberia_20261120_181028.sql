--------------------------------------
XAMPP-Lite - https://xampplite.sf.net/
Launcher for mariadb-dump.exe
--------------------------------------

/*M!999999\- enable the sandbox mode */ 
-- MariaDB dump 10.19-11.4.10-MariaDB, for Win64 (AMD64)
--
-- Host: localhost    Database: barberia
-- ------------------------------------------------------
-- Server version	11.4.10-MariaDB-log

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*M!100616 SET @OLD_NOTE_VERBOSITY=@@NOTE_VERBOSITY, NOTE_VERBOSITY=0 */;

--
-- Table structure for table `appointment_services`
--

DROP TABLE IF EXISTS `appointment_services`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `appointment_services` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `appointment_id` bigint(20) unsigned NOT NULL,
  `branch_id` bigint(20) unsigned NOT NULL,
  `service_id` bigint(20) unsigned NOT NULL,
  `service_name` varchar(150) NOT NULL,
  `quoted_price` decimal(12,2) NOT NULL,
  `duration_minutes` smallint(5) unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `appointment_id` (`appointment_id`,`branch_id`),
  KEY `branch_id` (`branch_id`,`service_id`),
  KEY `appointment_services_service_id_foreign` (`service_id`),
  CONSTRAINT `appointment_services_ibfk_1` FOREIGN KEY (`appointment_id`, `branch_id`) REFERENCES `appointments` (`id`, `branch_id`),
  CONSTRAINT `appointment_services_service_id_foreign` FOREIGN KEY (`service_id`) REFERENCES `services` (`id`),
  CONSTRAINT `CONSTRAINT_1` CHECK (`quoted_price` >= 0 and `duration_minutes` > 0)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `appointment_services`
--

LOCK TABLES `appointment_services` WRITE;
/*!40000 ALTER TABLE `appointment_services` DISABLE KEYS */;
INSERT INTO `appointment_services` VALUES
(1,2,1,1,'CORTE CLASICO',20.00,30,'2026-11-18 17:54:33','2026-11-18 17:54:33'),
(2,3,1,1,'CORTE CLASICO',20.00,30,'2026-11-18 23:42:43','2026-11-18 23:42:43');
/*!40000 ALTER TABLE `appointment_services` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `appointments`
--

DROP TABLE IF EXISTS `appointments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `appointments` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `branch_id` bigint(20) unsigned NOT NULL,
  `customer_id` bigint(20) unsigned NOT NULL,
  `barber_id` bigint(20) unsigned NOT NULL,
  `starts_at` datetime NOT NULL,
  `ends_at` datetime NOT NULL,
  `status` enum('PENDING','CONFIRMED','IN_PROGRESS','COMPLETED','CANCELLED','NO_SHOW') NOT NULL DEFAULT 'PENDING',
  `notes` text DEFAULT NULL,
  `cancellation_reason` varchar(255) DEFAULT NULL,
  `created_by` bigint(20) unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `id` (`id`,`branch_id`),
  KEY `customer_id` (`customer_id`),
  KEY `barber_id` (`barber_id`,`branch_id`),
  KEY `created_by` (`created_by`),
  KEY `branch_id` (`branch_id`,`barber_id`,`starts_at`,`ends_at`),
  KEY `branch_id_2` (`branch_id`,`status`,`starts_at`),
  CONSTRAINT `appointments_ibfk_1` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `appointments_ibfk_2` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`),
  CONSTRAINT `appointments_ibfk_3` FOREIGN KEY (`barber_id`, `branch_id`) REFERENCES `employee_branches` (`employee_id`, `branch_id`),
  CONSTRAINT `appointments_ibfk_4` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`),
  CONSTRAINT `CONSTRAINT_1` CHECK (`ends_at` > `starts_at`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `appointments`
--

LOCK TABLES `appointments` WRITE;
/*!40000 ALTER TABLE `appointments` DISABLE KEYS */;
INSERT INTO `appointments` VALUES
(2,1,1,1,'2026-11-18 18:00:00','2026-11-18 18:30:00','COMPLETED',NULL,NULL,1,'2026-11-18 17:54:33','2026-11-18 17:58:02'),
(3,1,1,1,'2026-11-19 00:00:00','2026-11-19 00:30:00','CONFIRMED',NULL,NULL,1,'2026-11-18 23:42:43','2026-11-18 23:44:16');
/*!40000 ALTER TABLE `appointments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `audit_logs`
--

DROP TABLE IF EXISTS `audit_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `audit_logs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `branch_id` bigint(20) unsigned DEFAULT NULL,
  `user_id` bigint(20) unsigned DEFAULT NULL,
  `action` varchar(100) NOT NULL,
  `entity_type` varchar(100) NOT NULL,
  `entity_id` bigint(20) unsigned DEFAULT NULL,
  `old_values` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`old_values`)),
  `new_values` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`new_values`)),
  `ip_address` varchar(45) DEFAULT NULL,
  `occurred_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `entity_type` (`entity_type`,`entity_id`),
  KEY `branch_id` (`branch_id`,`occurred_at`),
  CONSTRAINT `audit_logs_ibfk_1` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `audit_logs_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=95 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `audit_logs`
--

LOCK TABLES `audit_logs` WRITE;
/*!40000 ALTER TABLE `audit_logs` DISABLE KEYS */;
INSERT INTO `audit_logs` VALUES
(1,1,1,'CREATE','employees',1,NULL,NULL,'127.0.0.1','2026-11-03 16:12:57'),
(2,1,1,'CREATE','employees',4,NULL,NULL,'127.0.0.1','2026-11-03 16:29:28'),
(3,1,1,'UPDATE','employees',4,NULL,NULL,'127.0.0.1','2026-11-03 16:30:47'),
(4,1,1,'CREATE','employees',5,NULL,NULL,'127.0.0.1','2026-11-03 16:32:52'),
(5,1,1,'UPDATE','employees',5,NULL,NULL,'127.0.0.1','2026-11-03 16:33:32'),
(6,1,1,'CREATE','products',1,NULL,NULL,'127.0.0.1','2026-11-03 16:57:22'),
(14,1,1,'UPDATE','products',1,NULL,NULL,'127.0.0.1','2026-11-03 17:19:32'),
(15,1,1,'UPDATE','products',1,NULL,NULL,'127.0.0.1','2026-11-03 17:20:57'),
(16,1,1,'UPDATE','products',1,NULL,NULL,'127.0.0.1','2026-11-03 17:21:51'),
(17,1,1,'UPDATE','products',1,NULL,NULL,'127.0.0.1','2026-11-03 17:23:00'),
(18,1,1,'UPDATE','branch_products',1,NULL,NULL,'127.0.0.1','2026-11-03 17:23:02'),
(23,1,1,'CREATE','products',6,NULL,NULL,'127.0.0.1','2026-11-03 17:35:29'),
(24,1,1,'UPDATE','products',6,NULL,NULL,'127.0.0.1','2026-11-03 17:39:12'),
(25,1,1,'UPDATE','branch_products',6,NULL,NULL,'127.0.0.1','2026-11-03 17:39:14'),
(26,1,1,'CREATE','products',7,NULL,NULL,'127.0.0.1','2026-11-03 19:27:11'),
(27,1,1,'DEACTIVATE','products',7,NULL,NULL,'127.0.0.1','2026-11-03 19:27:46'),
(28,1,1,'DEACTIVATE','products',7,NULL,NULL,'127.0.0.1','2026-11-03 19:27:49'),
(29,1,1,'DEACTIVATE','products',6,NULL,NULL,'127.0.0.1','2026-11-03 19:27:54'),
(30,1,1,'UPDATE','products',6,NULL,NULL,'127.0.0.1','2026-11-03 19:30:20'),
(31,1,1,'UPDATE','branch_products',6,NULL,NULL,'127.0.0.1','2026-11-03 19:30:21'),
(32,1,1,'UPDATE','products',7,NULL,NULL,'127.0.0.1','2026-11-03 20:08:02'),
(33,1,1,'UPDATE','branch_products',7,NULL,NULL,'127.0.0.1','2026-11-03 20:08:04'),
(34,1,1,'CREATE','products',8,NULL,NULL,'127.0.0.1','2026-11-03 20:10:59'),
(35,1,1,'DEACTIVATE','products',8,NULL,NULL,'127.0.0.1','2026-11-03 20:13:32'),
(36,1,1,'CREATE','products',9,NULL,NULL,'127.0.0.1','2026-11-03 20:14:01'),
(37,1,1,'CREATE','products',10,NULL,NULL,'127.0.0.1','2026-11-03 20:21:02'),
(38,1,1,'UPDATE','products',8,NULL,NULL,'127.0.0.1','2026-11-03 20:21:27'),
(39,1,1,'UPDATE','products',9,NULL,NULL,'127.0.0.1','2026-11-03 20:26:06'),
(40,1,1,'CREATE','services',1,NULL,NULL,'127.0.0.1','2026-11-03 21:10:00'),
(41,1,1,'UPDATE','services',1,NULL,NULL,'127.0.0.1','2026-11-03 21:44:21'),
(42,1,1,'CREATE','services',2,NULL,NULL,'127.0.0.1','2026-11-03 21:53:29'),
(43,1,1,'DEACTIVATE','services',1,NULL,NULL,'127.0.0.1','2026-11-12 08:05:35'),
(44,1,1,'UPDATE','services',1,NULL,NULL,'127.0.0.1','2026-11-12 08:05:51'),
(45,1,1,'UPDATE','products',7,NULL,NULL,'127.0.0.1','2026-11-12 08:07:09'),
(46,1,1,'CREATE','customers',1,NULL,NULL,'127.0.0.1','2026-11-16 15:59:45'),
(47,1,1,'UPDATE','customers',1,NULL,NULL,'127.0.0.1','2026-11-16 16:47:09'),
(48,1,1,'UPDATE','customers',1,NULL,NULL,'127.0.0.1','2026-11-16 17:15:40'),
(49,1,1,'UPDATE','customers',1,NULL,NULL,'127.0.0.1','2026-11-16 19:33:29'),
(50,1,1,'CREATE','customers',2,NULL,NULL,'127.0.0.1','2026-11-16 20:55:04'),
(51,1,1,'CREATE','customers',3,NULL,NULL,'127.0.0.1','2026-11-16 21:07:38'),
(52,1,1,'CREATE','sales',1,NULL,NULL,'127.0.0.1','2026-11-16 22:00:19'),
(53,1,1,'PAYMENT','sales',1,NULL,NULL,'127.0.0.1','2026-11-16 22:00:20'),
(54,1,1,'UPDATE','employees',4,NULL,NULL,'127.0.0.1','2026-11-16 22:10:58'),
(55,1,1,'CREATE','sales',2,NULL,NULL,'127.0.0.1','2026-11-16 22:11:26'),
(56,1,1,'PAYMENT','sales',2,NULL,NULL,'127.0.0.1','2026-11-16 22:11:27'),
(57,1,1,'CREATE','sales',3,NULL,NULL,'127.0.0.1','2026-11-16 22:12:04'),
(58,1,1,'PAYMENT','sales',3,NULL,NULL,'127.0.0.1','2026-11-16 22:12:05'),
(59,1,1,'CREATE','employees',6,NULL,NULL,'127.0.0.1','2026-11-16 22:51:32'),
(60,1,1,'UPDATE','employees',1,NULL,NULL,'127.0.0.1','2026-11-16 22:51:33'),
(61,1,1,'UPDATE','employees',1,NULL,NULL,'127.0.0.1','2026-11-17 05:20:35'),
(62,1,1,'CREATE','sales',4,NULL,NULL,'127.0.0.1','2026-11-17 13:42:07'),
(63,1,1,'PAYMENT','sales',4,NULL,NULL,'127.0.0.1','2026-11-17 13:42:08'),
(64,1,1,'CREATE','sales',5,NULL,NULL,'127.0.0.1','2026-11-17 17:09:40'),
(65,1,1,'PAYMENT','sales',5,NULL,NULL,'127.0.0.1','2026-11-17 17:09:41'),
(66,1,1,'CREATE','services',3,NULL,NULL,'127.0.0.1','2026-11-17 22:18:54'),
(67,1,1,'UPDATE','services',3,NULL,NULL,'127.0.0.1','2026-11-17 22:19:17'),
(68,1,1,'CREATE','sales',8,NULL,NULL,'127.0.0.1','2026-11-17 22:34:07'),
(69,1,1,'PAYMENT','sales',8,NULL,NULL,'127.0.0.1','2026-11-17 22:34:09'),
(70,1,1,'CLOSE','cash_sessions',1,NULL,NULL,'127.0.0.1','2026-11-18 13:54:44'),
(71,1,1,'OPEN','cash_sessions',2,NULL,NULL,'127.0.0.1','2026-11-18 14:11:45'),
(72,1,1,'CLOSE','cash_sessions',2,NULL,NULL,'127.0.0.1','2026-11-18 14:28:33'),
(73,1,1,'OPEN','cash_sessions',3,NULL,NULL,'127.0.0.1','2026-11-18 15:12:33'),
(74,1,1,'CREATE','expenses',1,NULL,NULL,'127.0.0.1','2026-11-18 15:14:11'),
(75,1,1,'CREATE','expenses',2,NULL,NULL,'127.0.0.1','2026-11-18 15:19:00'),
(76,1,1,'SAVE','appointments',2,NULL,NULL,'127.0.0.1','2026-11-18 17:54:33'),
(77,1,1,'STATUS','appointments',2,NULL,'{\"status\":\"CONFIRMED\"}','127.0.0.1','2026-11-18 17:57:35'),
(78,1,1,'STATUS','appointments',2,NULL,'{\"status\":\"IN_PROGRESS\"}','127.0.0.1','2026-11-18 17:57:51'),
(79,1,1,'STATUS','appointments',2,NULL,'{\"status\":\"COMPLETED\"}','127.0.0.1','2026-11-18 17:58:02'),
(80,1,1,'CREATE','employees',7,NULL,NULL,'127.0.0.1','2026-11-18 20:53:16'),
(81,1,1,'UPDATE','employees',7,NULL,NULL,'127.0.0.1','2026-11-18 20:58:50'),
(82,1,1,'CREATE','sales',9,NULL,NULL,'127.0.0.1','2026-11-18 21:03:00'),
(83,1,1,'PAYMENT','sales',9,NULL,NULL,'127.0.0.1','2026-11-18 21:03:01'),
(84,1,1,'CREATE','sales',10,NULL,NULL,'127.0.0.1','2026-11-18 23:31:07'),
(85,1,1,'PAYMENT','sales',10,NULL,NULL,'127.0.0.1','2026-11-18 23:31:09'),
(86,1,1,'SAVE','appointments',3,NULL,NULL,'127.0.0.1','2026-11-18 23:42:43'),
(87,1,1,'STATUS','appointments',3,NULL,'{\"status\":\"CONFIRMED\"}','127.0.0.1','2026-11-18 23:44:16'),
(88,1,1,'CREATE','customers',6,NULL,NULL,'127.0.0.1','2026-11-19 00:02:22'),
(89,1,1,'PAY','commission_settlements',1,NULL,NULL,'127.0.0.1','2026-11-19 15:10:50'),
(90,1,1,'UPDATE','employees',5,NULL,NULL,'127.0.0.1','2026-11-19 17:25:39'),
(91,1,1,'UPDATE','employees',1,NULL,NULL,'127.0.0.1','2026-11-19 17:27:07'),
(92,1,1,'UPDATE','employees',1,NULL,NULL,'127.0.0.1','2026-11-19 17:28:35'),
(93,1,1,'UPDATE','products',6,NULL,NULL,'127.0.0.1','2026-11-19 17:37:16'),
(94,1,1,'ADJUST','inventory_movements',2,NULL,NULL,'127.0.0.1','2026-11-19 18:02:12');
/*!40000 ALTER TABLE `audit_logs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `barber_schedules`
--

DROP TABLE IF EXISTS `barber_schedules`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `barber_schedules` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `branch_id` bigint(20) unsigned NOT NULL,
  `employee_id` bigint(20) unsigned NOT NULL,
  `weekday` tinyint(3) unsigned NOT NULL COMMENT '1=Lunes, 7=Domingo',
  `starts_at` time NOT NULL,
  `ends_at` time NOT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `branch_id` (`branch_id`,`employee_id`,`weekday`,`starts_at`),
  KEY `employee_id` (`employee_id`,`branch_id`),
  CONSTRAINT `barber_schedules_ibfk_1` FOREIGN KEY (`employee_id`, `branch_id`) REFERENCES `employee_branches` (`employee_id`, `branch_id`),
  CONSTRAINT `CONSTRAINT_1` CHECK (`weekday` between 1 and 7 and `ends_at` > `starts_at`)
) ENGINE=InnoDB AUTO_INCREMENT=42 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `barber_schedules`
--

LOCK TABLES `barber_schedules` WRITE;
/*!40000 ALTER TABLE `barber_schedules` DISABLE KEYS */;
INSERT INTO `barber_schedules` VALUES
(22,1,1,1,'08:00:00','20:00:00',0,'2026-11-18 17:51:03','2026-11-20 23:06:03'),
(23,1,1,2,'08:00:00','20:00:00',1,'2026-11-18 17:51:03','2026-11-18 17:51:03'),
(24,1,1,3,'08:00:00','20:00:00',1,'2026-11-18 17:51:03','2026-11-18 17:51:03'),
(25,1,1,4,'08:00:00','20:00:00',1,'2026-11-18 17:51:03','2026-11-18 17:51:03'),
(26,1,1,5,'08:00:00','20:00:00',1,'2026-11-18 17:51:03','2026-11-18 17:51:03'),
(27,1,1,6,'09:00:00','18:00:00',1,'2026-11-18 17:51:03','2026-11-18 17:51:03'),
(28,1,1,7,'10:00:00','16:00:00',1,'2026-11-18 17:51:03','2026-11-18 17:51:03'),
(29,1,4,1,'12:00:00','21:00:00',1,'2026-11-18 17:51:03','2026-11-18 17:51:03'),
(30,1,4,2,'12:00:00','21:00:00',1,'2026-11-18 17:51:03','2026-11-18 17:51:03'),
(31,1,4,3,'12:00:00','21:00:00',1,'2026-11-18 17:51:03','2026-11-18 17:51:03'),
(32,1,4,4,'12:00:00','21:00:00',1,'2026-11-18 17:51:03','2026-11-18 17:51:03'),
(33,1,4,5,'12:00:00','21:00:00',1,'2026-11-18 17:51:03','2026-11-18 17:51:03'),
(34,1,4,6,'11:00:00','19:00:00',1,'2026-11-18 17:51:03','2026-11-18 17:51:03'),
(35,4,1,1,'08:00:00','20:00:00',1,'2026-11-18 17:51:03','2026-11-18 17:51:03'),
(36,4,1,2,'08:00:00','20:00:00',1,'2026-11-18 17:51:03','2026-11-18 17:51:03'),
(37,4,1,3,'08:00:00','20:00:00',1,'2026-11-18 17:51:03','2026-11-18 17:51:03'),
(38,4,1,4,'08:00:00','20:00:00',1,'2026-11-18 17:51:03','2026-11-18 17:51:03'),
(39,4,1,5,'08:00:00','20:00:00',1,'2026-11-18 17:51:03','2026-11-18 17:51:03'),
(40,4,1,6,'09:00:00','18:00:00',1,'2026-11-18 17:51:03','2026-11-18 17:51:03'),
(41,4,1,7,'10:00:00','16:00:00',1,'2026-11-18 17:51:03','2026-11-18 17:51:03');
/*!40000 ALTER TABLE `barber_schedules` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `barber_service_rates`
--

DROP TABLE IF EXISTS `barber_service_rates`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `barber_service_rates` (
  `branch_id` bigint(20) unsigned NOT NULL,
  `employee_id` bigint(20) unsigned NOT NULL,
  `service_id` bigint(20) unsigned NOT NULL,
  `barber_percentage` decimal(5,2) NOT NULL,
  `owner_percentage` decimal(5,2) NOT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`branch_id`,`employee_id`,`service_id`),
  KEY `employee_id` (`employee_id`,`branch_id`),
  KEY `branch_id` (`branch_id`,`service_id`),
  KEY `barber_service_rates_service_id_foreign` (`service_id`),
  CONSTRAINT `barber_service_rates_ibfk_1` FOREIGN KEY (`employee_id`, `branch_id`) REFERENCES `employee_branches` (`employee_id`, `branch_id`),
  CONSTRAINT `barber_service_rates_service_id_foreign` FOREIGN KEY (`service_id`) REFERENCES `services` (`id`),
  CONSTRAINT `CONSTRAINT_1` CHECK (`barber_percentage` between 0 and 100 and `owner_percentage` between 0 and 100 and `barber_percentage` + `owner_percentage` = 100)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `barber_service_rates`
--

LOCK TABLES `barber_service_rates` WRITE;
/*!40000 ALTER TABLE `barber_service_rates` DISABLE KEYS */;
/*!40000 ALTER TABLE `barber_service_rates` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `barber_time_off`
--

DROP TABLE IF EXISTS `barber_time_off`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `barber_time_off` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `branch_id` bigint(20) unsigned NOT NULL,
  `employee_id` bigint(20) unsigned NOT NULL,
  `starts_at` datetime NOT NULL,
  `ends_at` datetime NOT NULL,
  `reason` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `employee_id` (`employee_id`,`branch_id`),
  KEY `branch_id` (`branch_id`,`employee_id`,`starts_at`),
  CONSTRAINT `barber_time_off_ibfk_1` FOREIGN KEY (`employee_id`, `branch_id`) REFERENCES `employee_branches` (`employee_id`, `branch_id`),
  CONSTRAINT `CONSTRAINT_1` CHECK (`ends_at` > `starts_at`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `barber_time_off`
--

LOCK TABLES `barber_time_off` WRITE;
/*!40000 ALTER TABLE `barber_time_off` DISABLE KEYS */;
INSERT INTO `barber_time_off` VALUES
(1,1,4,'2026-11-20 13:21:00','2026-11-21 04:59:00','se enfermo','2026-11-20 13:21:40','2026-11-20 13:21:40');
/*!40000 ALTER TABLE `barber_time_off` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `branch_products`
--

DROP TABLE IF EXISTS `branch_products`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `branch_products` (
  `branch_id` bigint(20) unsigned NOT NULL,
  `product_id` bigint(20) unsigned NOT NULL,
  `sale_price` decimal(12,2) NOT NULL DEFAULT 0.00,
  `average_cost` decimal(12,4) NOT NULL DEFAULT 0.0000,
  `stock_qty` decimal(12,3) NOT NULL DEFAULT 0.000,
  `minimum_stock` decimal(12,3) NOT NULL DEFAULT 0.000,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`branch_id`,`product_id`),
  KEY `product_id` (`product_id`),
  CONSTRAINT `branch_products_ibfk_1` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `branch_products_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`),
  CONSTRAINT `CONSTRAINT_1` CHECK (`sale_price` >= 0 and `average_cost` >= 0 and `stock_qty` >= 0 and `minimum_stock` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `branch_products`
--

LOCK TABLES `branch_products` WRITE;
/*!40000 ALTER TABLE `branch_products` DISABLE KEYS */;
INSERT INTO `branch_products` VALUES
(1,1,10.00,0.0000,19.000,0.000,1,'2026-11-03 17:23:02','2026-11-03 17:23:02'),
(1,6,20.00,0.0000,17.000,0.000,1,'2026-11-03 17:35:29','2026-11-19 17:37:16'),
(1,7,18.00,0.0000,0.000,0.000,1,'2026-11-03 19:27:11','2026-11-12 08:07:09'),
(1,8,5.00,0.0000,22.000,0.000,1,'2026-11-03 20:10:59','2026-11-18 23:31:07'),
(1,9,100.00,0.0000,100.000,0.000,1,'2026-11-03 20:14:01','2026-11-03 20:26:06'),
(1,10,2.00,0.7142,70.000,0.000,1,'2026-11-03 20:21:02','2026-11-19 18:02:12');
/*!40000 ALTER TABLE `branch_products` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `branch_services`
--

DROP TABLE IF EXISTS `branch_services`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `branch_services` (
  `branch_id` bigint(20) unsigned NOT NULL,
  `service_id` bigint(20) unsigned NOT NULL,
  `price` decimal(12,2) NOT NULL,
  `duration_minutes` smallint(5) unsigned NOT NULL,
  `barber_percentage` decimal(5,2) NOT NULL,
  `owner_percentage` decimal(5,2) NOT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`branch_id`,`service_id`),
  KEY `service_id` (`service_id`),
  CONSTRAINT `branch_services_ibfk_1` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `branch_services_ibfk_2` FOREIGN KEY (`service_id`) REFERENCES `services` (`id`),
  CONSTRAINT `CONSTRAINT_1` CHECK (`price` >= 0 and `duration_minutes` > 0),
  CONSTRAINT `CONSTRAINT_2` CHECK (`barber_percentage` between 0 and 100 and `owner_percentage` between 0 and 100 and `barber_percentage` + `owner_percentage` = 100)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `branch_services`
--

LOCK TABLES `branch_services` WRITE;
/*!40000 ALTER TABLE `branch_services` DISABLE KEYS */;
INSERT INTO `branch_services` VALUES
(1,1,20.00,30,50.00,50.00,1,'2026-11-16 21:53:40','2026-11-16 21:53:40'),
(1,2,25.00,30,50.00,50.00,1,'2026-11-16 21:53:40','2026-11-16 21:53:40'),
(4,1,20.00,30,50.00,50.00,1,'2026-11-16 21:53:40','2026-11-16 21:53:40'),
(4,2,25.00,30,50.00,50.00,1,'2026-11-16 21:53:40','2026-11-16 21:53:40'),
(5,1,20.00,30,50.00,50.00,1,'2026-11-16 21:53:40','2026-11-16 21:53:40'),
(5,2,25.00,30,50.00,50.00,1,'2026-11-16 21:53:40','2026-11-16 21:53:40'),
(6,1,20.00,30,50.00,50.00,1,'2026-11-16 21:53:40','2026-11-16 21:53:40'),
(6,2,25.00,30,50.00,50.00,1,'2026-11-16 21:53:40','2026-11-16 21:53:40');
/*!40000 ALTER TABLE `branch_services` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `branch_user_roles`
--

DROP TABLE IF EXISTS `branch_user_roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `branch_user_roles` (
  `user_id` bigint(20) unsigned NOT NULL,
  `branch_id` bigint(20) unsigned NOT NULL,
  `role_id` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`user_id`,`branch_id`,`role_id`),
  KEY `role_id` (`role_id`),
  CONSTRAINT `branch_user_roles_ibfk_1` FOREIGN KEY (`user_id`, `branch_id`) REFERENCES `user_branches` (`user_id`, `branch_id`),
  CONSTRAINT `branch_user_roles_ibfk_2` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `branch_user_roles`
--

LOCK TABLES `branch_user_roles` WRITE;
/*!40000 ALTER TABLE `branch_user_roles` DISABLE KEYS */;
INSERT INTO `branch_user_roles` VALUES
(1,1,1),
(1,2,1),
(1,3,1),
(1,4,1),
(2,1,1),
(2,2,1),
(10,1,1),
(9,2,3),
(3,4,4),
(4,1,4),
(5,1,4),
(5,2,4);
/*!40000 ALTER TABLE `branch_user_roles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `branches`
--

DROP TABLE IF EXISTS `branches`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `branches` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(20) NOT NULL,
  `name` varchar(120) NOT NULL,
  `address` varchar(255) DEFAULT NULL,
  `phone` varchar(30) DEFAULT NULL,
  `timezone` varchar(60) NOT NULL DEFAULT 'America/Lima',
  `currency` char(3) NOT NULL DEFAULT 'PEN',
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `code` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `branches`
--

LOCK TABLES `branches` WRITE;
/*!40000 ALTER TABLE `branches` DISABLE KEYS */;
INSERT INTO `branches` VALUES
(1,'000','SEDE PRINCIPAL','CALLE ANDENES 535 - LA VICTORIA','074695038','America/Lima','PEN',1,NULL,'2026-11-18 23:23:13'),
(2,'001','SEDE UNIÓN','LA UNION 825 - LA VICTORIA','32654','America/Lima','PEN',1,'2026-10-21 01:53:16','2026-11-19 17:19:04'),
(3,'002','SEDE SAN JOSE','Calle Norte 456','555-0002','America/Lima','PEN',0,'2026-10-21 01:53:16','2026-11-19 17:19:24'),
(4,'003','SEDE PIMENTEL','Av. Sur 789','555-0003','America/Lima','PEN',1,'2026-10-21 01:53:16','2026-11-19 17:19:38'),
(5,'004','Sede Este','Jr. Este 321','555-0004','America/Lima','PEN',1,'2026-10-21 01:53:16','2026-10-21 01:53:16'),
(6,'005','Sede Oeste','Calle Oeste 654','555-0005','America/Lima','PEN',1,'2026-10-21 01:53:16','2026-10-21 01:53:16');
/*!40000 ALTER TABLE `branches` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cash_registers`
--

DROP TABLE IF EXISTS `cash_registers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cash_registers` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `branch_id` bigint(20) unsigned NOT NULL,
  `name` varchar(100) NOT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `id` (`id`,`branch_id`),
  UNIQUE KEY `branch_id` (`branch_id`,`name`),
  CONSTRAINT `cash_registers_ibfk_1` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cash_registers`
--

LOCK TABLES `cash_registers` WRITE;
/*!40000 ALTER TABLE `cash_registers` DISABLE KEYS */;
INSERT INTO `cash_registers` VALUES
(1,1,'Caja Principal',1,'2026-11-16 21:59:29','2026-11-16 21:59:29');
/*!40000 ALTER TABLE `cash_registers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cash_sessions`
--

DROP TABLE IF EXISTS `cash_sessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cash_sessions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `branch_id` bigint(20) unsigned NOT NULL,
  `cash_register_id` bigint(20) unsigned NOT NULL,
  `opened_by` bigint(20) unsigned NOT NULL,
  `closed_by` bigint(20) unsigned DEFAULT NULL,
  `opened_at` datetime NOT NULL,
  `closed_at` datetime DEFAULT NULL,
  `opening_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `expected_amount` decimal(12,2) DEFAULT NULL,
  `counted_amount` decimal(12,2) DEFAULT NULL,
  `difference_amount` decimal(12,2) DEFAULT NULL,
  `status` enum('OPEN','CLOSED') NOT NULL DEFAULT 'OPEN',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `id` (`id`,`branch_id`),
  KEY `cash_register_id` (`cash_register_id`,`branch_id`),
  KEY `opened_by` (`opened_by`),
  KEY `closed_by` (`closed_by`),
  KEY `branch_id` (`branch_id`,`status`),
  CONSTRAINT `cash_sessions_ibfk_1` FOREIGN KEY (`cash_register_id`, `branch_id`) REFERENCES `cash_registers` (`id`, `branch_id`),
  CONSTRAINT `cash_sessions_ibfk_2` FOREIGN KEY (`opened_by`) REFERENCES `users` (`id`),
  CONSTRAINT `cash_sessions_ibfk_3` FOREIGN KEY (`closed_by`) REFERENCES `users` (`id`),
  CONSTRAINT `CONSTRAINT_1` CHECK (`opening_amount` >= 0 and (`counted_amount` is null or `counted_amount` >= 0)),
  CONSTRAINT `CONSTRAINT_2` CHECK (`closed_at` is null or `closed_at` >= `opened_at`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cash_sessions`
--

LOCK TABLES `cash_sessions` WRITE;
/*!40000 ALTER TABLE `cash_sessions` DISABLE KEYS */;
INSERT INTO `cash_sessions` VALUES
(1,1,1,1,1,'2026-11-16 21:59:29','2026-11-18 13:54:44',0.00,165.00,165.00,0.00,'CLOSED','2026-11-16 21:59:29','2026-11-18 13:54:44'),
(2,1,1,1,1,'2026-11-18 14:11:45','2026-11-18 14:28:33',50.00,50.00,50.00,0.00,'CLOSED','2026-11-18 14:11:45','2026-11-18 14:28:33'),
(3,1,1,1,NULL,'2026-11-18 15:12:33',NULL,20.00,NULL,NULL,NULL,'OPEN','2026-11-18 15:12:33','2026-11-18 15:12:33');
/*!40000 ALTER TABLE `cash_sessions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `commission_settlement_items`
--

DROP TABLE IF EXISTS `commission_settlement_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `commission_settlement_items` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `settlement_id` bigint(20) unsigned NOT NULL,
  `branch_id` bigint(20) unsigned NOT NULL,
  `barber_id` bigint(20) unsigned NOT NULL,
  `sale_service_id` bigint(20) unsigned NOT NULL,
  `amount` decimal(12,2) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `sale_service_id` (`sale_service_id`),
  KEY `settlement_id` (`settlement_id`,`branch_id`,`barber_id`),
  KEY `sale_service_id_2` (`sale_service_id`,`branch_id`,`barber_id`),
  CONSTRAINT `commission_settlement_items_ibfk_1` FOREIGN KEY (`settlement_id`, `branch_id`, `barber_id`) REFERENCES `commission_settlements` (`id`, `branch_id`, `barber_id`),
  CONSTRAINT `commission_settlement_items_ibfk_2` FOREIGN KEY (`sale_service_id`, `branch_id`, `barber_id`) REFERENCES `sale_services` (`id`, `branch_id`, `barber_id`),
  CONSTRAINT `CONSTRAINT_1` CHECK (`amount` >= 0)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `commission_settlement_items`
--

LOCK TABLES `commission_settlement_items` WRITE;
/*!40000 ALTER TABLE `commission_settlement_items` DISABLE KEYS */;
INSERT INTO `commission_settlement_items` VALUES
(1,1,1,7,10,12.00,'2026-11-19 15:10:50','2026-11-19 15:10:50'),
(2,1,1,7,11,12.50,'2026-11-19 15:10:50','2026-11-19 15:10:50');
/*!40000 ALTER TABLE `commission_settlement_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `commission_settlements`
--

DROP TABLE IF EXISTS `commission_settlements`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `commission_settlements` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `branch_id` bigint(20) unsigned NOT NULL,
  `barber_id` bigint(20) unsigned NOT NULL,
  `period_start` date NOT NULL,
  `period_end` date NOT NULL,
  `amount` decimal(12,2) NOT NULL,
  `status` enum('DRAFT','PAID') NOT NULL DEFAULT 'DRAFT',
  `paid_at` datetime DEFAULT NULL,
  `payment_method_id` bigint(20) unsigned DEFAULT NULL,
  `expense_id` bigint(20) unsigned DEFAULT NULL,
  `cash_session_id` bigint(20) unsigned DEFAULT NULL,
  `reference` varchar(150) DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `created_by` bigint(20) unsigned NOT NULL,
  `operation_key` char(36) NOT NULL,
  `request_hash` char(64) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `operation_key` (`operation_key`),
  UNIQUE KEY `id` (`id`,`branch_id`,`barber_id`),
  KEY `barber_id` (`barber_id`,`branch_id`),
  KEY `payment_method_id` (`payment_method_id`),
  KEY `cash_session_id` (`cash_session_id`,`branch_id`),
  KEY `created_by` (`created_by`),
  KEY `branch_id` (`branch_id`,`barber_id`,`period_start`,`period_end`),
  CONSTRAINT `commission_settlements_ibfk_1` FOREIGN KEY (`barber_id`, `branch_id`) REFERENCES `employee_branches` (`employee_id`, `branch_id`),
  CONSTRAINT `commission_settlements_ibfk_2` FOREIGN KEY (`payment_method_id`) REFERENCES `payment_methods` (`id`),
  CONSTRAINT `commission_settlements_ibfk_3` FOREIGN KEY (`cash_session_id`, `branch_id`) REFERENCES `cash_sessions` (`id`, `branch_id`),
  CONSTRAINT `commission_settlements_ibfk_4` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`),
  CONSTRAINT `CONSTRAINT_1` CHECK (`period_end` >= `period_start` and `amount` >= 0),
  CONSTRAINT `CONSTRAINT_2` CHECK (`status` = 'DRAFT' and `paid_at` is null or `status` = 'PAID' and `paid_at` is not null and `payment_method_id` is not null)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `commission_settlements`
--

LOCK TABLES `commission_settlements` WRITE;
/*!40000 ALTER TABLE `commission_settlements` DISABLE KEYS */;
INSERT INTO `commission_settlements` VALUES
(1,1,7,'2026-11-18','2026-11-18',24.50,'PAID','2026-11-19 15:10:50',3,3,NULL,NULL,'adelanto de pago',1,'14c5702a-2d86-452d-a3d1-7f3d50f3e0be','f6c2e0fa4a940ee5ab52216b4c7cc1d845c3d76ec5d84457246a8a4c9dfe66cc','2026-11-19 15:10:50','2026-11-19 15:10:50');
/*!40000 ALTER TABLE `commission_settlements` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `customers`
--

DROP TABLE IF EXISTS `customers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `customers` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `first_name` varchar(100) NOT NULL,
  `last_name` varchar(100) DEFAULT NULL,
  `phone` varchar(30) DEFAULT NULL,
  `email` varchar(150) DEFAULT NULL,
  `document_type` varchar(20) DEFAULT NULL,
  `document_number` varchar(30) DEFAULT NULL,
  `birth_date` date DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `document_type` (`document_type`,`document_number`),
  KEY `phone` (`phone`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `customers`
--

LOCK TABLES `customers` WRITE;
/*!40000 ALTER TABLE `customers` DISABLE KEYS */;
INSERT INTO `customers` VALUES
(1,'ALVARO','HUMBERTO TORRES MIMBELA','994011407',NULL,'DNI','47941221',NULL,'actualizacion con api peru',1,'2026-11-16 15:59:45','2026-11-18 23:42:43'),
(2,'ALDO GUIDO','MOLOCHO DIAZ','954927482',NULL,'DNI','46856259',NULL,'El que se muere por la rara',1,'2026-11-16 20:55:04','2026-11-16 20:55:04'),
(3,'CLIENTE','GENERICO',NULL,NULL,'DNI','99999999',NULL,NULL,1,'2026-11-16 21:07:38','2026-11-16 21:28:04'),
(6,'JIAN','ZAPATA','994011408',NULL,'DNI','75516859',NULL,NULL,1,'2026-11-19 00:02:22','2026-11-19 00:02:22');
/*!40000 ALTER TABLE `customers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `employee_branches`
--

DROP TABLE IF EXISTS `employee_branches`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `employee_branches` (
  `employee_id` bigint(20) unsigned NOT NULL,
  `branch_id` bigint(20) unsigned NOT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`employee_id`,`branch_id`),
  KEY `branch_id` (`branch_id`),
  CONSTRAINT `employee_branches_ibfk_1` FOREIGN KEY (`employee_id`) REFERENCES `employees` (`id`),
  CONSTRAINT `employee_branches_ibfk_2` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `employee_branches`
--

LOCK TABLES `employee_branches` WRITE;
/*!40000 ALTER TABLE `employee_branches` DISABLE KEYS */;
INSERT INTO `employee_branches` VALUES
(1,1,1,'2026-11-03 16:12:57','2026-11-19 17:28:35'),
(1,4,0,'2026-11-16 22:51:33','2026-11-19 17:28:35'),
(4,1,1,'2026-11-03 16:29:28','2026-11-03 16:29:28'),
(5,1,1,'2026-11-03 16:32:52','2026-11-19 17:25:39'),
(7,1,1,'2026-11-18 20:53:16','2026-11-18 20:58:50');
/*!40000 ALTER TABLE `employee_branches` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `employees`
--

DROP TABLE IF EXISTS `employees`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `employees` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) unsigned DEFAULT NULL,
  `first_name` varchar(100) NOT NULL,
  `last_name` varchar(100) NOT NULL,
  `document_type` varchar(20) DEFAULT NULL,
  `document_number` varchar(30) DEFAULT NULL,
  `phone` varchar(30) DEFAULT NULL,
  `email` varchar(150) DEFAULT NULL,
  `avatar` varchar(255) DEFAULT NULL,
  `job_type` enum('BARBER','RECEPTIONIST','MANAGER','OTHER') NOT NULL,
  `hire_date` date DEFAULT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `user_id` (`user_id`),
  UNIQUE KEY `document_type` (`document_type`,`document_number`),
  CONSTRAINT `employees_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `employees`
--

LOCK TABLES `employees` WRITE;
/*!40000 ALTER TABLE `employees` DISABLE KEYS */;
INSERT INTO `employees` VALUES
(1,NULL,'ALVARO','TORRES','DNI','47941221','994011407',NULL,'/uploads/employees/emp_1_1795109315.png','BARBER',NULL,1,'2026-11-03 16:12:57','2026-11-19 17:28:35'),
(4,NULL,'CARLOS','VENTURA','DNI','47941222','994011407','alvaro.torres.is@outlook.com',NULL,'BARBER',NULL,1,'2026-11-03 16:29:28','2026-11-16 22:10:58'),
(5,NULL,'STEPHANY','Flores','DNI','12365482','1265899',NULL,NULL,'RECEPTIONIST',NULL,0,'2026-11-03 16:32:52','2026-11-19 17:25:39'),
(7,NULL,'YURI','DIAZ','DNI','47941225','13456789','ydiaz@gamil.com','/uploads/employees/emp_new_1795035196.png','BARBER',NULL,1,'2026-11-18 20:53:16','2026-11-18 20:58:50');
/*!40000 ALTER TABLE `employees` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `expense_categories`
--

DROP TABLE IF EXISTS `expense_categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `expense_categories` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `expense_categories`
--

LOCK TABLES `expense_categories` WRITE;
/*!40000 ALTER TABLE `expense_categories` DISABLE KEYS */;
INSERT INTO `expense_categories` VALUES
(1,'Suministros',1,'2026-11-18 15:09:39','2026-11-18 15:09:39'),
(2,'Servicios',1,'2026-11-18 15:09:39','2026-11-18 15:09:39'),
(3,'Alquiler',1,'2026-11-18 15:09:39','2026-11-18 15:09:39'),
(4,'Otros',1,'2026-11-18 15:09:39','2026-11-18 15:09:39'),
(5,'Pago a barberos',1,'2026-11-19 13:26:29','2026-11-19 13:26:29');
/*!40000 ALTER TABLE `expense_categories` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `expenses`
--

DROP TABLE IF EXISTS `expenses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `expenses` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `branch_id` bigint(20) unsigned NOT NULL,
  `category_id` bigint(20) unsigned NOT NULL,
  `cash_session_id` bigint(20) unsigned DEFAULT NULL,
  `payment_method_id` bigint(20) unsigned NOT NULL,
  `description` varchar(255) NOT NULL,
  `amount` decimal(12,2) NOT NULL,
  `spent_at` datetime NOT NULL,
  `reference` varchar(100) DEFAULT NULL,
  `created_by` bigint(20) unsigned NOT NULL,
  `operation_key` char(36) NOT NULL,
  `request_hash` char(64) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `operation_key` (`operation_key`),
  KEY `category_id` (`category_id`),
  KEY `cash_session_id` (`cash_session_id`,`branch_id`),
  KEY `payment_method_id` (`payment_method_id`),
  KEY `created_by` (`created_by`),
  KEY `branch_id` (`branch_id`,`spent_at`),
  CONSTRAINT `expenses_ibfk_1` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `expenses_ibfk_2` FOREIGN KEY (`category_id`) REFERENCES `expense_categories` (`id`),
  CONSTRAINT `expenses_ibfk_3` FOREIGN KEY (`cash_session_id`, `branch_id`) REFERENCES `cash_sessions` (`id`, `branch_id`),
  CONSTRAINT `expenses_ibfk_4` FOREIGN KEY (`payment_method_id`) REFERENCES `payment_methods` (`id`),
  CONSTRAINT `expenses_ibfk_5` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`),
  CONSTRAINT `CONSTRAINT_1` CHECK (`amount` > 0)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `expenses`
--

LOCK TABLES `expenses` WRITE;
/*!40000 ALTER TABLE `expenses` DISABLE KEYS */;
INSERT INTO `expenses` VALUES
(1,1,4,3,1,'compra de cinta de embalaje',5.00,'2026-11-18 15:14:11',NULL,1,'b0e87154-fc5b-449f-b030-33b5e70b83a3','4a453b839b008db568decede343f6bdc423acda76c60644e408c83aece85fdcd','2026-11-18 15:14:11','2026-11-18 15:14:11'),
(2,1,2,NULL,3,'luz',100.00,'2026-11-18 15:19:00',NULL,1,'2084ab77-cf07-4bb3-b71a-deb6fce3984e','711357e71588712b3b7623357ffa32d6cab72eec6a913143d03cd80f4dca946a','2026-11-18 15:19:00','2026-11-18 15:19:00'),
(3,1,5,NULL,3,'Liquidación de comisiones - YURI (18/11/2026 - 18/11/2026)',24.50,'2026-11-19 15:10:50',NULL,1,'14c5702a-2d86-452d-a3d1-7f3d50f3e0be','f6c2e0fa4a940ee5ab52216b4c7cc1d845c3d76ec5d84457246a8a4c9dfe66cc','2026-11-19 15:10:50','2026-11-19 15:10:50');
/*!40000 ALTER TABLE `expenses` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `inventory_movements`
--

DROP TABLE IF EXISTS `inventory_movements`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `inventory_movements` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `branch_id` bigint(20) unsigned NOT NULL,
  `product_id` bigint(20) unsigned NOT NULL,
  `sale_product_id` bigint(20) unsigned DEFAULT NULL,
  `type` enum('OPENING','PURCHASE','SALE','CONSUMPTION','ADJUSTMENT_IN','ADJUSTMENT_OUT','RETURN') NOT NULL,
  `quantity_delta` decimal(12,3) NOT NULL,
  `unit_cost` decimal(12,4) NOT NULL DEFAULT 0.0000,
  `occurred_at` datetime NOT NULL,
  `reason` varchar(255) DEFAULT NULL,
  `created_by` bigint(20) unsigned NOT NULL,
  `operation_key` char(36) NOT NULL,
  `request_hash` char(64) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `operation_key` (`operation_key`),
  UNIQUE KEY `sale_product_id` (`sale_product_id`),
  KEY `sale_product_id_2` (`sale_product_id`,`branch_id`,`product_id`),
  KEY `created_by` (`created_by`),
  KEY `branch_id` (`branch_id`,`product_id`,`occurred_at`),
  CONSTRAINT `inventory_movements_ibfk_1` FOREIGN KEY (`branch_id`, `product_id`) REFERENCES `branch_products` (`branch_id`, `product_id`),
  CONSTRAINT `inventory_movements_ibfk_2` FOREIGN KEY (`sale_product_id`, `branch_id`, `product_id`) REFERENCES `sale_products` (`id`, `branch_id`, `product_id`),
  CONSTRAINT `inventory_movements_ibfk_3` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`),
  CONSTRAINT `CONSTRAINT_1` CHECK (`quantity_delta` <> 0 and `unit_cost` >= 0),
  CONSTRAINT `CONSTRAINT_2` CHECK (`type` in ('OPENING','PURCHASE','ADJUSTMENT_IN','RETURN') and `quantity_delta` > 0 or `type` in ('SALE','CONSUMPTION','ADJUSTMENT_OUT') and `quantity_delta` < 0),
  CONSTRAINT `CONSTRAINT_3` CHECK (`type` = 'SALE' and `sale_product_id` is not null or `type` <> 'SALE' and `sale_product_id` is null)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `inventory_movements`
--

LOCK TABLES `inventory_movements` WRITE;
/*!40000 ALTER TABLE `inventory_movements` DISABLE KEYS */;
INSERT INTO `inventory_movements` VALUES
(1,1,8,1,'SALE',-1.000,0.0000,'2026-11-18 23:31:07',NULL,1,'45f3dee0-1d1f-44aa-8e66-51ef95886204',NULL,'2026-11-18 23:31:07','2026-11-18 23:31:07'),
(2,1,10,NULL,'PURCHASE',20.000,2.5000,'2026-11-19 18:02:12','compra para stock acabdo',1,'62866f6a-c6a3-4742-9ea2-65c1be377ec5','682dbf376e89b3940e64c69d5c0ac63a106b633a0d0cb71554305c08b12717dc','2026-11-19 18:02:12','2026-11-19 18:02:12');
/*!40000 ALTER TABLE `inventory_movements` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `menu_items`
--

DROP TABLE IF EXISTS `menu_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `menu_items` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `parent_id` bigint(20) unsigned DEFAULT NULL,
  `permission_id` bigint(20) unsigned DEFAULT NULL,
  `code` varchar(60) NOT NULL,
  `label` varchar(120) NOT NULL,
  `route` varchar(150) DEFAULT NULL,
  `icon` varchar(60) DEFAULT NULL,
  `sort_order` int(11) NOT NULL DEFAULT 0,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `code` (`code`),
  KEY `parent_id` (`parent_id`),
  KEY `permission_id` (`permission_id`),
  CONSTRAINT `menu_items_ibfk_1` FOREIGN KEY (`parent_id`) REFERENCES `menu_items` (`id`),
  CONSTRAINT `menu_items_ibfk_2` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `menu_items`
--

LOCK TABLES `menu_items` WRITE;
/*!40000 ALTER TABLE `menu_items` DISABLE KEYS */;
INSERT INTO `menu_items` VALUES
(1,NULL,1,'dashboard','Panel','/dashboard',NULL,10,1,NULL,NULL),
(2,NULL,2,'branches','Sucursales','/branches',NULL,20,1,NULL,NULL),
(3,NULL,4,'users','Usuarios','/users',NULL,30,1,NULL,NULL),
(4,NULL,6,'roles','Roles y permisos','/roles',NULL,40,1,NULL,NULL),
(5,NULL,8,'employees','Personal','/employees',NULL,50,1,NULL,NULL),
(6,NULL,10,'customers','Clientes','/customers',NULL,60,1,NULL,NULL),
(7,NULL,12,'services','Servicios','/services',NULL,70,1,NULL,NULL),
(8,NULL,14,'products','Productos','/products',NULL,80,1,NULL,NULL),
(9,NULL,16,'appointments','Citas','/appointments',NULL,90,1,NULL,NULL),
(10,NULL,19,'sales','Ventas','/sales',NULL,100,1,NULL,NULL),
(11,NULL,22,'inventory','Inventario','/inventory',NULL,110,1,NULL,NULL),
(12,NULL,24,'cash','Caja','/cash',NULL,120,1,NULL,NULL),
(13,NULL,26,'expenses','Gastos','/expenses',NULL,130,1,NULL,NULL),
(14,NULL,28,'commissions','Comisiones','/commissions',NULL,140,1,NULL,NULL),
(15,NULL,31,'reports','Reportes','/reports',NULL,150,1,NULL,NULL),
(16,NULL,33,'audit','Auditoría','/audit',NULL,160,1,NULL,NULL),
(17,NULL,18,'appointments_own','Mis citas','/my-appointments',NULL,200,1,NULL,NULL),
(18,NULL,30,'commissions_own','Mis comisiones','/my-commissions',NULL,200,1,NULL,NULL);
/*!40000 ALTER TABLE `menu_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `migrations`
--

DROP TABLE IF EXISTS `migrations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `migrations` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `migrations`
--

LOCK TABLES `migrations` WRITE;
/*!40000 ALTER TABLE `migrations` DISABLE KEYS */;
INSERT INTO `migrations` VALUES
(1,'2026_10_08_000002_create_auth_tables',1);
/*!40000 ALTER TABLE `migrations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `password_reset_tokens`
--

DROP TABLE IF EXISTS `password_reset_tokens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `password_reset_tokens` (
  `email` varchar(255) NOT NULL,
  `token` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `password_reset_tokens`
--

LOCK TABLES `password_reset_tokens` WRITE;
/*!40000 ALTER TABLE `password_reset_tokens` DISABLE KEYS */;
/*!40000 ALTER TABLE `password_reset_tokens` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payment_methods`
--

DROP TABLE IF EXISTS `payment_methods`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `payment_methods` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(30) NOT NULL,
  `name` varchar(80) NOT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `code` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payment_methods`
--

LOCK TABLES `payment_methods` WRITE;
/*!40000 ALTER TABLE `payment_methods` DISABLE KEYS */;
INSERT INTO `payment_methods` VALUES
(1,'CASH','Efectivo',1,NULL,NULL),
(2,'CARD','Tarjeta',1,NULL,NULL),
(3,'YAPE','Yape',1,NULL,NULL),
(4,'PLIN','Plin',1,NULL,NULL),
(5,'TRANSFER','Transferencia',1,NULL,NULL);
/*!40000 ALTER TABLE `payment_methods` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payments`
--

DROP TABLE IF EXISTS `payments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `payments` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `sale_id` bigint(20) unsigned NOT NULL,
  `branch_id` bigint(20) unsigned NOT NULL,
  `cash_session_id` bigint(20) unsigned DEFAULT NULL,
  `payment_method_id` bigint(20) unsigned NOT NULL,
  `amount` decimal(12,2) NOT NULL,
  `tip_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `reference` varchar(150) DEFAULT NULL,
  `paid_at` datetime NOT NULL,
  `created_by` bigint(20) unsigned NOT NULL,
  `operation_key` char(36) NOT NULL,
  `request_hash` char(64) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `operation_key` (`operation_key`),
  KEY `sale_id` (`sale_id`,`branch_id`),
  KEY `cash_session_id` (`cash_session_id`,`branch_id`),
  KEY `payment_method_id` (`payment_method_id`),
  KEY `created_by` (`created_by`),
  KEY `branch_id` (`branch_id`,`paid_at`),
  CONSTRAINT `payments_ibfk_1` FOREIGN KEY (`sale_id`, `branch_id`) REFERENCES `sales` (`id`, `branch_id`),
  CONSTRAINT `payments_ibfk_2` FOREIGN KEY (`cash_session_id`, `branch_id`) REFERENCES `cash_sessions` (`id`, `branch_id`),
  CONSTRAINT `payments_ibfk_3` FOREIGN KEY (`payment_method_id`) REFERENCES `payment_methods` (`id`),
  CONSTRAINT `payments_ibfk_4` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`),
  CONSTRAINT `CONSTRAINT_1` CHECK (`amount` > 0 and `tip_amount` >= 0)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payments`
--

LOCK TABLES `payments` WRITE;
/*!40000 ALTER TABLE `payments` DISABLE KEYS */;
INSERT INTO `payments` VALUES
(1,1,1,1,1,25.00,0.00,NULL,'2026-11-16 22:00:20',1,'8bccc94d-26a4-438b-9e0b-197161d5adaa','cb0faa6d437220435ae09cb772828028edfcc88265e01c0338d8130fb49c84d3','2026-11-16 22:00:20','2026-11-16 22:00:20'),
(2,2,1,1,1,20.00,0.00,NULL,'2026-11-16 22:11:27',1,'c2e393bb-9dac-4608-b824-a24abba68a41','77bc582338d2cf1644bcfe26cfccf173f81f031db99f1ef7e7e0e139eb9c2409','2026-11-16 22:11:27','2026-11-16 22:11:27'),
(3,3,1,1,1,25.00,0.00,NULL,'2026-11-16 22:12:05',1,'b734afe7-e078-4305-a0e0-ef119dc2a213','8eb35946008a80b11787054c416c746ccff5b5f7b580957d2d41638663bcd98e','2026-11-16 22:12:05','2026-11-16 22:12:05'),
(4,4,1,1,1,20.00,0.00,NULL,'2026-11-17 13:42:08',1,'0cab95f9-e386-4667-bbd5-849a93335555','13e8c6d832641aeabca1ba55f8576bb3f1129217e5186418f7910402c0e22896','2026-11-17 13:42:08','2026-11-17 13:42:08'),
(5,5,1,1,1,20.00,0.00,NULL,'2026-11-17 17:09:41',1,'42881698-f323-4788-88cb-60b806254e6a','3053d101ab3fed366420386cfd7c99d132b6f6eb58585957ead8d819b0487c87','2026-11-17 17:09:41','2026-11-17 17:09:41'),
(6,8,1,1,1,55.00,0.00,NULL,'2026-11-17 22:34:09',1,'621c61bc-7c3e-497a-88e1-9e457c52d8c6','315836f4d368310a963ccdb5dc6847616b62e461122720909a365a4310183ffe','2026-11-17 22:34:09','2026-11-17 22:34:09'),
(7,9,1,3,1,30.00,0.00,NULL,'2026-11-18 21:03:01',1,'02b5f047-73ed-4620-a24d-9a9a6496ff32','9aeb91dfb4a4186d40f7820eb36b1f524b1ab83841061c321400345dab7566a1','2026-11-18 21:03:01','2026-11-18 21:03:01'),
(8,10,1,3,1,60.00,0.00,NULL,'2026-11-18 23:31:09',1,'50b33393-e178-4fd5-810a-38efe2b68082','62b8e065b350a5693cd287bfb0a6034ab400e8493d4da23afe72af8c7a2faa4d','2026-11-18 23:31:09','2026-11-18 23:31:09');
/*!40000 ALTER TABLE `payments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `permissions`
--

DROP TABLE IF EXISTS `permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `permissions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(100) NOT NULL,
  `name` varchar(150) NOT NULL,
  `module` varchar(60) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `code` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=36 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `permissions`
--

LOCK TABLES `permissions` WRITE;
/*!40000 ALTER TABLE `permissions` DISABLE KEYS */;
INSERT INTO `permissions` VALUES
(1,'dashboard.view','Consultar Panel','Panel',NULL,NULL),
(2,'branches.view','Consultar Sucursales','Sucursales',NULL,NULL),
(3,'branches.manage','Administrar Sucursales','Sucursales',NULL,NULL),
(4,'users.view','Consultar Usuarios','Usuarios',NULL,NULL),
(5,'users.manage','Administrar Usuarios','Usuarios',NULL,NULL),
(6,'roles.view','Consultar Roles y permisos','Roles',NULL,NULL),
(7,'roles.manage','Administrar Roles y permisos','Roles',NULL,NULL),
(8,'employees.view','Consultar Personal','Personal',NULL,NULL),
(9,'employees.manage','Administrar Personal','Personal',NULL,NULL),
(10,'customers.view','Consultar Clientes','Clientes',NULL,NULL),
(11,'customers.manage','Administrar Clientes','Clientes',NULL,NULL),
(12,'services.view','Consultar Servicios','Servicios',NULL,NULL),
(13,'services.manage','Administrar Servicios','Servicios',NULL,NULL),
(14,'products.view','Consultar Productos','Productos',NULL,NULL),
(15,'products.manage','Administrar Productos','Productos',NULL,NULL),
(16,'appointments.view','Consultar Citas','Citas',NULL,NULL),
(17,'appointments.manage','Administrar Citas','Citas',NULL,NULL),
(18,'appointments.view_own','Consultar propios Citas','Citas',NULL,NULL),
(19,'sales.view','Consultar Ventas','Ventas',NULL,NULL),
(20,'sales.create','Registrar Ventas','Ventas',NULL,NULL),
(21,'sales.cancel','Anular Ventas','Ventas',NULL,NULL),
(22,'inventory.view','Consultar Inventario','Inventario',NULL,NULL),
(23,'inventory.manage','Administrar Inventario','Inventario',NULL,NULL),
(24,'cash.view','Consultar Caja','Caja',NULL,NULL),
(25,'cash.manage','Administrar Caja','Caja',NULL,NULL),
(26,'expenses.view','Consultar Gastos','Gastos',NULL,NULL),
(27,'expenses.manage','Administrar Gastos','Gastos',NULL,NULL),
(28,'commissions.view','Consultar Comisiones','Comisiones',NULL,NULL),
(29,'commissions.pay','Liquidar Comisiones','Comisiones',NULL,NULL),
(30,'commissions.view_own','Consultar propios Comisiones','Comisiones',NULL,NULL),
(31,'reports.view','Consultar Reportes','Reportes',NULL,NULL),
(32,'reports.global','Consultar todas las sucursales autorizadas Reportes','Reportes',NULL,NULL),
(33,'audit.view','Consultar Auditoría','Auditoría',NULL,NULL),
(34,'expenses.global','Consultar Gastos todas las sucursales','expenses','2026-11-18 15:25:21','2026-11-18 15:25:21'),
(35,'users.global','Ver todos los usuarios','users','2026-11-18 20:11:10','2026-11-18 20:11:10');
/*!40000 ALTER TABLE `permissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `personal_access_tokens`
--

DROP TABLE IF EXISTS `personal_access_tokens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `personal_access_tokens` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `tokenable_type` varchar(255) NOT NULL,
  `tokenable_id` bigint(20) unsigned NOT NULL,
  `name` varchar(255) NOT NULL,
  `token` varchar(64) NOT NULL,
  `abilities` text DEFAULT NULL,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
  KEY `personal_access_tokens_tokenable_type_tokenable_id_index` (`tokenable_type`,`tokenable_id`),
  KEY `personal_access_tokens_expires_at_index` (`expires_at`)
) ENGINE=InnoDB AUTO_INCREMENT=78 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `personal_access_tokens`
--

LOCK TABLES `personal_access_tokens` WRITE;
/*!40000 ALTER TABLE `personal_access_tokens` DISABLE KEYS */;
INSERT INTO `personal_access_tokens` VALUES
(1,'App\\Models\\User',1,'jotabarber','8c349e620c649fdfcac9423912cf80b06d9a3ddd8b57501269f574a1ff4b098d','[\"*\"]',NULL,'2026-10-13 21:22:47','2026-10-13 13:22:47','2026-10-13 13:22:47'),
(2,'App\\Models\\User',1,'jotabarber','181bbc26d694afd51519dd795fa1f9d321b332734cb5ad62f3bd084ec11cd554','[\"*\"]',NULL,'2026-10-13 21:28:19','2026-10-13 13:28:19','2026-10-13 13:28:19'),
(3,'App\\Models\\User',1,'jotabarber','c262db72bc60f91d0e4826c030423c139750354863b118e7c5c5eece92812dca','[\"*\"]',NULL,'2026-10-13 21:44:04','2026-10-13 13:44:04','2026-10-13 13:44:04'),
(4,'App\\Models\\User',1,'jotabarber','a53b9cb8abecc4840317dc35b23d65783d6c109a2950631e0be94214a70c2207','[\"*\"]',NULL,'2026-10-13 21:45:45','2026-10-13 13:45:45','2026-10-13 13:45:45'),
(5,'App\\Models\\User',1,'jotabarber','4a6661a5be4aac158a691a580fe9013c46bf821533bbbe5896a1ab028ab51238','[\"*\"]',NULL,'2026-10-13 21:51:05','2026-10-13 13:51:05','2026-10-13 13:51:05'),
(6,'App\\Models\\User',1,'jotabarber','7b4bfd144526c081a316ff377b3033fa15fd195f844a213d18c0c5580462f777','[\"*\"]',NULL,'2026-10-13 21:51:49','2026-10-13 13:51:49','2026-10-13 13:51:49'),
(7,'App\\Models\\User',1,'jotabarber','02d2b287897fa2f61d59c21f220520ab08e807d2117aa2ebfcc880ecfa0d5305','[\"*\"]','2026-10-13 14:00:35','2026-10-13 22:00:01','2026-10-13 14:00:01','2026-10-13 14:00:35'),
(8,'App\\Models\\User',1,'jotabarber','3784586c81bf92817f1170655b096d43eb39de6b086b2d8aa21f15a5118b4594','[\"*\"]','2026-10-13 14:53:49','2026-10-13 22:00:50','2026-10-13 14:00:50','2026-10-13 14:53:49'),
(9,'App\\Models\\User',1,'jotabarber','2ebbc94d196d602bf7a757b4bfa305fdff9812e3bb9f75acbbe91258e26aee7f','[\"*\"]','2026-10-13 15:20:40','2026-10-13 23:20:13','2026-10-13 15:20:13','2026-10-13 15:20:40'),
(10,'App\\Models\\User',1,'jotabarber','310bc5b4914dfcd1620c16381911c323a2a72c36dc73685f2d34a1b67ad6d56a','[\"*\"]','2026-10-13 15:44:07','2026-10-13 23:20:47','2026-10-13 15:20:47','2026-10-13 15:44:07'),
(11,'App\\Models\\User',1,'jotabarber','3d750a3b5a7b1163ebfb1ec26dedb7134bc152d0e46cff31246a8e14389fbe8a','[\"*\"]','2026-10-13 17:06:50','2026-10-13 23:52:24','2026-10-13 15:52:24','2026-10-13 17:06:50'),
(12,'App\\Models\\User',1,'jotabarber','b0f9ace10f94592c5bc989d2ec68ced6b474edff765c1c1832b6292a14669ed8','[\"*\"]','2026-10-13 17:12:09','2026-10-14 01:12:01','2026-10-13 17:12:01','2026-10-13 17:12:09'),
(13,'App\\Models\\User',1,'jotabarber','1d21bc42f3f8dbdd6162c99178c7d4fb079cfc2eff0fc86206839be7c3f4ff51','[\"*\"]','2026-10-13 17:38:33','2026-10-14 01:23:42','2026-10-13 17:23:42','2026-10-13 17:38:33'),
(14,'App\\Models\\User',1,'jotabarber','11c4ea53a5b9e7b6be01cd3b44070d4d549dd9eac7cd0933ed0532cb7cf82ded','[\"*\"]',NULL,'2026-10-14 01:39:16','2026-10-13 17:39:16','2026-10-13 17:39:16'),
(15,'App\\Models\\User',1,'jotabarber','65e81e6f021593dd81e1e8a688c105db5feac1adba977077255de68654bc03e3','[\"*\"]',NULL,'2026-10-14 01:39:26','2026-10-13 17:39:26','2026-10-13 17:39:26'),
(16,'App\\Models\\User',1,'jotabarber','e226a8ab3df747cda74815fdfd85e979cbbfe4c9224ff9d3927f9144309eb7f5','[\"*\"]','2026-10-13 20:13:06','2026-10-14 01:51:11','2026-10-13 17:51:11','2026-10-13 20:13:06'),
(17,'App\\Models\\User',1,'jotabarber','e8a7eeaed426562527359ac7df0d3d3a844cb685ed33a7bb9eff9c8fc7e75b7c','[\"*\"]','2026-10-13 20:19:24','2026-10-14 04:15:28','2026-10-13 20:15:28','2026-10-13 20:19:24'),
(18,'App\\Models\\User',1,'jotabarber','bc86f6e7e6277f6dd995559f47008e9d192cb8e8a3238b01e2a72c8c5219c204','[\"*\"]',NULL,'2026-10-14 04:19:32','2026-10-13 20:19:32','2026-10-13 20:19:32'),
(19,'App\\Models\\User',1,'jotabarber','6c2070964aa273cdb1e07e8165e9aa3f6e0f452060591b8c7af8ec8719d2ed8e','[\"*\"]','2026-10-13 22:37:46','2026-10-14 04:21:55','2026-10-13 20:21:55','2026-10-13 22:37:46'),
(20,'App\\Models\\User',1,'jotabarber','2f4ebbce734aa51849512b7ef6675fa960d21ba0ee1ceec88c828d7816f597f5','[\"*\"]','2026-10-14 14:01:10','2026-10-14 22:01:01','2026-10-14 14:01:01','2026-10-14 14:01:10'),
(21,'App\\Models\\User',1,'jotabarber','2ea796b2a4a4f4f158f81c86f3524fcf53ff9ceb4cc2a9ab07135716be8aa73f','[\"*\"]','2026-10-14 22:03:17','2026-10-14 22:03:49','2026-10-14 14:03:49','2026-10-14 22:03:17'),
(22,'App\\Models\\User',1,'jotabarber','ff81380eb0a71a33ad045bd56803d7e1a167be5b97138b03092a69775e503001','[\"*\"]','2026-10-14 22:09:01','2026-10-15 06:08:54','2026-10-14 22:08:54','2026-10-14 22:09:01'),
(23,'App\\Models\\User',1,'jotabarber','af81622bd2b4c4b66da08b579bd9e44394da2c01751943718b78c6ed437c5854','[\"*\"]',NULL,'2026-10-15 06:09:38','2026-10-14 22:09:38','2026-10-14 22:09:38'),
(24,'App\\Models\\User',1,'jotabarber','7f6af0c99aa3871aea135700faaa14942880eefc378156d4d55edf88271c0125','[\"*\"]',NULL,'2026-10-15 06:10:02','2026-10-14 22:10:02','2026-10-14 22:10:02'),
(25,'App\\Models\\User',1,'jotabarber','0209907844fbf897b963c163064d40030e841d591458c96618fa786c1439c0a0','[\"*\"]','2026-10-14 22:14:44','2026-10-15 06:11:27','2026-10-14 22:11:27','2026-10-14 22:14:44'),
(26,'App\\Models\\User',1,'jotabarber','1ccf613eeb2ab8714eb326ee8b1e965a7ad9e55edb683aa3db2dbdba8b5bd810','[\"*\"]',NULL,'2026-10-15 06:14:53','2026-10-14 22:14:53','2026-10-14 22:14:53'),
(27,'App\\Models\\User',1,'jotabarber','af13798a2fd37122ccbc343c8f11c80d0e8cffc57cddf9abc59657382494ad29','[\"*\"]','2026-10-15 17:02:04','2026-10-16 01:02:00','2026-10-15 17:02:00','2026-10-15 17:02:04'),
(28,'App\\Models\\User',1,'jotabarber','ead92105efe553b3d002010691659960a72db6d9cc125b8fe70a5a89f3997c50','[\"*\"]','2026-10-15 20:34:27','2026-10-16 02:08:11','2026-10-15 18:08:11','2026-10-15 20:34:27'),
(29,'App\\Models\\User',1,'jotabarber','a64e4387f1d38aeb53838b365cc0a1e1fc645c7ac939d71f804847a116c34933','[\"*\"]',NULL,'2026-10-16 04:41:31','2026-10-15 20:41:31','2026-10-15 20:41:31'),
(30,'App\\Models\\User',1,'jotabarber','74efa1e36d2e853d9274cec10105779a11bcbbccfcc32e49baf16d6f462f5435','[\"*\"]','2026-10-15 20:43:21','2026-10-16 04:41:41','2026-10-15 20:41:41','2026-10-15 20:43:21'),
(31,'App\\Models\\User',1,'jotabarber','ff40c257ca54bacdf610bc8d46b2a82bd7200b989a062b65def53e3863036430','[\"*\"]',NULL,'2026-10-16 04:43:34','2026-10-15 20:43:34','2026-10-15 20:43:34'),
(32,'App\\Models\\User',1,'jotabarber','69c75725560b8f48275c9abebba617a971851e6f7c11c3bb6290352edfcf9151','[\"*\"]',NULL,'2026-10-16 04:43:37','2026-10-15 20:43:37','2026-10-15 20:43:37'),
(33,'App\\Models\\User',1,'jotabarber','0ae12e554bce47751fa599e1d9ea81d310ac61904bc22ba2238057754b181864','[\"*\"]','2026-10-15 20:43:59','2026-10-16 04:43:42','2026-10-15 20:43:42','2026-10-15 20:43:59'),
(34,'App\\Models\\User',1,'jotabarber','29bcfd7841c7f6831afc81b22569b101372ba681681042137fe041e98cc4c001','[\"*\"]',NULL,'2026-10-16 04:44:06','2026-10-15 20:44:06','2026-10-15 20:44:06'),
(35,'App\\Models\\User',1,'jotabarber','1bfe5d919ade2db8e5b53f0e125985a9805da09afb81d797fd7fa98f9afbaafa','[\"*\"]','2026-10-15 20:46:21','2026-10-16 04:44:13','2026-10-15 20:44:13','2026-10-15 20:46:21'),
(36,'App\\Models\\User',1,'jotabarber','45e4b3130dd6cc3dff0b8861e7f0032119065e5a45a7aa585c292ef7b7f33e11','[\"*\"]',NULL,'2026-10-16 04:46:59','2026-10-15 20:46:59','2026-10-15 20:46:59'),
(37,'App\\Models\\User',1,'jotabarber','babfc7b07fd5776eb55996c12cc16584d383a4a74964428732334070ddebc1e5','[\"*\"]',NULL,'2026-10-16 04:47:20','2026-10-15 20:47:20','2026-10-15 20:47:20'),
(38,'App\\Models\\User',1,'jotabarber','768a06e73a2b3fc8c0252973b8328ad4287ac3e6e129e516c5efe3557ac92665','[\"*\"]','2026-10-15 20:48:25','2026-10-16 04:48:24','2026-10-15 20:48:24','2026-10-15 20:48:25'),
(39,'App\\Models\\User',1,'jotabarber','96becbfc5b497ea0507dad8437c854ac518b74b20c74b74ffffc6997f9cb0361','[\"*\"]','2026-10-15 20:48:45','2026-10-16 04:48:44','2026-10-15 20:48:44','2026-10-15 20:48:45'),
(40,'App\\Models\\User',1,'jotabarber','8f011bcc24d6031abe418d6a6576a9760429dd6bac154d5fca5555f11feaf861','[\"*\"]','2026-10-15 20:52:20','2026-10-16 04:52:19','2026-10-15 20:52:19','2026-10-15 20:52:20'),
(41,'App\\Models\\User',1,'jotabarber','7d344803c319bc0c0e547419400c98590a717d177687fa470586969c9006a8ee','[\"*\"]','2026-10-15 20:59:16','2026-10-16 04:59:15','2026-10-15 20:59:15','2026-10-15 20:59:16'),
(42,'App\\Models\\User',1,'jotabarber','e91e2cea477161649fefa28a6ba08150a3ce35b851d2f63a626c5d79775b1d39','[\"*\"]','2026-10-15 20:59:28','2026-10-16 04:59:27','2026-10-15 20:59:27','2026-10-15 20:59:28'),
(43,'App\\Models\\User',1,'jotabarber','968ee36af5404f1ccad621c0a20cb81d93bb05a5708c002ed2d4bb672a9e07e8','[\"*\"]','2026-10-15 21:09:23','2026-10-16 05:07:02','2026-10-15 21:07:02','2026-10-15 21:09:23'),
(44,'App\\Models\\User',1,'jotabarber','089de520eb289d0edb23a315391ba3c3aaf7df7eee86afffe3dd52c708149488','[\"*\"]','2026-10-15 21:09:34','2026-10-16 05:09:33','2026-10-15 21:09:33','2026-10-15 21:09:34'),
(45,'App\\Models\\User',1,'jotabarber','5cf9a38c7f99bfd93aca3c6a3a649bad646331b9e0a022d867920fb15769c035','[\"*\"]','2026-10-15 21:10:01','2026-10-16 05:09:48','2026-10-15 21:09:48','2026-10-15 21:10:01'),
(46,'App\\Models\\User',1,'jotabarber','5a4fc6af21f2f3b7d7ff9df1caa3fb7124dc52502d9ff07e532c06ca9d524ec3','[\"*\"]','2026-10-15 21:39:30','2026-10-16 05:11:20','2026-10-15 21:11:20','2026-10-15 21:39:30'),
(47,'App\\Models\\User',1,'jotabarber','5c20945cb77fdb091a0e849fa11547c5abab8f6227be5a5c0ea18eb20aa1179d','[\"*\"]','2026-10-15 21:34:13','2026-10-16 05:34:13','2026-10-15 21:34:13','2026-10-15 21:34:13'),
(48,'App\\Models\\User',1,'jotabarber','69090536ec4e3033f2dc9eda9d3ac6d3f91edd7c99bd1aeec9e343117d613c23','[\"*\"]','2026-10-15 21:55:39','2026-10-16 05:39:35','2026-10-15 21:39:35','2026-10-15 21:55:39'),
(49,'App\\Models\\User',1,'jotabarber','16d9eb715eb14aca1ad458ad4bcd5ff3e6a60a8b72a5c0aaa11ee1544085beb4','[\"*\"]','2026-10-16 14:55:08','2026-10-16 22:00:04','2026-10-16 14:00:04','2026-10-16 14:55:08'),
(50,'App\\Models\\User',1,'jotabarber','767328fa6e0322ebef045ab8beb8354293518bcc67a6086db0c39a3763a8e9fb','[\"*\"]','2026-10-17 17:54:35','2026-10-17 21:54:53','2026-10-17 13:54:53','2026-10-17 17:54:35'),
(51,'App\\Models\\User',1,'jotabarber','69d688c33942397349f510b0f81febdd7eb2acad46ce3b5739adb82d73b74743','[\"*\"]','2026-10-18 20:02:19','2026-10-19 03:16:22','2026-10-18 19:16:22','2026-10-18 20:02:19'),
(52,'App\\Models\\User',1,'jotabarber','d0785038ff4f454edc04f644248a1c0dd3e80a6e68424a451266cacc42345e56','[\"*\"]','2026-10-20 14:33:09','2026-10-20 22:25:15','2026-10-20 14:25:15','2026-10-20 14:33:09'),
(53,'App\\Models\\User',1,'jotabarber','c81aaed8b25b7cd086e13b485290139e2327f63510172734c34f28934891432c','[\"*\"]','2026-10-21 01:23:17','2026-10-21 09:07:10','2026-10-21 01:07:10','2026-10-21 01:23:17'),
(54,'App\\Models\\User',1,'jotabarber','45462c2e2c1fe10f8d7bfefa1e6ff633e626f37011a1607c2e261f4e7d791522','[\"*\"]','2026-10-21 01:27:45','2026-10-21 09:25:42','2026-10-21 01:25:42','2026-10-21 01:27:45'),
(55,'App\\Models\\User',1,'jotabarber','f3b3166564fa916539592b7cf1835be9b27f82c54f70aca53c9e6b83cdeafefd','[\"*\"]','2026-10-21 02:41:07','2026-10-21 09:28:07','2026-10-21 01:28:07','2026-10-21 02:41:07'),
(56,'App\\Models\\User',1,'jotabarber','42e0e1f538eadb10a0d5a20f20b32de300da89145528e9f584c6b4d172a629d6','[\"*\"]','2026-10-21 04:54:54','2026-10-21 11:17:02','2026-10-21 03:17:02','2026-10-21 04:54:54'),
(57,'App\\Models\\User',1,'jotabarber','ec2d158cef6c242d095b6c2643bd2d190fac56f335cca3527508b55f4347ec55','[\"*\"]','2026-11-03 15:22:48','2026-11-03 23:01:30','2026-11-03 15:01:30','2026-11-03 15:22:48'),
(58,'App\\Models\\User',1,'jotabarber','4838b274db34b53e62c1f461046439b3881844d409ce9894edd1e7ee69a2c0a7','[\"*\"]','2026-11-03 21:53:35','2026-11-03 23:24:38','2026-11-03 15:24:38','2026-11-03 21:53:35'),
(59,'App\\Models\\User',1,'jotabarber','c4684377a36bf2eb8a5bc0770a7a39f2cd81f74cb5482a31a0c16a3878d4376c','[\"*\"]','2026-11-12 14:39:29','2026-11-12 16:00:52','2026-11-12 08:00:52','2026-11-12 14:39:29'),
(60,'App\\Models\\User',1,'jotabarber','65950027a55c4dbf5d678951a9a7af8dd68ceeb7f5098a79fefdb311c28e92af','[\"*\"]','2026-11-12 22:59:36','2026-11-13 06:59:35','2026-11-12 22:59:35','2026-11-12 22:59:36'),
(61,'App\\Models\\User',1,'jotabarber','4c6dd23fc817be4aa69fa8fcfdac1c544aa057d95c75c0e907044568fc8e7ee6','[\"*\"]','2026-11-16 21:38:17','2026-11-16 21:42:55','2026-11-16 13:42:55','2026-11-16 21:38:17'),
(62,'App\\Models\\User',1,'jotabarber','8557348cbd5f6355dd5b214ccdf873bef48f20409e90e8cd830e195885d282a4','[\"*\"]','2026-11-17 05:39:22','2026-11-17 05:44:18','2026-11-16 21:44:18','2026-11-17 05:39:22'),
(63,'App\\Models\\User',1,'test','ab4017f0470d94c59c4622fa8976a4ace5846b2faba19c3ecdca27bd41d8fb92','[\"*\"]','2026-11-17 05:20:38',NULL,'2026-11-16 22:50:30','2026-11-17 05:20:38'),
(64,'App\\Models\\User',1,'jotabarber','d431d9ba3085b92493965b8646214779c2f2ab30b9f5946fa2399299f8e62839','[\"*\"]','2026-11-17 16:53:02','2026-11-17 21:08:49','2026-11-17 13:08:49','2026-11-17 16:53:02'),
(65,'App\\Models\\User',1,'jotabarber','a5974b6ec27cd91ea62ad18894463b786ad9f588f209c600e8dae3d95e38b86d','[\"*\"]','2026-11-17 23:00:15','2026-11-18 00:53:38','2026-11-17 16:53:38','2026-11-17 23:00:15'),
(66,'App\\Models\\User',1,'jotabarber','6c144bf52f950e6b35d76528d7c0cba786a884748eebdcb91b8e26e54b9717af','[\"*\"]','2026-11-18 06:46:55','2026-11-18 07:01:17','2026-11-17 23:01:17','2026-11-18 06:46:55'),
(67,'App\\Models\\User',1,'jotabarber','ca4408923bba8d4a9987b7c98ae28aaca38b87e7ce266c6901dec4313c06cc6e','[\"*\"]','2026-11-18 12:08:27','2026-11-18 19:34:39','2026-11-18 11:34:39','2026-11-18 12:08:27'),
(68,'App\\Models\\User',1,'jotabarber','b96f53bcd00814b59703a009415299ae220f99da6afff8c20fff1f81e8a961cb','[\"*\"]','2026-11-18 17:26:00','2026-11-18 21:45:28','2026-11-18 13:45:28','2026-11-18 17:26:00'),
(69,'App\\Models\\User',1,'jotabarber','d51a12c7358e396bd8d2941d643dcd57228cf0df632b7d61bd6788118e9c3884','[\"*\"]','2026-11-18 20:28:24','2026-11-19 01:26:22','2026-11-18 17:26:22','2026-11-18 20:28:24'),
(70,'App\\Models\\User',1,'jotabarber','94f46748df414efe22fdd0d5898f20c6a867bc7cadc0e6c2d951d1464e41dd83','[\"*\"]','2026-11-18 21:41:29','2026-11-19 04:32:06','2026-11-18 20:32:06','2026-11-18 21:41:29'),
(71,'App\\Models\\User',1,'jotabarber','e49ca7217a9767240d6bd22588f14b27285b8789717c16564b6dcd7d44a424ea','[\"*\"]','2026-11-18 23:16:05','2026-11-19 06:46:39','2026-11-18 22:46:39','2026-11-18 23:16:05'),
(72,'App\\Models\\User',1,'jotabarber','f5d3831bdd1056d5d7ddf2edfb1dca01d8fef10e4011ae756bc2682c0185bad2','[\"*\"]','2026-11-18 23:23:20','2026-11-19 07:16:56','2026-11-18 23:16:56','2026-11-18 23:23:20'),
(73,'App\\Models\\User',1,'jotabarber','fc0e769364052ec6f525ba7d8ee7479f42813a5067a52dbdeb881268ccc7b3cb','[\"*\"]','2026-11-19 00:04:07','2026-11-19 07:23:49','2026-11-18 23:23:49','2026-11-19 00:04:07'),
(74,'App\\Models\\User',1,'jotabarber','de856f62914a989dea3f7ee562887eb18d01d6b27b6d45159f2327cdb750dc79','[\"*\"]','2026-11-19 20:40:54','2026-11-19 21:23:53','2026-11-19 13:23:53','2026-11-19 20:40:54'),
(75,'App\\Models\\User',1,'jotabarber','5465640e2d5fcf01e90ff25c977596d0d43376b85411f760e27bd9b6c0b5092f','[\"*\"]','2026-11-19 23:22:22','2026-11-20 05:55:51','2026-11-19 21:55:51','2026-11-19 23:22:22'),
(76,'App\\Models\\User',1,'jotabarber','cc0ae442606feb6f1b9b21cd840b740f4c7be7e66a99f948fe5bd4a242ea4650','[\"*\"]','2026-11-20 17:26:27','2026-11-20 21:20:16','2026-11-20 13:20:16','2026-11-20 17:26:27'),
(77,'App\\Models\\User',1,'jotabarber','f2bbc247e80fe36ac4caa0544023688c8f1e7d31bf37f1e40e2c1bdb5e92f8af','[\"*\"]','2026-11-20 23:08:23','2026-11-21 07:02:50','2026-11-20 23:02:50','2026-11-20 23:08:23');
/*!40000 ALTER TABLE `personal_access_tokens` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `product_categories`
--

DROP TABLE IF EXISTS `product_categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `product_categories` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `product_categories`
--

LOCK TABLES `product_categories` WRITE;
/*!40000 ALTER TABLE `product_categories` DISABLE KEYS */;
INSERT INTO `product_categories` VALUES
(1,'Cuidado Capilar',1,'2026-11-03 16:45:12','2026-11-03 16:45:12'),
(2,'Afeitado',1,'2026-11-03 16:45:12','2026-11-03 16:45:12'),
(3,'Coloración',1,'2026-11-03 16:45:12','2026-11-03 16:45:12'),
(4,'Herramientas',1,'2026-11-03 16:45:12','2026-11-03 16:45:12'),
(5,'Accesorios',1,'2026-11-03 16:45:12','2026-11-03 16:45:12'),
(6,'Estilizado',1,'2026-11-03 16:45:12','2026-11-03 16:45:12'),
(7,'Tratamientos',1,'2026-11-03 16:45:12','2026-11-03 16:45:12');
/*!40000 ALTER TABLE `product_categories` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `products`
--

DROP TABLE IF EXISTS `products`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `products` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `category_id` bigint(20) unsigned NOT NULL,
  `sku` varchar(60) NOT NULL,
  `barcode` varchar(80) DEFAULT NULL,
  `name` varchar(150) NOT NULL,
  `description` text DEFAULT NULL,
  `unit` varchar(20) NOT NULL DEFAULT 'UND',
  `usage_type` enum('SALE','INTERNAL','BOTH') NOT NULL DEFAULT 'SALE',
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `sku` (`sku`),
  UNIQUE KEY `barcode` (`barcode`),
  KEY `category_id` (`category_id`),
  CONSTRAINT `products_ibfk_1` FOREIGN KEY (`category_id`) REFERENCES `product_categories` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `products`
--

LOCK TABLES `products` WRITE;
/*!40000 ALTER TABLE `products` DISABLE KEYS */;
INSERT INTO `products` VALUES
(1,1,'PROD-0.37780400-1103',NULL,'crema de pienar pantene',NULL,'UND','SALE',1,'2026-11-03 16:57:22','2026-11-03 17:23:00'),
(6,1,'PROD-0.95957400-5373',NULL,'GEL MOCO DE GORILA',NULL,'UND','SALE',0,'2026-11-03 17:35:29','2026-11-19 17:37:16'),
(7,7,'PROD-0.73968300-8817',NULL,'mascarillas','mascarillas pilling','UND','SALE',1,'2026-11-03 19:27:11','2026-11-12 08:07:09'),
(8,7,'PROD-0.01979700-6592',NULL,'cera',NULL,'UND','SALE',1,'2026-11-03 20:10:59','2026-11-03 20:21:27'),
(9,4,'PROD-0.41046500-9867',NULL,'peine','peine para barbero','UND','SALE',1,'2026-11-03 20:14:01','2026-11-03 20:26:06'),
(10,5,'PROD-0.59995800-5341',NULL,'cuchillas',NULL,'UND','SALE',1,'2026-11-03 20:21:02','2026-11-03 20:21:02');
/*!40000 ALTER TABLE `products` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `role_permissions`
--

DROP TABLE IF EXISTS `role_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `role_permissions` (
  `role_id` bigint(20) unsigned NOT NULL,
  `permission_id` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`role_id`,`permission_id`),
  KEY `permission_id` (`permission_id`),
  CONSTRAINT `role_permissions_ibfk_1` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`),
  CONSTRAINT `role_permissions_ibfk_2` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `role_permissions`
--

LOCK TABLES `role_permissions` WRITE;
/*!40000 ALTER TABLE `role_permissions` DISABLE KEYS */;
INSERT INTO `role_permissions` VALUES
(1,1),
(2,1),
(3,1),
(1,2),
(1,3),
(1,4),
(1,5),
(1,6),
(1,7),
(1,8),
(2,8),
(3,8),
(1,9),
(2,9),
(1,10),
(2,10),
(3,10),
(5,10),
(1,11),
(2,11),
(3,11),
(5,11),
(1,12),
(2,12),
(3,12),
(1,13),
(2,13),
(1,14),
(2,14),
(3,14),
(1,15),
(2,15),
(1,16),
(3,16),
(1,17),
(3,17),
(1,18),
(4,18),
(1,19),
(2,19),
(3,19),
(1,20),
(2,20),
(3,20),
(1,21),
(2,21),
(1,22),
(2,22),
(3,22),
(1,23),
(2,23),
(3,23),
(1,24),
(2,24),
(3,24),
(1,25),
(2,25),
(3,25),
(1,26),
(2,26),
(1,27),
(2,27),
(1,28),
(2,28),
(1,29),
(2,29),
(1,30),
(4,30),
(1,31),
(2,31),
(1,32),
(1,33),
(1,34),
(1,35);
/*!40000 ALTER TABLE `role_permissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `roles`
--

DROP TABLE IF EXISTS `roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `roles` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(60) NOT NULL,
  `name` varchar(120) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `code` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `roles`
--

LOCK TABLES `roles` WRITE;
/*!40000 ALTER TABLE `roles` DISABLE KEYS */;
INSERT INTO `roles` VALUES
(1,'admin','Administrador general',NULL,NULL,NULL),
(2,'manager','Administrador de sucursal','prueba de roles',NULL,'2026-10-21 03:34:40'),
(3,'receptionist','Recepcionista',NULL,NULL,NULL),
(4,'barber','Barbero',NULL,NULL,NULL),
(5,'ayudante','Ayudante','Ayudante debarberia','2026-11-03 15:02:42','2026-11-03 15:02:42');
/*!40000 ALTER TABLE `roles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sale_products`
--

DROP TABLE IF EXISTS `sale_products`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `sale_products` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `sale_id` bigint(20) unsigned NOT NULL,
  `branch_id` bigint(20) unsigned NOT NULL,
  `product_id` bigint(20) unsigned NOT NULL,
  `product_name` varchar(150) NOT NULL,
  `quantity` decimal(12,3) NOT NULL,
  `unit_price` decimal(12,2) NOT NULL,
  `unit_cost` decimal(12,4) NOT NULL,
  `discount_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `net_amount` decimal(12,2) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `id` (`id`,`branch_id`,`product_id`),
  KEY `sale_id` (`sale_id`,`branch_id`),
  KEY `branch_id` (`branch_id`,`product_id`),
  CONSTRAINT `sale_products_ibfk_1` FOREIGN KEY (`sale_id`, `branch_id`) REFERENCES `sales` (`id`, `branch_id`),
  CONSTRAINT `sale_products_ibfk_2` FOREIGN KEY (`branch_id`, `product_id`) REFERENCES `branch_products` (`branch_id`, `product_id`),
  CONSTRAINT `CONSTRAINT_1` CHECK (`quantity` > 0 and `unit_price` >= 0 and `unit_cost` >= 0 and `discount_amount` >= 0 and `net_amount` >= 0 and `net_amount` = round(`quantity` * `unit_price`,2) - `discount_amount`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sale_products`
--

LOCK TABLES `sale_products` WRITE;
/*!40000 ALTER TABLE `sale_products` DISABLE KEYS */;
INSERT INTO `sale_products` VALUES
(1,10,1,8,'cera',1.000,5.00,0.0000,0.00,5.00,'2026-11-18 23:31:07','2026-11-18 23:31:07');
/*!40000 ALTER TABLE `sale_products` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sale_services`
--

DROP TABLE IF EXISTS `sale_services`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `sale_services` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `sale_id` bigint(20) unsigned NOT NULL,
  `branch_id` bigint(20) unsigned NOT NULL,
  `service_id` bigint(20) unsigned NOT NULL,
  `barber_id` bigint(20) unsigned NOT NULL,
  `service_name` varchar(150) NOT NULL,
  `quantity` smallint(5) unsigned NOT NULL DEFAULT 1,
  `unit_price` decimal(12,2) NOT NULL,
  `discount_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `net_amount` decimal(12,2) NOT NULL,
  `barber_percentage` decimal(5,2) NOT NULL,
  `owner_percentage` decimal(5,2) NOT NULL,
  `barber_amount` decimal(12,2) NOT NULL,
  `owner_amount` decimal(12,2) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `id` (`id`,`branch_id`,`barber_id`),
  KEY `sale_id` (`sale_id`,`branch_id`),
  KEY `branch_id` (`branch_id`,`service_id`),
  KEY `barber_id` (`barber_id`,`branch_id`),
  KEY `branch_id_2` (`branch_id`,`barber_id`),
  KEY `sale_services_service_id_foreign` (`service_id`),
  CONSTRAINT `sale_services_ibfk_1` FOREIGN KEY (`sale_id`, `branch_id`) REFERENCES `sales` (`id`, `branch_id`),
  CONSTRAINT `sale_services_ibfk_3` FOREIGN KEY (`barber_id`, `branch_id`) REFERENCES `employee_branches` (`employee_id`, `branch_id`),
  CONSTRAINT `sale_services_service_id_foreign` FOREIGN KEY (`service_id`) REFERENCES `services` (`id`),
  CONSTRAINT `CONSTRAINT_1` CHECK (`quantity` > 0 and `unit_price` >= 0 and `discount_amount` >= 0 and `net_amount` >= 0 and `net_amount` = `quantity` * `unit_price` - `discount_amount`),
  CONSTRAINT `CONSTRAINT_2` CHECK (`barber_percentage` between 0 and 100 and `owner_percentage` between 0 and 100 and `barber_percentage` + `owner_percentage` = 100),
  CONSTRAINT `CONSTRAINT_3` CHECK (`barber_amount` >= 0 and `owner_amount` >= 0 and `barber_amount` = round(`net_amount` * `barber_percentage` / 100,2) and `owner_amount` + `barber_amount` = `net_amount`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sale_services`
--

LOCK TABLES `sale_services` WRITE;
/*!40000 ALTER TABLE `sale_services` DISABLE KEYS */;
INSERT INTO `sale_services` VALUES
(1,1,1,2,1,'CORTE DEGRADADO',1,25.00,0.00,25.00,50.00,50.00,12.50,12.50,'2026-11-16 22:00:19','2026-11-16 22:00:19'),
(2,2,1,1,4,'CORTE CLASICO',1,20.00,0.00,20.00,50.00,50.00,10.00,10.00,'2026-11-16 22:11:26','2026-11-16 22:11:26'),
(3,3,1,2,4,'CORTE DEGRADADO',1,25.00,0.00,25.00,50.00,50.00,12.50,12.50,'2026-11-16 22:12:04','2026-11-16 22:12:04'),
(4,4,1,1,1,'CORTE CLASICO',1,20.00,0.00,20.00,50.00,50.00,10.00,10.00,'2026-11-17 13:42:07','2026-11-17 13:42:07'),
(5,5,1,1,4,'CORTE CLASICO',1,20.00,0.00,20.00,50.00,50.00,10.00,10.00,'2026-11-17 17:09:40','2026-11-17 17:09:40'),
(8,8,1,3,4,'ONDULACIÓN',1,30.00,0.00,30.00,40.00,60.00,12.00,18.00,'2026-11-17 22:34:07','2026-11-17 22:34:07'),
(9,8,1,2,4,'CORTE DEGRADADO',1,25.00,0.00,25.00,50.00,50.00,12.50,12.50,'2026-11-17 22:34:07','2026-11-17 22:34:07'),
(10,9,1,3,7,'ONDULACIÓN',1,30.00,0.00,30.00,40.00,60.00,12.00,18.00,'2026-11-18 21:03:00','2026-11-18 21:03:00'),
(11,10,1,2,7,'CORTE DEGRADADO',1,25.00,0.00,25.00,50.00,50.00,12.50,12.50,'2026-11-18 23:31:07','2026-11-18 23:31:07'),
(12,10,1,3,7,'ONDULACIÓN',1,30.00,0.00,30.00,40.00,60.00,12.00,18.00,'2026-11-18 23:31:07','2026-11-18 23:31:07');
/*!40000 ALTER TABLE `sale_services` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sales`
--

DROP TABLE IF EXISTS `sales`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `sales` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `branch_id` bigint(20) unsigned NOT NULL,
  `customer_id` bigint(20) unsigned DEFAULT NULL,
  `appointment_id` bigint(20) unsigned DEFAULT NULL,
  `number` varchar(30) NOT NULL,
  `operation_key` char(36) NOT NULL,
  `request_hash` char(64) DEFAULT NULL,
  `sold_at` datetime NOT NULL,
  `status` enum('DRAFT','CONFIRMED','CANCELLED') NOT NULL DEFAULT 'DRAFT',
  `subtotal_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `discount_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `total_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `notes` text DEFAULT NULL,
  `created_by` bigint(20) unsigned NOT NULL,
  `cancelled_by` bigint(20) unsigned DEFAULT NULL,
  `cancelled_at` datetime DEFAULT NULL,
  `cancellation_reason` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `operation_key` (`operation_key`),
  UNIQUE KEY `id` (`id`,`branch_id`),
  UNIQUE KEY `branch_id` (`branch_id`,`number`),
  UNIQUE KEY `appointment_id` (`appointment_id`),
  KEY `customer_id` (`customer_id`),
  KEY `appointment_id_2` (`appointment_id`,`branch_id`),
  KEY `created_by` (`created_by`),
  KEY `cancelled_by` (`cancelled_by`),
  KEY `branch_id_2` (`branch_id`,`sold_at`),
  CONSTRAINT `sales_ibfk_1` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `sales_ibfk_2` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`),
  CONSTRAINT `sales_ibfk_3` FOREIGN KEY (`appointment_id`, `branch_id`) REFERENCES `appointments` (`id`, `branch_id`),
  CONSTRAINT `sales_ibfk_4` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`),
  CONSTRAINT `sales_ibfk_5` FOREIGN KEY (`cancelled_by`) REFERENCES `users` (`id`),
  CONSTRAINT `CONSTRAINT_1` CHECK (`subtotal_amount` >= 0 and `discount_amount` >= 0 and `discount_amount` <= `subtotal_amount` and `total_amount` = `subtotal_amount` - `discount_amount`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sales`
--

LOCK TABLES `sales` WRITE;
/*!40000 ALTER TABLE `sales` DISABLE KEYS */;
INSERT INTO `sales` VALUES
(1,1,3,NULL,'V-6NXRPFQLQD4CGRCU','b43a596d-284b-4e9d-8d87-c169cc5b0045','fc4292db46b2f3730a43447bf33130338eb306eca8b479d87f6cd2ae6379e671','2026-11-16 22:00:19','CONFIRMED',25.00,0.00,25.00,NULL,1,NULL,NULL,NULL,'2026-11-16 22:00:19','2026-11-16 22:00:19'),
(2,1,NULL,NULL,'V-LJUPGKF5DJE5SESV','4ebb0149-42d1-485a-89b7-5b9ccd08c14a','e94d0f7ca966774f3891612081cef954262c988d0c915e9890eeb4be3095f718','2026-11-16 22:11:26','CONFIRMED',20.00,0.00,20.00,NULL,1,NULL,NULL,NULL,'2026-11-16 22:11:26','2026-11-16 22:11:26'),
(3,1,1,NULL,'V-VAX5FDWXXDGENMFH','5151886b-0133-4055-93e5-6529450b9c96','6c45a87ec40d65080134e2746af3e8fdb4523067db8d3b7b041c59a9e529bfe1','2026-11-16 22:12:04','CONFIRMED',25.00,0.00,25.00,NULL,1,NULL,NULL,NULL,'2026-11-16 22:12:04','2026-11-16 22:12:04'),
(4,1,1,NULL,'V-UDAQHYN4T96PSAQ0','13be9d59-32e1-40e1-9043-40f77cc7b4b7','3c9fc7d541dc1eddd1a7b3c5e7ad3dfde97e823b47e6d589eebcc59ff7d3954e','2026-11-17 13:42:07','CONFIRMED',20.00,0.00,20.00,NULL,1,NULL,NULL,NULL,'2026-11-17 13:42:07','2026-11-17 13:42:07'),
(5,1,3,NULL,'V-ERBPLOSCPZA4L2CS','b1516cfd-8b81-4225-903a-c3da1cff37c5','acecb6be0f7bd65abe9b0e2881f7bd67f5a4a6c7d35eb3526799487cc739315b','2026-11-17 17:09:40','CONFIRMED',20.00,0.00,20.00,NULL,1,NULL,NULL,NULL,'2026-11-17 17:09:40','2026-11-17 17:09:40'),
(8,1,3,NULL,'V-L3NSAKX2MDBECEPA','801e8b21-9c52-4f54-9db2-413f27e7b03c','4d5d8f504ed605adca0cd95d125f87bf408be9fe5f20c0d2507c2e5266f794b3','2026-11-17 22:34:07','CONFIRMED',55.00,0.00,55.00,NULL,1,NULL,NULL,NULL,'2026-11-17 22:34:07','2026-11-17 22:34:07'),
(9,1,3,NULL,'V-7VTXXJQORHAYE4XQ','7f60bdd3-aaf9-4863-a34d-dc05e1d445ca','48d5560f4e96b49f496fd80e9a2a7c635bbbb37235d3bfe39159bb12d2f11346','2026-11-18 21:03:00','CONFIRMED',30.00,0.00,30.00,NULL,1,NULL,NULL,NULL,'2026-11-18 21:03:00','2026-11-18 21:03:00'),
(10,1,3,NULL,'V-JEHQZXTVTSHZBBKR','e4846261-ba87-43df-bc65-cefd9c81acf2','6e7d2b099b5bddfa2872fb7818a18cb9910d67a4e75d12360dfbac44891a36d8','2026-11-18 23:31:07','CONFIRMED',60.00,0.00,60.00,NULL,1,NULL,NULL,NULL,'2026-11-18 23:31:07','2026-11-18 23:31:07');
/*!40000 ALTER TABLE `sales` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `service_categories`
--

DROP TABLE IF EXISTS `service_categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `service_categories` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `service_categories`
--

LOCK TABLES `service_categories` WRITE;
/*!40000 ALTER TABLE `service_categories` DISABLE KEYS */;
/*!40000 ALTER TABLE `service_categories` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `services`
--

DROP TABLE IF EXISTS `services`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `services` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `category_id` bigint(20) unsigned DEFAULT NULL,
  `code` varchar(30) DEFAULT NULL,
  `name` varchar(150) NOT NULL,
  `description` text DEFAULT NULL,
  `price` decimal(12,2) DEFAULT 0.00,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `commission_percentage` decimal(5,2) DEFAULT 0.00,
  `duration_minutes` smallint(5) unsigned NOT NULL DEFAULT 30,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `code` (`code`),
  KEY `category_id` (`category_id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `services`
--

LOCK TABLES `services` WRITE;
/*!40000 ALTER TABLE `services` DISABLE KEYS */;
INSERT INTO `services` VALUES
(1,NULL,NULL,'CORTE CLASICO',NULL,20.00,1,50.00,30,'2026-11-03 21:10:00','2026-11-12 08:05:51'),
(2,NULL,NULL,'CORTE DEGRADADO',NULL,25.00,1,50.00,30,'2026-11-03 21:53:29','2026-11-03 21:53:29'),
(3,NULL,NULL,'ONDULACIÓN',NULL,30.00,1,40.00,30,'2026-11-17 22:18:54','2026-11-17 22:19:17');
/*!40000 ALTER TABLE `services` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `token_branches`
--

DROP TABLE IF EXISTS `token_branches`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `token_branches` (
  `token_id` bigint(20) unsigned NOT NULL,
  `branch_id` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`token_id`),
  KEY `token_branches_branch_id_foreign` (`branch_id`),
  CONSTRAINT `token_branches_branch_id_foreign` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `token_branches_token_id_foreign` FOREIGN KEY (`token_id`) REFERENCES `personal_access_tokens` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `token_branches`
--

LOCK TABLES `token_branches` WRITE;
/*!40000 ALTER TABLE `token_branches` DISABLE KEYS */;
INSERT INTO `token_branches` VALUES
(1,1),
(2,1),
(3,1),
(4,1),
(5,1),
(6,1),
(7,1),
(8,1),
(9,1),
(10,1),
(11,1),
(12,1),
(13,1),
(14,1),
(15,1),
(16,1),
(17,1),
(18,1),
(19,1),
(20,1),
(21,1),
(22,1),
(23,1),
(24,1),
(25,1),
(26,1),
(27,1),
(28,1),
(29,1),
(30,1),
(31,1),
(32,1),
(33,1),
(34,1),
(35,1),
(36,1),
(37,1),
(38,1),
(39,1),
(40,1),
(41,1),
(42,1),
(43,1),
(44,1),
(45,1),
(46,1),
(47,1),
(48,1),
(49,1),
(50,1),
(51,1),
(52,1),
(53,1),
(54,1),
(55,1),
(56,1),
(57,1),
(58,1),
(59,1),
(60,1),
(61,1),
(62,1),
(63,1),
(64,1),
(65,1),
(66,1),
(67,1),
(68,1),
(69,1),
(70,1),
(71,1),
(72,1),
(73,1),
(74,1),
(75,1),
(76,1),
(77,2);
/*!40000 ALTER TABLE `token_branches` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `user_branches`
--

DROP TABLE IF EXISTS `user_branches`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_branches` (
  `user_id` bigint(20) unsigned NOT NULL,
  `branch_id` bigint(20) unsigned NOT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`user_id`,`branch_id`),
  KEY `branch_id` (`branch_id`),
  CONSTRAINT `user_branches_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`),
  CONSTRAINT `user_branches_ibfk_2` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user_branches`
--

LOCK TABLES `user_branches` WRITE;
/*!40000 ALTER TABLE `user_branches` DISABLE KEYS */;
INSERT INTO `user_branches` VALUES
(1,1,1,'2026-11-18 20:31:37','2026-11-18 20:36:24'),
(1,2,1,'2026-10-21 01:53:16','2026-11-18 20:36:24'),
(1,3,1,'2026-10-21 01:53:16','2026-11-18 20:36:24'),
(1,4,1,'2026-10-21 01:53:16','2026-11-18 20:36:24'),
(2,1,1,'2026-10-17 14:14:03','2026-11-18 20:35:19'),
(2,2,1,NULL,'2026-11-18 20:35:07'),
(3,4,1,NULL,'2026-11-20 23:03:28'),
(4,1,1,'2026-10-17 15:01:18','2026-10-17 15:01:18'),
(5,1,0,NULL,'2026-11-18 20:36:07'),
(5,2,0,NULL,'2026-11-18 20:36:07'),
(9,2,1,NULL,'2026-11-18 23:20:17'),
(10,1,1,'2026-11-19 22:04:39','2026-11-20 23:03:50');
/*!40000 ALTER TABLE `user_branches` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(150) NOT NULL,
  `username` varchar(60) NOT NULL,
  `email` varchar(150) DEFAULT NULL,
  `email_verified_at` datetime DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `remember_token` varchar(100) DEFAULT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES
(1,'ADMINISTRADOR','admin',NULL,NULL,'$2y$12$.zoLN17C/iwQuHQe3mzK7.bCkLxa/Vch1G2aPrJly3OBch48BR/2a',NULL,1,'2026-10-13 13:19:58','2026-11-18 20:36:24'),
(2,'JEAN ZAPATA','JBARBER',NULL,NULL,'$2y$12$tsZxtDqIuYNC9RkwX4r6wuDG4r7JMNoGFuvpVLHSBNPcHdbXncTda',NULL,1,'2026-10-17 14:14:03','2026-10-17 14:14:03'),
(3,'CARLOS TORRES','CTORRES',NULL,NULL,'$2y$12$8NzYRBTE0/EDLr66/SlsPuX1NhVsS9jp6kHsSjnWwP0Gmu/poG./2',NULL,1,'2026-10-17 15:00:00','2026-10-17 15:00:00'),
(4,'DAVID TORRES','DTORRES',NULL,NULL,'$2y$12$2K9LeNkXm78Mq8hZHN0c9uahJqcQ/71Nh7EUlmy3iwBiyo8KTyQE.',NULL,1,'2026-10-17 15:01:18','2026-10-17 15:01:18'),
(5,'ALDO MOLOCHO','atorres',NULL,NULL,'$2y$12$cZW43ZS3yy2kTvfMk.uvd.KmBGn0Hg54Vci4zafcW3vgl1eI1/iNS',NULL,0,'2026-10-17 15:04:26','2026-11-18 20:36:07'),
(9,'JHON NUÑEZ','JNUÑEZ',NULL,NULL,'$2y$12$EiXQRZaNC.qHWS8dQkjDN.0Nn2Jy15xTdGws5NucsH4iPc94bkfym',NULL,1,'2026-11-18 23:19:23','2026-11-18 23:19:23'),
(10,'ERIK','Guillen',NULL,NULL,'$2y$12$nr7z4MK01OPioTWNh1zyT.j1IsegC.5TkYILpbUh1TnkYJ/A9pSmG',NULL,1,'2026-11-19 22:04:39','2026-11-20 23:03:50');
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*M!100616 SET NOTE_VERBOSITY=@OLD_NOTE_VERBOSITY */;

-- Dump completed on 2026-11-20 18:11:05
