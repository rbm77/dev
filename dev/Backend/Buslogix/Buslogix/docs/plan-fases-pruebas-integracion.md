# Buslogix — Plan de ejecución de pruebas de integración por fases

> Documento de control para ejecutar `casos-de-prueba-integracion.md` por fases y poder retomar en otra sesión.
> Los casos se marcan `[x]` en `casos-de-prueba-integracion.md` y el resumen se lleva en la §36 de ese archivo.

## Reglas acordadas

1. **No se inicia una fase sin aprobación explícita** del usuario.
2. **Si un caso falla**: detenerse en ese caso, corregir el código, mostrar el cambio y **pedir aprobación** antes de continuar. No se pasa al siguiente caso con uno fallido.
3. **Casos ⚠️** (defecto ya anticipado en el documento): si se confirma el defecto, **solo se anota** (no se detiene ni se corrige).
4. **Base de datos**: se pueden cambiar o borrar datos libremente (es BD de prueba). Cambiar la **estructura de tablas o los procedimientos** requiere aprobación.
5. **Simular a un usuario real** desde el frontend (Playwright + Chromium), salvo los casos que el documento pide por API (disparadores, webhook, llamadas directas). Verificar siempre en las capas que apliquen: UI, HTTP, filas en MySQL y log.
6. **Sin integraciones externas**: no se llama a Anthropic/Claude, Meta/WhatsApp, Gmail ni a la app Android. Todo lo que dependa de ellas queda en el bloque final y **no se ejecuta**.
   - `LlmFallback:ApiKey` se configura con una clave **falsa** (solo para que el backend arranque). No se ejecuta ningún caso que pueda llegar a la IA.
   - Antes de disparar `poll` u otros endpoints periódicos, verificar que **no haya cuentas de correo activas**.
   - No se registran tokens reales de WhatsApp.
