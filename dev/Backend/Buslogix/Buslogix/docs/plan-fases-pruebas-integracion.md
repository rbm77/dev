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
| Fase en curso | — (las 9 fases terminadas; 2026-12-23) |
| Último caso ejecutado | CONC-04 (OK) |
| Falla abierta | — |
| Bloqueado por | — |
| Pendiente | — (los 265 casos ejecutados; Next.js actualizado a 16.5.3) |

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

### Notas de la Fase 9 (para el cierre)

- **CONC-01 corregido solo en BD** (el usuario descartó el reintento en el backend): bloqueo por empresa en 22 procedimientos y revisión de referencia dentro de la transacción en `insert_payment` / `insert_payment_request`. Migraciones aplicadas: `e2e/sql/03-company-lock-inserts.sql`, `04-ref-check-inserts.sql`. Scripts generadores: `e2e/gen-company-lock.mjs`, `gen-ref-check.mjs`.
- CONC-02: los 2 `[ERR]` "Retry message ... I/O exception" son esperados (los fallidos basura `x`/`y` pasan al respaldo de IA, apuntado a 127.0.0.1:9); el script los excluye. auto-approve escribió 3-4 resúmenes en 5 rondas: el worker junta disparos que llegan mientras hay uno pendiente.
- CONC-03 (observación): 400 SMS con 202 y backend matado → 350 guardados y **50 perdidos** sin rastro en BD (la cola de extracción vive en memoria).
- LOG-03 OK: al arrancar quedan 30 archivos y se borran los más viejos; los archivos de prueba restantes se borraron.
- Observaciones UI/LOG: UI-02 `page=99` sin filtro muestra "Aún no hay vehículos registrados" y "Página 2 de 2"; UI-04 la página no encontrada responde HTTP 200 (`loading.tsx` empieza el streaming antes de `notFound()`); UI-05 tres `click()` en el mismo tick (solo por script) crean 3 registros; UI-09 aviso de consola `Permissions-Policy: interest-cohort`; UI-11 el INSERT termina después del timeout de 15 s del frontend (el usuario ve error pero el registro se crea; reintentar duplica); LOG-02 los errores no registran stack trace.
- Actualización de seguridad aplicada (2026-12-23, a pedido del usuario): Next.js y `eslint-config-next` 16.4.0 → **16.5.3** (versión exacta) en el checkout actual. Verificado: `tsc` y `eslint` sin errores, `next build` OK, `next dev` ya no muestra el aviso de vulnerabilidad, 35 páginas recorridas sin errores (`e2e/smoke-rutas.mjs`), `fase9-ui.mjs` y E2E-06 re-ejecutados OK. `next dev` añade por su cuenta un bloque en `dev/Frontend/AGENTS.md`. `npm audit` sigue reportando avisos en dependencias indirectas de herramientas de desarrollo (shadcn CLI, typescript-eslint, etc.), ninguno en `next`.
- CONC-04 (`e2e/fase9-conc04.mjs` + `e2e/conc04-helper.ps1`, que se ejecuta elevado: detiene e inicia `MySQL80` con archivos de señal y siempre lo deja encendido al salir): OK. MySQL detenido 38 s; mensajes controlados en la UI, backend sin reiniciar y recuperación inmediata. El SMS recibido durante la caída se pierde (solo [ERR] en el log), igual que en CONC-03.
- E2E-06 (`e2e/fase9-e2e.mjs`, acepta un paso inicial: PREP, REGLA, VACACIONES, EXONERACIONES, PAGOS, MOROSOS) en Empresa B: regla 2.000 cada 20 días con inicio hoy−40 desde la UI; 2 `schedule` → periodos 13/11, 03/12, 23/12 (el último = hoy; se detuvo ahí para no crear el futuro de MOR-09); vacaciones 01/12–05/12; periódicas Zacarías 25 % y Yolanda 10 %, específicas 50 % y 20 % en el 23/12 (sin combinar varias del mismo tipo, para no caer en MOR-07); pagos manuales Zacarías 2.000 y Xavier 1.000; solicitudes E2E601 (Yolanda 1.500) y E2E602 (Xavier 1.000) validadas y aprobadas desde la UI, E2E603 rechazada. API y UI = cálculo manual (`e2e/e2e06-calculo-manual.csv`): Zacarías 500, Yolanda 1.700, Xavier al día. Estudiantes 2 y 3 de B creados por API como preparación.
- Estado final de datos: Empresa B limpia otra vez (solo el estudiante 1, `entry_date` 2026-12-21, sin reglas, periodos, pagos, solicitudes, vacaciones ni exenciones). Empresa A sin cambios (reglas 1-2 y periodos 1-6).

