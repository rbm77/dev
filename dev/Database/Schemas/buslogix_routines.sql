-- MySQL dump 10.13  Distrib 8.0.34, for Win64 (x86_64)
--
-- Host: localhost    Database: buslogix
-- ------------------------------------------------------
-- Server version	8.0.35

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
    DECLARE v_error_number INT DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_error_number = MYSQL_ERRNO;
        ROLLBACK;

        -- Referencia ya usada en otro pago: reintentar no funcionaria, por eso la solicitud vuelve a pendiente.
        IF v_error_number = 1062 THEN
            UPDATE `payment_request` pr
              JOIN `payment_receipt_reference` prr
                ON prr.receipt_reference = pr.receipt_reference
               SET pr.is_validated = 0
             WHERE pr.company_id = p_company_id
               AND pr.id = p_id;
        END IF;

        RESIGNAL;
    END;

    SET p_new_payment_id = 0;

    START TRANSACTION;

    -- Serializa las altas de la empresa: sin esto, MAX(id) ... FOR UPDATE concurrentes toman el mismo gap lock y chocan al insertar (deadlock).
    SELECT id INTO @company_lock FROM `company` WHERE id = p_company_id FOR UPDATE;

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
            FALSE      AS is_authenticated,
            FALSE      AS is_company_active;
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
            TRUE AS is_authenticated,
            c.is_active AS is_company_active
        FROM `user` u
        INNER JOIN `company` c
               ON c.id = u.company_id
        LEFT JOIN `permission` p
               ON p.company_id = u.company_id
              AND p.role_id    = u.role_id
        LEFT JOIN `resource` r 
               ON r.id = p.resource_id
        WHERE u.company_id = v_company_id
          AND u.id         = v_user_id
        GROUP BY u.company_id, u.id, u.username, c.is_active;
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
    DECLARE v_call_error      TEXT DEFAULT NULL;
    DECLARE v_is_pending      INT DEFAULT 0;
    DECLARE v_failures        JSON DEFAULT (JSON_ARRAY());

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
            SET v_call_error = NULL;

            per_request: BEGIN
                DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
                BEGIN
                    GET DIAGNOSTICS CONDITION 1 v_call_error = MESSAGE_TEXT;
                    SET v_call_failed = 1;
                END;

                SET v_call_failed = 0;
                CALL approve_payment_request(v_company_id, v_request_id, v_new_payment_id);
            END;

            IF v_call_failed = 0 AND v_new_payment_id > 0 THEN
                SET v_approved_count = v_approved_count + 1;
            ELSE
                SET v_failed_count = v_failed_count + 1;
                SET v_is_pending = (SELECT COUNT(*)
                                      FROM `payment_request` pr
                                     WHERE pr.company_id = v_company_id
                                       AND pr.id = v_request_id
                                       AND pr.is_validated = 0);
                SET v_failures = JSON_ARRAY_APPEND(v_failures, '$',
                    JSON_OBJECT('companyId', v_company_id, 'requestId', v_request_id, 'isPending', v_is_pending > 0, 'error', v_call_error));
            END IF;
        END LOOP;

        CLOSE cur_ready_requests;

        DO RELEASE_LOCK('auto_approve_payment_requests_lock');
    END IF;

    SELECT v_processed_count AS processed_count,
           v_approved_count  AS approved_count,
           v_failed_count    AS failed_count,
           v_failures        AS failures;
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
    DECLARE v_affected INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    UPDATE `custom_transport`
       SET completed_date = p_completed_date
     WHERE company_id = p_company_id
       AND id = p_id;

    SET v_affected = ROW_COUNT();

    COMMIT;

    SELECT v_affected AS affected_rows;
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
    DECLARE v_affected INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    UPDATE `maintenance`
       SET completed_date = p_completed_date
     WHERE company_id = p_company_id
       AND id = p_id;

    SET v_affected = ROW_COUNT();

    COMMIT;

    SELECT v_affected AS affected_rows;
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
    DECLARE v_affected INT DEFAULT 0;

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

    SET v_affected = ROW_COUNT();

    COMMIT;

    SELECT v_affected AS affected_rows;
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
    DECLARE v_affected INT DEFAULT 0;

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

    SET v_affected = ROW_COUNT();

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

    SELECT v_affected AS affected_rows;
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
    DELETE e
      FROM `expense` e
     WHERE e.company_id = p_company_id
       AND e.id = p_id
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `delete_fuel_expense` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_fuel_expense`(
    IN p_company_id INT,
    IN p_id BIGINT
)
BEGIN
    DELETE e
      FROM `expense` e
      JOIN `fuel_expense` f
        ON f.company_id = e.company_id
       AND f.id = e.id
     WHERE e.company_id = p_company_id
       AND e.id = p_id;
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
/*!50003 DROP PROCEDURE IF EXISTS `delete_incident_expense` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_incident_expense`(
    IN p_company_id INT,
    IN p_id BIGINT
)
BEGIN
    DELETE e
      FROM `expense` e
      JOIN `incident_expense` i
        ON i.company_id = e.company_id
       AND i.id = e.id
     WHERE e.company_id = p_company_id
       AND e.id = p_id;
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
    DECLARE v_affected INT DEFAULT 0;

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

    SET v_affected = ROW_COUNT();

    COMMIT;

    SELECT v_affected AS affected_rows;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `delete_maintenance_expense` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_maintenance_expense`(
    IN p_company_id INT,
    IN p_id BIGINT
)
BEGIN
    DELETE e
      FROM `expense` e
      JOIN `maintenance_expense` m
        ON m.company_id = e.company_id
       AND m.id = e.id
     WHERE e.company_id = p_company_id
       AND e.id = p_id;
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
    DECLARE v_affected INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    DELETE FROM permission
    WHERE company_id = p_company_id
      AND role_id = p_id;

    DELETE FROM role
    WHERE company_id = p_company_id
      AND id = p_id;

    SET v_affected = ROW_COUNT();

    COMMIT;

    SELECT v_affected AS affected_rows;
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
/*!50003 DROP PROCEDURE IF EXISTS `delete_salary_expense` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_salary_expense`(
    IN p_company_id INT,
    IN p_id BIGINT
)
BEGIN
    DELETE e
      FROM `expense` e
      JOIN `salary_expense` s
        ON s.company_id = e.company_id
       AND s.id = e.id
     WHERE e.company_id = p_company_id
       AND e.id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `delete_sms_device` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_sms_device`(
    IN p_company_id INT,
    IN p_id INT
)
BEGIN
    DELETE FROM sms_device
     WHERE company_id = p_company_id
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
    DECLARE v_affected INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    DELETE FROM user
    WHERE company_id = p_company_id
      AND id = p_id;

    SET v_affected = ROW_COUNT();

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

    SELECT v_affected AS affected_rows;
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
        m.completed_date,
        m.amount
      FROM `custom_transport` m
     WHERE m.company_id = p_company_id
       AND m.completed_date IS NOT NULL
       AND (p_vehicle_id IS NULL OR m.vehicle_id = p_vehicle_id)
       AND (p_driver_id IS NULL OR m.driver_id = p_driver_id);

    SELECT
        id,
        vehicle_id,
        driver_id,
        completed_date,
        amount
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
          AND pp.payment_date < CURRENT_DATE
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
            (
                SELECT COALESCE(SUM(pe.percentage), 0)
                FROM periodic_exemption pe
                WHERE pe.company_id = pa.company_id
                  AND pe.student_id = pa.student_id
                  AND pa.payment_date BETWEEN pe.start_date AND pe.end_date
            ) AS periodic_percentage,
            (
                SELECT COALESCE(SUM(se.percentage), 0)
                FROM specific_exemption se
                WHERE se.company_id = pa.company_id
                  AND se.student_id = pa.student_id
                  AND se.payment_period_id = pa.payment_period_id
            ) AS specific_percentage
        FROM periods_applied pa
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
    IN p_search VARCHAR(50),
    IN p_search_by INT,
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
       AND (p_search IS NULL OR
            CASE p_search_by
                WHEN 1 THEN p.name
                WHEN 2 THEN p.last_name
                WHEN 3 THEN p.identity_document
            END LIKE CONCAT('%', p_search, '%'));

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
       AND e.id = p_id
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
        e.amount,
        e.`description`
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
        e.amount,
        e.`description`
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
        e.amount,
        e.`description`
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
        e.amount,
        e.`description`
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
        p.amount,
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
        ppr.start_date,
        ppr.amount,
        ppr.days_to_next_payment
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
        m.amount,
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
        scheduled_date,
        amount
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
        e.amount,
        e.`description`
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
/*!50003 DROP PROCEDURE IF EXISTS `get_sms_devices` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_sms_devices`(
    IN p_company_id INT,
    IN p_is_enabled TINYINT(1),
    IN p_page       INT,
    IN p_page_size  INT
)
BEGIN
    DECLARE v_offset INT DEFAULT 0;
    DECLARE v_limit  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_sms_devices;
        RESIGNAL;
    END;

    SET p_page      = GREATEST(COALESCE(p_page, 1), 1);
    SET p_page_size = GREATEST(COALESCE(p_page_size, 1), 1);
    SET v_offset    = (p_page - 1) * p_page_size;
    SET v_limit     = p_page_size;

    DROP TEMPORARY TABLE IF EXISTS tmp_sms_devices;

    CREATE TEMPORARY TABLE tmp_sms_devices AS
    SELECT id, description, (token IS NOT NULL) AS is_linked, is_enabled, last_sms_at
      FROM `sms_device`
     WHERE company_id = p_company_id
       AND (p_is_enabled IS NULL OR is_enabled = p_is_enabled);

    SELECT * FROM tmp_sms_devices ORDER BY id ASC LIMIT v_offset, v_limit;

    SELECT COUNT(*) AS total_count FROM tmp_sms_devices;

    DROP TEMPORARY TABLE IF EXISTS tmp_sms_devices;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_sms_device_by_credentials` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_sms_device_by_credentials`(
    IN p_id INT,
    IN p_token CHAR(16) CHARACTER SET ascii COLLATE ascii_bin
)
BEGIN
    -- El token se declara ascii_bin igual que la columna: con el cotejamiento normal no distinguiría mayúsculas de minúsculas.
    SELECT company_id, is_enabled
      FROM sms_device
     WHERE id = p_id
       AND token = p_token;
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
        e.payment_period_id,
        e.percentage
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
    IN p_search VARCHAR(50),
    IN p_search_by INT,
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
       AND (p_search IS NULL OR
            CASE p_search_by
                WHEN 1 THEN s.name
                WHEN 2 THEN s.last_name
                WHEN 3 THEN s.identity_document
            END LIKE CONCAT('%', p_search, '%'))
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
/*!50003 DROP PROCEDURE IF EXISTS `get_system_configuration` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_system_configuration`()
BEGIN
    SELECT api_url
      FROM system_configuration
     WHERE id = 1;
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
    IN p_search VARCHAR(50),
    IN p_search_by INT,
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
      AND (p_search IS NULL OR
           CASE p_search_by
               WHEN 1 THEN p.name
               WHEN 2 THEN p.last_name
               WHEN 3 THEN p.identity_document
           END LIKE CONCAT('%', p_search, '%'));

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
    IN p_search VARCHAR(50),
    IN p_search_by INT,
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
       AND (p_search IS NULL OR
            CASE p_search_by
                WHEN 1 THEN v.license_plate
                WHEN 2 THEN v.make
                WHEN 3 THEN v.model
            END LIKE CONCAT('%', p_search, '%'));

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

    -- Serializa las altas de la empresa: sin esto, MAX(id) ... FOR UPDATE concurrentes toman el mismo gap lock y chocan al insertar (deadlock).
    SELECT id INTO @company_lock FROM `company` WHERE id = p_company_id FOR UPDATE;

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

    -- Serializa las altas de la empresa: sin esto, MAX(id) ... FOR UPDATE concurrentes toman el mismo gap lock y chocan al insertar (deadlock).
    SELECT id INTO @company_lock FROM `company` WHERE id = p_company_id FOR UPDATE;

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

    -- Serializa las altas de la empresa: sin esto, MAX(id) ... FOR UPDATE concurrentes toman el mismo gap lock y chocan al insertar (deadlock).
    SELECT id INTO @company_lock FROM `company` WHERE id = p_company_id FOR UPDATE;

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

    -- Serializa las altas de la empresa: sin esto, MAX(id) ... FOR UPDATE concurrentes toman el mismo gap lock y chocan al insertar (deadlock).
    SELECT id INTO @company_lock FROM `company` WHERE id = p_company_id FOR UPDATE;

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

    -- Serializa las altas de la empresa: sin esto, MAX(id) ... FOR UPDATE concurrentes toman el mismo gap lock y chocan al insertar (deadlock).
    SELECT id INTO @company_lock FROM `company` WHERE id = p_company_id FOR UPDATE;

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

    -- Serializa las altas de la empresa: sin esto, MAX(id) ... FOR UPDATE concurrentes toman el mismo gap lock y chocan al insertar (deadlock).
    SELECT id INTO @company_lock FROM `company` WHERE id = p_company_id FOR UPDATE;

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

    -- Serializa las altas de la empresa: sin esto, MAX(id) ... FOR UPDATE concurrentes toman el mismo gap lock y chocan al insertar (deadlock).
    SELECT id INTO @company_lock FROM `company` WHERE id = p_company_id FOR UPDATE;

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

    -- Serializa las altas de la empresa: sin esto, MAX(id) ... FOR UPDATE concurrentes toman el mismo gap lock y chocan al insertar (deadlock).
    SELECT id INTO @company_lock FROM `company` WHERE id = p_company_id FOR UPDATE;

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

    -- La misma referencia guardada al mismo tiempo desde otra empresa: se responde como referencia ya usada.
    DECLARE EXIT HANDLER FOR 1062
    BEGIN
        ROLLBACK;
        SELECT -1 AS new_id;
    END;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- Serializa las altas de la empresa: sin esto, MAX(id) ... FOR UPDATE concurrentes toman el mismo gap lock y chocan al insertar (deadlock).
    -- También hace que la revisión de la referencia vea las altas que terminaron mientras esperaba.
    SELECT id INTO @company_lock FROM `company` WHERE id = p_company_id FOR UPDATE;

    IF p_receipt_reference IS NOT NULL THEN
        SELECT
            (SELECT COUNT(*) FROM `payment_receipt_reference` WHERE receipt_reference = p_receipt_reference)
          + (SELECT COUNT(*) FROM `payment_request`           WHERE receipt_reference = p_receipt_reference)
          INTO v_exists;
    END IF;

    IF v_exists > 0 THEN
        ROLLBACK;
        SELECT -1 AS new_id;
    ELSE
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

    -- Serializa las altas de la empresa: sin esto, MAX(id) ... FOR UPDATE concurrentes toman el mismo gap lock y chocan al insertar (deadlock).
    SELECT id INTO @company_lock FROM `company` WHERE id = p_company_id FOR UPDATE;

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

    -- La misma referencia guardada al mismo tiempo desde otra empresa: se responde como referencia ya usada.
    DECLARE EXIT HANDLER FOR 1062
    BEGIN
        ROLLBACK;
        SELECT -1 AS new_id;
    END;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET p_receipt_reference = NULLIF(TRIM(p_receipt_reference), '');

    START TRANSACTION;

    -- Serializa las altas de la empresa: sin esto, MAX(id) ... FOR UPDATE concurrentes toman el mismo gap lock y chocan al insertar (deadlock).
    -- También hace que la revisión de la referencia vea las altas que terminaron mientras esperaba.
    SELECT id INTO @company_lock FROM `company` WHERE id = p_company_id FOR UPDATE;

    IF p_receipt_reference IS NOT NULL THEN
        SELECT
            (SELECT COUNT(*) FROM `payment_receipt_reference` WHERE receipt_reference = p_receipt_reference)
          + (SELECT COUNT(*) FROM `payment_request`           WHERE receipt_reference = p_receipt_reference)
          INTO v_exists;
    END IF;

    IF v_exists > 0 THEN
        ROLLBACK;
        SELECT -1 AS new_id;
    ELSE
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

    -- Serializa las altas de la empresa: sin esto, MAX(id) ... FOR UPDATE concurrentes toman el mismo gap lock y chocan al insertar (deadlock).
    SELECT id INTO @company_lock FROM `company` WHERE id = p_company_id FOR UPDATE;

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

    -- Serializa las altas de la empresa: sin esto, MAX(id) ... FOR UPDATE concurrentes toman el mismo gap lock y chocan al insertar (deadlock).
    SELECT id INTO @company_lock FROM `company` WHERE id = p_company_id FOR UPDATE;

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

    -- Serializa las altas de la empresa: sin esto, MAX(id) ... FOR UPDATE concurrentes toman el mismo gap lock y chocan al insertar (deadlock).
    SELECT id INTO @company_lock FROM `company` WHERE id = p_company_id FOR UPDATE;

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

    -- Serializa las altas de la empresa: sin esto, MAX(id) ... FOR UPDATE concurrentes toman el mismo gap lock y chocan al insertar (deadlock).
    SELECT id INTO @company_lock FROM `company` WHERE id = p_company_id FOR UPDATE;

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
/*!50003 DROP PROCEDURE IF EXISTS `insert_sms_device` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_sms_device`(
    IN p_company_id INT,
    IN p_description VARCHAR(50),
    IN p_random_digits CHAR(10)
)
BEGIN
    DECLARE v_validity_seconds INT DEFAULT 180;
    DECLARE v_id INT;
    DECLARE v_link_code CHAR(10);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    INSERT INTO sms_device (company_id, description)
    VALUES (p_company_id, p_description);

    -- El código lleva la empresa, el dispositivo y los dígitos aleatorios que falten para completar 10.
    SET v_id = LAST_INSERT_ID();
    SET v_link_code = LEFT(CONCAT(p_company_id, v_id, p_random_digits), 10);

    UPDATE sms_device
       SET link_code = v_link_code,
           link_code_expires_at = NOW() + INTERVAL v_validity_seconds SECOND
     WHERE id = v_id;

    COMMIT;

    SELECT v_id               AS new_id,
           v_link_code        AS link_code,
           v_validity_seconds AS expires_in_seconds;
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

    -- Serializa las altas de la empresa: sin esto, MAX(id) ... FOR UPDATE concurrentes toman el mismo gap lock y chocan al insertar (deadlock).
    SELECT id INTO @company_lock FROM `company` WHERE id = p_company_id FOR UPDATE;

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

    -- Serializa las altas de la empresa: sin esto, MAX(id) ... FOR UPDATE concurrentes toman el mismo gap lock y chocan al insertar (deadlock).
    SELECT id INTO @company_lock FROM `company` WHERE id = p_company_id FOR UPDATE;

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

    -- Serializa las altas de la empresa: sin esto, MAX(id) ... FOR UPDATE concurrentes toman el mismo gap lock y chocan al insertar (deadlock).
    SELECT id INTO @company_lock FROM `company` WHERE id = p_company_id FOR UPDATE;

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

    -- Serializa las altas de la empresa: sin esto, MAX(id) ... FOR UPDATE concurrentes toman el mismo gap lock y chocan al insertar (deadlock).
    SELECT id INTO @company_lock FROM `company` WHERE id = p_company_id FOR UPDATE;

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

    -- Serializa las altas de la empresa: sin esto, MAX(id) ... FOR UPDATE concurrentes toman el mismo gap lock y chocan al insertar (deadlock).
    SELECT id INTO @company_lock FROM `company` WHERE id = p_company_id FOR UPDATE;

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

    -- Serializa las altas de la empresa: sin esto, MAX(id) ... FOR UPDATE concurrentes toman el mismo gap lock y chocan al insertar (deadlock).
    SELECT id INTO @company_lock FROM `company` WHERE id = p_company_id FOR UPDATE;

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
/*!50003 DROP PROCEDURE IF EXISTS `link_sms_device` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `link_sms_device`(
    IN p_link_code CHAR(10),
    IN p_token CHAR(16) CHARACTER SET ascii COLLATE ascii_bin
)
BEGIN
    DECLARE v_id INT;
    DECLARE v_company_id INT;
    DECLARE v_token CHAR(16) CHARACTER SET ascii COLLATE ascii_bin;
    DECLARE v_is_enabled TINYINT(1);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- Bloquea la fila: si el mismo código llega dos veces a la vez, solo una llamada lo encuentra.
    SELECT id, company_id, token, is_enabled
      INTO v_id, v_company_id, v_token, v_is_enabled
      FROM sms_device
     WHERE link_code = p_link_code
       AND link_code_expires_at > NOW()
       FOR UPDATE;

    IF v_id IS NOT NULL THEN
        IF v_token IS NULL THEN
            SET v_token = p_token;
            SET v_is_enabled = 1;
        END IF;

        UPDATE sms_device
           SET link_code = NULL,
               link_code_expires_at = NULL,
               token = v_token,
               is_enabled = v_is_enabled
         WHERE id = v_id;
    END IF;

    COMMIT;

    IF v_id IS NOT NULL THEN
        SELECT v_id         AS id,
               v_company_id AS company_id,
               v_token      AS token,
               v_is_enabled AS is_enabled;
    END IF;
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
          JOIN `company` c
            ON c.id        = pr.company_id
           AND c.is_active = 1
          JOIN `message_extraction_result` mer
            ON mer.company_id = pr.company_id
           AND mer.reference  = pr.receipt_reference
           AND mer.amount     = pr.amount
           SET pr.is_validated = 1
         WHERE pr.is_validated = 0;

        SET v_matched_count = ROW_COUNT();

        DELETE mer FROM `message_extraction_result` mer
          JOIN `company` c
            ON c.id        = mer.company_id
           AND c.is_active = 1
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
/*!50003 DROP PROCEDURE IF EXISTS `renew_sms_device_link_code` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `renew_sms_device_link_code`(
    IN p_company_id INT,
    IN p_id INT,
    IN p_random_digits CHAR(10)
)
BEGIN
    DECLARE v_validity_seconds INT DEFAULT 180;
    DECLARE v_link_code CHAR(10);

    SET v_link_code = LEFT(CONCAT(p_company_id, p_id, p_random_digits), 10);

    UPDATE sms_device
       SET link_code = v_link_code,
           link_code_expires_at = NOW() + INTERVAL v_validity_seconds SECOND
     WHERE company_id = p_company_id
       AND id = p_id;

    -- Sin filas cuando el dispositivo no existe o es de otra empresa.
    SELECT v_link_code        AS link_code,
           v_validity_seconds AS expires_in_seconds
      FROM sms_device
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
                     ORDER BY pr.start_date DESC, pr.id DESC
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
    DECLARE v_affected INT DEFAULT 0;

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

    SET v_affected = ROW_COUNT();

    COMMIT;

    SELECT v_affected AS affected_rows;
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
    DECLARE v_affected INT DEFAULT 0;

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

    SET v_affected = ROW_COUNT();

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

    SELECT v_affected AS affected_rows;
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
    UPDATE `expense` e
       SET e.`date` = p_date,
           e.amount = p_amount,
           e.`description` = p_description
     WHERE e.company_id = p_company_id
       AND e.id = p_id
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
    DECLARE v_affected INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    UPDATE `expense` e
      JOIN `fuel_expense` f
        ON f.company_id = e.company_id
       AND f.id = e.id
       SET e.`date` = p_date,
           e.amount = p_amount,
           e.`description` = p_description
     WHERE e.company_id = p_company_id
       AND e.id = p_id;

    UPDATE `fuel_expense`
       SET vehicle_id = p_vehicle_id,
           driver_id = p_driver_id,
           liters = p_liters
     WHERE company_id = p_company_id
       AND id = p_id;

    SET v_affected = ROW_COUNT();

    COMMIT;

    SELECT v_affected AS affected_rows;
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
    DECLARE v_affected INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    UPDATE `expense` e
      JOIN `incident_expense` i
        ON i.company_id = e.company_id
       AND i.id = e.id
       SET e.`date` = p_date,
           e.amount = p_amount,
           e.`description` = p_description
     WHERE e.company_id = p_company_id
       AND e.id = p_id;

    UPDATE `incident_expense`
       SET incident_id = p_incident_id
     WHERE company_id = p_company_id
       AND id = p_id;

    SET v_affected = ROW_COUNT();

    COMMIT;

    SELECT v_affected AS affected_rows;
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
    DECLARE v_affected INT DEFAULT 0;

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

    SET v_affected = ROW_COUNT();

    COMMIT;

    SELECT v_affected AS affected_rows;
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
    DECLARE v_affected INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    UPDATE `expense` e
      JOIN `maintenance_expense` m
        ON m.company_id = e.company_id
       AND m.id = e.id
       SET e.`date` = p_date,
           e.amount = p_amount,
           e.`description` = p_description
     WHERE e.company_id = p_company_id
       AND e.id = p_id;

    UPDATE `maintenance_expense`
       SET maintenance_id = p_maintenance_id
     WHERE company_id = p_company_id
       AND id = p_id;

    SET v_affected = ROW_COUNT();

    COMMIT;

    SELECT v_affected AS affected_rows;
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
    DECLARE v_affected INT DEFAULT 0;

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

    SET v_affected = ROW_COUNT();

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

    SELECT v_affected AS affected_rows;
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
    -- Misma regla que insert_payment_period_request: el inicio debe ser la fecha del ultimo periodo, para no dejar dias sin cobrar.
    -- Sin SELECT ... INTO: contaria como fila afectada y la API responderia 204 aunque no se actualice nada.
    IF NOT EXISTS (
        SELECT 1
          FROM `payment_period`
         WHERE company_id = p_company_id
           AND request_id = p_id
         LIMIT 1
    ) AND p_start_date = IFNULL((
        SELECT MAX(payment_date)
          FROM `payment_period`
         WHERE company_id = p_company_id
    ), p_start_date) THEN
        UPDATE `payment_period_request`
           SET amount = p_amount,
               start_date = p_start_date,
               days_to_next_payment = p_days_to_next_payment
         WHERE company_id = p_company_id
           AND id = p_id;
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
    DECLARE v_affected INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    UPDATE `expense` e
      JOIN `salary_expense` s
        ON s.company_id = e.company_id
       AND s.id = e.id
       SET e.`date` = p_date,
           e.amount = p_amount,
           e.`description` = p_description
     WHERE e.company_id = p_company_id
       AND e.id = p_id;

    UPDATE `salary_expense`
       SET employee_id = p_employee_id
     WHERE company_id = p_company_id
       AND id = p_id;

    SET v_affected = ROW_COUNT();

    COMMIT;

    SELECT v_affected AS affected_rows;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_sms_device` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_sms_device`(
    IN p_company_id INT,
    IN p_id INT,
    IN p_description VARCHAR(50),
    IN p_is_enabled TINYINT(1)
)
BEGIN
    -- Sin token el dispositivo aún no se ha vinculado: se queda deshabilitado.
    UPDATE sms_device
       SET description = p_description,
           is_enabled = IF(token IS NULL, 0, p_is_enabled)
     WHERE company_id = p_company_id
       AND id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_sms_device_last_sms` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_sms_device_last_sms`(
    IN p_id INT
)
BEGIN
    UPDATE sms_device
       SET last_sms_at = NOW()
     WHERE id = p_id;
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
    DECLARE v_affected INT DEFAULT 0;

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

    SET v_affected = ROW_COUNT();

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

    SELECT v_affected AS affected_rows;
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
    DECLARE v_reference_in_use INT DEFAULT 0;
    DECLARE v_approval_error TEXT DEFAULT NULL;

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
            approval: BEGIN
                DECLARE EXIT HANDLER FOR SQLEXCEPTION
                    GET DIAGNOSTICS CONDITION 1 v_approval_error = MESSAGE_TEXT;

                CALL approve_payment_request(p_company_id, p_id, v_new_payment_id);
            END;
        END IF;

        -- Referencia ya usada en otro pago: la solicitud queda pendiente, con o sin aprobacion automatica.
        SELECT COUNT(*) INTO v_reference_in_use
          FROM `payment_request` pr
          JOIN `payment_receipt_reference` prr
            ON prr.receipt_reference = pr.receipt_reference
         WHERE pr.company_id = p_company_id
           AND pr.id = p_id;

        IF v_reference_in_use > 0 THEN
            UPDATE `payment_request`
               SET is_validated = 0
             WHERE company_id = p_company_id
               AND id = p_id;
        END IF;
    END IF;

    SELECT v_rows_updated     AS affected_rows,
           v_reference_in_use AS reference_in_use,
           v_approval_error   AS approval_error;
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

-- Dump completed on 2026-12-29 15:06:09
