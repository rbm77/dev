-- MySQL dump 10.13  Distrib 8.0.35, for Win64 (x86_64)
--
-- Host: localhost    Database: buslogix
-- ------------------------------------------------------
-- Server version	8.0.35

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

--
-- Table structure for table `company`
--

DROP TABLE IF EXISTS `company`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `company` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(50) NOT NULL,
  `phone_number` varchar(12) DEFAULT NULL,
  `email` varchar(50) DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '0',
  `auto_approval_enabled` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `company`
--

LOCK TABLES `company` WRITE;
/*!40000 ALTER TABLE `company` DISABLE KEYS */;
INSERT INTO `company` VALUES (1,'Tech Solutions S.A.','7787878','info@techsolutions.com',1,0);
/*!40000 ALTER TABLE `company` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `contact`
--

DROP TABLE IF EXISTS `contact`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `contact` (
  `company_id` int NOT NULL,
  `student_id` int NOT NULL,
  `id` int NOT NULL,
  `phone_number` varchar(12) DEFAULT NULL,
  `description` varchar(50) DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`company_id`,`student_id`,`id`),
  CONSTRAINT `fk_contact_student` FOREIGN KEY (`company_id`, `student_id`) REFERENCES `student` (`company_id`, `id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `contact`
--

LOCK TABLES `contact` WRITE;
/*!40000 ALTER TABLE `contact` DISABLE KEYS */;
INSERT INTO `contact` VALUES (1,1,1,'22110826','Madre Changed',1);
/*!40000 ALTER TABLE `contact` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `critical_process_user`
--

DROP TABLE IF EXISTS `critical_process_user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `critical_process_user` (
  `company_id` int NOT NULL,
  `user_id` int NOT NULL,
  PRIMARY KEY (`company_id`,`user_id`),
  CONSTRAINT `fk_critical_process_user` FOREIGN KEY (`company_id`, `user_id`) REFERENCES `user` (`company_id`, `id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `critical_process_user`
--

LOCK TABLES `critical_process_user` WRITE;
/*!40000 ALTER TABLE `critical_process_user` DISABLE KEYS */;
INSERT INTO `critical_process_user` VALUES (1,1);
/*!40000 ALTER TABLE `critical_process_user` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `custom_transport`
--

DROP TABLE IF EXISTS `custom_transport`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `custom_transport` (
  `company_id` int NOT NULL,
  `id` int NOT NULL,
  `vehicle_id` int NOT NULL,
  `driver_id` int NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `description` varchar(150) DEFAULT NULL,
  `completed_date` date DEFAULT NULL,
  PRIMARY KEY (`company_id`,`id`),
  KEY `fk_custom_transport_vehicle` (`company_id`,`vehicle_id`),
  KEY `fk_custom_transport_driver` (`company_id`,`driver_id`),
  CONSTRAINT `fk_custom_transport_driver` FOREIGN KEY (`company_id`, `driver_id`) REFERENCES `driver` (`company_id`, `id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_custom_transport_vehicle` FOREIGN KEY (`company_id`, `vehicle_id`) REFERENCES `vehicle` (`company_id`, `id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `custom_transport`
--

LOCK TABLES `custom_transport` WRITE;
/*!40000 ALTER TABLE `custom_transport` DISABLE KEYS */;
/*!40000 ALTER TABLE `custom_transport` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `driver`
--

DROP TABLE IF EXISTS `driver`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `driver` (
  `company_id` int NOT NULL,
  `id` int NOT NULL,
  `license_number` varchar(17) NOT NULL,
  `license_expiry_date` date NOT NULL,
  PRIMARY KEY (`company_id`,`id`),
  CONSTRAINT `fk_driver_employee` FOREIGN KEY (`company_id`, `id`) REFERENCES `employee` (`company_id`, `id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `driver`
--

LOCK TABLES `driver` WRITE;
/*!40000 ALTER TABLE `driver` DISABLE KEYS */;
INSERT INTO `driver` VALUES (1,1,'55678965','2027-08-04');
/*!40000 ALTER TABLE `driver` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `email_account`
--

DROP TABLE IF EXISTS `email_account`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `email_account` (
  `company_id` int NOT NULL,
  `id` int NOT NULL,
  `email_address` varchar(50) NOT NULL,
  `app_password` varchar(30) NOT NULL,
  `imap_host` varchar(50) NOT NULL DEFAULT 'imap.gmail.com',
  `imap_port` int NOT NULL DEFAULT '993',
  `is_active` tinyint(1) NOT NULL DEFAULT '0',
  `last_checked_at` datetime DEFAULT NULL,
  PRIMARY KEY (`company_id`,`id`),
  CONSTRAINT `fk_email_account_company` FOREIGN KEY (`company_id`) REFERENCES `company` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `email_account`
--

LOCK TABLES `email_account` WRITE;
/*!40000 ALTER TABLE `email_account` DISABLE KEYS */;
/*!40000 ALTER TABLE `email_account` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `email_sender`
--

DROP TABLE IF EXISTS `email_sender`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `email_sender` (
  `company_id` int NOT NULL,
  `id` int NOT NULL,
  `sender_address` varchar(50) NOT NULL,
  `description` varchar(50) DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`company_id`,`id`),
  CONSTRAINT `fk_email_sender_company` FOREIGN KEY (`company_id`) REFERENCES `company` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `email_sender`
--

LOCK TABLES `email_sender` WRITE;
/*!40000 ALTER TABLE `email_sender` DISABLE KEYS */;
/*!40000 ALTER TABLE `email_sender` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `employee`
--

DROP TABLE IF EXISTS `employee`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `employee` (
  `company_id` int NOT NULL,
  `id` int NOT NULL,
  `hire_date` date NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`company_id`,`id`),
  CONSTRAINT `fk_employee_personal_data` FOREIGN KEY (`company_id`, `id`) REFERENCES `personal_data` (`company_id`, `id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `employee`
--

LOCK TABLES `employee` WRITE;
/*!40000 ALTER TABLE `employee` DISABLE KEYS */;
INSERT INTO `employee` VALUES (1,1,'2025-09-04',1);
/*!40000 ALTER TABLE `employee` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `expense`
--

DROP TABLE IF EXISTS `expense`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `expense` (
  `company_id` int NOT NULL,
  `id` bigint NOT NULL,
  `date` date NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `description` varchar(130) DEFAULT NULL,
  PRIMARY KEY (`company_id`,`id`),
  CONSTRAINT `fk_expense_company` FOREIGN KEY (`company_id`) REFERENCES `company` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `expense`
--

LOCK TABLES `expense` WRITE;
/*!40000 ALTER TABLE `expense` DISABLE KEYS */;
INSERT INTO `expense` VALUES (1,1,'2025-09-27',7589.00,'Compra de repuestos para mantenimiento'),(1,2,'2025-09-27',5610.00,'INcidente de mis camnios para unidad de transporte'),(1,3,'2025-09-27',5610.00,'INcidecambiossss para unidad de transporte'),(1,4,'2026-08-08',45.50,'Carga de combustible ruta norte'),(1,5,'2026-08-08',45.50,'Carga de combustible ruta norte');
/*!40000 ALTER TABLE `expense` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `fuel_expense`
--

DROP TABLE IF EXISTS `fuel_expense`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fuel_expense` (
  `company_id` int NOT NULL,
  `id` bigint NOT NULL,
  `vehicle_id` int NOT NULL,
  `driver_id` int NOT NULL,
  `liters` int NOT NULL,
  PRIMARY KEY (`company_id`,`id`),
  KEY `fk_fuel_expense_vehicle` (`company_id`,`vehicle_id`),
  KEY `fk_fuel_expense_driver` (`company_id`,`driver_id`),
  CONSTRAINT `fk_fuel_expense_driver` FOREIGN KEY (`company_id`, `driver_id`) REFERENCES `driver` (`company_id`, `id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_fuel_expense_expense` FOREIGN KEY (`company_id`, `id`) REFERENCES `expense` (`company_id`, `id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_fuel_expense_vehicle` FOREIGN KEY (`company_id`, `vehicle_id`) REFERENCES `vehicle` (`company_id`, `id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `fuel_expense`
--

LOCK TABLES `fuel_expense` WRITE;
/*!40000 ALTER TABLE `fuel_expense` DISABLE KEYS */;
INSERT INTO `fuel_expense` VALUES (1,4,1,1,30),(1,5,1,1,30);
/*!40000 ALTER TABLE `fuel_expense` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `grade`
--

DROP TABLE IF EXISTS `grade`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `grade` (
  `company_id` int NOT NULL,
  `id` int NOT NULL,
  `description` varchar(30) NOT NULL,
  PRIMARY KEY (`company_id`,`id`),
  CONSTRAINT `fk_grade_company` FOREIGN KEY (`company_id`) REFERENCES `company` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `grade`
--

LOCK TABLES `grade` WRITE;
/*!40000 ALTER TABLE `grade` DISABLE KEYS */;
INSERT INTO `grade` VALUES (1,1,'Sexto');
/*!40000 ALTER TABLE `grade` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `incident`
--

DROP TABLE IF EXISTS `incident`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `incident` (
  `company_id` int NOT NULL,
  `id` int NOT NULL,
  `vehicle_id` int DEFAULT NULL,
  `driver_id` int DEFAULT NULL,
  `date` date NOT NULL,
  `description` varchar(150) DEFAULT NULL,
  `type` int NOT NULL,
  `corrective_actions` varchar(150) DEFAULT NULL,
  PRIMARY KEY (`company_id`,`id`),
  KEY `fk_incident_vehicle` (`company_id`,`vehicle_id`),
  KEY `fk_incident_driver` (`company_id`,`driver_id`),
  KEY `fk_incident_type` (`type`),
  CONSTRAINT `fk_incident_company` FOREIGN KEY (`company_id`) REFERENCES `company` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_incident_driver` FOREIGN KEY (`company_id`, `driver_id`) REFERENCES `driver` (`company_id`, `id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_incident_type` FOREIGN KEY (`type`) REFERENCES `incident_type` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_incident_vehicle` FOREIGN KEY (`company_id`, `vehicle_id`) REFERENCES `vehicle` (`company_id`, `id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `incident`
--

LOCK TABLES `incident` WRITE;
/*!40000 ALTER TABLE `incident` DISABLE KEYS */;
INSERT INTO `incident` VALUES (1,1,1,1,'2025-09-18','Accidente leve en la carretera principal, daños menores al vehículo.',1,'Reparar el parachoques y revisar sistema de frenos.');
/*!40000 ALTER TABLE `incident` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `incident_expense`
--

DROP TABLE IF EXISTS `incident_expense`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `incident_expense` (
  `company_id` int NOT NULL,
  `id` bigint NOT NULL,
  `incident_id` int NOT NULL,
  PRIMARY KEY (`company_id`,`id`),
  KEY `fk_incident_expense_incident` (`company_id`,`incident_id`),
  CONSTRAINT `fk_incident_expense_expense` FOREIGN KEY (`company_id`, `id`) REFERENCES `expense` (`company_id`, `id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_incident_expense_incident` FOREIGN KEY (`company_id`, `incident_id`) REFERENCES `incident` (`company_id`, `id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `incident_expense`
--

LOCK TABLES `incident_expense` WRITE;
/*!40000 ALTER TABLE `incident_expense` DISABLE KEYS */;
INSERT INTO `incident_expense` VALUES (1,3,1);
/*!40000 ALTER TABLE `incident_expense` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `incident_type`
--

DROP TABLE IF EXISTS `incident_type`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `incident_type` (
  `id` int NOT NULL,
  `description` varchar(30) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `incident_type`
--

LOCK TABLES `incident_type` WRITE;
/*!40000 ALTER TABLE `incident_type` DISABLE KEYS */;
INSERT INTO `incident_type` VALUES (1,'Accident'),(2,'Breakdown'),(3,'Delay'),(4,'Traffic Violation'),(5,'Security Event');
/*!40000 ALTER TABLE `incident_type` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `maintenance`
--

DROP TABLE IF EXISTS `maintenance`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `maintenance` (
  `company_id` int NOT NULL,
  `id` int NOT NULL,
  `vehicle_id` int NOT NULL,
  `description` varchar(100) DEFAULT NULL,
  `type` int NOT NULL,
  `completed_date` date DEFAULT NULL,
  PRIMARY KEY (`company_id`,`id`),
  KEY `fk_maintenance_vehicle` (`company_id`,`vehicle_id`),
  KEY `fk_maintenance_type` (`type`),
  CONSTRAINT `fk_maintenance_type` FOREIGN KEY (`type`) REFERENCES `maintenance_type` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_maintenance_vehicle` FOREIGN KEY (`company_id`, `vehicle_id`) REFERENCES `vehicle` (`company_id`, `id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `maintenance`
--

LOCK TABLES `maintenance` WRITE;
/*!40000 ALTER TABLE `maintenance` DISABLE KEYS */;
INSERT INTO `maintenance` VALUES (1,3,1,'Progrmado de llantas delanteras dos',1,'2035-09-20');
/*!40000 ALTER TABLE `maintenance` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `maintenance_expense`
--

DROP TABLE IF EXISTS `maintenance_expense`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `maintenance_expense` (
  `company_id` int NOT NULL,
  `id` bigint NOT NULL,
  `maintenance_id` int NOT NULL,
  PRIMARY KEY (`company_id`,`id`),
  KEY `fk_maintenance_expense_maintenance` (`company_id`,`maintenance_id`),
  CONSTRAINT `fk_maintenance_expense_expense` FOREIGN KEY (`company_id`, `id`) REFERENCES `expense` (`company_id`, `id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_maintenance_expense_maintenance` FOREIGN KEY (`company_id`, `maintenance_id`) REFERENCES `maintenance` (`company_id`, `id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `maintenance_expense`
--

LOCK TABLES `maintenance_expense` WRITE;
/*!40000 ALTER TABLE `maintenance_expense` DISABLE KEYS */;
/*!40000 ALTER TABLE `maintenance_expense` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `maintenance_type`
--

DROP TABLE IF EXISTS `maintenance_type`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `maintenance_type` (
  `id` int NOT NULL,
  `description` varchar(30) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `maintenance_type`
--

LOCK TABLES `maintenance_type` WRITE;
/*!40000 ALTER TABLE `maintenance_type` DISABLE KEYS */;
INSERT INTO `maintenance_type` VALUES (1,'Preventive'),(2,'Corrective'),(3,'Technical Inspection');
/*!40000 ALTER TABLE `maintenance_type` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `message_extraction_failure`
--

DROP TABLE IF EXISTS `message_extraction_failure`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `message_extraction_failure` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `company_id` int NOT NULL,
  `raw_text` text NOT NULL,
  `received_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_message_extraction_failure_company` (`company_id`),
  CONSTRAINT `fk_message_extraction_failure_company` FOREIGN KEY (`company_id`) REFERENCES `company` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `message_extraction_failure`
--

LOCK TABLES `message_extraction_failure` WRITE;
/*!40000 ALTER TABLE `message_extraction_failure` DISABLE KEYS */;
/*!40000 ALTER TABLE `message_extraction_failure` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `message_extraction_result`
--

DROP TABLE IF EXISTS `message_extraction_result`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `message_extraction_result` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` int NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `reference` varchar(50) NOT NULL,
  `date` date DEFAULT NULL,
  `extracted_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_message_extraction_result_reference` (`reference`),
  KEY `idx_message_extraction_result_company` (`company_id`),
  CONSTRAINT `fk_message_extraction_result_company` FOREIGN KEY (`company_id`) REFERENCES `company` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `message_extraction_result`
--

LOCK TABLES `message_extraction_result` WRITE;
/*!40000 ALTER TABLE `message_extraction_result` DISABLE KEYS */;
/*!40000 ALTER TABLE `message_extraction_result` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payment`
--

DROP TABLE IF EXISTS `payment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payment` (
  `company_id` int NOT NULL,
  `id` bigint NOT NULL,
  `date` date NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `student_id` int NOT NULL,
  PRIMARY KEY (`company_id`,`id`),
  KEY `fk_payment_student` (`company_id`,`student_id`),
  CONSTRAINT `fk_payment_student` FOREIGN KEY (`company_id`, `student_id`) REFERENCES `student` (`company_id`, `id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payment`
--

LOCK TABLES `payment` WRITE;
/*!40000 ALTER TABLE `payment` DISABLE KEYS */;
INSERT INTO `payment` VALUES (1,1,'2026-02-01',5000.00,1),(1,2,'2026-02-08',5000.00,1),(1,3,'2026-02-16',5000.00,1),(1,4,'2026-02-24',5000.00,1);
/*!40000 ALTER TABLE `payment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payment_period`
--

DROP TABLE IF EXISTS `payment_period`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payment_period` (
  `company_id` int NOT NULL,
  `id` int NOT NULL,
  `request_id` int NOT NULL,
  `payment_date` date NOT NULL,
  PRIMARY KEY (`company_id`,`id`),
  KEY `fk_payment_period_request` (`company_id`,`request_id`),
  CONSTRAINT `fk_payment_period_request` FOREIGN KEY (`company_id`, `request_id`) REFERENCES `payment_period_request` (`company_id`, `id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payment_period`
--

LOCK TABLES `payment_period` WRITE;
/*!40000 ALTER TABLE `payment_period` DISABLE KEYS */;
INSERT INTO `payment_period` VALUES (1,1,1,'2026-01-01'),(1,2,1,'2026-01-08'),(1,3,1,'2026-01-16'),(1,4,1,'2026-01-24'),(1,5,1,'2026-02-01'),(1,6,1,'2026-02-08'),(1,7,1,'2026-02-16'),(1,8,1,'2026-02-24'),(1,9,1,'2026-03-01'),(1,10,1,'2026-03-08'),(1,11,1,'2026-03-16'),(1,12,1,'2026-03-24'),(1,13,1,'2026-04-01'),(1,14,1,'2026-04-08'),(1,15,1,'2026-04-16'),(1,16,1,'2026-04-24');
/*!40000 ALTER TABLE `payment_period` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payment_period_request`
--

DROP TABLE IF EXISTS `payment_period_request`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payment_period_request` (
  `company_id` int NOT NULL,
  `id` int NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `start_date` date NOT NULL,
  `days_to_next_payment` int NOT NULL,
  PRIMARY KEY (`company_id`,`id`),
  CONSTRAINT `fk_payment_period_request_company` FOREIGN KEY (`company_id`) REFERENCES `company` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payment_period_request`
--

LOCK TABLES `payment_period_request` WRITE;
/*!40000 ALTER TABLE `payment_period_request` DISABLE KEYS */;
INSERT INTO `payment_period_request` VALUES (1,1,5000.00,'2026-01-01',8);
/*!40000 ALTER TABLE `payment_period_request` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payment_receipt_reference`
--

DROP TABLE IF EXISTS `payment_receipt_reference`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payment_receipt_reference` (
  `receipt_reference` varchar(50) NOT NULL,
  `company_id` int NOT NULL,
  `payment_id` bigint NOT NULL,
  PRIMARY KEY (`receipt_reference`),
  KEY `fk_payment_receipt_reference_payment` (`company_id`,`payment_id`),
  CONSTRAINT `fk_payment_receipt_reference_payment` FOREIGN KEY (`company_id`, `payment_id`) REFERENCES `payment` (`company_id`, `id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payment_receipt_reference`
--

LOCK TABLES `payment_receipt_reference` WRITE;
/*!40000 ALTER TABLE `payment_receipt_reference` DISABLE KEYS */;
/*!40000 ALTER TABLE `payment_receipt_reference` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payment_request`
--

DROP TABLE IF EXISTS `payment_request`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payment_request` (
  `company_id` int NOT NULL,
  `id` int NOT NULL,
  `date` date NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `student_id` int NOT NULL,
  `receipt_reference` varchar(50) DEFAULT NULL,
  `requested_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `is_validated` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`company_id`,`id`),
  UNIQUE KEY `uq_payment_request_receipt_reference` (`receipt_reference`),
  KEY `fk_payment_request_student` (`company_id`,`student_id`),
  KEY `idx_payment_request_is_validated` (`is_validated`),
  CONSTRAINT `fk_payment_request_student` FOREIGN KEY (`company_id`, `student_id`) REFERENCES `student` (`company_id`, `id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_payment_request_receipt_reference` CHECK (((`receipt_reference` is null) or (char_length(trim(`receipt_reference`)) > 0)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payment_request`
--

LOCK TABLES `payment_request` WRITE;
/*!40000 ALTER TABLE `payment_request` DISABLE KEYS */;
/*!40000 ALTER TABLE `payment_request` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `periodic_exemption`
--

DROP TABLE IF EXISTS `periodic_exemption`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `periodic_exemption` (
  `company_id` int NOT NULL,
  `id` int NOT NULL,
  `student_id` int NOT NULL,
  `description` varchar(50) NOT NULL,
  `start_date` date NOT NULL,
  `end_date` date NOT NULL,
  `percentage` decimal(10,2) NOT NULL,
  PRIMARY KEY (`company_id`,`id`),
  KEY `fk_periodic_exemption_student` (`company_id`,`student_id`),
  CONSTRAINT `fk_periodic_exemption_student` FOREIGN KEY (`company_id`, `student_id`) REFERENCES `student` (`company_id`, `id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `periodic_exemption`
--

LOCK TABLES `periodic_exemption` WRITE;
/*!40000 ALTER TABLE `periodic_exemption` DISABLE KEYS */;
INSERT INTO `periodic_exemption` VALUES (1,1,1,'Prueba','2026-02-01','2026-02-28',50.00);
/*!40000 ALTER TABLE `periodic_exemption` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `permission`
--

DROP TABLE IF EXISTS `permission`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `permission` (
  `company_id` int NOT NULL,
  `role_id` int NOT NULL,
  `resource_id` int NOT NULL,
  `is_editable` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`company_id`,`role_id`,`resource_id`),
  KEY `fk_permission_resource` (`resource_id`),
  CONSTRAINT `fk_permission_resource` FOREIGN KEY (`resource_id`) REFERENCES `resource` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_permission_role` FOREIGN KEY (`company_id`, `role_id`) REFERENCES `role` (`company_id`, `id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `permission`
--

LOCK TABLES `permission` WRITE;
/*!40000 ALTER TABLE `permission` DISABLE KEYS */;
INSERT INTO `permission` VALUES (1,1,1,1),(1,1,3,1),(1,1,4,0),(1,1,5,1),(1,1,6,1),(1,1,7,1),(1,1,8,1),(1,1,9,1),(1,1,10,1),(1,1,11,1),(1,1,12,1),(1,1,13,1),(1,1,14,1),(1,1,15,1),(1,1,16,1),(1,1,17,1),(1,1,18,1),(1,1,19,1),(1,1,20,1),(1,1,21,0);
/*!40000 ALTER TABLE `permission` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `personal_data`
--

DROP TABLE IF EXISTS `personal_data`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `personal_data` (
  `company_id` int NOT NULL,
  `id` int NOT NULL,
  `identity_document` varchar(12) NOT NULL,
  `name` varchar(50) NOT NULL,
  `last_name` varchar(50) NOT NULL,
  `address` varchar(130) DEFAULT NULL,
  `phone_number` varchar(12) DEFAULT NULL,
  `email` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`company_id`,`id`),
  CONSTRAINT `fk_personal_company` FOREIGN KEY (`company_id`) REFERENCES `company` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `personal_data`
--

LOCK TABLES `personal_data` WRITE;
/*!40000 ALTER TABLE `personal_data` DISABLE KEYS */;
INSERT INTO `personal_data` VALUES (1,1,'111111304','Juan','Ramírez','San José, Costa Rica','88887777','juan.ramirez@example.com'),(1,2,'121497998','Maria','Perez','Palmares','12345677','maria@gmail.com');
/*!40000 ALTER TABLE `personal_data` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `resource`
--

DROP TABLE IF EXISTS `resource`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `resource` (
  `id` int NOT NULL AUTO_INCREMENT,
  `description` varchar(30) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=26 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `resource`
--

LOCK TABLES `resource` WRITE;
/*!40000 ALTER TABLE `resource` DISABLE KEYS */;
INSERT INTO `resource` VALUES (1,'COMPANY'),(2,'ROLE'),(3,'USER'),(4,'OWN_USER'),(5,'EMPLOYEE'),(6,'SALARY'),(7,'VEHICLE'),(8,'ROUTE'),(9,'GRADE'),(10,'STUDENT'),(11,'CONTACT'),(12,'MAINTENANCE'),(13,'INCIDENT'),(14,'CUSTOM_TRANSPORT'),(15,'EXPENSE'),(16,'PAYMENT_PERIOD'),(17,'VACATION'),(18,'SPECIFIC_EXEMPTION'),(19,'PERIODIC_EXEMPTION'),(20,'PAYMENT'),(21,'DEBTOR'),(22,'PAYMENT_REQUEST'),(23,'PAYMENT_APPROVAL'),(24,'EMAIL_ACCOUNT'),(25,'EMAIL_SENDER');
/*!40000 ALTER TABLE `resource` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `role`
--

DROP TABLE IF EXISTS `role`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `role` (
  `company_id` int NOT NULL,
  `id` int NOT NULL,
  `description` varchar(30) NOT NULL,
  PRIMARY KEY (`company_id`,`id`),
  CONSTRAINT `fk_role_company` FOREIGN KEY (`company_id`) REFERENCES `company` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `role`
--

LOCK TABLES `role` WRITE;
/*!40000 ALTER TABLE `role` DISABLE KEYS */;
INSERT INTO `role` VALUES (1,1,'Administrador');
/*!40000 ALTER TABLE `role` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `route`
--

DROP TABLE IF EXISTS `route`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `route` (
  `company_id` int NOT NULL,
  `id` int NOT NULL,
  `name` varchar(30) NOT NULL,
  `description` varchar(70) DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`company_id`,`id`),
  CONSTRAINT `fk_route_company` FOREIGN KEY (`company_id`) REFERENCES `company` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `route`
--

LOCK TABLES `route` WRITE;
/*!40000 ALTER TABLE `route` DISABLE KEYS */;
INSERT INTO `route` VALUES (1,1,'San Juan','Naranjo',1);
/*!40000 ALTER TABLE `route` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `salary`
--

DROP TABLE IF EXISTS `salary`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `salary` (
  `company_id` int NOT NULL,
  `employee_id` int NOT NULL,
  `id` int NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `start_date` date NOT NULL DEFAULT (curdate()),
  PRIMARY KEY (`company_id`,`employee_id`,`id`),
  CONSTRAINT `fk_salary_employee` FOREIGN KEY (`company_id`, `employee_id`) REFERENCES `employee` (`company_id`, `id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `salary`
--

LOCK TABLES `salary` WRITE;
/*!40000 ALTER TABLE `salary` DISABLE KEYS */;
INSERT INTO `salary` VALUES (1,1,2,6790.00,'2025-09-04');
/*!40000 ALTER TABLE `salary` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `salary_expense`
--

DROP TABLE IF EXISTS `salary_expense`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `salary_expense` (
  `company_id` int NOT NULL,
  `id` bigint NOT NULL,
  `employee_id` int NOT NULL,
  PRIMARY KEY (`company_id`,`id`),
  KEY `fk_salary_expense_employee` (`company_id`,`employee_id`),
  CONSTRAINT `fk_salary_expense_employee` FOREIGN KEY (`company_id`, `employee_id`) REFERENCES `employee` (`company_id`, `id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_salary_expense_expense` FOREIGN KEY (`company_id`, `id`) REFERENCES `expense` (`company_id`, `id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `salary_expense`
--

LOCK TABLES `salary_expense` WRITE;
/*!40000 ALTER TABLE `salary_expense` DISABLE KEYS */;
/*!40000 ALTER TABLE `salary_expense` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `scheduled_custom_transport`
--

DROP TABLE IF EXISTS `scheduled_custom_transport`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `scheduled_custom_transport` (
  `company_id` int NOT NULL,
  `custom_transport_id` int NOT NULL,
  `scheduled_date` date NOT NULL,
  PRIMARY KEY (`company_id`,`custom_transport_id`),
  CONSTRAINT `fk_scheduled_custom_transport` FOREIGN KEY (`company_id`, `custom_transport_id`) REFERENCES `custom_transport` (`company_id`, `id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `scheduled_custom_transport`
--

LOCK TABLES `scheduled_custom_transport` WRITE;
/*!40000 ALTER TABLE `scheduled_custom_transport` DISABLE KEYS */;
/*!40000 ALTER TABLE `scheduled_custom_transport` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `scheduled_maintenance`
--

DROP TABLE IF EXISTS `scheduled_maintenance`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `scheduled_maintenance` (
  `company_id` int NOT NULL,
  `maintenance_id` int NOT NULL,
  `scheduled_date` date NOT NULL,
  PRIMARY KEY (`company_id`,`maintenance_id`),
  CONSTRAINT `fk_scheduled_maintenance` FOREIGN KEY (`company_id`, `maintenance_id`) REFERENCES `maintenance` (`company_id`, `id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `scheduled_maintenance`
--

LOCK TABLES `scheduled_maintenance` WRITE;
/*!40000 ALTER TABLE `scheduled_maintenance` DISABLE KEYS */;
/*!40000 ALTER TABLE `scheduled_maintenance` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `specific_exemption`
--

DROP TABLE IF EXISTS `specific_exemption`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `specific_exemption` (
  `company_id` int NOT NULL,
  `id` int NOT NULL,
  `student_id` int NOT NULL,
  `payment_period_id` int NOT NULL,
  `description` varchar(50) NOT NULL,
  `percentage` decimal(10,2) NOT NULL,
  PRIMARY KEY (`company_id`,`id`),
  KEY `fk_specific_exemption_student` (`company_id`,`student_id`),
  KEY `fk_specific_exemption_payment_period` (`company_id`,`payment_period_id`),
  CONSTRAINT `fk_specific_exemption_payment_period` FOREIGN KEY (`company_id`, `payment_period_id`) REFERENCES `payment_period` (`company_id`, `id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_specific_exemption_student` FOREIGN KEY (`company_id`, `student_id`) REFERENCES `student` (`company_id`, `id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `specific_exemption`
--

LOCK TABLES `specific_exemption` WRITE;
/*!40000 ALTER TABLE `specific_exemption` DISABLE KEYS */;
INSERT INTO `specific_exemption` VALUES (1,1,1,2,'test',100.00),(1,2,1,3,'test',50.00);
/*!40000 ALTER TABLE `specific_exemption` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `student`
--

DROP TABLE IF EXISTS `student`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student` (
  `company_id` int NOT NULL,
  `id` int NOT NULL,
  `name` varchar(50) NOT NULL,
  `last_name` varchar(50) NOT NULL,
  `address` varchar(130) DEFAULT NULL,
  `identity_document` varchar(12) DEFAULT NULL,
  `route_id` int NOT NULL,
  `grade_id` int NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '0',
  `entry_date` date NOT NULL DEFAULT (curdate()),
  PRIMARY KEY (`company_id`,`id`),
  KEY `fk_student_route` (`company_id`,`route_id`),
  KEY `fk_student_grade` (`company_id`,`grade_id`),
  CONSTRAINT `fk_student_grade` FOREIGN KEY (`company_id`, `grade_id`) REFERENCES `grade` (`company_id`, `id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_student_route` FOREIGN KEY (`company_id`, `route_id`) REFERENCES `route` (`company_id`, `id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student`
--

LOCK TABLES `student` WRITE;
/*!40000 ALTER TABLE `student` DISABLE KEYS */;
INSERT INTO `student` VALUES (1,1,'Pedro','Castro','Palmares Changed','124896135',1,1,1,'2026-01-01');
/*!40000 ALTER TABLE `student` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `user`
--

DROP TABLE IF EXISTS `user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user` (
  `company_id` int NOT NULL,
  `id` int NOT NULL,
  `username` varchar(50) NOT NULL,
  `password` varchar(10) NOT NULL,
  `role_id` int NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`company_id`,`id`),
  UNIQUE KEY `username` (`username`),
  KEY `fk_user_role` (`company_id`,`role_id`),
  CONSTRAINT `fk_user_personal_data` FOREIGN KEY (`company_id`, `id`) REFERENCES `personal_data` (`company_id`, `id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_user_role` FOREIGN KEY (`company_id`, `role_id`) REFERENCES `role` (`company_id`, `id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user`
--

LOCK TABLES `user` WRITE;
/*!40000 ALTER TABLE `user` DISABLE KEYS */;
INSERT INTO `user` VALUES (1,1,'juan.r','123',1,1),(1,2,'mar.p','123',1,1);
/*!40000 ALTER TABLE `user` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `vacation`
--

DROP TABLE IF EXISTS `vacation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `vacation` (
  `company_id` int NOT NULL,
  `id` int NOT NULL,
  `description` varchar(50) NOT NULL,
  `start_date` date NOT NULL,
  `end_date` date NOT NULL,
  PRIMARY KEY (`company_id`,`id`),
  CONSTRAINT `fk_vacation_company` FOREIGN KEY (`company_id`) REFERENCES `company` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `vacation`
--

LOCK TABLES `vacation` WRITE;
/*!40000 ALTER TABLE `vacation` DISABLE KEYS */;
INSERT INTO `vacation` VALUES (1,1,'Vacaciones de prueba','2026-03-01','2026-03-30');
/*!40000 ALTER TABLE `vacation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `vehicle`
--

DROP TABLE IF EXISTS `vehicle`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehicle` (
  `company_id` int NOT NULL,
  `id` int NOT NULL,
  `license_plate` varchar(10) NOT NULL,
  `make` varchar(15) NOT NULL,
  `model` varchar(15) NOT NULL,
  `manufacture_year` int NOT NULL,
  `capacity` int NOT NULL,
  `mileage` int NOT NULL,
  `acquisition_date` date NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`company_id`,`id`),
  CONSTRAINT `fk_vehicle_company` FOREIGN KEY (`company_id`) REFERENCES `company` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `vehicle`
--

LOCK TABLES `vehicle` WRITE;
/*!40000 ALTER TABLE `vehicle` DISABLE KEYS */;
INSERT INTO `vehicle` VALUES (1,1,'123','Test','Test',2015,12,12345,'2025-01-12',1);
/*!40000 ALTER TABLE `vehicle` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `whatsapp_account`
--

DROP TABLE IF EXISTS `whatsapp_account`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `whatsapp_account` (
  `company_id` int NOT NULL,
  `id` int NOT NULL,
  `phone_number_id` varchar(32) NOT NULL,
  `access_token` varchar(512) NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`company_id`,`id`),
  UNIQUE KEY `uq_whatsapp_account_phone_number_id` (`phone_number_id`),
  CONSTRAINT `fk_whatsapp_account_company` FOREIGN KEY (`company_id`) REFERENCES `company` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `whatsapp_account`
--

LOCK TABLES `whatsapp_account` WRITE;
/*!40000 ALTER TABLE `whatsapp_account` DISABLE KEYS */;
/*!40000 ALTER TABLE `whatsapp_account` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'buslogix'
--
/*!50003 DROP PROCEDURE IF EXISTS `approve_payment_request` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `approve_payment_request`(
    IN  p_company_id INT,
    IN  p_id INT,
    OUT p_new_payment_id BIGINT
)
BEGIN
    DECLARE v_date DATE;
    DECLARE v_amount DECIMAL(10,2);
    DECLARE v_student_id INT;
    DECLARE v_receipt_reference VARCHAR(50);
    DECLARE v_is_validated TINYINT DEFAULT NULL;
    DECLARE v_new_payment_id BIGINT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET p_new_payment_id = 0;

    START TRANSACTION;

    SELECT `date`, amount, student_id, receipt_reference, is_validated
      INTO v_date, v_amount, v_student_id, v_receipt_reference, v_is_validated
      FROM `payment_request`
     WHERE company_id = p_company_id AND id = p_id
       FOR UPDATE;

    IF v_is_validated = 1 THEN
        SELECT IFNULL(MAX(id), 0) + 1 INTO v_new_payment_id
          FROM `payment`
         WHERE company_id = p_company_id
           FOR UPDATE;

        INSERT INTO `payment` (company_id, id, `date`, amount, student_id)
        VALUES (p_company_id, v_new_payment_id, v_date, v_amount, v_student_id);

        IF v_receipt_reference IS NOT NULL THEN
            INSERT INTO `payment_receipt_reference` (receipt_reference, company_id, payment_id)
            VALUES (v_receipt_reference, p_company_id, v_new_payment_id);
        END IF;

        DELETE FROM `payment_request`
         WHERE company_id = p_company_id AND id = p_id;

        SET p_new_payment_id = v_new_payment_id;
    END IF;

    COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `authenticate_user` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `authenticate_user`(
    IN p_username VARCHAR(50),
    IN p_password VARCHAR(10)
)
BEGIN
	DECLARE v_company_id INT;
    DECLARE v_user_id INT;

    SELECT u.company_id, u.id
      INTO v_company_id, v_user_id
    FROM `user` u
    WHERE u.username   = p_username
      AND u.`password` = p_password
      AND u.is_active  = TRUE
    LIMIT 1;

    IF v_user_id IS NULL THEN
        SELECT
			NULL       AS company_id,
            NULL       AS id,
            p_username AS username,
            ''         AS permissions,
            FALSE      AS is_authenticated;
    ELSE
        SELECT
			u.company_id,
            u.id,
            u.username,
            COALESCE(
                GROUP_CONCAT(
                    DISTINCT CONCAT(
                        r.description,
                        '.',
                        CASE WHEN p.is_editable THEN 'WRITE' ELSE 'READ' END
                    )
                    SEPARATOR ','
                ),
                ''
            ) AS permissions,
            TRUE AS is_authenticated
        FROM `user` u
        LEFT JOIN `permission` p 
               ON p.company_id = u.company_id
              AND p.role_id    = u.role_id
        LEFT JOIN `resource` r 
               ON r.id = p.resource_id
        WHERE u.company_id = v_company_id
          AND u.id         = v_user_id
        GROUP BY u.company_id, u.id, u.username;
    END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `auto_approve_payment_requests` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `auto_approve_payment_requests`()
BEGIN
    DECLARE v_got_lock        INT DEFAULT 0;
    DECLARE v_done            INT DEFAULT 0;
    DECLARE v_company_id      INT;
    DECLARE v_request_id      INT;
    DECLARE v_new_payment_id  BIGINT;
    DECLARE v_call_failed     INT DEFAULT 0;
    DECLARE v_processed_count INT DEFAULT 0;
    DECLARE v_approved_count  INT DEFAULT 0;
    DECLARE v_failed_count    INT DEFAULT 0;

    DECLARE cur_ready_requests CURSOR FOR
        SELECT pr.company_id, pr.id
          FROM `payment_request` pr
          JOIN `company` c
            ON c.id = pr.company_id
         WHERE pr.is_validated = 1
           AND c.auto_approval_enabled = 1
           AND c.is_active = 1
         ORDER BY pr.company_id ASC, pr.id ASC;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        IF v_got_lock = 1 THEN
            DO RELEASE_LOCK('auto_approve_payment_requests_lock');
        END IF;
        RESIGNAL;
    END;

    SET v_got_lock = GET_LOCK('auto_approve_payment_requests_lock', 10);

    IF v_got_lock = 1 THEN
        OPEN cur_ready_requests;

        read_loop: LOOP
            FETCH cur_ready_requests INTO v_company_id, v_request_id;
            IF v_done = 1 THEN
                LEAVE read_loop;
            END IF;

            SET v_processed_count = v_processed_count + 1;
            SET v_new_payment_id = 0;

            per_request: BEGIN
                DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET v_call_failed = 1;

                SET v_call_failed = 0;
                CALL approve_payment_request(v_company_id, v_request_id, v_new_payment_id);
            END;

            IF v_call_failed = 1 THEN
                SET v_failed_count = v_failed_count + 1;
            ELSEIF v_new_payment_id > 0 THEN
                SET v_approved_count = v_approved_count + 1;
            ELSE
                SET v_failed_count = v_failed_count + 1;
            END IF;
        END LOOP;

        CLOSE cur_ready_requests;

        DO RELEASE_LOCK('auto_approve_payment_requests_lock');
    END IF;

    SELECT v_processed_count AS processed_count,
           v_approved_count  AS approved_count,
           v_failed_count    AS failed_count;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `complete_custom_transport` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `complete_custom_transport`(
    IN p_company_id INT,
    IN p_id INT,
    IN p_completed_date DATE
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    DELETE FROM `scheduled_custom_transport`
     WHERE company_id = p_company_id
       AND custom_transport_id = p_id;

    UPDATE `custom_transport`
       SET completed_date = p_completed_date
     WHERE company_id = p_company_id
       AND id = p_id;

    COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `complete_maintenance` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `complete_maintenance`(
    IN p_company_id INT,
    IN p_id INT,
    IN p_completed_date DATE
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    DELETE FROM `scheduled_maintenance`
     WHERE company_id = p_company_id
       AND maintenance_id = p_id;

    UPDATE `maintenance`
       SET completed_date = p_completed_date
     WHERE company_id = p_company_id
       AND id = p_id;

    COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `delete_contact` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_contact`(
    IN p_company_id INT,
    IN p_student_id INT,
    IN p_id INT
)
BEGIN
    DELETE FROM contact
     WHERE company_id = p_company_id
       AND student_id = p_student_id
       AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `delete_custom_transport` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_custom_transport`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    DELETE FROM `scheduled_custom_transport`
     WHERE company_id = p_company_id
       AND custom_transport_id = p_id;

    DELETE FROM `custom_transport`
     WHERE company_id = p_company_id
       AND id = p_id;

    COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `delete_email_account` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_email_account`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    DELETE FROM email_account
     WHERE company_id = p_company_id
       AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `delete_email_sender` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_email_sender`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    DELETE FROM email_sender
     WHERE company_id = p_company_id
       AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `delete_employee` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_employee`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    DELETE FROM driver
	WHERE company_id = p_company_id
     AND id = p_id;

    DELETE FROM employee
     WHERE company_id = p_company_id
       AND id = p_id;

    IF NOT EXISTS (
        SELECT 1
          FROM `user`
         WHERE company_id = p_company_id
           AND id = p_id
    ) THEN
        DELETE FROM personal_data
         WHERE company_id = p_company_id
           AND id = p_id;
    END IF;

    COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `delete_expense` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_expense`(
    IN p_company_id INT,
    IN p_id BIGINT
)
BEGIN
    DELETE FROM `expense`
     WHERE company_id = p_company_id
       AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `delete_grade` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_grade`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    DELETE FROM grade
     WHERE company_id = p_company_id
       AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `delete_incident` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_incident`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    DELETE FROM `incident`
     WHERE company_id = p_company_id
       AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `delete_maintenance` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_maintenance`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    DELETE FROM `scheduled_maintenance`
     WHERE company_id = p_company_id
       AND maintenance_id = p_id;

	DELETE FROM `maintenance`
     WHERE company_id = p_company_id
       AND id = p_id;

    COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `delete_payment` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_payment`(
    IN p_company_id INT,
    IN p_id BIGINT
)
BEGIN
    DELETE FROM `payment`
     WHERE company_id = p_company_id
       AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `delete_payment_period_request` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_payment_period_request`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    DELETE FROM `payment_period_request`
     WHERE company_id = p_company_id
       AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `delete_periodic_exemption` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_periodic_exemption`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    DELETE FROM `periodic_exemption`
     WHERE company_id = p_company_id
       AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `delete_role` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_role`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    DELETE FROM role
    WHERE company_id = p_company_id AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `delete_route` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_route`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    DELETE FROM route
     WHERE company_id = p_company_id
       AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `delete_salary` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_salary`(
    IN p_company_id INT,
    IN p_employee_id INT,
    IN p_id INT
)
BEGIN
    DELETE FROM salary
     WHERE company_id = p_company_id
       AND employee_id = p_employee_id
       AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `delete_specific_exemption` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_specific_exemption`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    DELETE FROM `specific_exemption`
     WHERE company_id = p_company_id
       AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `delete_student` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_student`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    DELETE FROM student
     WHERE company_id = p_company_id
       AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `delete_user` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_user`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    DELETE FROM user
    WHERE company_id = p_company_id
      AND id = p_id;

    IF NOT EXISTS (
        SELECT 1
        FROM employee
        WHERE company_id = p_company_id
          AND id = p_id
    ) THEN
        DELETE FROM personal_data
        WHERE company_id = p_company_id
          AND id = p_id;
    END IF;

    COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `delete_vacation` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_vacation`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    DELETE FROM `vacation`
     WHERE company_id = p_company_id
       AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `delete_vehicle` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_vehicle`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    DELETE FROM `vehicle`
     WHERE company_id = p_company_id
       AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `delete_whatsapp_account` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_whatsapp_account`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    DELETE FROM whatsapp_account
     WHERE company_id = p_company_id
       AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_all_vacation` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_all_vacation`(
    IN p_company_id INT,
    IN p_page       INT,
    IN p_page_size  INT
)
BEGIN
    DECLARE v_offset INT DEFAULT 0;
    DECLARE v_limit  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_vacation;
        RESIGNAL;
    END;

    SET p_page      = GREATEST(COALESCE(p_page, 1), 1);
    SET p_page_size = GREATEST(COALESCE(p_page_size, 1), 1);
    SET v_offset    = (p_page - 1) * p_page_size;
    SET v_limit     = p_page_size;

    DROP TEMPORARY TABLE IF EXISTS tmp_vacation;

    CREATE TEMPORARY TABLE tmp_vacation AS
    SELECT
        v.id,
        v.start_date,
        v.end_date
      FROM `vacation` v
     WHERE v.company_id = p_company_id;

    SELECT
        id,
        start_date,
        end_date
      FROM tmp_vacation
  ORDER BY start_date ASC, end_date ASC, id ASC
     LIMIT v_offset, v_limit;

    SELECT
        COUNT(*) AS total_count
      FROM tmp_vacation;

    DROP TEMPORARY TABLE IF EXISTS tmp_vacation;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_company` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_company`(
    IN p_id INT
)
BEGIN
    SELECT
        id,
        name,
        phone_number,
        email,
        is_active,
        auto_approval_enabled
    FROM company
    WHERE id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_completed_custom_transports` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_completed_custom_transports`(
    IN p_company_id INT,
    IN p_vehicle_id INT,
    IN p_driver_id INT,
    IN p_page       INT,
    IN p_page_size  INT
)
BEGIN
    DECLARE v_offset INT DEFAULT 0;
    DECLARE v_limit  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_completed_custom_transports;
        RESIGNAL;
    END;

    SET p_page      = GREATEST(COALESCE(p_page, 1), 1);
    SET p_page_size = GREATEST(COALESCE(p_page_size, 1), 1);
    SET v_offset    = (p_page - 1) * p_page_size;
    SET v_limit     = p_page_size;

    DROP TEMPORARY TABLE IF EXISTS tmp_completed_custom_transports;

    CREATE TEMPORARY TABLE tmp_completed_custom_transports AS
    SELECT
        m.id,
        m.vehicle_id,
        m.driver_id,
        m.completed_date
      FROM `custom_transport` m
     WHERE m.company_id = p_company_id
       AND m.completed_date IS NOT NULL
       AND (p_vehicle_id IS NULL OR m.vehicle_id = p_vehicle_id)
       AND (p_driver_id IS NULL OR m.driver_id = p_driver_id);

    SELECT
        id,
        vehicle_id,
        driver_id,
        completed_date
      FROM tmp_completed_custom_transports
  ORDER BY completed_date ASC, id ASC
     LIMIT v_offset, v_limit;

    SELECT
        COUNT(*) AS total_count
      FROM tmp_completed_custom_transports;

    DROP TEMPORARY TABLE IF EXISTS tmp_completed_custom_transports;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_completed_maintenances` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_completed_maintenances`(
    IN p_company_id INT,
    IN p_vehicle_id INT,
    IN p_type       INT,
    IN p_page       INT,
    IN p_page_size  INT
)
BEGIN
    DECLARE v_offset INT DEFAULT 0;
    DECLARE v_limit  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_completed_maintenances;
        RESIGNAL;
    END;

    SET p_page      = GREATEST(COALESCE(p_page, 1), 1);
    SET p_page_size = GREATEST(COALESCE(p_page_size, 1), 1);
    SET v_offset    = (p_page - 1) * p_page_size;
    SET v_limit     = p_page_size;

    DROP TEMPORARY TABLE IF EXISTS tmp_completed_maintenances;

    CREATE TEMPORARY TABLE tmp_completed_maintenances AS
    SELECT
        m.id,
        m.vehicle_id,
        m.type,
        m.completed_date
      FROM `maintenance` m
     WHERE m.company_id = p_company_id
       AND m.completed_date IS NOT NULL
       AND (p_vehicle_id IS NULL OR m.vehicle_id = p_vehicle_id)
       AND (p_type IS NULL OR m.type = p_type);

    SELECT
        id,
        vehicle_id,
        type,
        completed_date
      FROM tmp_completed_maintenances
  ORDER BY completed_date ASC, id ASC
     LIMIT v_offset, v_limit;

    SELECT
        COUNT(*) AS total_count
      FROM tmp_completed_maintenances;

    DROP TEMPORARY TABLE IF EXISTS tmp_completed_maintenances;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_contacts` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_contacts`(
    IN p_company_id INT,
    IN p_student_id INT,
    IN p_page       INT,
    IN p_page_size  INT
)
BEGIN
    DECLARE v_offset INT DEFAULT 0;
    DECLARE v_limit  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_contacts;
        RESIGNAL;
    END;

    SET p_page      = GREATEST(COALESCE(p_page, 1), 1);
    SET p_page_size = GREATEST(COALESCE(p_page_size, 1), 1);
    SET v_offset    = (p_page - 1) * p_page_size;
    SET v_limit     = p_page_size;

    DROP TEMPORARY TABLE IF EXISTS tmp_contacts;

    CREATE TEMPORARY TABLE tmp_contacts AS
    SELECT
        c.id,
        c.phone_number,
        c.description,
        c.is_active
      FROM contact c
     WHERE c.company_id = p_company_id
       AND c.student_id = p_student_id;

    SELECT
        id,
        phone_number,
        description,
        is_active
      FROM tmp_contacts
  ORDER BY id ASC
     LIMIT v_offset, v_limit;

    SELECT
        COUNT(*) AS total_count
      FROM tmp_contacts;

    DROP TEMPORARY TABLE IF EXISTS tmp_contacts;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_critical_process_users` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_critical_process_users`(
    IN p_company_id INT,
    IN p_page       INT,
    IN p_page_size  INT
)
BEGIN
    DECLARE v_offset INT DEFAULT 0;
    DECLARE v_limit  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_critical_process_users;
        RESIGNAL;
    END;

    SET p_page      = GREATEST(COALESCE(p_page, 1), 1);
    SET p_page_size = GREATEST(COALESCE(p_page_size, 1), 1);
    SET v_offset    = (p_page - 1) * p_page_size;
    SET v_limit     = p_page_size;

    DROP TEMPORARY TABLE IF EXISTS tmp_critical_process_users;

    CREATE TEMPORARY TABLE tmp_critical_process_users AS
    SELECT
        c.user_id,
        p.name,
        p.last_name
    FROM critical_process_user c
    INNER JOIN personal_data p
		ON p.company_id = c.company_id
        AND p.id = c.user_id
	WHERE c.company_id = p_company_id;

    SELECT *
    FROM tmp_critical_process_users
    ORDER BY name desc, last_name desc
    LIMIT v_offset, v_limit;

    SELECT COUNT(*) AS total_count
    FROM tmp_critical_process_users;

    DROP TEMPORARY TABLE IF EXISTS tmp_critical_process_users;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_custom_transport` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_custom_transport`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    SELECT
        m.id,
        m.vehicle_id,
        m.driver_id,
        m.amount,
        m.description,
        s.scheduled_date,
        m.completed_date
      FROM `custom_transport` m
      LEFT JOIN scheduled_custom_transport s
        ON m.company_id = s.company_id
       AND m.id = s.custom_transport_id
     WHERE m.company_id = p_company_id
       AND m.id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_debtors` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_debtors`(
    IN p_company_id INT,
    IN p_route_id   INT,
    IN p_student_id INT,
    IN p_page       INT,
    IN p_page_size  INT,
    IN p_is_active  TINYINT
)
BEGIN
    DECLARE v_offset INT DEFAULT 0;
    DECLARE v_limit  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_debtors;
        RESIGNAL;
    END;

    SET p_page      = GREATEST(COALESCE(p_page, 1), 1);
    SET p_page_size = GREATEST(COALESCE(p_page_size, 1), 1);
    SET v_offset    = (p_page - 1) * p_page_size;
    SET v_limit     = p_page_size;

    DROP TEMPORARY TABLE IF EXISTS tmp_debtors;

    CREATE TEMPORARY TABLE tmp_debtors AS
    WITH
    eligible_periods AS (
        SELECT
            pp.company_id,
            pp.id AS payment_period_id,
            pp.payment_date,
            r.amount
        FROM payment_period pp
        JOIN payment_period_request r
          ON r.company_id = pp.company_id
         AND r.id = pp.request_id
        WHERE pp.company_id = p_company_id
          AND NOT EXISTS (
              SELECT 1
              FROM vacation v
              WHERE v.company_id = pp.company_id
                AND pp.payment_date BETWEEN v.start_date AND v.end_date
          )
    ),
    students_scope AS (
        SELECT s.*
        FROM student s
        WHERE s.company_id = p_company_id
          AND (p_route_id IS NULL OR s.route_id = p_route_id)
          AND (p_student_id IS NULL OR s.id = p_student_id)
          AND (p_is_active IS NULL OR s.is_active = p_is_active)
    ),
    periods_applied AS (
        SELECT
            s.company_id,
            s.id AS student_id,
            ep.payment_period_id,
            ep.payment_date,
            ep.amount
        FROM students_scope s
        JOIN eligible_periods ep
          ON ep.company_id = s.company_id
         AND ep.payment_date >= s.entry_date
    ),
    exemptions_applied AS (
        SELECT
            pa.company_id,
            pa.student_id,
            pa.payment_period_id,
            pa.amount,
            LEAST(COALESCE(SUM(pe.percentage), 0), 100) AS periodic_percentage,
            LEAST(COALESCE(SUM(se.percentage), 0), 100) AS specific_percentage
        FROM periods_applied pa
        LEFT JOIN periodic_exemption pe
          ON pe.company_id = pa.company_id
         AND pe.student_id = pa.student_id
         AND pa.payment_date BETWEEN pe.start_date AND pe.end_date
        LEFT JOIN specific_exemption se
          ON se.company_id = pa.company_id
         AND se.student_id = pa.student_id
         AND se.payment_period_id = pa.payment_period_id
        GROUP BY
            pa.company_id,
            pa.student_id,
            pa.payment_period_id,
            pa.amount
    ),
    due AS (
        SELECT
            ea.company_id,
            ea.student_id,
            SUM(
                ea.amount * (
                    1 - LEAST(
                        COALESCE(ea.specific_percentage + ea.periodic_percentage, 0),
                        100
                    ) / 100
                )
            ) AS due_amount,
            COUNT(*) AS periods_count
        FROM exemptions_applied ea
        GROUP BY
            ea.company_id,
            ea.student_id
    ),
    payments AS (
        SELECT
            p.company_id,
            p.student_id,
            COALESCE(SUM(p.amount), 0) AS payments_amount,
            COUNT(*) AS payments_count
        FROM payment p
        INNER JOIN students_scope ss
          ON ss.company_id = p.company_id
         AND ss.id = p.student_id
        GROUP BY
            p.company_id,
            p.student_id
    )
    SELECT
        ss.id,
        ss.name,
        ss.last_name,
        ss.identity_document,
        ss.grade_id,
        ss.route_id,
        ss.entry_date,
        ss.is_active,
        d.due_amount - COALESCE(p.payments_amount, 0) AS due_amount,
        d.periods_count,
        COALESCE(p.payments_count, 0) AS payments_count
    FROM due d
    INNER JOIN students_scope ss
      ON ss.company_id = d.company_id
     AND ss.id = d.student_id
    LEFT JOIN payments p
      ON p.company_id = d.company_id
     AND p.student_id = d.student_id
    WHERE d.due_amount > COALESCE(p.payments_amount, 0);

    SELECT
        id,
        name,
        last_name,
        identity_document,
        grade_id,
        route_id,
        entry_date,
        is_active,
        due_amount,
        periods_count,
        payments_count
    FROM tmp_debtors
    ORDER BY last_name, name, id
    LIMIT v_offset, v_limit;

    SELECT COUNT(*) AS total_count
    FROM tmp_debtors;

    DROP TEMPORARY TABLE IF EXISTS tmp_debtors;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_email_accounts` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_email_accounts`(
    IN p_company_id INT,
    IN p_is_active  TINYINT(1),
    IN p_page       INT,
    IN p_page_size  INT
)
BEGIN
    DECLARE v_offset INT DEFAULT 0;
    DECLARE v_limit  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_email_accounts;
        RESIGNAL;
    END;

    SET p_page      = GREATEST(COALESCE(p_page, 1), 1);
    SET p_page_size = GREATEST(COALESCE(p_page_size, 1), 1);
    SET v_offset    = (p_page - 1) * p_page_size;
    SET v_limit     = p_page_size;

    DROP TEMPORARY TABLE IF EXISTS tmp_email_accounts;

    CREATE TEMPORARY TABLE tmp_email_accounts AS
    SELECT company_id, id, email_address, app_password, imap_host, imap_port, is_active, last_checked_at
      FROM `email_account`
     WHERE (p_company_id IS NULL OR company_id = p_company_id)
       AND (p_is_active IS NULL OR is_active = p_is_active);

    SELECT * FROM tmp_email_accounts ORDER BY company_id ASC, id ASC LIMIT v_offset, v_limit;

    SELECT COUNT(*) AS total_count FROM tmp_email_accounts;

    DROP TEMPORARY TABLE IF EXISTS tmp_email_accounts;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_email_senders` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_email_senders`(
    IN p_company_id INT,
    IN p_is_active  TINYINT(1),
    IN p_page       INT,
    IN p_page_size  INT
)
BEGIN
    DECLARE v_offset INT DEFAULT 0;
    DECLARE v_limit  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_email_senders;
        RESIGNAL;
    END;

    SET p_page      = GREATEST(COALESCE(p_page, 1), 1);
    SET p_page_size = GREATEST(COALESCE(p_page_size, 1), 1);
    SET v_offset    = (p_page - 1) * p_page_size;
    SET v_limit     = p_page_size;

    DROP TEMPORARY TABLE IF EXISTS tmp_email_senders;

    CREATE TEMPORARY TABLE tmp_email_senders AS
    SELECT company_id, id, sender_address, description, is_active
      FROM `email_sender`
     WHERE (p_company_id IS NULL OR company_id = p_company_id)
       AND (p_is_active IS NULL OR is_active = p_is_active);

    SELECT * FROM tmp_email_senders ORDER BY company_id ASC, id ASC LIMIT v_offset, v_limit;

    SELECT COUNT(*) AS total_count FROM tmp_email_senders;

    DROP TEMPORARY TABLE IF EXISTS tmp_email_senders;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_employee` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_employee`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    SELECT
        e.id,
        e.hire_date,
        e.is_active,
        p.identity_document,
        p.name,
        p.last_name,
        p.address,
        p.phone_number,
        p.email,
        d.license_number,
        d.license_expiry_date
      FROM employee e
INNER JOIN personal_data p
        ON p.company_id = e.company_id
       AND p.id = e.id
 LEFT JOIN driver d
        ON d.company_id = e.company_id
       AND d.id = e.id
     WHERE e.company_id = p_company_id
       AND e.id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_employees` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_employees`(
    IN p_company_id INT,
    IN p_is_active TINYINT(1),
    IN p_identity_document VARCHAR(12),
    IN p_name VARCHAR(50),
    IN p_lastname VARCHAR(50),
    IN p_page       INT,
    IN p_page_size  INT
)
BEGIN
    DECLARE v_offset INT DEFAULT 0;
    DECLARE v_limit  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_employees;
        RESIGNAL;
    END;

    SET p_page      = GREATEST(COALESCE(p_page, 1), 1);
    SET p_page_size = GREATEST(COALESCE(p_page_size, 1), 1);
    SET v_offset    = (p_page - 1) * p_page_size;
    SET v_limit     = p_page_size;

    DROP TEMPORARY TABLE IF EXISTS tmp_employees;

    CREATE TEMPORARY TABLE tmp_employees AS
    SELECT
        e.id,
        e.hire_date,
        e.is_active,
        p.identity_document,
        p.name,
        p.last_name,
        d.license_number
      FROM employee e
INNER JOIN personal_data p
        ON p.company_id = e.company_id
       AND p.id = e.id
 LEFT JOIN driver d
        ON d.company_id = e.company_id
       AND d.id = e.id
     WHERE e.company_id = p_company_id
       AND (p_is_active IS NULL OR e.is_active = p_is_active)
       AND (p_identity_document IS NULL OR p.identity_document = p_identity_document)
       AND (p_name IS NULL OR p.name LIKE CONCAT('%', p_name, '%'))
       AND (p_lastname IS NULL OR p.last_name LIKE CONCAT('%', p_lastname, '%'));

    SELECT *
      FROM tmp_employees
  ORDER BY name ASC, last_name ASC
     LIMIT v_offset, v_limit;

    SELECT COUNT(*) AS total_count
      FROM tmp_employees;

    DROP TEMPORARY TABLE IF EXISTS tmp_employees;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_expense` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_expense`(
    IN p_company_id INT,
    IN p_id BIGINT
)
BEGIN
    SELECT
        e.id,
        e.`date`,
        e.amount,
        e.`description`
      FROM `expense` e
     WHERE e.company_id = p_company_id
       AND e.id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_expenses` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_expenses`(
    IN p_company_id INT,
    IN p_date DATE,
    IN p_page       INT,
    IN p_page_size  INT
)
BEGIN
    DECLARE v_offset INT DEFAULT 0;
    DECLARE v_limit  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_expenses;
        RESIGNAL;
    END;

    SET p_page      = GREATEST(COALESCE(p_page, 1), 1);
    SET p_page_size = GREATEST(COALESCE(p_page_size, 1), 1);
    SET v_offset    = (p_page - 1) * p_page_size;
    SET v_limit     = p_page_size;

    DROP TEMPORARY TABLE IF EXISTS tmp_expenses;

    CREATE TEMPORARY TABLE tmp_expenses AS
    SELECT
        e.id,
        e.`date`,
        e.amount
      FROM `expense` e
     WHERE e.company_id = p_company_id
       AND (p_date IS NULL OR e.`date` = p_date)
       AND NOT EXISTS (
             SELECT 1
               FROM `fuel_expense` f
              WHERE f.company_id = e.company_id
                AND f.id = e.id
       )
       AND NOT EXISTS (
             SELECT 1
               FROM `salary_expense` s
              WHERE s.company_id = e.company_id
                AND s.id = e.id
       )
       AND NOT EXISTS (
             SELECT 1
               FROM `maintenance_expense` m
              WHERE m.company_id = e.company_id
                AND m.id = e.id
       )
       AND NOT EXISTS (
             SELECT 1
               FROM `incident_expense` i
              WHERE i.company_id = e.company_id
                AND i.id = e.id
       );

    SELECT *
      FROM tmp_expenses
  ORDER BY `date` DESC, id ASC
     LIMIT v_offset, v_limit;

    SELECT COUNT(*) AS total_count
      FROM tmp_expenses;

    DROP TEMPORARY TABLE IF EXISTS tmp_expenses;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_fuel_expense` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_fuel_expense`(
    IN p_company_id INT,
    IN p_id BIGINT
)
BEGIN
    SELECT
        e.id,
        e.`date`,
        e.amount,
        e.`description`,
        f.vehicle_id,
        f.driver_id,
        f.liters
      FROM `fuel_expense` f
      JOIN `expense` e
        ON e.company_id = f.company_id
       AND e.id = f.id
     WHERE f.company_id = p_company_id
       AND f.id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_fuel_expenses` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_fuel_expenses`(
    IN p_company_id INT,
    IN p_date DATE,
    IN p_vehicle_id INT,
    IN p_driver_id INT,
    IN p_page       INT,
    IN p_page_size  INT
)
BEGIN
    DECLARE v_offset INT DEFAULT 0;
    DECLARE v_limit  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_fuel_expenses;
        RESIGNAL;
    END;

    SET p_page      = GREATEST(COALESCE(p_page, 1), 1);
    SET p_page_size = GREATEST(COALESCE(p_page_size, 1), 1);
    SET v_offset    = (p_page - 1) * p_page_size;
    SET v_limit     = p_page_size;

    DROP TEMPORARY TABLE IF EXISTS tmp_fuel_expenses;

    CREATE TEMPORARY TABLE tmp_fuel_expenses AS
    SELECT
        e.id,
        e.`date`,
        e.amount
      FROM `fuel_expense` f
      JOIN `expense` e
        ON e.company_id = f.company_id
       AND e.id = f.id
     WHERE f.company_id = p_company_id
       AND (p_date IS NULL OR e.`date` = p_date)
       AND (p_vehicle_id IS NULL OR f.vehicle_id = p_vehicle_id)
       AND (p_driver_id IS NULL OR f.driver_id = p_driver_id);

    SELECT *
      FROM tmp_fuel_expenses
  ORDER BY `date` DESC, id ASC
     LIMIT v_offset, v_limit;

    SELECT COUNT(*) AS total_count
      FROM tmp_fuel_expenses;

    DROP TEMPORARY TABLE IF EXISTS tmp_fuel_expenses;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_grade` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_grade`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    SELECT
        g.id,
        g.description
      FROM grade g
     WHERE g.company_id = p_company_id
       AND g.id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_grades` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_grades`(
    IN p_company_id INT,
    IN p_description VARCHAR(30),
    IN p_page       INT,
    IN p_page_size  INT
)
BEGIN
    DECLARE v_offset INT DEFAULT 0;
    DECLARE v_limit  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_grades;
        RESIGNAL;
    END;

    SET p_page      = GREATEST(COALESCE(p_page, 1), 1);
    SET p_page_size = GREATEST(COALESCE(p_page_size, 1), 1);
    SET v_offset    = (p_page - 1) * p_page_size;
    SET v_limit     = p_page_size;

    DROP TEMPORARY TABLE IF EXISTS tmp_grades;

    CREATE TEMPORARY TABLE tmp_grades AS
    SELECT
        g.id,
        g.description
      FROM grade g
     WHERE g.company_id = p_company_id
       AND (p_description IS NULL OR g.description LIKE CONCAT('%', p_description, '%'));

    SELECT *
      FROM tmp_grades
  ORDER BY description ASC, id ASC
     LIMIT v_offset, v_limit;

    SELECT COUNT(*) AS total_count
      FROM tmp_grades;

    DROP TEMPORARY TABLE IF EXISTS tmp_grades;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_incident` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_incident`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    SELECT
        i.id,
        i.vehicle_id,
        i.driver_id,
        i.`date`,
        i.`description`,
        i.`type`,
        i.corrective_actions
      FROM `incident` i
     WHERE i.company_id = p_company_id
       AND i.id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_incidents` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_incidents`(
    IN p_company_id INT,
    IN p_vehicle_id INT,
    IN p_driver_id INT,
    IN p_type INT,
    IN p_page       INT,
    IN p_page_size  INT
)
BEGIN
    DECLARE v_offset INT DEFAULT 0;
    DECLARE v_limit  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_incidents;
        RESIGNAL;
    END;

    SET p_page      = GREATEST(COALESCE(p_page, 1), 1);
    SET p_page_size = GREATEST(COALESCE(p_page_size, 1), 1);
    SET v_offset    = (p_page - 1) * p_page_size;
    SET v_limit     = p_page_size;

    DROP TEMPORARY TABLE IF EXISTS tmp_incidents;

    CREATE TEMPORARY TABLE tmp_incidents AS
    SELECT
        i.id,
        i.vehicle_id,
        i.driver_id,
        i.`date`,
        i.`type`
      FROM `incident` i
     WHERE i.company_id = p_company_id
       AND (p_vehicle_id IS NULL OR i.vehicle_id = p_vehicle_id)
       AND (p_driver_id IS NULL OR i.driver_id = p_driver_id)
       AND (p_type IS NULL OR i.`type` = p_type);

    SELECT *
      FROM tmp_incidents
  ORDER BY `date` DESC, id ASC
     LIMIT v_offset, v_limit;

    SELECT COUNT(*) AS total_count
      FROM tmp_incidents;

    DROP TEMPORARY TABLE IF EXISTS tmp_incidents;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_incident_expense` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_incident_expense`(
    IN p_company_id INT,
    IN p_id BIGINT
)
BEGIN
    SELECT
        e.id,
        e.`date`,
        e.amount,
        e.`description`,
        i.incident_id
      FROM `incident_expense` i
      JOIN `expense` e
        ON e.company_id = i.company_id
       AND e.id = i.id
     WHERE i.company_id = p_company_id
       AND i.id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_incident_expenses` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_incident_expenses`(
    IN p_company_id INT,
    IN p_date DATE,
    IN p_incident_id INT,
    IN p_page       INT,
    IN p_page_size  INT
)
BEGIN
    DECLARE v_offset INT DEFAULT 0;
    DECLARE v_limit  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_incident_expenses;
        RESIGNAL;
    END;

    SET p_page      = GREATEST(COALESCE(p_page, 1), 1);
    SET p_page_size = GREATEST(COALESCE(p_page_size, 1), 1);
    SET v_offset    = (p_page - 1) * p_page_size;
    SET v_limit     = p_page_size;

    DROP TEMPORARY TABLE IF EXISTS tmp_incident_expenses;

    CREATE TEMPORARY TABLE tmp_incident_expenses AS
    SELECT
        e.id,
        e.`date`,
        e.amount
      FROM `incident_expense` i
      JOIN `expense` e
        ON e.company_id = i.company_id
       AND e.id = i.id
     WHERE i.company_id = p_company_id
       AND (p_date IS NULL OR e.`date` = p_date)
       AND (p_incident_id IS NULL OR i.incident_id = p_incident_id);

    SELECT *
      FROM tmp_incident_expenses
  ORDER BY `date` DESC, id ASC
     LIMIT v_offset, v_limit;

    SELECT COUNT(*) AS total_count
      FROM tmp_incident_expenses;

    DROP TEMPORARY TABLE IF EXISTS tmp_incident_expenses;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_maintenance` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_maintenance`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    SELECT
        m.id,
        m.vehicle_id,
        m.description,
        m.type,
        s.scheduled_date,
        m.completed_date
      FROM `maintenance` m
      LEFT JOIN scheduled_maintenance s
		ON m.company_id = s.company_id
        AND m.id = s.maintenance_id
     WHERE m.company_id = p_company_id
       AND m.id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_maintenance_expense` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_maintenance_expense`(
    IN p_company_id INT,
    IN p_id BIGINT
)
BEGIN
    SELECT
        e.id,
        e.`date`,
        e.amount,
        e.`description`,
        m.maintenance_id
      FROM `maintenance_expense` m
      JOIN `expense` e
        ON e.company_id = m.company_id
       AND e.id = m.id
     WHERE m.company_id = p_company_id
       AND m.id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_maintenance_expenses` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_maintenance_expenses`(
    IN p_company_id INT,
    IN p_date DATE,
    IN p_maintenance_id INT,
    IN p_page       INT,
    IN p_page_size  INT
)
BEGIN
    DECLARE v_offset INT DEFAULT 0;
    DECLARE v_limit  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_maintenance_expenses;
        RESIGNAL;
    END;

    SET p_page      = GREATEST(COALESCE(p_page, 1), 1);
    SET p_page_size = GREATEST(COALESCE(p_page_size, 1), 1);
    SET v_offset    = (p_page - 1) * p_page_size;
    SET v_limit     = p_page_size;

    DROP TEMPORARY TABLE IF EXISTS tmp_maintenance_expenses;

    CREATE TEMPORARY TABLE tmp_maintenance_expenses AS
    SELECT
        e.id,
        e.`date`,
        e.amount
      FROM `maintenance_expense` m
      JOIN `expense` e
        ON e.company_id = m.company_id
       AND e.id = m.id
     WHERE m.company_id = p_company_id
       AND (p_date IS NULL OR e.`date` = p_date)
       AND (p_maintenance_id IS NULL OR m.maintenance_id = p_maintenance_id);

    SELECT *
      FROM tmp_maintenance_expenses
  ORDER BY `date` DESC, id ASC
     LIMIT v_offset, v_limit;

    SELECT COUNT(*) AS total_count
      FROM tmp_maintenance_expenses;

    DROP TEMPORARY TABLE IF EXISTS tmp_maintenance_expenses;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_payment` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_payment`(
    IN p_company_id INT,
    IN p_id BIGINT
)
BEGIN
    SELECT
        p.id,
        p.`date`,
        p.amount,
        p.student_id,
        prr.receipt_reference
      FROM `payment` p
      LEFT JOIN `payment_receipt_reference` prr
        ON prr.company_id = p.company_id
       AND prr.payment_id = p.id
     WHERE p.company_id = p_company_id
       AND p.id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_payments` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_payments`(
    IN p_company_id INT,
    IN p_date DATE,
    IN p_student_id INT,
    IN p_receipt_reference VARCHAR(50),
    IN p_page       INT,
    IN p_page_size  INT
)
BEGIN
    DECLARE v_offset INT DEFAULT 0;
    DECLARE v_limit  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_payments;
        RESIGNAL;
    END;

    SET p_page      = GREATEST(COALESCE(p_page, 1), 1);
    SET p_page_size = GREATEST(COALESCE(p_page_size, 1), 1);
    SET v_offset    = (p_page - 1) * p_page_size;
    SET v_limit     = p_page_size;

    DROP TEMPORARY TABLE IF EXISTS tmp_payments;

    CREATE TEMPORARY TABLE tmp_payments AS
    SELECT
        p.id,
        p.`date`,
        p.student_id,
        prr.receipt_reference
      FROM `payment` p
      LEFT JOIN `payment_receipt_reference` prr
        ON prr.company_id = p.company_id
       AND prr.payment_id = p.id
     WHERE p.company_id = p_company_id
       AND (p_date IS NULL OR p.`date` = p_date)
       AND (p_student_id IS NULL OR p.student_id = p_student_id)
       AND (p_receipt_reference IS NULL OR prr.receipt_reference = p_receipt_reference);

    SELECT *
      FROM tmp_payments
  ORDER BY `date` ASC, id ASC
     LIMIT v_offset, v_limit;

    SELECT COUNT(*) AS total_count
      FROM tmp_payments;

    DROP TEMPORARY TABLE IF EXISTS tmp_payments;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_payment_periods` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_payment_periods`(
    IN p_company_id INT,
    IN p_request_id INT,
    IN p_page       INT,
    IN p_page_size  INT
)
BEGIN
    DECLARE v_offset INT DEFAULT 0;
    DECLARE v_limit  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_payment_periods;
        RESIGNAL;
    END;

    SET p_page      = GREATEST(COALESCE(p_page, 1), 1);
    SET p_page_size = GREATEST(COALESCE(p_page_size, 1), 1);
    SET v_offset    = (p_page - 1) * p_page_size;
    SET v_limit     = p_page_size;

    DROP TEMPORARY TABLE IF EXISTS tmp_payment_periods;

    CREATE TEMPORARY TABLE tmp_payment_periods AS
    SELECT
        pp.id,
        pp.request_id,
        pp.payment_date
      FROM `payment_period` pp
     WHERE pp.company_id = p_company_id
       AND (p_request_id IS NULL OR pp.request_id = p_request_id);

    SELECT *
      FROM tmp_payment_periods
  ORDER BY payment_date DESC
     LIMIT v_offset, v_limit;

    SELECT COUNT(*) AS total_count
      FROM tmp_payment_periods;

    DROP TEMPORARY TABLE IF EXISTS tmp_payment_periods;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_payment_period_request` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_payment_period_request`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    SELECT
        ppr.id,
        ppr.amount,
        ppr.start_date,
        ppr.days_to_next_payment
      FROM `payment_period_request` ppr
     WHERE ppr.company_id = p_company_id
       AND ppr.id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_payment_period_requests` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_payment_period_requests`(
    IN p_company_id INT,
    IN p_page       INT,
    IN p_page_size  INT
)
BEGIN
    DECLARE v_offset INT DEFAULT 0;
    DECLARE v_limit  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_payment_period_requests;
        RESIGNAL;
    END;

    SET p_page      = GREATEST(COALESCE(p_page, 1), 1);
    SET p_page_size = GREATEST(COALESCE(p_page_size, 1), 1);
    SET v_offset    = (p_page - 1) * p_page_size;
    SET v_limit     = p_page_size;

    DROP TEMPORARY TABLE IF EXISTS tmp_payment_period_requests;

    CREATE TEMPORARY TABLE tmp_payment_period_requests AS
    SELECT
        ppr.id,
        ppr.start_date
      FROM `payment_period_request` ppr
     WHERE ppr.company_id = p_company_id;

    SELECT *
      FROM tmp_payment_period_requests
  ORDER BY start_date ASC, id ASC
     LIMIT v_offset, v_limit;

    SELECT COUNT(*) AS total_count
      FROM tmp_payment_period_requests;

    DROP TEMPORARY TABLE IF EXISTS tmp_payment_period_requests;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_payment_request` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_payment_request`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    SELECT id, `date`, amount, student_id, receipt_reference, requested_at, is_validated
      FROM `payment_request`
     WHERE company_id = p_company_id
       AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_payment_requests` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_payment_requests`(
    IN p_company_id INT,
    IN p_requested_at DATE,
    IN p_is_validated TINYINT(1),
    IN p_receipt_reference VARCHAR(50),
    IN p_page       INT,
    IN p_page_size  INT
)
BEGIN
    DECLARE v_offset INT DEFAULT 0;
    DECLARE v_limit  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_payment_requests;
        RESIGNAL;
    END;

    SET p_page      = GREATEST(COALESCE(p_page, 1), 1);
    SET p_page_size = GREATEST(COALESCE(p_page_size, 1), 1);
    SET v_offset    = (p_page - 1) * p_page_size;
    SET v_limit     = p_page_size;

    DROP TEMPORARY TABLE IF EXISTS tmp_payment_requests;

    CREATE TEMPORARY TABLE tmp_payment_requests AS
    SELECT pr.id, pr.`date`, pr.amount, pr.student_id, pr.receipt_reference, pr.requested_at, pr.is_validated
      FROM `payment_request` pr
     WHERE pr.company_id = p_company_id
       AND (p_requested_at IS NULL OR DATE(pr.requested_at) = p_requested_at)
       AND (p_is_validated IS NULL OR pr.is_validated = p_is_validated)
       AND (p_receipt_reference IS NULL OR pr.receipt_reference = p_receipt_reference);

    SELECT * FROM tmp_payment_requests ORDER BY requested_at ASC, id ASC LIMIT v_offset, v_limit;

    SELECT COUNT(*) AS total_count FROM tmp_payment_requests;

    DROP TEMPORARY TABLE IF EXISTS tmp_payment_requests;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_pending_custom_transports` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_pending_custom_transports`(
    IN p_company_id INT,
    IN p_vehicle_id INT,
    IN p_driver_id INT,
    IN p_page       INT,
    IN p_page_size  INT
)
BEGIN
    DECLARE v_offset INT DEFAULT 0;
    DECLARE v_limit  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_pending_custom_transports;
        RESIGNAL;
    END;

    SET p_page      = GREATEST(COALESCE(p_page, 1), 1);
    SET p_page_size = GREATEST(COALESCE(p_page_size, 1), 1);
    SET v_offset    = (p_page - 1) * p_page_size;
    SET v_limit     = p_page_size;

    DROP TEMPORARY TABLE IF EXISTS tmp_pending_custom_transports;

    CREATE TEMPORARY TABLE tmp_pending_custom_transports AS
    SELECT
        m.id,
        m.vehicle_id,
        m.driver_id,
        s.scheduled_date,
        s.custom_transport_id
      FROM scheduled_custom_transport s
      INNER JOIN `custom_transport` m
        ON s.company_id = m.company_id
       AND s.custom_transport_id = m.id
     WHERE m.company_id = p_company_id
       AND m.completed_date IS NULL
       AND (p_vehicle_id IS NULL OR m.vehicle_id = p_vehicle_id)
       AND (p_driver_id IS NULL OR m.driver_id = p_driver_id);

    SELECT
        id,
        vehicle_id,
        driver_id,
        scheduled_date
      FROM tmp_pending_custom_transports
  ORDER BY scheduled_date ASC, custom_transport_id ASC
     LIMIT v_offset, v_limit;

    SELECT COUNT(*) AS total_count
      FROM tmp_pending_custom_transports;

    DROP TEMPORARY TABLE IF EXISTS tmp_pending_custom_transports;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_pending_maintenances` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_pending_maintenances`(
    IN p_company_id INT,
    IN p_vehicle_id INT,
    IN p_type INT,
    IN p_page       INT,
    IN p_page_size  INT
)
BEGIN
    DECLARE v_offset INT DEFAULT 0;
    DECLARE v_limit  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_pending_maintenances;
        RESIGNAL;
    END;

    SET p_page      = GREATEST(COALESCE(p_page, 1), 1);
    SET p_page_size = GREATEST(COALESCE(p_page_size, 1), 1);
    SET v_offset    = (p_page - 1) * p_page_size;
    SET v_limit     = p_page_size;

    DROP TEMPORARY TABLE IF EXISTS tmp_pending_maintenances;

    CREATE TEMPORARY TABLE tmp_pending_maintenances AS
    SELECT
        m.id,
        m.vehicle_id,
        m.type,
        s.scheduled_date,
        s.maintenance_id
      FROM scheduled_maintenance s
		INNER JOIN `maintenance` m
        ON s.company_id = m.company_id
        AND s.maintenance_id = m.id
     WHERE m.company_id = p_company_id
       AND m.completed_date IS NULL
       AND (p_vehicle_id IS NULL OR m.vehicle_id = p_vehicle_id)
       AND (p_type IS NULL OR m.type = p_type);

    SELECT
        id,
        vehicle_id,
        type,
        scheduled_date
      FROM tmp_pending_maintenances
  ORDER BY scheduled_date ASC, maintenance_id ASC
     LIMIT v_offset, v_limit;

    SELECT COUNT(*) AS total_count
      FROM tmp_pending_maintenances;

    DROP TEMPORARY TABLE IF EXISTS tmp_pending_maintenances;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_periodic_exemption` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_periodic_exemption`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    SELECT
        e.id,
        e.student_id,
        e.description,
        e.start_date,
        e.end_date,
        e.percentage
      FROM `periodic_exemption` e
     WHERE e.company_id = p_company_id
       AND e.id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_periodic_exemptions` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_periodic_exemptions`(
    IN p_company_id INT,
    IN p_student_id INT,
    IN p_page       INT,
    IN p_page_size  INT
)
BEGIN
    DECLARE v_offset INT DEFAULT 0;
    DECLARE v_limit  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_periodic_exemptions;
        RESIGNAL;
    END;

    SET p_page      = GREATEST(COALESCE(p_page, 1), 1);
    SET p_page_size = GREATEST(COALESCE(p_page_size, 1), 1);
    SET v_offset    = (p_page - 1) * p_page_size;
    SET v_limit     = p_page_size;

    DROP TEMPORARY TABLE IF EXISTS tmp_periodic_exemptions;

    CREATE TEMPORARY TABLE tmp_periodic_exemptions AS
    SELECT
        e.id,
        e.student_id,
        e.percentage,
        e.start_date,
        e.end_date
      FROM `periodic_exemption` e
     WHERE e.company_id = p_company_id
       AND (p_student_id IS NULL OR e.student_id = p_student_id);

    SELECT
        id,
        student_id,
        percentage
      FROM tmp_periodic_exemptions
  ORDER BY start_date ASC, end_date ASC, id ASC
     LIMIT v_offset, v_limit;

    SELECT COUNT(*) AS total_count
      FROM tmp_periodic_exemptions;

    DROP TEMPORARY TABLE IF EXISTS tmp_periodic_exemptions;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_permissions` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_permissions`(
    IN p_company_id INT,
    IN p_role_id INT,
    IN p_page       INT,
    IN p_page_size  INT
)
BEGIN
    DECLARE v_offset INT DEFAULT 0;
    DECLARE v_limit  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_permissions;
        RESIGNAL;
    END;

    SET p_page      = GREATEST(COALESCE(p_page, 1), 1);
    SET p_page_size = GREATEST(COALESCE(p_page_size, 1), 1);
    SET v_offset    = (p_page - 1) * p_page_size;
    SET v_limit     = p_page_size;

    DROP TEMPORARY TABLE IF EXISTS tmp_permissions;

    CREATE TEMPORARY TABLE tmp_permissions AS
    SELECT
        r.id AS resource_id,
        r.description AS description,
        IF(p.resource_id IS NULL, 0, 1) AS is_assigned,
        COALESCE(p.is_editable, 0) AS is_editable
    FROM resource r
    LEFT JOIN permission p
      ON p.resource_id = r.id
     AND p.company_id  = p_company_id
     AND p.role_id     = p_role_id;

    SELECT *
    FROM tmp_permissions
    ORDER BY resource_id
    LIMIT v_offset, v_limit;

    SELECT COUNT(*) AS total_count
    FROM tmp_permissions;

    DROP TEMPORARY TABLE IF EXISTS tmp_permissions;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_role` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_role`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    SELECT id, description
    FROM role
    WHERE company_id = p_company_id AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_roles` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_roles`(
    IN p_company_id INT,
    IN p_description VARCHAR(30),
    IN p_page       INT,
    IN p_page_size  INT
)
BEGIN
    DECLARE v_offset INT DEFAULT 0;
    DECLARE v_limit  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_roles;
        RESIGNAL;
    END;

    SET p_page      = GREATEST(COALESCE(p_page, 1), 1);
    SET p_page_size = GREATEST(COALESCE(p_page_size, 1), 1);
    SET v_offset    = (p_page - 1) * p_page_size;
    SET v_limit     = p_page_size;

    DROP TEMPORARY TABLE IF EXISTS tmp_roles;

    CREATE TEMPORARY TABLE tmp_roles AS
    SELECT id, description
    FROM role
    WHERE company_id = p_company_id
      AND (p_description IS NULL OR description LIKE CONCAT('%', p_description, '%'));

    SELECT *
    FROM tmp_roles
    ORDER BY description ASC
    LIMIT v_offset, v_limit;

    SELECT COUNT(*) AS total_count
    FROM tmp_roles;

    DROP TEMPORARY TABLE IF EXISTS tmp_roles;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_route` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_route`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    SELECT
        r.id,
        r.name,
        r.description,
        r.is_active
      FROM route r
     WHERE r.company_id = p_company_id
       AND r.id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_routes` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_routes`(
    IN p_company_id INT,
    IN p_is_active TINYINT(1),
    IN p_name VARCHAR(30),
    IN p_page       INT,
    IN p_page_size  INT
)
BEGIN
    DECLARE v_offset INT DEFAULT 0;
    DECLARE v_limit  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_routes;
        RESIGNAL;
    END;

    SET p_page      = GREATEST(COALESCE(p_page, 1), 1);
    SET p_page_size = GREATEST(COALESCE(p_page_size, 1), 1);
    SET v_offset    = (p_page - 1) * p_page_size;
    SET v_limit     = p_page_size;

    DROP TEMPORARY TABLE IF EXISTS tmp_routes;

    CREATE TEMPORARY TABLE tmp_routes AS
    SELECT
        r.id,
        r.name,
        r.description,
        r.is_active
      FROM route r
     WHERE r.company_id = p_company_id
       AND (p_is_active IS NULL OR r.is_active = p_is_active)
       AND (p_name IS NULL OR r.name LIKE CONCAT('%', p_name, '%'));

    SELECT *
      FROM tmp_routes
  ORDER BY name ASC, id ASC
     LIMIT v_offset, v_limit;

    SELECT COUNT(*) AS total_count
      FROM tmp_routes;

    DROP TEMPORARY TABLE IF EXISTS tmp_routes;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_salaries` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_salaries`(
    IN p_company_id INT,
    IN p_employee_id INT,
    IN p_page       INT,
    IN p_page_size  INT
)
BEGIN
    DECLARE v_offset INT DEFAULT 0;
    DECLARE v_limit  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_salaries;
        RESIGNAL;
    END;

    SET p_page      = GREATEST(COALESCE(p_page, 1), 1);
    SET p_page_size = GREATEST(COALESCE(p_page_size, 1), 1);
    SET v_offset    = (p_page - 1) * p_page_size;
    SET v_limit     = p_page_size;

    DROP TEMPORARY TABLE IF EXISTS tmp_salaries;

    CREATE TEMPORARY TABLE tmp_salaries AS
    SELECT
        id,
        amount,
        start_date
      FROM salary
     WHERE company_id = p_company_id
       AND employee_id = p_employee_id;

    SELECT *
      FROM tmp_salaries
  ORDER BY start_date DESC, id DESC
     LIMIT v_offset, v_limit;

    SELECT COUNT(*) AS total_count
      FROM tmp_salaries;

    DROP TEMPORARY TABLE IF EXISTS tmp_salaries;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_salary_expense` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_salary_expense`(
    IN p_company_id INT,
    IN p_id BIGINT
)
BEGIN
    SELECT
        e.id,
        e.`date`,
        e.amount,
        e.`description`,
        s.employee_id
      FROM `salary_expense` s
      JOIN `expense` e
        ON e.company_id = s.company_id
       AND e.id = s.id
     WHERE s.company_id = p_company_id
       AND s.id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_salary_expenses` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_salary_expenses`(
    IN p_company_id INT,
    IN p_date DATE,
    IN p_employee_id INT,
    IN p_page       INT,
    IN p_page_size  INT
)
BEGIN
    DECLARE v_offset INT DEFAULT 0;
    DECLARE v_limit  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_salary_expenses;
        RESIGNAL;
    END;

    SET p_page      = GREATEST(COALESCE(p_page, 1), 1);
    SET p_page_size = GREATEST(COALESCE(p_page_size, 1), 1);
    SET v_offset    = (p_page - 1) * p_page_size;
    SET v_limit     = p_page_size;

    DROP TEMPORARY TABLE IF EXISTS tmp_salary_expenses;

    CREATE TEMPORARY TABLE tmp_salary_expenses AS
    SELECT
        e.id,
        e.`date`,
        e.amount
      FROM `salary_expense` s
      JOIN `expense` e
        ON e.company_id = s.company_id
       AND e.id = s.id
     WHERE s.company_id = p_company_id
       AND (p_date IS NULL OR e.`date` = p_date)
       AND (p_employee_id IS NULL OR s.employee_id = p_employee_id);

    SELECT *
      FROM tmp_salary_expenses
  ORDER BY `date` DESC, id ASC
     LIMIT v_offset, v_limit;

    SELECT COUNT(*) AS total_count
      FROM tmp_salary_expenses;

    DROP TEMPORARY TABLE IF EXISTS tmp_salary_expenses;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_specific_exemption` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_specific_exemption`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    SELECT
        e.id,
        e.student_id,
        e.payment_period_id,
        e.description,
        e.percentage
      FROM `specific_exemption` e
     WHERE e.company_id = p_company_id
       AND e.id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_specific_exemptions` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_specific_exemptions`(
    IN p_company_id INT,
    IN p_student_id INT,
    IN p_payment_period INT,
    IN p_page       INT,
    IN p_page_size  INT
)
BEGIN
    DECLARE v_offset INT DEFAULT 0;
    DECLARE v_limit  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_specific_exemptions;
        RESIGNAL;
    END;

    SET p_page      = GREATEST(COALESCE(p_page, 1), 1);
    SET p_page_size = GREATEST(COALESCE(p_page_size, 1), 1);
    SET v_offset    = (p_page - 1) * p_page_size;
    SET v_limit     = p_page_size;

    DROP TEMPORARY TABLE IF EXISTS tmp_specific_exemptions;

    CREATE TEMPORARY TABLE tmp_specific_exemptions AS
    SELECT
        e.id,
        e.student_id,
        e.payment_period_id
      FROM `specific_exemption` e
     WHERE e.company_id = p_company_id
       AND (p_student_id IS NULL OR e.student_id = p_student_id)
       AND (p_payment_period IS NULL OR e.payment_period_id = p_payment_period);

    SELECT *
      FROM tmp_specific_exemptions
  ORDER BY student_id ASC, payment_period_id ASC, id ASC
     LIMIT v_offset, v_limit;

    SELECT COUNT(*) AS total_count
      FROM tmp_specific_exemptions;

    DROP TEMPORARY TABLE IF EXISTS tmp_specific_exemptions;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_student` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_student`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    SELECT
        s.id,
        s.name,
        s.last_name,
        s.address,
        s.identity_document,
        s.route_id,
        s.grade_id,
        s.is_active
      FROM student s
     WHERE s.company_id = p_company_id
       AND s.id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_students` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_students`(
    IN p_company_id INT,
    IN p_is_active TINYINT(1),
    IN p_identity_document VARCHAR(12),
    IN p_name VARCHAR(50),
    IN p_lastname VARCHAR(50),
    IN p_route_id INT,
    IN p_grade_id INT,
    IN p_page       INT,
    IN p_page_size  INT
)
BEGIN
    DECLARE v_offset INT DEFAULT 0;
    DECLARE v_limit  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_students;
        RESIGNAL;
    END;

    SET p_page      = GREATEST(COALESCE(p_page, 1), 1);
    SET p_page_size = GREATEST(COALESCE(p_page_size, 1), 1);
    SET v_offset    = (p_page - 1) * p_page_size;
    SET v_limit     = p_page_size;

    DROP TEMPORARY TABLE IF EXISTS tmp_students;

    CREATE TEMPORARY TABLE tmp_students AS
    SELECT
        s.id,
        s.name,
        s.last_name,
        s.identity_document,
        s.route_id,
        s.grade_id,
        s.is_active
      FROM student s
     WHERE s.company_id = p_company_id
       AND (p_is_active IS NULL OR s.is_active = p_is_active)
       AND (p_identity_document IS NULL OR s.identity_document = p_identity_document)
       AND (p_name IS NULL OR s.name LIKE CONCAT('%', p_name, '%'))
       AND (p_lastname IS NULL OR s.last_name LIKE CONCAT('%', p_lastname, '%'))
       AND (p_route_id IS NULL OR s.route_id = p_route_id)
       AND (p_grade_id IS NULL OR s.grade_id = p_grade_id);

    SELECT *
      FROM tmp_students
  ORDER BY name ASC, last_name ASC, id ASC
     LIMIT v_offset, v_limit;

    SELECT COUNT(*) AS total_count
      FROM tmp_students;

    DROP TEMPORARY TABLE IF EXISTS tmp_students;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_students_by_ids` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_students_by_ids`(
    IN p_company_id INT,
    IN p_ids_json JSON
)
BEGIN
    DROP TEMPORARY TABLE IF EXISTS tmp_student_ids;

    CREATE TEMPORARY TABLE tmp_student_ids (
        id INT PRIMARY KEY
    ) ENGINE=MEMORY;

    INSERT IGNORE INTO tmp_student_ids (id)
    SELECT jt.id
      FROM JSON_TABLE(
            p_ids_json, '$[*]'
            COLUMNS(
                id INT PATH '$'
            )
           ) AS jt;

    SELECT
        s.id,
        s.name,
        s.last_name,
        s.address,
        s.identity_document,
        s.route_id,
        s.grade_id,
        s.is_active
      FROM student s
      JOIN tmp_student_ids t ON t.id = s.id
     WHERE s.company_id = p_company_id;

    DROP TEMPORARY TABLE IF EXISTS tmp_student_ids;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_user` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_user`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    SELECT
        u.id,
        u.username,
        u.role_id,
        u.is_active,
        p.identity_document,
        p.name,
        p.last_name,
        p.address,
        p.phone_number,
        p.email
    FROM user u
    INNER JOIN personal_data p
        ON p.company_id = u.company_id
       AND p.id = u.id
    WHERE u.company_id = p_company_id
      AND u.id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_users` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_users`(
    IN p_company_id INT,
    IN p_role_id INT,
    IN p_is_active TINYINT(1),
    IN p_identity_document VARCHAR(12),
    IN p_name VARCHAR(50),
    IN p_lastname VARCHAR(50),
    IN p_page       INT,
    IN p_page_size  INT
)
BEGIN
    DECLARE v_offset INT DEFAULT 0;
    DECLARE v_limit  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_users;
        RESIGNAL;
    END;

    SET p_page      = GREATEST(COALESCE(p_page, 1), 1);
    SET p_page_size = GREATEST(COALESCE(p_page_size, 1), 1);
    SET v_offset    = (p_page - 1) * p_page_size;
    SET v_limit     = p_page_size;

    DROP TEMPORARY TABLE IF EXISTS tmp_users;

    CREATE TEMPORARY TABLE tmp_users AS
    SELECT
        u.id,
        u.username,
        u.role_id,
        u.is_active,
        p.identity_document,
        p.name,
        p.last_name
    FROM user u
    INNER JOIN personal_data p
        ON p.company_id = u.company_id
       AND p.id = u.id
    WHERE u.company_id = p_company_id
      AND (p_role_id IS NULL OR u.role_id = p_role_id)
      AND (p_is_active IS NULL OR u.is_active = p_is_active)
      AND (p_identity_document IS NULL OR p.identity_document = p_identity_document)
      AND (p_name IS NULL OR p.name LIKE CONCAT('%', p_name, '%'))
      AND (p_lastname IS NULL OR p.last_name LIKE CONCAT('%', p_lastname, '%'));

    SELECT *
    FROM tmp_users
    ORDER BY name ASC, last_name ASC
    LIMIT v_offset, v_limit;

    SELECT COUNT(*) AS total_count
    FROM tmp_users;

    DROP TEMPORARY TABLE IF EXISTS tmp_users;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_vacation` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_vacation`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    SELECT
        v.id,
        v.description,
        v.start_date,
        v.end_date
      FROM `vacation` v
     WHERE v.company_id = p_company_id
       AND v.id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_vehicle` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_vehicle`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    SELECT
        v.id,
        v.license_plate,
        v.make,
        v.model,
        v.manufacture_year,
        v.capacity,
        v.mileage,
        v.acquisition_date,
        v.is_active
      FROM `vehicle` v
     WHERE v.company_id = p_company_id
       AND v.id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_vehicles` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_vehicles`(
    IN p_company_id INT,
    IN p_is_active TINYINT(1),
    IN p_license_plate VARCHAR(10),
    IN p_make VARCHAR(15),
    IN p_model VARCHAR(15),
    IN p_page       INT,
    IN p_page_size  INT
)
BEGIN
    DECLARE v_offset INT DEFAULT 0;
    DECLARE v_limit  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_vehicles;
        RESIGNAL;
    END;

    SET p_page      = GREATEST(COALESCE(p_page, 1), 1);
    SET p_page_size = GREATEST(COALESCE(p_page_size, 1), 1);
    SET v_offset    = (p_page - 1) * p_page_size;
    SET v_limit     = p_page_size;

    DROP TEMPORARY TABLE IF EXISTS tmp_vehicles;

    CREATE TEMPORARY TABLE tmp_vehicles AS
    SELECT
        v.id,
        v.license_plate,
        v.make,
        v.model,
        v.is_active
      FROM `vehicle` v
     WHERE v.company_id = p_company_id
       AND (p_is_active IS NULL OR v.is_active = p_is_active)
       AND (p_license_plate IS NULL OR v.license_plate = p_license_plate)
       AND (p_make IS NULL OR v.make LIKE CONCAT('%', p_make, '%'))
       AND (p_model IS NULL OR v.model LIKE CONCAT('%', p_model, '%'));

    SELECT *
      FROM tmp_vehicles
  ORDER BY make ASC, model ASC, id ASC
     LIMIT v_offset, v_limit;

    SELECT COUNT(*) AS total_count
      FROM tmp_vehicles;

    DROP TEMPORARY TABLE IF EXISTS tmp_vehicles;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_whatsapp_accounts` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_whatsapp_accounts`(
    IN p_company_id INT,
    IN p_is_active  TINYINT(1),
    IN p_page       INT,
    IN p_page_size  INT
)
BEGIN
    DECLARE v_offset INT DEFAULT 0;
    DECLARE v_limit  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_whatsapp_accounts;
        RESIGNAL;
    END;

    SET p_page      = GREATEST(COALESCE(p_page, 1), 1);
    SET p_page_size = GREATEST(COALESCE(p_page_size, 1), 1);
    SET v_offset    = (p_page - 1) * p_page_size;
    SET v_limit     = p_page_size;

    DROP TEMPORARY TABLE IF EXISTS tmp_whatsapp_accounts;

    CREATE TEMPORARY TABLE tmp_whatsapp_accounts AS
    SELECT company_id, id, phone_number_id, access_token, is_active
      FROM `whatsapp_account`
     WHERE (p_company_id IS NULL OR company_id = p_company_id)
       AND (p_is_active IS NULL OR is_active = p_is_active);

    SELECT * FROM tmp_whatsapp_accounts ORDER BY company_id ASC, id ASC LIMIT v_offset, v_limit;

    SELECT COUNT(*) AS total_count FROM tmp_whatsapp_accounts;

    DROP TEMPORARY TABLE IF EXISTS tmp_whatsapp_accounts;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_whatsapp_account_by_phone_number_id` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_whatsapp_account_by_phone_number_id`(
    IN p_phone_number_id VARCHAR(32)
)
BEGIN
    SELECT company_id, id, phone_number_id, access_token, is_active
      FROM `whatsapp_account`
     WHERE phone_number_id = p_phone_number_id
       AND is_active = 1
     LIMIT 1;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_contact` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_contact`(
    IN p_company_id INT,
    IN p_student_id INT,
    IN p_phone_number VARCHAR(12),
    IN p_description VARCHAR(50),
    IN p_is_active TINYINT(1)
)
BEGIN
    DECLARE v_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT IFNULL(MAX(id), 0) + 1 INTO v_id
      FROM contact
     WHERE company_id = p_company_id
       AND student_id = p_student_id
       FOR UPDATE;

    INSERT INTO contact (company_id, student_id, id, phone_number, description, is_active)
    VALUES (p_company_id, p_student_id, v_id, p_phone_number, p_description, p_is_active);

    COMMIT;

    SELECT v_id AS new_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_custom_transport` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_custom_transport`(
    IN p_company_id INT,
    IN p_vehicle_id INT,
    IN p_driver_id INT,
    IN p_amount DECIMAL(10,2),
    IN p_description VARCHAR(150),
    IN p_scheduled_date DATE
)
BEGIN
    DECLARE v_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT IFNULL(MAX(id), 0) + 1 INTO v_id
      FROM `custom_transport`
     WHERE company_id = p_company_id
       FOR UPDATE;

    INSERT INTO `custom_transport` (
        company_id, id, vehicle_id, driver_id, amount, description
    ) VALUES (
        p_company_id, v_id, p_vehicle_id, p_driver_id, p_amount, p_description
    );

    IF p_scheduled_date IS NOT NULL THEN
        INSERT INTO `scheduled_custom_transport` (
            company_id, custom_transport_id, scheduled_date
        ) VALUES (
            p_company_id, v_id, p_scheduled_date
        );
    END IF;

    COMMIT;

    SELECT v_id AS new_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_email_account` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_email_account`(
    IN p_company_id INT,
    IN p_email_address VARCHAR(50),
    IN p_app_password VARCHAR(30),
    IN p_imap_host VARCHAR(50),
    IN p_imap_port INT,
    IN p_is_active TINYINT(1)
)
BEGIN
    DECLARE v_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT IFNULL(MAX(id), 0) + 1 INTO v_id
      FROM email_account
     WHERE company_id = p_company_id
       FOR UPDATE;

    INSERT INTO email_account (
        company_id, id, email_address, app_password, imap_host, imap_port, is_active
    ) VALUES (
        p_company_id, v_id, p_email_address, p_app_password, p_imap_host, p_imap_port, p_is_active
    );

    COMMIT;

    SELECT v_id AS new_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_email_sender` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_email_sender`(
    IN p_company_id INT,
    IN p_sender_address VARCHAR(50),
    IN p_description VARCHAR(50),
    IN p_is_active TINYINT(1)
)
BEGIN
    DECLARE v_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT IFNULL(MAX(id), 0) + 1 INTO v_id
      FROM email_sender
     WHERE company_id = p_company_id
       FOR UPDATE;

    INSERT INTO email_sender (
        company_id, id, sender_address, description, is_active
    ) VALUES (
        p_company_id, v_id, p_sender_address, p_description, p_is_active
    );

    COMMIT;

    SELECT v_id AS new_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_employee` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_employee`(
    IN p_company_id INT,
    IN p_hire_date DATE,
    IN p_is_active TINYINT(1),

    IN p_identity_document VARCHAR(12),
    IN p_name VARCHAR(50),
    IN p_lastname VARCHAR(50),
    IN p_address VARCHAR(130),
    IN p_phone_number VARCHAR(12),
    IN p_email VARCHAR(50),

    IN p_license_number VARCHAR(17),
    IN p_license_expiry_date DATE
)
BEGIN
    DECLARE v_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT id
      INTO v_id
      FROM personal_data
     WHERE company_id = p_company_id
       AND identity_document = p_identity_document
     LIMIT 1;

    IF v_id IS NULL THEN
        SELECT IFNULL(MAX(id), 0) + 1
          INTO v_id
          FROM personal_data
         WHERE company_id = p_company_id
           FOR UPDATE;

        INSERT INTO personal_data (company_id, id, identity_document, name, last_name, address, phone_number, email)
        VALUES (p_company_id, v_id, p_identity_document, p_name, p_lastname, p_address, p_phone_number, p_email);
    ELSE
        UPDATE personal_data
           SET name = p_name,
               last_name = p_lastname,
               address = p_address,
               phone_number = p_phone_number,
               email = p_email
         WHERE company_id = p_company_id
           AND id = v_id;
    END IF;

    INSERT INTO employee (company_id, id, hire_date, is_active)
    VALUES (p_company_id, v_id, p_hire_date, p_is_active);

    IF p_license_number IS NOT NULL AND p_license_number <> ''
       AND p_license_expiry_date IS NOT NULL THEN
        INSERT INTO driver (company_id, id, license_number, license_expiry_date)
        VALUES (p_company_id, v_id, p_license_number, p_license_expiry_date);
    END IF;

    COMMIT;

    SELECT v_id AS new_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_expense` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_expense`(
    IN p_company_id INT,
    IN p_date DATE,
    IN p_amount DECIMAL(10,2),
    IN p_description VARCHAR(130)
)
BEGIN
    DECLARE v_new_id BIGINT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT COALESCE(MAX(x.id) + 1, 1)
      INTO v_new_id
      FROM `expense` x
     WHERE x.company_id = p_company_id
       FOR UPDATE;

    INSERT INTO `expense`(company_id, id, `date`, amount, `description`)
    VALUES (p_company_id, v_new_id, p_date, p_amount, p_description);

    COMMIT;

    SELECT v_new_id AS id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_fuel_expense` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_fuel_expense`(
    IN p_company_id INT,
    IN p_date DATE,
    IN p_amount DECIMAL(10,2),
    IN p_description VARCHAR(130),
    IN p_vehicle_id INT,
    IN p_driver_id INT,
    IN p_liters INT
)
BEGIN
    DECLARE v_new_id BIGINT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT COALESCE(MAX(x.id) + 1, 1)
      INTO v_new_id
      FROM `expense` x
     WHERE x.company_id = p_company_id
       FOR UPDATE;

    INSERT INTO `expense`(company_id, id, `date`, amount, `description`)
    VALUES (p_company_id, v_new_id, p_date, p_amount, p_description);

    INSERT INTO `fuel_expense`(company_id, id, vehicle_id, driver_id, liters)
    VALUES (p_company_id, v_new_id, p_vehicle_id, p_driver_id, p_liters);

    COMMIT;

    SELECT v_new_id AS id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_grade` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_grade`(
    IN p_company_id INT,
    IN p_description VARCHAR(30)
)
BEGIN
    DECLARE v_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT IFNULL(MAX(id), 0) + 1 INTO v_id
      FROM grade
     WHERE company_id = p_company_id
       FOR UPDATE;

    INSERT INTO grade (company_id, id, description)
    VALUES (p_company_id, v_id, p_description);

    COMMIT;

    SELECT v_id AS new_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_incident` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_incident`(
    IN p_company_id INT,
    IN p_vehicle_id INT,
    IN p_driver_id INT,
    IN p_date DATE,
    IN p_description VARCHAR(150),
    IN p_type INT,
    IN p_corrective_actions VARCHAR(150)
)
BEGIN
    DECLARE v_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT IFNULL(MAX(id), 0) + 1 INTO v_id
      FROM `incident`
     WHERE company_id = p_company_id
       FOR UPDATE;

    INSERT INTO `incident` (
        company_id, id, vehicle_id, driver_id, `date`, `description`, `type`, corrective_actions
    ) VALUES (
        p_company_id, v_id, p_vehicle_id, p_driver_id, p_date, p_description, p_type, p_corrective_actions
    );

    COMMIT;

    SELECT v_id AS new_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_incident_expense` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_incident_expense`(
    IN p_company_id INT,
    IN p_date DATE,
    IN p_amount DECIMAL(10,2),
    IN p_description VARCHAR(130),
    IN p_incident_id INT
)
BEGIN
    DECLARE v_new_id BIGINT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT COALESCE(MAX(x.id) + 1, 1)
      INTO v_new_id
      FROM `expense` x
     WHERE x.company_id = p_company_id
       FOR UPDATE;

    INSERT INTO `expense`(company_id, id, `date`, amount, `description`)
    VALUES (p_company_id, v_new_id, p_date, p_amount, p_description);

    INSERT INTO `incident_expense`(company_id, id, incident_id)
    VALUES (p_company_id, v_new_id, p_incident_id);

    COMMIT;

    SELECT v_new_id AS id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_maintenance` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_maintenance`(
    IN p_company_id INT,
    IN p_vehicle_id INT,
    IN p_description VARCHAR(100),
    IN p_type INT,
    IN p_scheduled_date DATE
)
BEGIN
    DECLARE v_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT IFNULL(MAX(id), 0) + 1 INTO v_id
      FROM `maintenance`
     WHERE company_id = p_company_id
       FOR UPDATE;

    INSERT INTO `maintenance` (
        company_id, id, vehicle_id, description, type
    ) VALUES (
        p_company_id, v_id, p_vehicle_id, p_description, p_type
    );

    IF p_scheduled_date IS NOT NULL THEN
        INSERT INTO `scheduled_maintenance` (
        company_id, maintenance_id, scheduled_date
        ) VALUES (
            p_company_id, v_id, p_scheduled_date
        );
    END IF;

    COMMIT;

    SELECT v_id AS new_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_maintenance_expense` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_maintenance_expense`(
    IN p_company_id INT,
    IN p_date DATE,
    IN p_amount DECIMAL(10,2),
    IN p_description VARCHAR(130),
    IN p_maintenance_id INT
)
BEGIN
    DECLARE v_new_id BIGINT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT COALESCE(MAX(x.id) + 1, 1)
      INTO v_new_id
      FROM `expense` x
     WHERE x.company_id = p_company_id
       FOR UPDATE;

    INSERT INTO `expense`(company_id, id, `date`, amount, `description`)
    VALUES (p_company_id, v_new_id, p_date, p_amount, p_description);

    INSERT INTO `maintenance_expense`(company_id, id, maintenance_id)
    VALUES (p_company_id, v_new_id, p_maintenance_id);

    COMMIT;

    SELECT v_new_id AS id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_message_extraction_failure` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_message_extraction_failure`(
    IN p_company_id INT,
    IN p_raw_text TEXT
)
BEGIN
    INSERT INTO `message_extraction_failure` (company_id, raw_text, received_at)
    VALUES (p_company_id, p_raw_text, NOW());

    SELECT LAST_INSERT_ID() AS new_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_message_extraction_result` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_message_extraction_result`(
    IN p_company_id INT,
    IN p_amount DECIMAL(10,2),
    IN p_reference VARCHAR(50),
    IN p_date DATE
)
BEGIN
    DECLARE v_exists INT DEFAULT 0;

    SELECT
        (SELECT COUNT(*) FROM `message_extraction_result` WHERE reference = p_reference)
      + (SELECT COUNT(*) FROM `payment_receipt_reference`  WHERE receipt_reference = p_reference)
      INTO v_exists;

    IF v_exists > 0 THEN
        SELECT -1 AS new_id;
    ELSE
        INSERT INTO `message_extraction_result` (company_id, amount, reference, `date`, extracted_at)
        VALUES (p_company_id, p_amount, p_reference, p_date, NOW());

        SELECT LAST_INSERT_ID() AS new_id;
    END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_payment` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_payment`(
    IN p_company_id INT,
    IN p_date DATE,
    IN p_amount DECIMAL(10,2),
    IN p_student_id INT,
    IN p_receipt_reference VARCHAR(50)
)
BEGIN
    DECLARE v_id BIGINT;
    DECLARE v_exists INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_receipt_reference IS NOT NULL THEN
        SELECT
            (SELECT COUNT(*) FROM `payment_receipt_reference` WHERE receipt_reference = p_receipt_reference)
          + (SELECT COUNT(*) FROM `payment_request`           WHERE receipt_reference = p_receipt_reference)
          INTO v_exists;
    END IF;

    IF v_exists > 0 THEN
        SELECT -1 AS new_id;
    ELSE
        START TRANSACTION;

        SELECT IFNULL(MAX(id), 0) + 1 INTO v_id
          FROM `payment`
         WHERE company_id = p_company_id
           FOR UPDATE;

        INSERT INTO `payment` (
            company_id, id, `date`, amount, student_id
        ) VALUES (
            p_company_id, v_id, p_date, p_amount, p_student_id
        );

        IF p_receipt_reference IS NOT NULL THEN
            INSERT INTO `payment_receipt_reference` (
                receipt_reference, company_id, payment_id
            ) VALUES (
                p_receipt_reference, p_company_id, v_id
            );
        END IF;

        COMMIT;

        SELECT v_id AS new_id;
    END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_payment_period_request` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_payment_period_request`(
    IN p_company_id INT,
    IN p_amount DECIMAL(10,2),
    IN p_start_date DATE,
    IN p_days_to_next_payment INT
)
BEGIN
    DECLARE v_last_period_date DATE;
    DECLARE v_id INT;
    DECLARE v_pp_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT MAX(payment_date)
      INTO v_last_period_date
      FROM payment_period
     WHERE company_id = p_company_id;

    IF v_last_period_date IS NOT NULL AND p_start_date <> v_last_period_date THEN
        COMMIT;
        SELECT NULL AS new_id;
    ELSE
        SELECT IFNULL(MAX(id), 0) + 1
          INTO v_id
          FROM payment_period_request
         WHERE company_id = p_company_id
           FOR UPDATE;

        INSERT INTO payment_period_request (
            company_id, id, amount, start_date, days_to_next_payment
        ) VALUES (
            p_company_id, v_id, p_amount, p_start_date, p_days_to_next_payment
        );

        IF v_last_period_date IS NULL THEN
            SELECT IFNULL(MAX(id), 0) + 1
              INTO v_pp_id
              FROM payment_period
             WHERE company_id = p_company_id
               FOR UPDATE;

            INSERT INTO payment_period (
                company_id, id, request_id, payment_date
            ) VALUES (
                p_company_id, v_pp_id, v_id, p_start_date
            );
        END IF;

        COMMIT;

        SELECT v_id AS new_id;
    END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_payment_request` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_payment_request`(
    IN p_company_id INT,
    IN p_date DATE,
    IN p_amount DECIMAL(10,2),
    IN p_student_id INT,
    IN p_receipt_reference VARCHAR(50)
)
BEGIN
    DECLARE v_id INT;
    DECLARE v_exists INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET p_receipt_reference = NULLIF(TRIM(p_receipt_reference), '');

    IF p_receipt_reference IS NOT NULL THEN
        SELECT
            (SELECT COUNT(*) FROM `payment_receipt_reference` WHERE receipt_reference = p_receipt_reference)
          + (SELECT COUNT(*) FROM `payment_request`           WHERE receipt_reference = p_receipt_reference)
          INTO v_exists;
    END IF;

    IF v_exists > 0 THEN
        SELECT -1 AS new_id;
    ELSE
        START TRANSACTION;

        SELECT IFNULL(MAX(id), 0) + 1 INTO v_id
          FROM `payment_request`
         WHERE company_id = p_company_id
           FOR UPDATE;

        INSERT INTO `payment_request` (
            company_id, id, `date`, amount, student_id, receipt_reference, requested_at
        ) VALUES (
            p_company_id, v_id, p_date, p_amount, p_student_id, p_receipt_reference, NOW()
        );

        COMMIT;

        SELECT v_id AS new_id;
    END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_periodic_exemption` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_periodic_exemption`(
    IN p_company_id INT,
    IN p_student_id INT,
    IN p_description VARCHAR(50),
    IN p_start_date DATE,
    IN p_end_date DATE,
    IN p_percentage DECIMAL(10,2)
)
BEGIN
    DECLARE v_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT IFNULL(MAX(id), 0) + 1 INTO v_id
      FROM `periodic_exemption`
     WHERE company_id = p_company_id
       FOR UPDATE;

    INSERT INTO `periodic_exemption` (
        company_id, id, student_id, description, start_date, end_date, percentage
    ) VALUES (
        p_company_id, v_id, p_student_id, p_description, p_start_date, p_end_date, p_percentage
    );

    COMMIT;

    SELECT v_id AS new_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_role` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_role`(
    IN p_company_id INT,
    IN p_description VARCHAR(30)
)
BEGIN
    DECLARE new_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT IFNULL(MAX(id), 0) + 1 INTO new_id
    FROM role
    WHERE company_id = p_company_id
      FOR UPDATE;

    INSERT INTO role (company_id, id, description)
    VALUES (p_company_id, new_id, p_description);

    COMMIT;

    SELECT new_id AS id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_route` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_route`(
    IN p_company_id INT,
    IN p_name VARCHAR(30),
    IN p_description VARCHAR(70),
    IN p_is_active TINYINT(1)
)
BEGIN
    DECLARE v_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT IFNULL(MAX(id), 0) + 1 INTO v_id
      FROM route
     WHERE company_id = p_company_id
       FOR UPDATE;

    INSERT INTO route (company_id, id, name, description, is_active)
    VALUES (p_company_id, v_id, p_name, p_description, p_is_active);

    COMMIT;

    SELECT v_id AS new_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_salary` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_salary`(
    IN p_company_id INT,
    IN p_employee_id INT,
    IN p_amount DECIMAL(10,2)
)
BEGIN
    DECLARE v_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT IFNULL(MAX(id), 0) + 1 INTO v_id
      FROM salary
     WHERE company_id = p_company_id
       AND employee_id = p_employee_id
       FOR UPDATE;

    INSERT INTO salary (company_id, employee_id, id, amount)
    VALUES (p_company_id, p_employee_id, v_id, p_amount);

    COMMIT;

    SELECT v_id AS new_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_salary_expense` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_salary_expense`(
    IN p_company_id INT,
    IN p_date DATE,
    IN p_amount DECIMAL(10,2),
    IN p_description VARCHAR(130),
    IN p_employee_id INT
)
BEGIN
    DECLARE v_new_id BIGINT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT COALESCE(MAX(x.id) + 1, 1)
      INTO v_new_id
      FROM `expense` x
     WHERE x.company_id = p_company_id
       FOR UPDATE;

    INSERT INTO `expense`(company_id, id, `date`, amount, `description`)
    VALUES (p_company_id, v_new_id, p_date, p_amount, p_description);

    INSERT INTO `salary_expense`(company_id, id, employee_id)
    VALUES (p_company_id, v_new_id, p_employee_id);

    COMMIT;

    SELECT v_new_id AS id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_specific_exemption` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_specific_exemption`(
    IN p_company_id INT,
    IN p_student_id INT,
    IN p_payment_period INT,
    IN p_description VARCHAR(50),
    IN p_percentage DECIMAL(10,2)
)
BEGIN
    DECLARE v_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT IFNULL(MAX(id), 0) + 1 INTO v_id
      FROM `specific_exemption`
     WHERE company_id = p_company_id
       FOR UPDATE;

    INSERT INTO `specific_exemption` (
        company_id, id, student_id, payment_period_id, description, percentage
    ) VALUES (
        p_company_id, v_id, p_student_id, p_payment_period, p_description, p_percentage
    );

    COMMIT;

    SELECT v_id AS new_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_student` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_student`(
    IN p_company_id INT,
    IN p_name VARCHAR(50),
    IN p_lastname VARCHAR(50),
    IN p_address VARCHAR(130),
    IN p_identity_document VARCHAR(12),
    IN p_route_id INT,
    IN p_grade_id INT,
    IN p_is_active TINYINT(1)
)
BEGIN
    DECLARE v_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT IFNULL(MAX(id), 0) + 1 INTO v_id
      FROM student
     WHERE company_id = p_company_id
       FOR UPDATE;

    INSERT INTO student (
        company_id, id, name, last_name, address, identity_document, route_id, grade_id, is_active
    ) VALUES (
        p_company_id, v_id, p_name, p_lastname, p_address, p_identity_document, p_route_id, p_grade_id, p_is_active
    );

    COMMIT;

    SELECT v_id AS new_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_user` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_user`(
    IN p_company_id INT,
    IN p_username VARCHAR(50),
    IN p_password VARCHAR(10),
    IN p_role_id INT,
    IN p_is_active TINYINT(1),
    IN p_identity_document VARCHAR(12),
    IN p_name VARCHAR(50),
    IN p_lastname VARCHAR(50),
    IN p_address VARCHAR(130),
    IN p_phone_number VARCHAR(12),
    IN p_email VARCHAR(50)
)
BEGIN
    DECLARE v_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT id
    INTO v_id
    FROM personal_data
    WHERE company_id = p_company_id
      AND identity_document = p_identity_document
    LIMIT 1;

    IF v_id IS NULL THEN
        SELECT IFNULL(MAX(id), 0) + 1
        INTO v_id
        FROM personal_data
        WHERE company_id = p_company_id
          FOR UPDATE;

        INSERT INTO personal_data (company_id, id, identity_document, name, last_name, address, phone_number, email)
        VALUES (p_company_id, v_id, p_identity_document, p_name, p_lastname, p_address, p_phone_number, p_email);
    ELSE
        UPDATE personal_data
        SET name = p_name,
            last_name = p_lastname,
            address = p_address,
            phone_number = p_phone_number,
            email = p_email
        WHERE company_id = p_company_id
          AND id = v_id;
    END IF;

    INSERT INTO user (company_id, id, username, password, role_id, is_active)
    VALUES (p_company_id, v_id, p_username, p_password, p_role_id, p_is_active);

    COMMIT;

    SELECT v_id AS new_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_vacation` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_vacation`(
    IN p_company_id INT,
    IN p_description VARCHAR(50),
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    DECLARE v_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT IFNULL(MAX(id), 0) + 1 INTO v_id
      FROM `vacation`
     WHERE company_id = p_company_id
       FOR UPDATE;

    INSERT INTO `vacation` (
        company_id, id, description, start_date, end_date
    ) VALUES (
        p_company_id, v_id, p_description, p_start_date, p_end_date
    );

    COMMIT;

    SELECT v_id AS new_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_vehicle` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_vehicle`(
    IN p_company_id INT,
    IN p_license_plate VARCHAR(10),
    IN p_make VARCHAR(15),
    IN p_model VARCHAR(15),
    IN p_manufacture_year INT,
    IN p_capacity INT,
    IN p_mileage INT,
    IN p_acquisition_date DATE,
    IN p_is_active TINYINT(1)
)
BEGIN
    DECLARE v_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT IFNULL(MAX(id), 0) + 1 INTO v_id
      FROM `vehicle`
     WHERE company_id = p_company_id
       FOR UPDATE;

    INSERT INTO `vehicle` (
        company_id, id, license_plate, make, model, manufacture_year, capacity, mileage, acquisition_date, is_active
    ) VALUES (
        p_company_id, v_id, p_license_plate, p_make, p_model, p_manufacture_year, p_capacity, p_mileage, p_acquisition_date, p_is_active
    );

    COMMIT;

    SELECT v_id AS new_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_whatsapp_account` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_whatsapp_account`(
    IN p_company_id INT,
    IN p_phone_number_id VARCHAR(32),
    IN p_access_token VARCHAR(512),
    IN p_is_active TINYINT(1)
)
BEGIN
    DECLARE v_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT IFNULL(MAX(id), 0) + 1 INTO v_id
      FROM whatsapp_account
     WHERE company_id = p_company_id
       FOR UPDATE;

    INSERT INTO whatsapp_account (
        company_id, id, phone_number_id, access_token, is_active
    ) VALUES (
        p_company_id, v_id, p_phone_number_id, p_access_token, p_is_active
    );

    COMMIT;

    SELECT v_id AS new_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `is_critical_process_user` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `is_critical_process_user`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN

	SELECT EXISTS(
	  SELECT 1
	  FROM critical_process_user c
	  WHERE c.company_id = p_company_id
		AND c.user_id    = p_id
	) AS found;

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `match_payment_requests` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `match_payment_requests`()
BEGIN
    DECLARE v_got_lock      INT DEFAULT 0;
    DECLARE v_matched_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        IF v_got_lock = 1 THEN
            DO RELEASE_LOCK('match_payment_requests_lock');
        END IF;
        ROLLBACK;
        RESIGNAL;
    END;

    SET v_got_lock = GET_LOCK('match_payment_requests_lock', 10);

    IF v_got_lock = 1 THEN
        START TRANSACTION;

        UPDATE `payment_request` pr
          JOIN `message_extraction_result` mer
            ON mer.company_id = pr.company_id
           AND mer.reference  = pr.receipt_reference
           AND mer.amount     = pr.amount
           SET pr.is_validated = 1
         WHERE pr.is_validated = 0;

        SET v_matched_count = ROW_COUNT();

        DELETE mer FROM `message_extraction_result` mer
          JOIN `payment_request` pr
            ON pr.company_id        = mer.company_id
           AND pr.receipt_reference = mer.reference
           AND pr.amount            = mer.amount
         WHERE pr.is_validated = 1;

        COMMIT;

        DO RELEASE_LOCK('match_payment_requests_lock');
    END IF;

    SELECT v_matched_count AS matched_count;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `match_payment_request_extraction` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `match_payment_request_extraction`(
    IN  p_company_id INT,
    IN  p_reference VARCHAR(50),
    OUT p_matched INT,
    OUT p_amount_mismatch INT,
    OUT p_payment_request_id INT,
    OUT p_new_payment_id BIGINT
)
BEGIN
    DECLARE v_pr_id INT DEFAULT NULL;
    DECLARE v_pr_amount DECIMAL(10,2) DEFAULT NULL;
    DECLARE v_mer_id BIGINT DEFAULT NULL;
    DECLARE v_mer_amount DECIMAL(10,2) DEFAULT NULL;
    DECLARE v_auto_approval_enabled INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET p_matched = 0;
    SET p_amount_mismatch = 0;
    SET p_payment_request_id = NULL;
    SET p_new_payment_id = 0;

    IF p_reference IS NOT NULL THEN
        START TRANSACTION;

        SELECT id, amount INTO v_pr_id, v_pr_amount
          FROM `payment_request`
         WHERE company_id = p_company_id AND receipt_reference = p_reference
           FOR UPDATE;

        SELECT id, amount INTO v_mer_id, v_mer_amount
          FROM `message_extraction_result`
         WHERE company_id = p_company_id AND reference = p_reference
           FOR UPDATE;

        IF v_pr_id IS NOT NULL AND v_mer_id IS NOT NULL THEN
            IF v_pr_amount = v_mer_amount THEN
                DELETE FROM `message_extraction_result` WHERE id = v_mer_id;

                UPDATE `payment_request`
                   SET is_validated = 1
                 WHERE company_id = p_company_id AND id = v_pr_id;

                SET p_matched = 1;
                SET p_payment_request_id = v_pr_id;
            ELSE
                SET p_amount_mismatch = 1;
            END IF;
        END IF;

        COMMIT;
    END IF;

    IF p_matched = 1 THEN
        SELECT COUNT(*) INTO v_auto_approval_enabled
          FROM `company` c
         WHERE c.id = p_company_id
           AND c.auto_approval_enabled = 1
           AND c.is_active = 1;

        IF v_auto_approval_enabled > 0 THEN
            CALL approve_payment_request(p_company_id, v_pr_id, p_new_payment_id);
        END IF;
    END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `purge_message_extraction_history` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `purge_message_extraction_history`()
BEGIN
    DECLARE v_got_lock INT DEFAULT 0;
    DECLARE v_failures_deleted INT DEFAULT 0;
    DECLARE v_results_deleted INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        IF v_got_lock = 1 THEN
            DO RELEASE_LOCK('purge_message_extraction_history_lock');
        END IF;
        RESIGNAL;
    END;

    SET v_got_lock = GET_LOCK('purge_message_extraction_history_lock', 10);

    IF v_got_lock = 1 THEN
        DELETE FROM `message_extraction_failure`
         WHERE `received_at` < (NOW() - INTERVAL 3 DAY);
        SET v_failures_deleted = ROW_COUNT();

        DELETE FROM `message_extraction_result`
         WHERE `extracted_at` < (NOW() - INTERVAL 3 DAY);
        SET v_results_deleted = ROW_COUNT();

        DO RELEASE_LOCK('purge_message_extraction_history_lock');
    END IF;

    SELECT v_failures_deleted AS failures_deleted_count, v_results_deleted AS results_deleted_count;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `reject_payment_request` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `reject_payment_request`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    DELETE FROM `payment_request`
     WHERE company_id = p_company_id
       AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `reset_password` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `reset_password`(
    IN p_username  VARCHAR(50),
    IN p_password  VARCHAR(10)
)
BEGIN
    UPDATE user
       SET password = p_password
     WHERE username = p_username
     AND is_active = 1;

    IF ROW_COUNT() > 0 THEN
        SELECT
            pd.company_id,
            pd.name,
            pd.last_name,
            pd.email,
            pd.phone_number
        FROM user u
        INNER JOIN personal_data pd
          ON pd.company_id = u.company_id
         AND pd.id = u.id
        WHERE u.username = p_username
        LIMIT 1;
    ELSE
        SELECT
            NULL AS company_id,
            NULL AS name,
            NULL AS last_name,
            NULL AS email,
            NULL AS phone_number;
    END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `retry_message_extraction_failures` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `retry_message_extraction_failures`()
BEGIN
    DECLARE v_got_lock INT DEFAULT 0;
    DECLARE v_max_id BIGINT UNSIGNED DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        IF v_got_lock = 1 THEN
            DO RELEASE_LOCK('retry_message_extraction_failures_lock');
        END IF;
        RESIGNAL;
    END;

    SET v_got_lock = GET_LOCK('retry_message_extraction_failures_lock', 10);

    IF v_got_lock = 1 THEN

        SELECT MAX(`id`) INTO v_max_id FROM `message_extraction_failure`;

        SELECT `company_id`, `raw_text`, `received_at`
          FROM `message_extraction_failure`
         WHERE v_max_id IS NOT NULL AND `id` <= v_max_id
         ORDER BY `id` ASC;

        IF v_max_id IS NOT NULL THEN
            DELETE FROM `message_extraction_failure` WHERE `id` <= v_max_id;
        END IF;

        DO RELEASE_LOCK('retry_message_extraction_failures_lock');
    ELSE

        SELECT `company_id`, `raw_text`, `received_at`
          FROM `message_extraction_failure`
         WHERE 1 = 0;
    END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `schedule_payment_periods` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `schedule_payment_periods`()
BEGIN
    DECLARE v_done             INT DEFAULT 0;
    DECLARE v_call_failed      INT DEFAULT 0;
    DECLARE v_ignore_not_found TINYINT DEFAULT 0;
    DECLARE v_company_id       INT;
    DECLARE v_request_id       INT;
    DECLARE v_start_date       DATE;
    DECLARE v_days             INT;
    DECLARE v_last_or_start    DATE;
    DECLARE v_new_payment_date DATE;
    DECLARE v_new_id           INT;
    DECLARE v_exist_future_id  INT;
    DECLARE v_is_skipped       TINYINT;
    DECLARE v_today            DATE;
    DECLARE v_processed_count  INT DEFAULT 0;
    DECLARE v_scheduled_count  INT DEFAULT 0;
    DECLARE v_skipped_count    INT DEFAULT 0;
    DECLARE v_failed_count     INT DEFAULT 0;
    DECLARE v_got_lock         INT DEFAULT 0;

    DECLARE cur_companies CURSOR FOR
        SELECT c.id
          FROM company c
         WHERE c.is_active = 1
         ORDER BY c.id ASC;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        IF v_got_lock = 1 THEN
            DO RELEASE_LOCK('schedule_payment_periods_lock');
        END IF;
        RESIGNAL;
    END;

    SET v_got_lock = GET_LOCK('schedule_payment_periods_lock', 10);

    IF v_got_lock = 1 THEN
        SET v_today = CURRENT_DATE;

        OPEN cur_companies;

        company_loop: LOOP
            FETCH cur_companies INTO v_company_id;
            IF v_done = 1 THEN
                LEAVE company_loop;
            END IF;

            SET v_processed_count = v_processed_count + 1;
            SET v_call_failed = 0;
            SET v_is_skipped = 0;
            SET v_exist_future_id = NULL;
            SET v_request_id = NULL;

            per_company: BEGIN

                DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_ignore_not_found = 1;
                DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET v_call_failed = 1;

                SELECT pp.id
                  INTO v_exist_future_id
                  FROM payment_period pp
                 WHERE pp.company_id = v_company_id
                   AND pp.payment_date > v_today
                 ORDER BY pp.payment_date ASC
                 LIMIT 1;

                IF v_exist_future_id IS NOT NULL THEN
                    SET v_is_skipped = 1;
                ELSE
                    SELECT pr.id, pr.start_date, pr.days_to_next_payment
                      INTO v_request_id, v_start_date, v_days
                      FROM payment_period_request pr
                     WHERE pr.company_id = v_company_id
                       AND pr.start_date <= v_today
                     ORDER BY pr.start_date DESC
                     LIMIT 1;

                    IF v_request_id IS NULL THEN
                        SET v_is_skipped = 1;
                    ELSE
                        SELECT COALESCE(MAX(pp.payment_date), v_start_date)
                          INTO v_last_or_start
                          FROM payment_period pp
                         WHERE pp.company_id = v_company_id
                           AND pp.request_id = v_request_id;

                        SET v_new_payment_date = DATE_ADD(v_last_or_start, INTERVAL v_days DAY);

                        SELECT id
                          INTO v_new_id
                          FROM payment_period
                         WHERE company_id = v_company_id
                         ORDER BY id DESC
                         LIMIT 1;

                        SET v_new_id = IFNULL(v_new_id, 0) + 1;

                        INSERT INTO payment_period (company_id, id, request_id, payment_date)
                        VALUES (v_company_id, v_new_id, v_request_id, v_new_payment_date);
                    END IF;
                END IF;
            END per_company;

            IF v_call_failed = 1 THEN
                SET v_failed_count = v_failed_count + 1;
            ELSEIF v_is_skipped = 1 THEN
                SET v_skipped_count = v_skipped_count + 1;
            ELSE
                SET v_scheduled_count = v_scheduled_count + 1;
            END IF;
        END LOOP;

        CLOSE cur_companies;

        DO RELEASE_LOCK('schedule_payment_periods_lock');

        SELECT v_processed_count AS processed_count,
               v_scheduled_count AS scheduled_count,
               v_skipped_count   AS skipped_count,
               v_failed_count    AS failed_count;
    ELSE
        SELECT 0 AS processed_count,
               0 AS scheduled_count,
               0 AS skipped_count,
               0 AS failed_count;
    END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_company` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_company`(
    IN p_id INT,
    IN p_name VARCHAR(50),
    IN p_phone_number VARCHAR(12),
    IN p_email VARCHAR(50),
    IN p_is_active BOOLEAN,
    IN p_auto_approval_enabled TINYINT(1)
)
BEGIN
    UPDATE company
    SET
        name = p_name,
        phone_number = p_phone_number,
        email = p_email,
        is_active = p_is_active,
        auto_approval_enabled = p_auto_approval_enabled
    WHERE id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_contact` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_contact`(
    IN p_company_id INT,
    IN p_student_id INT,
    IN p_id INT,
    IN p_phone_number VARCHAR(12),
    IN p_description VARCHAR(50),
    IN p_is_active TINYINT(1)
)
BEGIN
    UPDATE contact
       SET phone_number = p_phone_number,
           description = p_description,
           is_active = p_is_active
     WHERE company_id = p_company_id
       AND student_id = p_student_id
       AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_critical_process_users` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_critical_process_users`(
    IN p_company_id INT,
    IN p_users_json JSON
)
BEGIN
    DECLARE v_upserted INT DEFAULT 0;
    DECLARE v_deleted  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    DROP TEMPORARY TABLE IF EXISTS users_tmp;
    CREATE TEMPORARY TABLE users_tmp (
        id  INT PRIMARY KEY
    ) ENGINE=MEMORY;

    INSERT INTO users_tmp (id)
    SELECT jt.id
    FROM JSON_TABLE(
            p_users_json, '$[*]'
            COLUMNS(
                id INT     PATH '$.Id'
            )
         ) AS jt;

	INSERT INTO critical_process_user (company_id, user_id)
	SELECT p_company_id, t.id
	FROM users_tmp t
	ON DUPLICATE KEY UPDATE user_id = user_id;

    SET v_upserted = ROW_COUNT();

    DELETE c
    FROM critical_process_user c
    LEFT JOIN users_tmp t
           ON t.id = c.user_id
    WHERE c.company_id = p_company_id
    AND t.id IS NULL;

    SET v_deleted = ROW_COUNT();

    COMMIT;

    SELECT v_upserted + v_deleted AS rows_affected;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_custom_transport` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_custom_transport`(
    IN p_company_id INT,
    IN p_id INT,
    IN p_vehicle_id INT,
    IN p_driver_id INT,
    IN p_amount DECIMAL(10,2),
    IN p_description VARCHAR(150),
    IN p_scheduled_date DATE
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF p_scheduled_date IS NOT NULL THEN
       UPDATE `scheduled_custom_transport`
          SET scheduled_date = p_scheduled_date
        WHERE company_id = p_company_id
          AND custom_transport_id = p_id;
    END IF;

    UPDATE `custom_transport`
       SET vehicle_id = p_vehicle_id,
           driver_id = p_driver_id,
           amount = p_amount,
           description = p_description
     WHERE company_id = p_company_id
       AND id = p_id;

    COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_email_account` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_email_account`(
    IN p_company_id INT,
    IN p_id INT,
    IN p_email_address VARCHAR(50),
    IN p_app_password VARCHAR(30),
    IN p_imap_host VARCHAR(50),
    IN p_imap_port INT,
    IN p_is_active TINYINT(1)
)
BEGIN
    UPDATE email_account
       SET email_address = p_email_address,
           app_password = p_app_password,
           imap_host = p_imap_host,
           imap_port = p_imap_port,
           is_active = p_is_active
     WHERE company_id = p_company_id
       AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_email_account_last_checked` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_email_account_last_checked`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    UPDATE email_account
       SET last_checked_at = NOW()
     WHERE company_id = p_company_id
       AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_email_sender` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_email_sender`(
    IN p_company_id INT,
    IN p_id INT,
    IN p_sender_address VARCHAR(50),
    IN p_description VARCHAR(50),
    IN p_is_active TINYINT(1)
)
BEGIN
    UPDATE email_sender
       SET sender_address = p_sender_address,
           description = p_description,
           is_active = p_is_active
     WHERE company_id = p_company_id
       AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_employee` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_employee`(
    IN p_company_id INT,
    IN p_id INT,
    IN p_hire_date DATE,
    IN p_is_active TINYINT(1),

    IN p_identity_document VARCHAR(12),
    IN p_name VARCHAR(50),
    IN p_lastname VARCHAR(50),
    IN p_address VARCHAR(130),
    IN p_phone_number VARCHAR(12),
    IN p_email VARCHAR(50),

    IN p_license_number VARCHAR(17),
    IN p_license_expiry_date DATE
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    UPDATE employee
       SET hire_date = p_hire_date,
           is_active = p_is_active
     WHERE company_id = p_company_id
       AND id = p_id;

    UPDATE personal_data
       SET identity_document = p_identity_document,
           name = p_name,
           last_name = p_lastname,
           address = p_address,
           phone_number = p_phone_number,
           email = p_email
     WHERE company_id = p_company_id
       AND id = p_id;

    IF p_license_number IS NOT NULL AND p_license_number <> '' AND p_license_expiry_date IS NOT NULL THEN
        INSERT INTO driver (company_id, id, license_number, license_expiry_date)
        VALUES (p_company_id, p_id, p_license_number, p_license_expiry_date)
        ON DUPLICATE KEY UPDATE
            license_number = VALUES(license_number),
            license_expiry_date = VALUES(license_expiry_date);
    ELSE
        DELETE FROM driver
         WHERE company_id = p_company_id
           AND id = p_id;
    END IF;

    COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_expense` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_expense`(
    IN p_company_id INT,
    IN p_id BIGINT,
    IN p_date DATE,
    IN p_amount DECIMAL(10,2),
    IN p_description VARCHAR(130)
)
BEGIN
    UPDATE `expense`
       SET `date` = p_date,
           amount = p_amount,
           `description` = p_description
     WHERE company_id = p_company_id
       AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_fuel_expense` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_fuel_expense`(
    IN p_company_id INT,
    IN p_id BIGINT,
    IN p_date DATE,
    IN p_amount DECIMAL(10,2),
    IN p_description VARCHAR(130),
    IN p_vehicle_id INT,
    IN p_driver_id INT,
    IN p_liters INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    UPDATE `expense`
       SET `date` = p_date,
           amount = p_amount,
           `description` = p_description
     WHERE company_id = p_company_id
       AND id = p_id;

    UPDATE `fuel_expense`
       SET vehicle_id = p_vehicle_id,
           driver_id = p_driver_id,
           liters = p_liters
     WHERE company_id = p_company_id
       AND id = p_id;

    COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_grade` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_grade`(
    IN p_company_id INT,
    IN p_id INT,
    IN p_description VARCHAR(30)
)
BEGIN
    UPDATE grade
       SET description = p_description
     WHERE company_id = p_company_id
       AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_incident` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_incident`(
    IN p_company_id INT,
    IN p_id INT,
    IN p_vehicle_id INT,
    IN p_driver_id INT,
    IN p_date DATE,
    IN p_description VARCHAR(150),
    IN p_type INT,
    IN p_corrective_actions VARCHAR(150)
)
BEGIN
    UPDATE `incident`
       SET vehicle_id = p_vehicle_id,
           driver_id = p_driver_id,
           `date` = p_date,
           `description` = p_description,
           `type` = p_type,
           corrective_actions = p_corrective_actions
     WHERE company_id = p_company_id
       AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_incident_expense` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_incident_expense`(
    IN p_company_id INT,
    IN p_id BIGINT,
    IN p_date DATE,
    IN p_amount DECIMAL(10,2),
    IN p_description VARCHAR(130),
    IN p_incident_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    UPDATE `expense`
       SET `date` = p_date,
           amount = p_amount,
           `description` = p_description
     WHERE company_id = p_company_id
       AND id = p_id;

    UPDATE `incident_expense`
       SET incident_id = p_incident_id
     WHERE company_id = p_company_id
       AND id = p_id;

    COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_maintenance` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_maintenance`(
    IN p_company_id INT,
    IN p_id INT,
    IN p_vehicle_id INT,
    IN p_description VARCHAR(100),
    IN p_type INT,
    IN p_scheduled_date DATE
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF p_scheduled_date IS NOT NULL THEN
	   UPDATE `scheduled_maintenance`
       SET scheduled_date = p_scheduled_date
		 WHERE company_id = p_company_id
		   AND maintenance_id = p_id;
    END IF;

    UPDATE `maintenance`
       SET vehicle_id = p_vehicle_id,
           description = p_description,
           type = p_type
     WHERE company_id = p_company_id
       AND id = p_id;

    COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_maintenance_expense` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_maintenance_expense`(
    IN p_company_id INT,
    IN p_id BIGINT,
    IN p_date DATE,
    IN p_amount DECIMAL(10,2),
    IN p_description VARCHAR(130),
    IN p_maintenance_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    UPDATE `expense`
       SET `date` = p_date,
           amount = p_amount,
           `description` = p_description
     WHERE company_id = p_company_id
       AND id = p_id;

    UPDATE `maintenance_expense`
       SET maintenance_id = p_maintenance_id
     WHERE company_id = p_company_id
       AND id = p_id;

    COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_own_user` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_own_user`(
    IN p_company_id INT,
    IN p_id INT,
    IN p_username VARCHAR(50),
    IN p_identity_document VARCHAR(12),
    IN p_name VARCHAR(50),
    IN p_lastname VARCHAR(50),
    IN p_address VARCHAR(130),
    IN p_phone_number VARCHAR(12),
    IN p_email VARCHAR(50)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    UPDATE user
    SET username = p_username
    WHERE company_id = p_company_id
      AND id = p_id;

    UPDATE personal_data
    SET identity_document = p_identity_document,
		name = p_name,
        last_name = p_lastname,
        address = p_address,
        phone_number = p_phone_number,
        email = p_email
    WHERE company_id = p_company_id
      AND id = p_id;

    COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_payment` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_payment`(
    IN p_company_id INT,
    IN p_id BIGINT,
    IN p_date DATE,
    IN p_amount DECIMAL(10,2),
    IN p_student_id INT,
    IN p_receipt_reference VARCHAR(50)
)
BEGIN
    DECLARE v_exists INT DEFAULT 0;
    DECLARE v_affected INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_receipt_reference IS NOT NULL THEN
        SELECT
            (SELECT COUNT(*) FROM `payment_receipt_reference`
              WHERE receipt_reference = p_receipt_reference
                AND NOT (company_id = p_company_id AND payment_id = p_id))
          + (SELECT COUNT(*) FROM `payment_request` WHERE receipt_reference = p_receipt_reference)
          INTO v_exists;
    END IF;

    IF v_exists > 0 THEN
        SELECT -1 AS affected_rows;
    ELSE
        START TRANSACTION;

        UPDATE `payment`
           SET `date` = p_date,
               amount = p_amount,
               student_id = p_student_id
         WHERE company_id = p_company_id
           AND id = p_id;

        SET v_affected = ROW_COUNT();

        DELETE FROM `payment_receipt_reference`
         WHERE company_id = p_company_id AND payment_id = p_id;

        IF p_receipt_reference IS NOT NULL THEN
            INSERT INTO `payment_receipt_reference` (
                receipt_reference, company_id, payment_id
            ) VALUES (
                p_receipt_reference, p_company_id, p_id
            );
        END IF;

        COMMIT;

        SELECT v_affected AS affected_rows;
    END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_payment_period_request` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_payment_period_request`(
    IN p_company_id INT,
    IN p_id INT,
    IN p_amount DECIMAL(10,2),
    IN p_start_date DATE,
    IN p_days_to_next_payment INT
)
BEGIN
    DECLARE v_last_start DATE;

    IF NOT EXISTS (
        SELECT 1
          FROM `payment_period`
         WHERE company_id = p_company_id
           AND request_id = p_id
         LIMIT 1
    ) THEN
        SELECT MAX(start_date)
          INTO v_last_start
          FROM `payment_period_request`
         WHERE company_id = p_company_id
           AND id <> p_id;

        IF v_last_start IS NULL OR p_start_date > v_last_start THEN
            UPDATE `payment_period_request`
               SET amount = p_amount,
                   start_date = p_start_date,
                   days_to_next_payment = p_days_to_next_payment
             WHERE company_id = p_company_id
               AND id = p_id;
        END IF;
    END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_periodic_exemption` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_periodic_exemption`(
    IN p_company_id INT,
    IN p_id INT,
    IN p_student_id INT,
    IN p_description VARCHAR(50),
    IN p_start_date DATE,
    IN p_end_date DATE,
    IN p_percentage DECIMAL(10,2)
)
BEGIN
    UPDATE `periodic_exemption`
       SET student_id = p_student_id,
           description = p_description,
           start_date = p_start_date,
           end_date = p_end_date,
           percentage = p_percentage
     WHERE company_id = p_company_id
       AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_permissions` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_permissions`(
    IN p_company_id INT,
    IN p_role_id INT,
    IN p_permissions_json JSON
)
BEGIN
    DECLARE v_upserted INT DEFAULT 0;
    DECLARE v_deleted  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    DROP TEMPORARY TABLE IF EXISTS perms_tmp;
    CREATE TEMPORARY TABLE perms_tmp (
        resource_id  INT PRIMARY KEY,
        is_editable  TINYINT(1) NOT NULL
    ) ENGINE=MEMORY;

    INSERT INTO perms_tmp (resource_id, is_editable)
    SELECT jt.resource_id, IFNULL(jt.is_editable, 0)
    FROM JSON_TABLE(
            p_permissions_json, '$[*]'
            COLUMNS(
                resource_id INT     PATH '$.ResourceId',
                is_editable TINYINT PATH '$.IsEditable'
            )
         ) AS jt;

    INSERT INTO permission (company_id, role_id, resource_id, is_editable)
    SELECT p_company_id, p_role_id, t.resource_id, t.is_editable
    FROM perms_tmp t
    ON DUPLICATE KEY UPDATE
        is_editable = VALUES(is_editable);

    SET v_upserted = ROW_COUNT();

    DELETE p
    FROM permission p
    LEFT JOIN perms_tmp t
           ON t.resource_id = p.resource_id
    WHERE p.company_id = p_company_id
      AND p.role_id    = p_role_id
      AND t.resource_id IS NULL;

    SET v_deleted = ROW_COUNT();

    COMMIT;

    SELECT v_upserted + v_deleted AS rows_affected;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_role` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_role`(
    IN p_company_id INT,
    IN p_id INT,
    IN p_description VARCHAR(30)
)
BEGIN
    UPDATE role
    SET description = p_description
    WHERE company_id = p_company_id AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_route` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_route`(
    IN p_company_id INT,
    IN p_id INT,
    IN p_name VARCHAR(30),
    IN p_description VARCHAR(70),
    IN p_is_active TINYINT(1)
)
BEGIN
    UPDATE route
       SET name = p_name,
           description = p_description,
           is_active = p_is_active
     WHERE company_id = p_company_id
       AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_salary_expense` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_salary_expense`(
    IN p_company_id INT,
    IN p_id BIGINT,
    IN p_date DATE,
    IN p_amount DECIMAL(10,2),
    IN p_description VARCHAR(130),
    IN p_employee_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    UPDATE `expense`
       SET `date` = p_date,
           amount = p_amount,
           `description` = p_description
     WHERE company_id = p_company_id
       AND id = p_id;

    UPDATE `salary_expense`
       SET employee_id = p_employee_id
     WHERE company_id = p_company_id
       AND id = p_id;

    COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_specific_exemption` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_specific_exemption`(
    IN p_company_id INT,
    IN p_id INT,
    IN p_student_id INT,
    IN p_payment_period INT,
    IN p_description VARCHAR(50),
    IN p_percentage DECIMAL(10,2)
)
BEGIN
    UPDATE `specific_exemption`
       SET student_id = p_student_id,
           payment_period_id = p_payment_period,
           description = p_description,
           percentage = p_percentage
     WHERE company_id = p_company_id
       AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_student` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_student`(
    IN p_company_id INT,
    IN p_id INT,
    IN p_name VARCHAR(50),
    IN p_lastname VARCHAR(50),
    IN p_address VARCHAR(130),
    IN p_identity_document VARCHAR(12),
    IN p_route_id INT,
    IN p_grade_id INT,
    IN p_is_active TINYINT(1)
)
BEGIN
    UPDATE student
       SET name = p_name,
           last_name = p_lastname,
           address = p_address,
           identity_document = p_identity_document,
           route_id = p_route_id,
           grade_id = p_grade_id,
           is_active = p_is_active
     WHERE company_id = p_company_id
       AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_user` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_user`(
    IN p_company_id INT,
    IN p_id INT,
    IN p_username VARCHAR(50),
    IN p_role_id INT,
    IN p_is_active TINYINT(1),
    IN p_identity_document VARCHAR(12),
    IN p_name VARCHAR(50),
    IN p_lastname VARCHAR(50),
    IN p_address VARCHAR(130),
    IN p_phone_number VARCHAR(12),
    IN p_email VARCHAR(50)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    UPDATE user
    SET username = p_username,
        role_id = p_role_id,
        is_active = p_is_active
    WHERE company_id = p_company_id
      AND id = p_id;

    UPDATE personal_data
    SET identity_document = p_identity_document,
        name = p_name,
        last_name = p_lastname,
        address = p_address,
        phone_number = p_phone_number,
        email = p_email
    WHERE company_id = p_company_id
      AND id = p_id;

    COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_user_password` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_user_password`(
    IN p_company_id INT,
    IN p_id INT,
    IN p_password VARCHAR(10)
)
BEGIN
    UPDATE user
    SET password = p_password
    WHERE company_id = p_company_id
      AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_vacation` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_vacation`(
    IN p_company_id INT,
    IN p_id INT,
    IN p_description VARCHAR(50),
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    UPDATE `vacation`
       SET description = p_description,
           start_date = p_start_date,
           end_date = p_end_date
     WHERE company_id = p_company_id
       AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_vehicle` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_vehicle`(
    IN p_company_id INT,
    IN p_id INT,
    IN p_license_plate VARCHAR(10),
    IN p_make VARCHAR(15),
    IN p_model VARCHAR(15),
    IN p_manufacture_year INT,
    IN p_capacity INT,
    IN p_mileage INT,
    IN p_acquisition_date DATE,
    IN p_is_active TINYINT(1)
)
BEGIN
    UPDATE `vehicle`
       SET license_plate = p_license_plate,
           make = p_make,
           model = p_model,
           manufacture_year = p_manufacture_year,
           capacity = p_capacity,
           mileage = p_mileage,
           acquisition_date = p_acquisition_date,
           is_active = p_is_active
     WHERE company_id = p_company_id
       AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_whatsapp_account` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_whatsapp_account`(
    IN p_company_id INT,
    IN p_id INT,
    IN p_phone_number_id VARCHAR(32),
    IN p_access_token VARCHAR(512),
    IN p_is_active TINYINT(1)
)
BEGIN
    UPDATE whatsapp_account
       SET phone_number_id = p_phone_number_id,
           access_token = p_access_token,
           is_active = p_is_active
     WHERE company_id = p_company_id
       AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `validate_payment_request` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `validate_payment_request`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    DECLARE v_rows_updated INT DEFAULT 0;
    DECLARE v_auto_approval_enabled INT DEFAULT 0;
    DECLARE v_new_payment_id BIGINT DEFAULT 0;
    DECLARE v_approval_failed INT DEFAULT 0;

    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET v_approval_failed = 1;

    UPDATE `payment_request`
       SET is_validated = 1
     WHERE company_id = p_company_id
       AND id = p_id;

    SET v_rows_updated = ROW_COUNT();

    IF v_rows_updated > 0 THEN
        SELECT COUNT(*) INTO v_auto_approval_enabled
          FROM `company` c
         WHERE c.id = p_company_id
           AND c.auto_approval_enabled = 1
           AND c.is_active = 1;

        IF v_auto_approval_enabled > 0 THEN
            CALL approve_payment_request(p_company_id, p_id, v_new_payment_id);
        END IF;
    END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-21 19:50:14