### Avance por fase

| Fase | Estado | OK | Falló | ⚠️ confirmados |
|---|---|---|---|---|
| 0 Entorno | Completada | — | — | — |
| 1 SETUP + AUTH | Completada | 14 | 0 | 4 (AUTH-04, 12, 14, 15) |
| 2 SEC + COMP + CRIT | Completada | 25 | 1 (SEC-09, corregido) + hallazgo TriggerWorker (corregido) | 5 (SEC-05, SEC-18, COMP-04 a/e, CRIT-05, CRIT-08); CRIT-07 no reproducido |
| 3 USR + ROL | Completada | 24 | 0 | 4 (USR-02, USR-09, ROL-07, ROL-11); ROL-05 no reproducido |
| 4 EMPL + VEH + RUT/GRD + EST | Completada | 35 | 0 | 4 (EMPL-05, VEH-03, RUT-04, EST-05) |
| 5 MANT + INC + TRE + GAS | Completada | 25 | 0 | 5 (MANT-03, MANT-06, INC-03, TRE-06, GAS-08) |
| 6 PER + VAC + EXO | Completada (25 de 27; VAC-04 y EXO-06 pasan a la Fase 7) | 21 | 1 (PER-09, corregido) | 4 (PER-10, PER-13, VAC-03, EXO-05) |
| 7 PAG + SOL + MOR | Completada (34 + VAC-04 y EXO-06; MOR-12 queda en el bloque externo) | 30 | 3 (PAG-08, SOL-03, SOL-06; corregidos) | 6 (PAG-04, PAG-06, PAG-11, SOL-07, MOR-07, MOR-09) |
| 8 Automáticos internos | Completada (39) | 33 | 0 | 6 (SMS-08, SMS-09, SMS-13, EXT-05, MATCH-07, AUTO-04) |
| 9 UI + LOG + CONC + E2E-06 | Completada (20) | 20 | 1 (CONC-01, corregida) | — |
| **Total** | 265 de 265 ejecutados | 227 | 7 corregidas | 38 |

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

Fase 3: todos los datos de prueba se borraron al terminar (usuarios `nuevo_a`, `asist_a`, `rolp_a`; roles "Rol Prueba Editado" y "Rol Temporal"). Los usuarios 6 (Ana Asistente Rojas) y 9 dejaron de existir como usuarios. El empleado 6 conserva su `personal_data`, restaurado a sus datos originales. El `AUTO_INCREMENT` de `role` avanzó: el siguiente rol nuevo no tendrá id 7. Contraseñas y usernames de `operador_a` y `lector_a` restaurados. Scripts: `fase3-usr.mjs`, `fase3-rol.mjs` (aceptan un caso inicial) y `upd-docs.mjs` (marca casos en el checklist).

Notas de la Fase 3: los casos de perfil (USR-13, 15, 16, 17) se probaron con `operador_a`, porque `lector_a` solo tiene `OWN_USER.READ` y ve su perfil deshabilitado (correcto según su rol). USR-14 se probó con los dos usuarios. Observaciones sin ⚠️: USR-17, por API una contraseña de 11 caracteres → 500 (el backend no valida la longitud; la BD la rechaza). En ROL-10 el 500 viene primero de la FK `permission → role`, porque Lector tiene permisos.