7. Los scripts de prueba van en `c:\Workspace\dev\e2e\`. No se incluyen en commits.
8. Las claves de servicio de prueba se configuran en `appsettings.Development.json`, no en `appsettings.json`.

---

## Fases a ejecutar (265 casos)

### Fase 0 — Entorno
- R1: MySQL 8 con `dev/Database/Schemas/*.sql` (tablas + `buslogix_routines.sql`).
- R2: datos semilla: `resource` (26), `maintenance_type`, `incident_type`, empresas A y B, roles, usuarios, `critical_process_user`.
- R3: backend con perfil `https` (`https://localhost:7108`) y certificado de desarrollo confiable.
- R4: frontend (`npm run dev`) con `API_BASE_URL=https://localhost:7108` (y `NODE_EXTRA_CA_CERTS` si hace falta).
- R5: JWT (ya configurado).
- R6: 7 `ServiceApiKeys` con valores distintos.
- `LlmFallback:ApiKey` con clave falsa; `WhatsApp:VerifyToken` y `WhatsApp:AppSecret` con valores de prueba locales.
- R12: acceso a `Logs/` y cliente MySQL.
- Instalar Playwright + Chromium en `dev/e2e/`.

### Fase 1 — SETUP + AUTH (18)
SETUP-01..03, AUTH-01..15.

### Fase 2 — SEC + COMP + CRIT (30)
SEC-01..18, COMP-01..04, CRIT-01..08.
- COMP-04: solo incisos (a), (b), (c), (e). El inciso (d) (bot de WhatsApp y correo) queda en el bloque externo.
- SEC-16: verificar antes que no haya cuentas de correo activas.

### Fase 3 — USR + ROL (28)
USR-01..17, ROL-01..11.

### Fase 4 — EMPL + VEH + RUT/GRD + EST (39)
EMPL-01..14, VEH-01..05, RUT-01..04, GRD-01..02, EST-01..14.

### Fase 5 — MANT + INC + TRE + GAS (30)
MANT-01..10, INC-01..05, TRE-01..06, GAS-01..09.

### Fase 6 — PER + VAC + EXO (27)
PER-01..17, VAC-01..04, EXO-01..06.

### Fase 7 — PAG + SOL + MOR (34)
PAG-01..12, SOL-01..11, MOR-01..11 (sin MOR-12, que depende de E2E-01).
- Las solicitudes de pago se crean por SQL (`insert_payment_request`), no por WhatsApp.

### Fase 8 — Procesos automáticos internos (39)
- INT-01..07: solo guardar en BD. No hay conexión IMAP ni a Meta.
- SMS-01, 02, 05, 06, 07, 08, 09, 12, 13, 15: solo mensajes que reconoce el regex.
- EXT-01..06: en EXT-01 se omite el "texto basura" porque iría a la IA.
- MATCH-01, 03, 04, 05, 06, 07, 08, 09.
- AUTO-01..04.
- WA-01..04: verificación del webhook, firma inválida, JSON inválido y número no registrado. No se le envía nada a Meta.

### Fase 9 — UI + LOG + CONC + E2E-06 (20)
UI-01..11, LOG-01..04, CONC-01..04, E2E-06.
- Va al final porque detiene MySQL y reinicia el backend.
- LOG-04 y CONC-02: verificar antes que no haya cuentas de correo activas.

---

## Bloque externo — NO se ejecuta (56 casos)

| Dependencia | Casos |
|---|---|
| Anthropic / Claude (R7) | SMS-03, SMS-04, SMS-10, SMS-11, SMS-14 |
| Gmail / IMAP (R10) | MAIL-01..11 |
| WhatsApp / Meta (R8, R9) | MATCH-02, WA-05..29 |
| Flujos completos | E2E-01..05, E2E-07, MOR-12 |
| App Android (R11) | AND-01..07 |
| Parcial | COMP-04 inciso (d) |

---

## Estado actual

| Campo | Valor |
|---|---|
| Fase en curso | Fase 2 completada — esperando aprobación para iniciar la Fase 3 |
| Último caso ejecutado | CRIT-08 |
| Falla abierta | Ninguna (las 2 fallas de la Fase 2 se corrigieron con aprobación) |
| Bloqueado por | Aprobación del usuario |
| Para retomar | Fase 3: USR-01..17, ROL-01..11 |

### Cómo levantar el entorno (para retomar)

1. MySQL: servicio `MySQL80` (root / 1234, BD `buslogix`). Cliente: `C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe`.
2. Backend (PowerShell), con clave de IA falsa y la URL de Anthropic apuntando a un puerto local cerrado (no hay llamadas externas):
   ```powershell
   $env:LlmFallback__ApiKey="fake-key-no-external-calls"; $env:ANTHROPIC_BASE_URL="http://127.0.0.1:9"
   cd c:\Workspace\dev\Backend\Buslogix\Buslogix; dotnet run --launch-profile https
   ```
3. Frontend (PowerShell):
   ```powershell
   $env:NODE_EXTRA_CA_CERTS="c:\Workspace\dev\e2e\devcert.pem"; cd c:\Workspace\dev\Frontend; npm run dev
   ```
   Si `next dev` se detiene con el aviso de vulnerabilidad, se vuelve a ejecutar antes de 5 minutos y continúa.
4. Playwright: `cd c:\Workspace\dev\e2e; node <script>.mjs` (Chromium ya instalado).

### Notas de la Fase 0

- **BD existente reutilizada** (no se recreó). Se comparó contra `dev/Database/Schemas`: tablas y las 149 rutinas son **idénticas**.
- Respaldo previo: `dev/e2e/backup/buslogix-antes-pruebas.sql`.
- Datos limpiados y semilla cargada con `dev/e2e/sql/00-limpiar-y-sembrar.sql`.
- **Hallazgo para SETUP-01**: `resource` tenía **25** filas; faltaba `WHATSAPP_ACCOUNT` (id 26). Se agregó en la semilla (dato, no estructura).
- `maintenance_type` / `incident_type` tienen descripciones en inglés (Preventive, Accident...); los ids coinciden con `Enums.cs`.
- Certificado de desarrollo **no** marcado como confiable en Windows (requiere un diálogo del sistema). Se exportó su parte pública a `dev/e2e/devcert.pem` para Node.
- Archivos de configuración modificados (**no hacer commit**): `appsettings.Development.json` (claves de prueba) y `dev/Frontend/.env.local` (`API_BASE_URL=https://localhost:7108`).
- `next dev` muestra un aviso de vulnerabilidad de Next.js 16.4.0 y recomienda actualizar. **No se actualizó** (decisión pendiente del usuario).

### Avance por fase

| Fase | Estado | OK | Falló | ⚠️ confirmados |
|---|---|---|---|---|
| 0 Entorno | Completada | — | — | — |
| 1 SETUP + AUTH | Completada | 14 | 0 | 4 (AUTH-04, 12, 14, 15) |
| 2 SEC + COMP + CRIT | Completada | 25 | 1 (SEC-09, corregido) + hallazgo TriggerWorker (corregido) | 5 (SEC-05, SEC-18, COMP-04 a/e, CRIT-05, CRIT-08); CRIT-07 no reproducido |
| 3 USR + ROL | Pendiente | | | |
| 4 EMPL + VEH + RUT/GRD + EST | Pendiente | | | |
| 5 MANT + INC + TRE + GAS | Pendiente | | | |
| 6 PER + VAC + EXO | Pendiente | | | |
| 7 PAG + SOL + MOR | Pendiente | | | |
| 8 Automáticos internos | Pendiente | | | |
| 9 UI + LOG + CONC + E2E-06 | Pendiente | | | |

### Datos de prueba creados (ids)

Empresa A (creados en SETUP-03 desde el frontend con `admin_a`):

| Entidad | id | Datos |
|---|---|---|
| route | 1 | Ruta Norte |
| route | 2 | Ruta Sur |
| grade | 1 | Primer grado |
| grade | 2 | Segundo grado |
| vehicle | 1 | ABC-101 Toyota Coaster 2020, 30 pasajeros |
| vehicle | 2 | ABC-102 Nissan Civilian 2019, 25 pasajeros |
| employee | 5 | Carlos Chofer Mora (300000001), **conductor** LIC-001 vence 2028-12-31 |
| employee | 6 | Ana Asistente Rojas (300000002), no conductor |
| student | 1 | Luis Uno Pérez (400000001), ruta 1, grado 1, activo |
| student | 2 | María Dos Gómez (400000002), ruta 1, grado 2, activo |
| student | 3 | Pedro Tres Vargas (400000003), ruta 2, grado 1, activo |
| student | 4 | Sofía Cuatro Solís (400000004), ruta 2, grado 2, activo |
| student | 5 | Diego Cinco Castro (**sin cédula**), ruta 1, grado 1, activo |
| student | 6 | Laura Seis Inactiva (400000006), ruta 2, grado 2, **inactivo** |

Empresa B: `admin_b` y, desde SEC-11 (creados por API con `admin_b`), route 1 "Ruta B", grade 1 "Grado B", vehicle 1 "ZZZ-999" y student 1 "Zacarías Editado Bravo Beta" (900000001). Se dejan para las pruebas de aislamiento.

Fase 2 (datos de apoyo creados por SQL en SEC-00):

| Entidad | id | Datos |
|---|---|---|
| role | 5 | SoloVehiculo (VEHICLE escritura) |
| role | 6 | SoloEstudiante (STUDENT lectura) |
| personal_data / user | 7 | `veh_a` / `Veh123`, rol 5 |
| personal_data / user | 8 | `est_a` / `Est123`, rol 6 |

Los vehículos, contactos, mantenimientos, incidentes, transportes, cuentas, reglas de cobro, periodos, pagos y solicitudes creados durante la Fase 2 se borraron al terminar cada caso. Empresa A quedó con sus datos originales (`auto_approval_enabled=0`, `is_active=1`) y críticos = `admin_a`.

Scripts de la Fase 2 (`dev/e2e/`, todos aceptan un caso inicial): `fase2-sec.mjs`, `fase2-comp.mjs`, `fase2-crit.mjs`, y `ui.mjs` (helpers de formularios, toasts y diálogos).

### Scripts de la Fase 1 (`dev/e2e/`)

- `lib.mjs`: utilidades (login, SQL, API, JWT, log).
- `fase1-setup02.mjs`, `fase1-setup03.mjs`, `fase1-auth.mjs` (acepta un caso inicial: `node fase1-auth.mjs AUTH-06`).
- Ejecutar con `$env:NODE_EXTRA_CA_CERTS="c:\Workspace\dev\e2e\devcert.pem"`.

### Credenciales de prueba

| Empresa | Usuario | Contraseña | Rol (id) | Crítico | personal_data / user id |
|---|---|---|---|---|---|
| A (1) | admin_a | Admin123 | Admin (1) | Sí | 1 |
| A (1) | operador_a | Oper123 | Operador (2) | No | 2 |
| A (1) | lector_a | Lector123 | Lector (3) | No | 3 |
| A (1) | sinrol_a | Sinrol123 | SinPermisos (4) | No | 4 |
| B (2) | admin_b | AdminB123 | Admin (1) | Sí | 1 |

Claves de servicio (`appsettings.Development.json`): `test-key-auto-approval`, `test-key-matching`, `test-key-sms`, `test-key-email`, `test-key-scheduling`, `test-key-retry`, `test-key-purge`. WhatsApp: `VerifyToken=test-verify-token`, `AppSecret=test-app-secret`.

### Fallas encontradas y cambios de código

_(caso, descripción, archivo cambiado, aprobado sí/no)_

| Caso | Descripción | Cambio propuesto | Aprobado |
|---|---|---|---|
| SEC-09 | `PUT /employees/6` (operador_a, datos válidos) → **404**, pero la BD sí se actualizó. Causa: el repositorio usa `ExecuteNonQuery` y un `CALL` reporta las filas de la última sentencia; en los procedimientos con transacción (`... COMMIT`) eso es 0. Probado con datos sin cambios: también dan 404 `PUT /employees/{id}`, `/users/{id}`, `/users/{id}/own`, `/maintenances/{id}`, `/custom-transports/{id}`. Afecta a 15 procedimientos: `update_employee`, `update_user`, `update_own_user`, `update_maintenance`, `update_custom_transport`, `update_fuel_expense`, `update_maintenance_expense`, `update_salary_expense`, `update_incident_expense`, `complete_maintenance`, `complete_custom_transport`, `delete_employee`, `delete_user`, `delete_maintenance`, `delete_custom_transport`. En la UI se muestra "El registro no existe o ya fue modificado." aunque se guardó. | Mismo patrón que ya usa `update_payment`: en cada procedimiento, `SET v_affected = ROW_COUNT()` tras la sentencia principal y `SELECT v_affected AS affected_rows` tras el `COMMIT`; en los 15 repositorios, `ExecuteScalar` en lugar de `ExecuteNonQuery`. Actualizar también `dev/Database/Schemas/buslogix_routines.sql`. | **Sí — aplicado.** Procedimientos aplicados a la BD (`dev/e2e/sql/01-fix-rowcount.sql`; copia previa en `dev/e2e/backup/buslogix_routines.antes-fix.sql`), 8 repositorios cambiados, backend reiniciado. SEC-09 re-ejecutado OK. |
| (tras SEC-16) | Los 6 endpoints de disparo responden 202, pero solo `email-ingestion/poll` escribe su resumen: `schedule`, `auto-approve`, `match-pending`, `retry-failures` y `purge-history` nunca se ejecutan. Causa: `AddHostedService(sp => new TriggerWorker(...))` usa `TryAddEnumerable` y descarta los registros repetidos del mismo tipo de implementación, así que solo queda el primer `TriggerWorker`. | `Program.cs`: registrar los 6 con `builder.Services.AddSingleton<IHostedService>(sp => new TriggerWorker(...))`. Verificado: los 6 escriben su resumen "... completed". | **Sí — aplicado** y backend reiniciado. |

Observación (no es falla, se revisará en TRE): `GET /custom-transports/pending` devuelve `amount: 0` aunque en BD está 50000.00 (el detalle sí trae el monto).

### Defectos ⚠️ confirmados (solo anotados)

| Caso | Descripción |
|---|---|
| AUTH-04 | `sinrol_a` con contraseña correcta recibe 401 "Invalid credentials." y en la UI "Usuario o contraseña incorrectos." (`TokenHandler` no genera token sin permisos). El mensaje confunde al usuario. |
| AUTH-12 | El reset genera una contraseña de 10 caracteres pero no la entrega a nadie: el bloque `if` de `UserService.ResetPassword` (líneas 66-68) está vacío. La API responde 202 sin cuerpo. El usuario queda bloqueado. |
| AUTH-14 | `POST /users/reset-password` es anónimo: cualquiera puede cambiar la contraseña de `admin_a` y dejarlo sin acceso (combinado con AUTH-12). |
| AUTH-15 | `user.password` es `varchar(10)` y se guarda en texto plano. |
| SEC-05 | Con el permiso VEHICLE quitado del rol, y luego con `operador_a` inactivo, el token anterior siguió creando vehículos desde la UI (ids 3 y 4). Los permisos viajan en el JWT y no se revisan hasta que expira (1 h). |
| SEC-18 | Clave de servicio vacía: ese servicio no puede autenticarse (401). Clave repetida entre `SmsIngestionService` y `EmailRetrievalService`: gana `EmailRetrievalService` porque la configuración se recorre en orden alfabético (no en el del archivo), y SMS recibe 403. No se valida al arrancar. |
| COMP-04 | Con Empresa A inactiva: (a) los usuarios inician sesión y escriben; (e) `match-pending` valida su solicitud. (b) `schedule` sí la omite y (c) `auto-approve` sí la omite (con la empresa activa ambos la procesan). (d) no ejecutado: externo. |
| CRIT-05 | `admin_a` puede guardar la lista sin incluirse y pierde el doble candado al instante. También se acepta una lista con solo un usuario inactivo: nadie operativo queda crítico y solo se recupera por SQL. |
| CRIT-08 | Con `admin_a` desactivado, su token vigente siguió creando y borrando vehículos (acción crítica, con log). |
| CRIT-07 (no reproducido) | Guardar la misma lista responde **204**, no 404: con `UseAffectedRows=false`, el `INSERT ... ON DUPLICATE KEY UPDATE` cuenta la fila encontrada. La UI además deshabilita "Guardar lista" si no hay cambios. |

Notas de la Fase 2: COMP-02, como AUTH-05, depende de `maxlength` (nombre 50, teléfono 12); para probar la validación de zod se forzó el valor por JS. CRIT-04: la UI permite enviar la lista vacía (muestra un aviso) y el backend la rechaza con 400 ("Revisa los datos ingresados e intenta de nuevo."). CRIT-06: id de otra empresa o inexistente → 500 genérico, con rollback.

Nota: tras AUTH-11/12 y AUTH-14 las contraseñas de `lector_a` y `admin_a` se restauraron por SQL.
