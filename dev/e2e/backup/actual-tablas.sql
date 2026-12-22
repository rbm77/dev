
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
DROP TABLE IF EXISTS `incident_type`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `incident_type` (
  `id` int NOT NULL,
  `description` varchar(30) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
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
DROP TABLE IF EXISTS `maintenance_type`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `maintenance_type` (
  `id` int NOT NULL,
  `description` varchar(30) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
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
DROP TABLE IF EXISTS `resource`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `resource` (
  `id` int NOT NULL AUTO_INCREMENT,
  `description` varchar(30) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=26 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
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
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