Fase 4: todos los datos de prueba se borraron al terminar. Empresa A quedó como al inicio: vehículos 1-2, rutas 1-2 (activas), grados 1-2, empleados 5 (conductor) y 6, estudiantes 1-6, sin salarios, contactos, incidentes, gastos ni pagos. Los datos personales de `lector_a` (sobrescritos en EMPL-07) se restauraron. Los ids nuevos se calculan con `MAX(id)+1`, así que los siguientes vuelven a empezar en 3 (vehículo/ruta/grado), 7 (estudiante) y 9 (personal_data). Scripts: `fase4-empl.mjs`, `fase4-veh.mjs` (VEH + RUT + GRD), `fase4-est.mjs` (aceptan un caso inicial), `f4.mjs` (helpers). Se instalaron `jsqr` y `pngjs` en `dev/e2e` para decodificar los QR.

Notas de la Fase 4: los datos de historial (incidentes, mantenimientos, combustible, transportes, pagos, solicitudes, exoneraciones, salary_expense) se crearon por SQL y se borraron en el mismo caso. En EST-04 se fijó `entry_date` a 2026-01-05 por SQL para ver que la edición no la cambia. Observaciones sin ⚠️: por API, `POST /employees/{id}/salaries` acepta montos 0, negativos y con 3 decimales (los redondea); solo la UI los valida. En el buscador de QR un término con dígitos se trata como cédula (no busca por nombre).

Fase 5: todos los datos de prueba se borraron al terminar. Empresa A quedó sin mantenimientos, incidentes, transportes especiales ni gastos (igual que al inicio). Scripts: `fase5-mant.mjs` (MANT + INC), `fase5-tre.mjs`, `fase5-gas.mjs` (aceptan un caso inicial), `f5.mjs` (helpers: selects, filtros, textarea forzado, contador de inicio). `lib.mjs` ahora llama a `mysql` con `--default-character-set=utf8mb4` (antes los acentos salían mal en la lectura; en BD siempre estuvieron bien).

Notas de la Fase 5: en los formularios hay que esperar `networkidle` antes de escribir; si no, la hidratación borra o concatena lo escrito (problema del script, no de la app). Observación sin ⚠️: `GET /custom-transports/pending` (y `completed`) devuelve `amount: 0`; el detalle trae el monto real. La lista no muestra el monto, así que no se ve en la UI.

Fase 6: **quedan datos para la Fase 7** en Empresa A: reglas 1 (1.500 cada 30 días, inicio 2026-09-08) y 2 (1.800 cada 15 días, inicio 2026-12-07); periodos 1 (2026-09-08), 2 (2026-10-08), 3 (2026-11-07), 4 (2026-12-07) de la regla 1 y 5 (2026-12-22), 6 (2027-01-06) de la regla 2 — fechas válidas al 2026-12-22, ya movidas para simular el paso del tiempo. Sin vacaciones ni exenciones. Empresa B sin reglas ni periodos y activa. Scripts: `fase6-per.mjs`, `fase6-vac-exo.mjs` (aceptan un caso inicial), `f6.mjs` (helpers: fechas, `shiftCompany` para simular el paso del tiempo, `schedule` que espera la línea de resumen). `lib.mjs` ahora lee el log más reciente del día: al reiniciar el backend, Serilog crea `buslogix-AAAAMMDD_001.log`.

Notas de la Fase 6: PER-17 sin bloqueo dio 3 ejecuciones secuenciales (cada una dura ~3 ms y cada disparo encontró la cola vacía; no es defecto). Para probar la cola se retuvo `GET_LOCK('schedule_payment_periods_lock')` 4 s desde otra sesión: exactamente 2 ejecuciones y 3 descartadas. Observación sin ⚠️: `GET /payment-period-requests` (lista) devuelve `amount: 0` y `daysToNextPayment: 0` (el procedimiento solo trae id e inicio); la UI no los muestra en la lista.

