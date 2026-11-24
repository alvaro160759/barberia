/*M!999999\- enable the sandbox mode */ 
-- MariaDB dump 10.19-11.4.10-MariaDB, for Win64 (AMD64)
--
-- Host: 127.0.0.1    Database: barberia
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `appointment_services`
--

LOCK TABLES `appointment_services` WRITE;
/*!40000 ALTER TABLE `appointment_services` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `appointments`
--

LOCK TABLES `appointments` WRITE;
/*!40000 ALTER TABLE `appointments` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `audit_logs`
--

LOCK TABLES `audit_logs` WRITE;
/*!40000 ALTER TABLE `audit_logs` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `barber_schedules`
--

LOCK TABLES `barber_schedules` WRITE;
/*!40000 ALTER TABLE `barber_schedules` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `barber_time_off`
--

LOCK TABLES `barber_time_off` WRITE;
/*!40000 ALTER TABLE `barber_time_off` DISABLE KEYS */;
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
(1,2,1);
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
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `branches`
--

LOCK TABLES `branches` WRITE;
/*!40000 ALTER TABLE `branches` DISABLE KEYS */;
INSERT INTO `branches` VALUES
(1,'000','SEDE PRINCIPAL','CALLE ANDENES 535 - LA VICTORIA','074695038','America/Lima','PEN',1,NULL,'2026-11-18 23:23:13'),
(2,'001','SEDE UNIÓN','LA UNION 825 - LA VICTORIA','32654','America/Lima','PEN',1,'2026-10-21 01:53:16','2026-11-19 17:19:04');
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cash_sessions`
--

LOCK TABLES `cash_sessions` WRITE;
/*!40000 ALTER TABLE `cash_sessions` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `commission_settlement_items`
--

LOCK TABLES `commission_settlement_items` WRITE;
/*!40000 ALTER TABLE `commission_settlement_items` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `commission_settlements`
--

LOCK TABLES `commission_settlements` WRITE;
/*!40000 ALTER TABLE `commission_settlements` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `customers`
--

LOCK TABLES `customers` WRITE;
/*!40000 ALTER TABLE `customers` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `employees`
--

LOCK TABLES `employees` WRITE;
/*!40000 ALTER TABLE `employees` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `expenses`
--

LOCK TABLES `expenses` WRITE;
/*!40000 ALTER TABLE `expenses` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `inventory_movements`
--

LOCK TABLES `inventory_movements` WRITE;
/*!40000 ALTER TABLE `inventory_movements` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payments`
--

LOCK TABLES `payments` WRITE;
/*!40000 ALTER TABLE `payments` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `products`
--

LOCK TABLES `products` WRITE;
/*!40000 ALTER TABLE `products` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sale_products`
--

LOCK TABLES `sale_products` WRITE;
/*!40000 ALTER TABLE `sale_products` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sale_services`
--

LOCK TABLES `sale_services` WRITE;
/*!40000 ALTER TABLE `sale_services` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sales`
--

LOCK TABLES `sales` WRITE;
/*!40000 ALTER TABLE `sales` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `services`
--

LOCK TABLES `services` WRITE;
/*!40000 ALTER TABLE `services` DISABLE KEYS */;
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
(1,1,1,'2026-11-20 23:12:18','2026-11-20 23:12:18'),
(1,2,1,'2026-11-20 23:12:18','2026-11-20 23:12:18');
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
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES
(1,'ADMINISTRADOR','admin',NULL,NULL,'$2y$12$.zoLN17C/iwQuHQe3mzK7.bCkLxa/Vch1G2aPrJly3OBch48BR/2a',NULL,1,'2026-10-13 13:19:58','2026-11-18 20:36:24');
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

-- Dump completed on 2026-11-20 18:34:13
