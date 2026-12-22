-- Fase 0: limpia todos los datos operativos de buslogix y carga la semilla base.
-- NO modifica estructura ni procedimientos. Conserva maintenance_type, incident_type y resource.
SET FOREIGN_KEY_CHECKS = 0;

DELETE FROM payment_receipt_reference;
DELETE FROM payment_request;
DELETE FROM payment;
DELETE FROM message_extraction_failure;
DELETE FROM message_extraction_result;
DELETE FROM specific_exemption;
DELETE FROM periodic_exemption;
DELETE FROM vacation;
DELETE FROM payment_period;
DELETE FROM payment_period_request;
DELETE FROM fuel_expense;
DELETE FROM maintenance_expense;
DELETE FROM salary_expense;
DELETE FROM incident_expense;
DELETE FROM expense;
DELETE FROM scheduled_custom_transport;
DELETE FROM custom_transport;
DELETE FROM scheduled_maintenance;
DELETE FROM maintenance;
DELETE FROM incident;
DELETE FROM contact;
DELETE FROM student;
DELETE FROM route;
DELETE FROM grade;
DELETE FROM vehicle;
DELETE FROM salary;
DELETE FROM driver;
DELETE FROM employee;
DELETE FROM critical_process_user;
DELETE FROM user;
DELETE FROM permission;
DELETE FROM role;
DELETE FROM personal_data;
DELETE FROM email_sender;
DELETE FROM email_account;
DELETE FROM whatsapp_account;
DELETE FROM company;

SET FOREIGN_KEY_CHECKS = 1;

ALTER TABLE company AUTO_INCREMENT = 1;

-- Catálogo de recursos: completar el faltante (WHATSAPP_ACCOUNT = 26) según Common/Auth/Resources.cs
INSERT INTO resource (id, description)
SELECT 26, 'WHATSAPP_ACCOUNT' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM resource WHERE id = 26);

-- Empresas
INSERT INTO company (id, name, phone_number, email, is_active, auto_approval_enabled) VALUES
 (1, 'Empresa A', '22223333', 'empresa.a@test.local', 1, 0),
 (2, 'Empresa B', '22224444', 'empresa.b@test.local', 1, 0);

-- Roles
INSERT INTO role (company_id, id, description) VALUES
 (1, 1, 'Admin'),
 (1, 2, 'Operador'),
 (1, 3, 'Lector'),
 (1, 4, 'SinPermisos'),
 (2, 1, 'Admin');

-- Permisos
-- Recursos de modo único: DEBTOR(21) y PAYMENT_REQUEST(22) solo lectura; PAYMENT_APPROVAL(23) solo escritura.
-- Admin A, Operador A y Admin B: escritura en todo (respetando modos únicos)
INSERT INTO permission (company_id, role_id, resource_id, is_editable)
SELECT c.company_id, c.role_id, r.id, CASE WHEN r.id IN (21, 22) THEN 0 ELSE 1 END
FROM resource r
CROSS JOIN (SELECT 1 company_id, 1 role_id UNION ALL SELECT 1, 2 UNION ALL SELECT 2, 1) c;

-- Lector A: lectura en todo (PAYMENT_APPROVAL no tiene modo lectura → se omite)
INSERT INTO permission (company_id, role_id, resource_id, is_editable)
SELECT 1, 3, r.id, 0 FROM resource r WHERE r.id <> 23;

-- SinPermisos A: sin filas

-- Datos personales y usuarios (contraseñas fijadas por SQL, máx. 10 caracteres)
INSERT INTO personal_data (company_id, id, identity_document, name, last_name, address, phone_number, email) VALUES
 (1, 1, '100000001', 'Ana',    'Administradora', 'San José', '88880001', 'admin.a@test.local'),
 (1, 2, '100000002', 'Oscar',  'Operador',       'San José', '88880002', 'operador.a@test.local'),
 (1, 3, '100000003', 'Luis',   'Lector',         'San José', '88880003', 'lector.a@test.local'),
 (1, 4, '100000004', 'Sara',   'Sinrol',         'San José', '88880004', 'sinrol.a@test.local'),
 (2, 1, '200000001', 'Bruno',  'Administrador',  'Heredia',  '88880101', 'admin.b@test.local');

INSERT INTO user (company_id, id, username, password, role_id, is_active) VALUES
 (1, 1, 'admin_a',    'Admin123', 1, 1),
 (1, 2, 'operador_a', 'Oper123',  2, 1),
 (1, 3, 'lector_a',   'Lector123', 3, 1),
 (1, 4, 'sinrol_a',   'Sinrol123', 4, 1),
 (2, 1, 'admin_b',    'AdminB123', 1, 1);

INSERT INTO critical_process_user (company_id, user_id) VALUES
 (1, 1),
 (2, 1);