Fase 7: todos los datos de prueba se borraron al terminar. Empresa A quedó sin pagos, solicitudes, vacaciones ni exenciones, con `auto_approval_enabled=0`, y conserva las reglas 1-2 y los periodos 1-6 de la Fase 6. La `entry_date` de los estudiantes 1-6 se restauró a 2026-12-21 (en MOR se movió la de Luis a 2026-09-01). Empresa B sin pagos ni solicitudes. Los roles/usuarios temporales (`pago_a`, `sol_a`; rol 7, personal_data 9) se borraron. Scripts: `fase7-pag.mjs`, `fase7-sol.mjs`, `fase7-mor.mjs` (aceptan un caso inicial), `f7.mjs` (helpers: formulario de pago, solicitudes por SQL, morosos por API) y `upd-docs.mjs`.

Notas de la Fase 7: en MOR, el escenario de 3 periodos de 1.500 no existe con los datos de la Fase 6 (hay 4 de 1.500 y 2 de 1.800); se usó Luis con `entry_date` 2026-09-01 (9.600) y se comparó cada caso contra un cálculo manual en SQL. Los bordes de vacaciones y exenciones se ajustaron por SQL sobre registros creados desde la UI. En los scripts de SOL hay que recargar la lista entre dos acciones de la misma fila: si no, el toast anterior sigue en pantalla.

Fase 8: todos los datos de prueba se borraron al terminar. Quedan vacías `email_account`, `email_sender`, `whatsapp_account`, `message_extraction_result`, `message_extraction_failure`, `payment_request`, `payment` y `payment_receipt_reference`; Empresas A y B activas con `auto_approval_enabled=0`. El rol 7 y el usuario temporal `rem_a` (personal_data 9) se borraron. `extraction-patterns.json` y `appsettings.Development.json` se modificaron durante SMS-15, WA-01 y WA-02 y se restauraron idénticos (el backend los recarga sin reiniciar). Scripts: `fase8-int.mjs`, `fase8-sms.mjs` (SMS + EXT), `fase8-match.mjs` (MATCH + AUTO + WA), todos aceptan un caso inicial, y `f8.mjs` (helpers: SMS, disparadores, espera de log, webhook firmado). Ojo: `lib.logLength()` cuenta la línea vacía final; `f8.mjs` exporta un `logLength` que resta 1 para no saltarse la primera línea nueva.

Notas de la Fase 8: ningún caso llegó a la IA, a IMAP ni a Meta. Solo se enviaron mensajes que reconoce el regex; en SMS-15 la recarga del JSON se confirmó con el Warning del patrón mal formado antes de enviar el SMS del patrón nuevo. No hay `POST /payment-requests`: las solicitudes se crean por SQL y, sin el bot, solo la llegada del SMS encola la conciliación inmediata. Por eso MATCH-01 (banco primero) se concilió con `match-pending` y MATCH-08 se hizo con solicitud → SMS. Observaciones sin ⚠️: la API de integraciones no valida nada (INT-02, INT-06; solo la UI); INT-05 responde 500 genérico; con `VerifyToken` vacío el webhook no se puede verificar (403).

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
| PER-09 | Crear una regla con fecha de inicio ≠ último periodo → **500** (UI: "Ocurrió un error inesperado."), no 400. El procedimiento sí rechaza (no inserta nada) y devuelve `SELECT NULL AS new_id`, pero `PaymentPeriodRequestRepository.InsertPaymentPeriodRequest` hace `(int)result` con `DBNull` → `InvalidCastException`. Es el único procedimiento que devuelve `NULL` como id. | `PaymentPeriodRequestRepository.cs`: `return result is null or DBNull ? 0 : Convert.ToInt32(result);` (el controlador ya responde 400 con id 0). | **Sí — aplicado**, backend reiniciado y PER-09 re-ejecutado OK (UI: "Revisa los datos ingresados e intenta de nuevo."; API 400). |
| PAG-08 | Editar un pago con una referencia ya usada (en otro pago o en una solicitud pendiente) → **500**, no el 404 anticipado. `update_payment` responde `SELECT -1 AS affected_rows`; el literal llega como `BIGINT` (Int64), mientras que el camino normal (`v_affected`, INT) llega como Int32. `PaymentRepository.UpdatePayment` hace `(int)result` → `InvalidCastException`. No se modifica nada en BD. Por casualidad la UI muestra el mensaje correcto ("No se pudo guardar. Verifica que la referencia de recibo no esté registrada en otro pago."), porque el frontend traduce el 500 a ese texto. | Opción A: `PaymentRepository.cs`: `return result is null or DBNull ? 0 : Convert.ToInt32(result);` → 404 y mensaje engañoso (el ⚠️ que anticipa el documento). Opción B: A + en el controlador, `-1` → 400, y en el frontend traducir el 400 de crear/editar pago al mensaje de referencia duplicada (corrige también PAG-04). | **Sí — opción B aplicada** (`PaymentRepository.cs`, `PaymentsController.cs`, `dev/Frontend/src/features/payments/actions.ts`), backend reiniciado y PAG-04..12 re-ejecutados OK: API 400 y UI "No se pudo guardar. Verifica que la referencia de recibo no esté registrada en otro pago." en PAG-04, 05, 06 y 08; pago inexistente sigue en 404. |
| SOL-03 | Aprobar una solicitud validada crea bien el pago (fecha, monto, estudiante, `payment_receipt_reference`) y elimina la solicitud, pero la UI no lleva ni enlaza al pago: solo el toast "Pago registrado." y se queda en `/payment-requests`. `approvePaymentRequest` ya devuelve el id del pago, pero `ConfirmDialog` lo descarta. | `confirm-dialog.tsx`: nueva prop opcional `successHref?: (data) => string \| null`; si devuelve una ruta, el toast lleva una acción "Ver pago" que navega a ella. `payment-request-actions.tsx`: en "Aprobar", `successHref={(id) => id ? \`/payments/${id}\` : null}`. Se queda en la lista (no interrumpe la aprobación de varias). | **Sí — aplicado** (`successLink` en `confirm-dialog.tsx`, acción "Ver pago" en `payment-request-actions.tsx`; `tsc` sin errores). SOL-01..05 re-ejecutados OK: el toast ofrece "Ver pago" y abre `/payments/{id}`. |
| CONC-01 | 10 `POST /students` en paralelo (Empresa A) → 3 × 201 y **7 × 500** "Deadlock found when trying to get lock". Igual con 10 pagos (8 × 500) y 10 vehículos (8 × 500). Causa: los procedimientos de alta hacen `SELECT IFNULL(MAX(id),0)+1 ... FOR UPDATE`; en REPEATABLE READ esa lectura toma gap locks compatibles entre sí y cada `INSERT` pide un insert intention lock sobre el mismo hueco → deadlock → 500. Tras corregirlo apareció un segundo defecto: la misma referencia de pago 5 veces en paralelo → 1 × 201 y 4 × 500 (`Duplicate entry`), porque `insert_payment` / `insert_payment_request` revisaban la referencia fuera de la transacción. | Solo en BD (el usuario descartó el reintento en el backend): (1) los 22 procedimientos con `MAX(id)` bloquean la fila de `company` (`SELECT id INTO @company_lock FROM company WHERE id = p_company_id FOR UPDATE`) justo después de `START TRANSACTION`; (2) en `insert_payment` e `insert_payment_request` la revisión de referencia pasa a hacerse después de ese bloqueo y un duplicado entre empresas (error 1062) devuelve `-1` (400). Aplicado en `buslogix_routines.sql` y en la BD (`e2e/sql/03-company-lock-inserts.sql`, `04-ref-check-inserts.sql`). Re-ejecución: 10 estudiantes, 20 A+B y 10 pagos → todos 201 con ids consecutivos; misma referencia × 5 → 201 + 4 × 400. | Corregida |
| SOL-06 | Con aprobación automática activa, "Validar" sí crea el pago (con referencia) y borra la solicitud, pero la API responde **404** y la UI muestra "El registro no existe o ya fue modificado." Mismo patrón que SEC-09: `ValidatePaymentRequest` usa `ExecuteNonQuery` y el `CALL` reporta las filas de la última sentencia, que con el `CALL approve_payment_request` anidado es el `COMMIT` (0). | `validate_payment_request`: al final, `SELECT v_rows_updated AS affected_rows;` (`dev/Database/Schemas/buslogix_routines.sql` y BD). `PaymentRequestRepository.ValidatePaymentRequest`: `ExecuteScalar` + `Convert.ToInt32`. SOL-07 seguirá respondiendo éxito (es el ⚠️ anticipado). | **Sí — aplicado.** Procedimiento en BD (`dev/e2e/sql/02-fix-validate-payment-request.sql`; copia previa en `dev/e2e/backup/validate_payment_request.antes-fix.sql`) y en `dev/Database/Schemas/buslogix_routines.sql`; `PaymentRequestRepository.cs` cambiado; backend reiniciado; SOL-01..11 re-ejecutados OK. |

Observación (no es falla; confirmada otra vez en TRE-01): `GET /custom-transports/pending` devuelve `amount: 0` aunque en BD está 50000.00 (el detalle sí trae el monto). La lista del frontend no muestra el monto.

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
| USR-02 | La contraseña aleatoria del usuario creado no se muestra en la UI ni la devuelve la API. El usuario no puede entrar hasta que se le fija una por SQL. |
| USR-09 | Al editar un usuario se le puede poner la cédula de otro empleado (quedan dos `personal_data` con 300000001). Después, `POST /employees` con esa cédula toma el id 5 por `LIMIT 1`, choca por PK y devuelve 500. |
| ROL-07 | La API acepta DEBTOR en escritura y PAYMENT_APPROVAL en lectura (204). El JWT solo lleva `39` (PAYMENT.WRITE): `/reports/debtors` y `approve` dan 403. En el editor esos recursos quedan sin ninguna opción marcada. |
| ROL-11 | Borrar un rol sin usuarios pero con permisos → 500 (FK `fk_permission_role`). Se puede borrar después de quitarle todos los permisos desde el editor. |
| EMPL-05 | Quitar "Es conductor" a un chofer con incidentes → 500 (FK `incident → driver`). Se revierte toda la edición, también nombre y teléfono, y el mensaje genérico no explica la causa. |
| VEH-03 | Se registran dos vehículos con la misma placa (DUP-777): no hay restricción única ni validación en la API. |
| RUT-04 | Con una ruta inactiva, el formulario de estudiante la sigue ofreciendo como "Ruta Sur (inactivo)" y permite asignarla a un estudiante nuevo. |
| EST-05 | Se permiten dos estudiantes activos con la misma cédula. El filtro de cédula devuelve los dos; en el bot (WA-07, externo) el padre tendría que elegir. |
| MANT-03 | `POST /maintenances` con `scheduledDate: null` → 201. Sin `scheduled_maintenance` ni `completed_date`, no sale en pendientes ni en completados. Solo se llega por URL ("Programado para el —"). |
| MANT-06 | `PUT /maintenances/{id}/complete` sobre uno ya completado → 204 y sobrescribe la fecha; con fecha futura (2027-06-01) → 204. La UI oculta "Marcar como completado" en los completados, pero el diálogo no limita fechas futuras. |
| INC-03 | La API no puede crear un incidente sin vehículo/chofer: el modelo usa `int`, manda 0 y la FK da 500. Con NULL insertado por SQL: la lista muestra "—", el detalle abre con los selects vacíos y no se puede guardar sin asignarlos. |
| TRE-06 | Igual que MANT-03: un transporte creado sin `scheduledDate` queda invisible (tampoco cuenta en el contador de inicio). |
| GAS-08 | `GET`, `PUT` (crítico) y `DELETE /expenses/{id}` (crítico) funcionan sobre un gasto de combustible; el DELETE borra el `fuel_expense` por CASCADE. La UI también abre `/expenses/general/{id}` de un gasto especial y muestra "Eliminar". |
| PER-10 | Se aceptan dos reglas con la misma fecha de inicio (`insert_payment_period_request` solo compara con el último periodo). `schedule` ordena por `start_date DESC` sin desempate: eligió la regla 3 (cada 10 días); la regla 4 nunca se usará. |
| PER-13 | Editar una regla sin periodos acepta un inicio posterior al último periodo pero distinto de él (la creación lo prohíbe: 400). Al llegar la fecha, el siguiente periodo sale de esa regla con un hueco de 25 días y la fecha de inicio nunca se cobra. |
| VAC-03 | `POST /vacation` con `endDate < startDate` → 201 (la UI sí lo valida). Nunca cubre ningún periodo. |
| EXO-05 | `POST /periodic-exemptions` con `endDate < startDate` → 201 (la UI sí lo valida). |
| PAG-04 | `insert_payment` devuelve -1 → 400 y la UI mostraba "Revisa los datos ingresados..." en vez del mensaje de referencia duplicada. Confirmado y luego corregido con la opción B de PAG-08. |
| PAG-06 | La referencia de comprobante es única global: `admin_b` no puede usar REF001 (usada en A). Revela indirectamente que la referencia existe en otra empresa. |
| PAG-11 | Se aceptan pagos a un estudiante inactivo y mayores que la deuda. El sobrepago queda como saldo a favor que no se ve en ningún lado (el reporte solo lista deuda > pagos). |
| SOL-07 | Con aprobación automática, si la aprobación falla (referencia ya usada en un pago), `validate_payment_request` se traga el error: la UI dice "Solicitud validada.", la solicitud queda validada sin pago y no queda ningún log. |
| MOR-07 | `get_debtors` multiplica filas con los dos LEFT JOIN: 1 periódica + 2 específicas de 10 % → 40 % (correcto 30 %); 2 + 2 → 80 % (correcto 40 %). |
| MOR-09 | `get_debtors` no filtra `payment_date <= hoy`: el periodo futuro (06/01/2027) ya cuenta como deuda para todos. |
| SMS-08 | `POST /sms-ingestion/receive` con `companyId` 9999 u omitido (0) → 202. El insert falla por FK, el intento de guardarlo en `message_extraction_failure` también, y el aviso se pierde: solo queda un [ERR] en el log. |
| SMS-09 | Con la clave SMS y `companyId` de Empresa B se validó una solicitud de B: el backend confía en el `companyId` del cuerpo y la clave no está ligada a una empresa. |
| SMS-13 | SPEI con fecha 31/02/2026 → se guarda con `date` NULL, sin ningún log. |
| EXT-05 | Un aviso bancario de hace 4 días sin solicitud se purga; la solicitud con esa referencia que llega después ya no concilia (barrido: 0 matched) y queda para revisión manual, sin rastro del aviso. |
| MATCH-07 | Con aprobación automática activa, `match-pending` valida la solicitud pero no crea el pago; queda esperando al siguiente `auto-approve` (el log lo avisa). |
| AUTO-04 | Con una referencia ya usada en un pago: "3 processed, 2 approved, 1 failed". La fallida queda validada; el log no dice cuál ni por qué y se vuelve a intentar en cada barrido. |
| ROL-05 (no reproducido) | Guardar el mismo conjunto de permisos responde **204**, no 404 (igual que CRIT-07). La UI deshabilita "Guardar permisos" si no hay cambios. |
| CRIT-07 (no reproducido) | Guardar la misma lista responde **204**, no 404: con `UseAffectedRows=false`, el `INSERT ... ON DUPLICATE KEY UPDATE` cuenta la fila encontrada. La UI además deshabilita "Guardar lista" si no hay cambios. |

Notas de la Fase 2: COMP-02, como AUTH-05, depende de `maxlength` (nombre 50, teléfono 12); para probar la validación de zod se forzó el valor por JS. CRIT-04: la UI permite enviar la lista vacía (muestra un aviso) y el backend la rechaza con 400 ("Revisa los datos ingresados e intenta de nuevo."). CRIT-06: id de otra empresa o inexistente → 500 genérico, con rollback.

Nota: tras AUTH-11/12 y AUTH-14 las contraseñas de `lector_a` y `admin_a` se restauraron por SQL.
