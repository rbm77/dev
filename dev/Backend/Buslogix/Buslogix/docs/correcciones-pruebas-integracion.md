# Correcciones pendientes de las pruebas de integración

Lista de fallas, defectos ⚠️ y observaciones de las pruebas de integración (fases 0 a 9, 265 casos ejecutados al 2026-12-23).
Fuentes: [plan-fases-pruebas-integracion.md](plan-fases-pruebas-integracion.md) y [casos-de-prueba-integracion.md](casos-de-prueba-integracion.md) (§35 y §36).

Forma de trabajo: una entrevista por punto para aclarar el defecto y aprobar el cambio. No se cambia código, BD ni configuración sin aprobación explícita. La prioridad es una sugerencia para ordenar las entrevistas.

Estados: **Pendiente** · **En entrevista** · **Aprobado** · **Corregido** · **Descartado** (no se corrige) · **Diferido**.

---

## A. Fallas ya corregidas (solo revisión)

| # | Caso | Qué fallaba | Corrección aplicada | Estado |
|---|---|---|---|---|
| A1 | SEC-09 | 15 procedimientos con `COMMIT` devolvían 404 al guardar, aunque sí se guardaba | Los procedimientos devuelven `affected_rows` y los repositorios usan `ExecuteScalar` | Corregido |
| A2 | TriggerWorker | Solo funcionaba 1 de los 6 disparadores (`TryAddEnumerable`) | `Program.cs` registra los 6 con `AddSingleton<IHostedService>` | Corregido |
| A3 | PER-09 | Una regla con inicio distinto del último periodo daba 500 por `(int)DBNull` | `Convert.ToInt32` en el repositorio; responde 400 | Corregido |
| A4 | PAG-08 (y PAG-04) | Una referencia duplicada al editar daba 500 por el cast de Int64 | Opción B: la API responde 400 y la UI muestra el mensaje de referencia duplicada | Corregido |
| A5 | SOL-03 | Al aprobar, la UI no llevaba al pago creado | El toast ofrece la acción "Ver pago" | Corregido |
| A6 | SOL-06 | Con aprobación automática, validar daba 404 aunque creaba el pago | `validate_payment_request` devuelve `affected_rows` | Corregido |
| A7 | CONC-01 | Las altas en paralelo daban deadlock y 500; la misma referencia en paralelo también daba 500 | Bloqueo de la fila de `company` en 22 procedimientos y revisión de la referencia dentro de la transacción (`buslogix_routines.sql`, con commit) | Corregido |

---

## B. Defectos ⚠️ confirmados por corregir

37 abiertos (PAG-04 ya se corrigió con A4). Agrupados por causa común.

### B1. Contraseñas y acceso — prioridad alta

| # | Caso | Defecto | Estado |
|---|---|---|---|
| B1.1 | AUTH-12 / USR-02 | La contraseña generada al resetear o al crear un usuario no se entrega a nadie (el `if` de `UserService.ResetPassword` está vacío; la API de alta no la devuelve). El usuario queda sin acceso. | Diferido → D7 |
| B1.2 | AUTH-14 | `POST /users/reset-password` es anónimo: cualquiera puede resetear la contraseña de `admin_a` y dejarlo bloqueado. | Diferido → D8 |
| B1.3 | AUTH-15 | `user.password` es `varchar(10)` y se guarda en texto plano. | Descartado |
| B1.4 | AUTH-04 | Un usuario sin permisos recibe 401 "Usuario o contraseña incorrectos" (`TokenHandler` no genera token sin permisos), lo que confunde. | Corregido |

### B2. Token vigente tras revocar acceso — alta

| # | Caso | Defecto | Estado |
|---|---|---|---|
| B2.1 | SEC-05 | Con los permisos quitados o el usuario desactivado, el JWT sigue funcionando hasta que expira (1 h). | Descartado |
| B2.2 | CRIT-08 | Con `admin_a` desactivado, su token siguió haciendo acciones críticas. | Descartado |
| B2.3 | COMP-04 (a, e) | Con la empresa inactiva: (a) se puede iniciar sesión y escribir; (e) `match-pending` sigue validando sus solicitudes. (b) `schedule` y (c) `auto-approve` sí la omiten. | Corregido |

### B3. Seguridad de servicios — alta

| # | Caso | Defecto | Estado |
|---|---|---|---|
| B3.1 | SMS-09 | La clave SMS no está ligada a una empresa: con el `companyId` de B se valida una solicitud de B. El backend confía en el `companyId` del cuerpo. | Corregido (la clave única se mantiene por diseño; se descartan los SMS de empresas inactivas) |
| B3.2 | SMS-08 | `companyId` inexistente u omitido → 202; el insert y el guardado en `message_extraction_failure` fallan por FK y el aviso se pierde (solo un [ERR] en el log). | Corregido (el SMS se descarta con un warning) |
| B3.3 | SEC-18 | Claves de servicio vacías o repetidas no se validan al arrancar; con clave repetida gana el primer servicio en orden alfabético y el otro recibe 403. | Corregido (con claves vacías o repetidas el backend no arranca) |

### B4. Cálculo de morosos y pagos — alta (afecta dinero)

| # | Caso | Defecto | Estado |
|---|---|---|---|
| B4.1 | MOR-07 | Producto cartesiano en `get_debtors` (dos LEFT JOIN): 1 periódica + 2 específicas de 10 % → 40 % (correcto 30 %); 2 + 2 → 80 % (correcto 40 %). | Corregido (cada tipo de exoneración se suma por separado) |
| B4.2 | MOR-09 | `get_debtors` no filtra `payment_date <= hoy`: los periodos futuros ya cuentan como deuda. | Corregido (cada periodo cuenta desde el día siguiente a su fecha) |
| B4.3 | PAG-11 | Se aceptan pagos a estudiantes inactivos y mayores que la deuda; el saldo a favor no se ve en ningún lado. | Descartado (se mantiene así por decisión del negocio) |

### B5. Aprobación automática silenciosa — media

| # | Caso | Defecto | Estado |
|---|---|---|---|
| B5.1 | SOL-07 | Si la aprobación automática falla (p. ej. referencia ya usada), `validate_payment_request` se traga el error: la UI dice "Solicitud validada.", la solicitud queda validada sin pago y sin log. | Corregido (la pantalla avisa y el log dice la causa; con referencia repetida vuelve a pendiente) |
| B5.2 | AUTO-04 | El barrido registra "3 processed, 2 approved, 1 failed" sin decir cuál ni por qué; la fallida se reintenta en cada barrido. | Corregido (el log dice cuál y por qué; con referencia repetida vuelve a pendiente, también al pulsar "Aprobar") |
| B5.3 | MATCH-07 | `match-pending` valida pero no aprueba aunque la empresa tenga aprobación automática; el pago espera al siguiente `auto-approve`. | Descartado (se mantiene así por decisión del negocio) |

### B6. Reglas de cobro — media

| # | Caso | Defecto | Estado |
|---|---|---|---|
| B6.1 | PER-10 | Se aceptan dos reglas con la misma fecha de inicio; `schedule` ordena por `start_date DESC` sin desempate y la otra regla nunca se usa. | Corregido (en un empate se usa la última regla creada) |
| B6.2 | PER-13 | Editar una regla sin periodos acepta un inicio distinto del último periodo (la creación lo prohíbe): queda un hueco de 25 días y la fecha de inicio nunca se cobra. | Corregido (editar exige lo mismo que crear, y la pantalla explica el rechazo) |

### B7. Validación de fechas en la API — media

| # | Caso | Defecto | Estado |
|---|---|---|---|
| B7.1 | VAC-03 / EXO-05 | La API acepta rangos invertidos (`endDate < startDate`) en vacaciones y exenciones periódicas; solo la UI valida. | Corregido (la API los rechaza al crear y al editar) |
| B7.2 | MANT-03 / TRE-06 | Mantenimientos y transportes sin `scheduledDate` se aceptan y quedan invisibles (ni pendientes ni completados; solo por URL). | Corregido (la API exige la fecha al crear) |
| B7.3 | MANT-06 | Se puede completar un mantenimiento dos veces (sobrescribe la fecha) y con fecha futura. | Corregido (fecha de realización obligatoria y no futura; se conserva la programada). Completar dos veces se deja como está |
| B7.4 | SMS-13 | Una fecha inválida en el SMS (31/02/2026) se guarda como NULL sin ningún log. | Corregido (sin fecha o con fecha inválida se guarda la del día en que se lee el mensaje) |

### B8. Duplicados y unicidad — media

| # | Caso | Defecto | Estado |
|---|---|---|---|
| B8.1 | USR-09 | Al editar un usuario se le puede poner la cédula de otro; después, `POST /employees` con esa cédula toma el id por `LIMIT 1` y da 500. | Corregido (cédula única por empresa en la BD; la API y la pantalla la rechazan) |
| B8.2 | VEH-03 | Se permiten dos vehículos con la misma placa (sin restricción única ni validación). | Corregido (placa única por empresa en la BD; la API y la pantalla la rechazan) |
| B8.3 | EST-05 | Se permiten dos estudiantes activos con la misma cédula (impacto en el bot, WA-07, en el bloque externo). | Corregido (cédula única por empresa en la BD; la API y la pantalla la rechazan) |
| B8.4 | PAG-06 | La referencia de comprobante es única global: otra empresa no puede usarla, lo que revela que existe. | Descartado (se mantiene así por decisión del negocio) |

### B9. Roles y usuarios críticos — media

| # | Caso | Defecto | Estado |
|---|---|---|---|
| B9.1 | CRIT-05 | El admin puede guardar la lista de críticos sin incluirse, o con solo un usuario inactivo: nadie operativo queda crítico y solo se recupera por SQL. | Corregido (la lista puede quedar vacía; no se exige ningún usuario crítico) |
| B9.2 | ROL-07 | La API acepta DEBTOR en escritura y PAYMENT_APPROVAL en lectura; se descartan del JWT y el usuario pierde el acceso. | Corregido (la API rechaza los modos que no existen) |
| B9.3 | ROL-11 | No se puede borrar un rol sin usuarios pero con permisos (500 por FK `fk_permission_role`). | Corregido (el rol se borra con sus permisos; si tiene usuarios, 409) |

### B10. Integridad de datos — media/baja

| # | Caso | Defecto | Estado |
|---|---|---|---|
| B10.1 | GAS-08 | `GET`, `PUT` y `DELETE /expenses/{id}` operan sobre gastos especiales (el DELETE borra el `fuel_expense` por CASCADE); la UI abre `/expenses/general/{id}` de un gasto especial y muestra "Eliminar". | Corregido (cada gasto solo se ve, edita y borra desde su categoría; los 5 tipos se pueden borrar) |
| B10.2 | EMPL-05 | Quitar "Es conductor" a un chofer con incidentes → 500 (FK) y se revierte toda la edición sin explicar la causa. | Corregido (409 y la pantalla explica la causa; no se guarda nada) |
| B10.3 | INC-03 | La API no puede crear un incidente sin vehículo/chofer: el modelo usa `int`, manda 0 y la FK da 500. | Corregido (vehículo y conductor opcionales en la API y en la pantalla) |
| B10.4 | RUT-04 | Una ruta inactiva se sigue ofreciendo ("(inactivo)") y se puede asignar a un estudiante nuevo. | Corregido (no se ofrece y la API la rechaza; quien ya estaba en ella la conserva). A pedido, se aplicó lo mismo a los vehículos, choferes y empleados inactivos |
| B10.5 | EXT-05 | La purga borra avisos bancarios pendientes de conciliar; la solicitud que llega después ya no concilia y queda para revisión manual. | Pendiente |

### B11. No reproducidos (decidir si se cierran)

| # | Caso | Resultado | Estado |
|---|---|---|---|
| B11.1 | ROL-05 / CRIT-07 | Guardar sin cambios responde 204, no el 404 anticipado (`UseAffectedRows=false`); la UI deshabilita el botón si no hay cambios. | Pendiente |

---

## C. Observaciones menores (no marcadas ⚠️)

| # | Observación | Estado |
|---|---|---|
| C1 | Rechazos correctos pero con 500 y mensaje genérico (FK o duplicado): RUT-03, GRD-02, VEH-04, EST-03, EST-07, EMPL-10, EMPL-14, MANT-09, INC-04, INC-05, EXO-04, CRIT-06, USR-05, USR-15, INT-05. | Pendiente |
| C2 | La API no valida lo que sí valida la UI: salarios 0, negativos o con 3 decimales (EMPL); contraseña de 11 caracteres → 500 (USR-17; también en el login, `POST /users/authenticate`, visto al verificar B1.4); integraciones (INT-02, INT-06); pago sin fecha → 500 (PAG-10). | Pendiente |
| C3 | Listas con `amount: 0`: `/custom-transports/pending` y `completed`; `/payment-period-requests` (también `daysToNextPayment: 0`). | Pendiente |
| C4 | PAG-12: sin STUDENT.READ el buscador muestra "Sin resultados." en vez de avisar del permiso. | Pendiente |
| C5 | MANT-07: el formulario de un mantenimiento completado no muestra la fecha. | Pendiente |
| C6 | Buscador de QR: un término con dígitos se trata como cédula y no busca por nombre. | Pendiente |
| C7 | UI-02: `page=99` muestra "Aún no hay vehículos registrados" y "Página 2 de 2". | Pendiente |
| C8 | UI-04: la página no encontrada responde HTTP 200 (`loading.tsx` inicia el streaming antes de `notFound()`). | Pendiente |
| C9 | UI-05: varios clics en el mismo instante crean registros duplicados. | Pendiente |
| C10 | UI-11: el frontend corta a los 15 s pero el registro se crea igual; reintentar lo duplica. | Pendiente |
| C11 | UI-09: aviso de consola `Permissions-Policy: interest-cohort`. | Pendiente |
| C12 | LOG-02: los errores no registran el stack trace. | Pendiente |
| C13 | CONC-03 / CONC-04: la cola de SMS vive en memoria; si el backend cae se pierden SMS (50 de 400) y un SMS recibido con la BD caída tampoco se recupera con `retry-failures`. | Pendiente |
| C14 | CONC-04: con la BD caída cada petición tarda ~9 s en fallar (timeout de conexión). | Pendiente |
| C15 | WhatsApp: con `VerifyToken` vacío en configuración el webhook no se puede verificar (403). | Pendiente |

---

## D. Bloque externo (al final; no se ejecuta ahora)

Requiere credenciales reales (R7 a R11): clave de Claude con crédito, app de Meta, cuenta Gmail con contraseña de aplicación y teléfono con la app de SMS.

| # | Área | Casos | ⚠️ anticipados |
|---|---|---|---|
| D1 | IA de Anthropic | SMS-03, 04, 10, 11, 14 | SMS-10 (fallo de la IA no se guarda para reintento), SMS-14 (montos 0 o negativos) |
| D2 | Gmail | MAIL-01 a 11 | MAIL-07 (solo Gmail), MAIL-08 (la primera revisión solo ve el día de hoy, UTC) |
| D3 | WhatsApp/Meta | MATCH-02, WA-05 a 29 | WA-05 (PDF ignorado), WA-08 / WA-09 (búsqueda por nombre completo o cédula con guiones), WA-10 (10+ coincidencias), WA-19 (aviso de inactividad), WA-20 (reinicio del servidor), WA-21 (estado compartido entre empresas), WA-24 (comprobante sin fecha), WA-26 (montos), WA-29 (monto distinto a la cuota) |
| D4 | Flujos completos | E2E-01 a 05, E2E-07, MOR-12 | — |
| D5 | Android | AND-01 a 07 | AND-06 (reenvía todos los SMS) |
| D6 | Parciales | COMP-04 inciso (d); efecto de EST-05 en el bot (WA-07) | — |
| D7 | Correo saliente (viene de B1.1) | AUTH-12 / USR-02 | Enviar por correo al usuario la contraseña generada al crearlo y al restablecerla. Requiere un servicio de correo saliente. Decidido el 2026-12-23; no se toca nada hasta el bloque externo. |
| D8 | Correo saliente (viene de B1.2) | AUTH-14 | Al pedir el restablecimiento, el usuario escribe su usuario y su correo. Solo si el correo coincide con el registrado en la BD se genera la nueva contraseña y se envía a ese correo; si no coincide, no se cambia nada y no se envía nada. Decidido el 2026-12-23. Detalles por definir al retomarlo: qué mensaje ve el usuario cuando no coincide (¿el mismo mensaje genérico?), si se ignoran mayúsculas y espacios al comparar el correo, y si se limita el número de intentos. |

---

## Registro de entrevistas

_(fecha, punto, decisión, cambio aprobado, archivos tocados, verificación)_

| Fecha | Punto | Decisión | Cambio aprobado | Verificación |
|---|---|---|---|---|
| 2026-12-23 | B1.1 | La contraseña generada se enviará por correo al usuario. | Ninguno por ahora; pasa al bloque externo como D7. | — |
| 2026-12-23 | B1.2 | Para restablecer se pide también el correo; solo si coincide con el de la BD se genera la contraseña y se envía. | Ninguno por ahora; pasa al bloque externo como D8. | — |
| 2026-12-23 | B1.3 | Se deja como está: texto plano, varchar(10). | Ninguno; se acepta el riesgo. | — |
| 2026-12-23 | B1.4 | Usuario con credenciales válidas y rol sin permisos: no inicia sesión y ve un mensaje propio. | API: `UsersController.Authenticate` responde 403 `{"message":"User has no permissions."}`. Frontend: `features/auth/api.ts` traduce el 403 a "Tu usuario no tiene permisos para ingresar al sistema." | `e2e/b14-auth04.mjs`: sinrol_a → 403 y mensaje nuevo, sin cookie; contraseña incorrecta → 401 y "Usuario o contraseña incorrectos."; admin_a entra. `tsc` sin errores. |
| 2026-12-23 | B2.1 | Se deja como está: los cambios de permisos o la desactivación se aplican cuando vence el token (hasta 1 h). | Ninguno; se acepta el riesgo. | — |
| 2026-12-23 | B2.2 | Igual que B2.1: las acciones críticas tampoco se vuelven a comprobar contra la BD. | Ninguno; se acepta el riesgo. | — |
| 2026-12-23 | B2.3 (a) | Si la empresa está inactiva, la autenticación no entrega token y el login muestra "Tu empresa está inactiva.". Esto se revisa antes que los permisos. Los tokens ya emitidos siguen hasta que vencen (como en B2.1). | BD: `authenticate_user` hace JOIN con `company` y devuelve `is_company_active` (BD y `buslogix_routines.sql`). API: `UserIdentity.IsCompanyActive`, `UserRepository` lee la columna 5, `UsersController.Authenticate` responde 403 `{"message":"Company is inactive."}`. Frontend: `ApiError.detail` (`lib/api.ts`) y `features/auth/api.ts` distingue los dos 403. | `e2e/b23-comp04a.mjs`: empresa inactiva → 403 y mensaje nuevo, sin cookie (también para sinrol_a); contraseña incorrecta → 401; tras reactivar, admin_a entra y sinrol_a ve el mensaje de sin permisos. `b14-auth04.mjs` sigue en verde. `tsc` sin errores. El procedimiento es idéntico en la BD y en el archivo. |
| 2026-12-23 | B2.3 (e) | El barrido `match-pending` omite las empresas inactivas, igual que `schedule` y `auto-approve`. Sus solicitudes y avisos quedan intactos hasta que se reactive la empresa. | BD: `match_payment_requests` hace JOIN con `company` (`is_active = 1`) en el UPDATE y en el DELETE (BD y `buslogix_routines.sql`). | `e2e/b23-comp04e.mjs`: A inactiva y B activa → solo se valida la de B y el aviso de A queda; al reactivar A, el barrido la valida y borra el aviso. El procedimiento es idéntico en la BD y en el archivo. |
| 2026-12-23 | B3.1 | La clave SMS única se mantiene: no hay clave por empresa ni por dispositivo. El proveedor configura los teléfonos (URL, clave, `companyId`) y la empresa cliente no ve la clave. Si el `companyId` es de una empresa inactiva, el SMS se descarta: se responde 202 para que el teléfono no reintente y queda un warning en el log, sin el texto del SMS. El `companyId` inexistente queda para B3.2, y los reintentos de `message_extraction_failure` se dejan como están. | API: `SmsIngestionController.Receive` consulta `ICompanyRepository.GetCompany` antes de encolar; con la empresa inactiva escribe "SMS discarded: company X is inactive." y responde 202 sin encolar. Sin cambios en la BD. | `e2e/b31-sms09.mjs`: A inactiva → 202, warning sin texto y sin resultado, fallo ni [ERR]; B activa se extrae; A reactivada se extrae sin warning. `fase8-sms.mjs` sin fallos (32 OK). |
| 2026-12-23 | B3.2 | Si el `companyId` no existe o se omite (0), el SMS se descarta igual que con la empresa inactiva: 202 para que el teléfono no reintente y un warning en el log, sin el texto del SMS. Se acepta que el aviso se pierde. | API: `SmsIngestionController.Receive` descarta también cuando `GetCompany` no devuelve la empresa y escribe "SMS discarded: company X does not exist.". Sin cambios en la BD ni en la app Android. | `e2e/b32-sms08.mjs`: 9999, omitido y 0 → 202, warning sin texto, sin filas nuevas ni [ERR]; la empresa activa se extrae. `b31-sms09.mjs` y `fase8-sms.mjs` sin fallos (en este último, SMS-08 se ajustó al nuevo comportamiento). |
| 2026-12-23 | B3.3 | Si al arrancar hay una clave de servicio vacía, faltante o repetida, el backend deja el error en el log y no arranca. Las 7 claves pasan a ser obligatorias. Solo se revisa al arrancar, no si se edita la configuración con el backend en marcha. | API: `ServiceApiKeys.Validate` (nuevo, en `Common/Auth`) y su llamada en `Program.cs`: escribe un [FTL] "The backend did not start. Invalid ServiceApiKeys configuration. ..." con los nombres de los servicios, sin las claves, y termina el programa. Sin cambios en la BD ni en los `appsettings`. | `e2e/b33-sec18.mjs`: clave vacía, solo espacios, faltante (nombre mal escrito), repetida, y vacía y repetida a la vez → no arranca, un [FTL] y ninguna clave visible. Con la configuración normal arranca y las 7 claves siguen autenticando. `b31-sms09.mjs` y `fase8-sms.mjs` sin fallos. |
| 2026-12-23 | B4.1 | Las exoneraciones periódicas y específicas de un mismo periodo se suman por separado y luego entre sí, con tope de 100 % (la regla ya documentada). | BD: en `get_debtors`, el bloque `exemptions_applied` usa una subconsulta por tipo en lugar de los dos LEFT JOIN (BD y `buslogix_routines.sql`). Sin cambios en la API ni en la UI. | `e2e/b41-mor07.mjs`: 25 combinaciones de 0 a 4 periódicas y específicas, y 360 estudiantes en dos empresas temporales contra un cálculo independiente, con filtros y paginación → todo igual; con el procedimiento anterior fallaban 36 estudiantes, todos con exoneraciones cruzadas. `fase7-mor.mjs` (API y UI) sin fallos, con MOR-07 ajustado al resultado correcto. El procedimiento es idéntico en la BD y en el archivo. |
| 2026-12-23 | B4.2 | El estudiante tiene todo el día del cobro para pagar: el periodo cuenta como deuda desde el día siguiente. Los periodos futuros no cuentan. | BD: `get_debtors` filtra `pp.payment_date < CURRENT_DATE` (BD y `buslogix_routines.sql`). Regla añadida en `documentacion-backend.md` 6.7. Sin cambios en la API ni en la UI. | `e2e/b42-mor09.mjs`: víspera, día del cobro (00:00:00 y 23:59:59) y día siguiente, pagos puntuales y adelantados, y 61 reportes en fechas simuladas contra un cálculo independiente → todo igual; con el procedimiento anterior fallaban 59 de los 61. `b41-mor07.mjs` y `fase7-mor.mjs` (API y UI) sin fallos, este último ajustado a la nueva regla. El procedimiento es idéntico en la BD y en el archivo. |
| 2026-12-23 | B4.3 | Se deja como está: se aceptan pagos adelantados o mayores que la deuda, y pagos a estudiantes inactivos. El saldo a favor no se muestra. | Sin cambios en la BD, la API ni la UI. Regla añadida en `documentacion-backend.md` 6.5. | No aplica: el comportamiento es el que ya confirmó PAG-11. |
| 2026-12-23 | B5.1 | Si al validar falla la aprobación automática, se avisa en pantalla y se registra la causa en el log. Con la referencia ya usada en otro pago, la solicitud vuelve a pendiente para que no se reintente en cada barrido; con cualquier otro fallo queda validada y el siguiente barrido la reintenta. | BD: `validate_payment_request` devuelve también `reference_in_use` y `approval_error` (BD y `buslogix_routines.sql`). API: `POST /payment-requests/{id}/validate` responde 200 con `approvalFailed`, 409 si la referencia ya está en otro pago y 404 si no existe; advertencia en el log. UI: error con la referencia o aviso amarillo. | `e2e/b51-sol07.mjs`: referencia repetida, otro fallo de la BD y su recuperación en el barrido, aprobación normal con y sin referencia, aprobación apagada, inexistente y de otra empresa → sin fallos; antes del cambio detectaba el defecto. `fase7-sol.mjs` (SOL-01 a SOL-11) sin fallos, con SOL-07 y SOL-09 ajustados. El procedimiento es idéntico en la BD y en el archivo. |
| 2026-12-26 | B5.2 | Si la referencia ya está en otro pago, la solicitud vuelve a pendiente al validarla, al aprobarla a mano y en el barrido, y no se reintenta. Con cualquier otro fallo queda validada y el siguiente barrido la reintenta. El log dice cuál falló, por qué y cómo quedó. Al aprobar a mano, la pantalla muestra el mismo mensaje que al validar. | BD: `approve_payment_request` devuelve la solicitud a pendiente si la referencia ya está en otro pago; `validate_payment_request` lo hace también con la aprobación automática apagada; `auto_approve_payment_requests` devuelve además `failures` (JSON con empresa, solicitud, si quedó pendiente y causa) (BD y `buslogix_routines.sql`). API: una advertencia en el log por cada fallida; `POST /payment-requests/{id}/approve` responde 409, en lugar de 500, con la referencia repetida. UI: error con la referencia al aprobar; el diálogo se cierra y la lista muestra la solicitud pendiente. | `e2e/b52-auto04.mjs`: referencia repetida en el barrido, al aprobar (UI y API) y al validar con la aprobación apagada; aprobación al corregir el otro pago, otro fallo de la BD, dos empresas en el mismo barrido, barrido vacío y aprobación normal → sin fallos. `b51-sol07.mjs` (ajustado a la nueva columna), `fase7-sol.mjs` y AUTO-01 a AUTO-04 (AUTO-04 ajustado) sin fallos. Los tres procedimientos son idénticos en la BD y en el archivo. |
| 2026-12-26 | B5.3 | Se deja como está: el barrido `match-pending` solo valida, y el pago se crea en el siguiente barrido `auto-approve`. Tampoco cambia la conciliación con una referencia ya usada en otro pago: sin aprobación automática, la solicitud queda validada y vuelve a pendiente al pulsar "Aprobar". | Sin cambios en la BD, la API ni la UI. Regla aclarada en `documentacion-backend.md` 7.3 y 7.4. | No aplica: el comportamiento es el que ya confirmó MATCH-07. |
| 2026-12-26 | B6.1 | Se siguen aceptando reglas con la misma fecha de inicio, y se usa la última creada. Así se puede corregir una regla recién creada o cambiar la primera regla de la empresa antes de su segundo periodo. La regla reemplazada sigue en la lista y se puede borrar si no generó periodos. | BD: `schedule_payment_periods` desempata por `id DESC` (BD y `buslogix_routines.sql`). Regla añadida en `documentacion-backend.md` 6.1. Sin cambios en la API ni en la UI. | `e2e/b61-per10.mjs` (UI y API): regla recién creada y corregida, primera regla de la empresa cambiada, última regla borrada antes de generar, y reglas sin empate → sin fallos; con el procedimiento anterior, el cambio de la primera regla se ignoraba. El procedimiento es idéntico en la BD y en el archivo. |
| 2026-12-26 | B6.2 | Al editar una regla sin periodos, el inicio debe ser la fecha del último periodo, igual que al crearla. Si no se puede modificar, la pantalla explica por qué. Una regla con la misma fecha de inicio que otra ya se puede editar conservando su fecha. | BD: `update_payment_period_request` compara el inicio con el último periodo, en lugar de con el inicio de las demás reglas. Además, al rechazar la fecha ya no cuenta filas de más: antes la API respondía 204 y la pantalla decía "Configuración actualizada." sin guardar nada (BD y `buslogix_routines.sql`). UI: mensaje propio para el 404 al editar. Regla añadida en `documentacion-backend.md` 6.1. Sin cambios en el código de la API. | `e2e/b62-per13.mjs` (UI y API): inicio posterior y anterior, regla empatada, regla con periodos, inexistente, usuario no crítico, siguiente periodo sin hueco, regla con fecha vieja y empresa sin periodos → sin fallos. PER-11 a PER-13 sin fallos, con PER-12 y PER-13 ajustados. El procedimiento es idéntico en la BD y en el archivo. |
| 2026-12-26 | B7.1 | La API rechaza las vacaciones y las exenciones periódicas con la fecha final anterior a la inicial, al crear y al editar. Un rango de un solo día es válido. No se agrega una restricción en la base de datos. | API: `VacationController` y `PeriodicExemptionsController` responden 400 con el mensaje "End date cannot be earlier than start date." y no guardan nada. Regla añadida en `documentacion-backend.md` 6.3 y 6.4. Sin cambios en la BD ni en la UI, que ya lo validaba. | `e2e/b71-vac03.mjs` (API): crear y editar con rango invertido, un solo día, rango válido, inexistente y usuario no crítico. VAC-01..03 y EXO-01..05 de la Fase 6 (UI y API) repetidos. |
| 2026-12-26 | B7.2 | La API exige la fecha programada al crear mantenimientos y transportes. Editar no cambia: sin fecha, se conserva la que había, porque la pantalla lo usa para los completados. | API: `MaintenancesController` y `CustomTransportsController` responden 400 con el mensaje "Scheduled date is required." y no guardan nada. Regla añadida en `documentacion-backend.md` 5.8 y 5.10. Sin cambios en la BD ni en la UI, que ya la exigía. | `e2e/b72-mant03.mjs` (API): crear con fecha nula, omitida y válida, editar sin fecha un pendiente y un completado, y completar. MANT-01..10 y TRE-01..06 de la Fase 5 (UI y API) repetidos. |
| 2026-12-26 | B7.3 | Un mantenimiento o transporte sin fecha de realización es pendiente, aunque su fecha programada haya pasado. La fecha de realización es obligatoria y puede ser hoy o anterior, nunca futura. Completar ya no borra la fecha programada: queda como registro y solo la cambia el usuario. Completar dos veces se deja como está. | BD: `complete_maintenance` y `complete_custom_transport` ya no borran la fila programada (BD y `buslogix_routines.sql`). API: ambos controladores responden 400 si la fecha de realización falta o es futura, según el día de Costa Rica. UI: el diálogo rechaza fechas futuras, y los completados muestran la fecha programada y permiten editarla. Los completados antes de este cambio ya no la tienen y se editan como antes. Regla añadida en `documentacion-backend.md` 5.8 y 5.10. | `e2e/b73-mant06.mjs` (UI y API), en mantenimientos y transportes: fecha nula, omitida, de mañana, de hoy y de ayer, completar dos veces, editar la fecha programada de un pendiente vencido y de un completado, completado antiguo sin fecha programada y borrado → sin fallos. MANT-01..10, INC-01..05 y TRE-01..06 de la Fase 5 repetidos, ajustados a las reglas nuevas. Los procedimientos son idénticos en la BD y en el archivo. |
| 2026-12-26 | B7.4 | Ningún mensaje se descarta ni se guarda sin fecha: si no trae fecha o es inválida, se guarda la del momento en que se lee. Aplica siempre, también a lo que lee la IA. Sin logs ni nada más. | API: `MessageExtractionWorker` usa el día actual de Costa Rica cuando no se extrajo una fecha válida; aplica a SMS y correo, por formato conocido o por IA. `WhatsAppReceiptProcessor` hace lo mismo con los comprobantes (antes, uno sin fecha se perdía porque `payment_request.date` es obligatoria). `LenientDateJsonConverter`: una fecha inexistente devuelta por la IA ya no descarta el mensaje completo. Sin cambios de BD. Regla añadida en `documentacion-backend.md` 7.2. |
| 2026-12-26 | B8.1 | En una misma empresa no puede haber dos personas con la misma cédula. Se impide en la base de datos y se valida en la API y en la pantalla. Dos empresas distintas sí pueden tener la misma cédula. Una persona puede seguir siendo empleado y usuario a la vez. | BD: clave única `uq_personal_data_identity_document` (`company_id`, `identity_document`) en `personal_data` (BD y `buslogix_personal_data.sql`); sin cambios en los procedimientos. En una base con cédulas repetidas hay que corregirlas antes de agregarla. API: crear y editar usuarios y empleados, y editar el perfil propio, responden 409 con el mensaje "The identity document is already registered." y no guardan nada (antes, crear un empleado o usuario que ya lo era daba 500: EMPL-06 y USR-04). UI: mensaje propio en el aviso y bajo el campo Identificación. Regla añadida en `documentacion-backend.md` 5.2. | `e2e/b81-usr09.mjs` (UI y API): los siete rechazos sin guardar nada, misma cédula en otra empresa, cédula libre y liberada, empleado que reutiliza a la persona de un usuario, y 10 rondas de ediciones simultáneas → sin fallos. USR-01..17 y EMPL-01..14 repetidos sin fallos, con USR-04, USR-09 y EMPL-06 ajustados. La tabla es idéntica en la BD y en el archivo. |
| 2026-12-26 | B8.1 (cambio) | La cédula es única en todo el sistema, no por empresa: no se puede repetir aunque sean empresas distintas. Reemplaza la regla anterior de B8.1. Una persona puede seguir siendo empleado y usuario a la vez en su empresa. | BD: la clave única `uq_personal_data_identity_document` queda solo sobre `identity_document` (BD y `buslogix_personal_data.sql`); sin cambios en los procedimientos. API: sigue respondiendo 409 sin guardar nada, ahora también si la cédula es de otra empresa. UI: un solo mensaje, "Esa identificación ya está registrada.", que no revela en qué empresa. Regla actualizada en `documentacion-backend.md` 5.2. | `e2e/b81-usr09.mjs` (UI y API) ampliado: rechazos entre empresas en ambos sentidos, al crear y al editar, y 10 rondas de altas simultáneas desde dos empresas → sin fallos. USR-01..17 y EMPL-01..14 repetidos sin fallos. La tabla es idéntica en la BD y en el archivo. |
| 2026-12-26 | B8.1 (cambio 2) | La cédula vuelve a ser única por empresa: no se puede repetir en una misma empresa, pero sí en empresas distintas. Reemplaza el cambio anterior y usa la misma lógica que la placa (B8.2). | BD: la clave única `uq_personal_data_identity_document` vuelve a ser (`company_id`, `identity_document`) (BD y `buslogix_personal_data.sql`); sin cambios en los procedimientos. API: sigue respondiendo 409 sin guardar nada cuando se repite en la misma empresa. UI: se mantiene el mensaje "Esa identificación ya está registrada.". Regla actualizada en `documentacion-backend.md` 5.2. | `e2e/b81-usr09.mjs` (UI y API) ajustado: rechazos dentro de cada empresa, misma cédula permitida en la otra al crear y al editar, y 10 rondas de altas simultáneas desde dos empresas → sin fallos. USR-01..17 y EMPL-01..14 repetidos sin fallos. La tabla es idéntica en la BD y en el archivo. |
| 2026-12-26 | B8.2 | En una misma empresa no puede haber dos vehículos con la misma placa; en empresas distintas sí. No distingue mayúsculas de minúsculas y cuenta los vehículos inactivos. Se compara tal como se escribe: `ABC-101` y `ABC101` son distintas. | BD: clave única `uq_vehicle_license_plate` (`company_id`, `license_plate`) en `vehicle` (BD y `buslogix_vehicle.sql`); sin cambios en los procedimientos. API: crear y editar responden 409 con el mensaje "The license plate is already registered." y no guardan nada. UI: "Esa placa ya está registrada." en el aviso y bajo el campo Placa. Regla añadida en `documentacion-backend.md` 5.5. | `e2e/b82-veh03.mjs` (UI y API): rechazos al crear y al editar, minúsculas, vehículo inactivo, placa liberada, misma placa en otra empresa, y 10 rondas de altas y de ediciones simultáneas → sin fallos. VEH-01..05, RUT-01..04 y GRD-01..02 repetidos sin fallos, con VEH-03 ajustado. La tabla es idéntica en la BD y en el archivo. |
| 2026-12-26 | B8.3 | En una misma empresa no puede haber dos estudiantes con la misma cédula, sin importar si están activos o inactivos; en empresas distintas sí. La cédula sigue siendo opcional. | BD: clave única `uq_student_identity_document` (`company_id`, `identity_document`) en `student` (BD y `buslogix_student.sql`); sin cambios en los procedimientos. API: crear y editar responden 409 con el mensaje "The identity document is already registered." y no guardan nada; una cédula en blanco se guarda como NULL. UI: "Esa identificación ya está registrada." en el aviso y bajo el campo Identificación. Regla añadida en `documentacion-backend.md` 5.7. | `e2e/b83-est05.mjs` (UI y API): rechazos al crear y al editar, inactivos, varios sin cédula, cédula liberada, misma cédula en otra empresa, y 10 rondas de altas y de ediciones simultáneas → sin fallos. EST-01..14 repetidos sin fallos, con EST-05 ajustado. La tabla es idéntica en la BD y en el archivo. |
| 2026-12-26 | B8.4 | Se deja como está: la referencia de comprobante es única en todo el sistema, entre pagos, solicitudes de pago y notificaciones del banco. Una empresa no puede usar una referencia que ya tiene otra. | Ninguno; se acepta el riesgo. | — |
| 2026-12-26 | B9.1 | No es obligatorio que una empresa tenga usuarios críticos: la lista se puede guardar vacía y no se valida quién queda ni si está activo. Con la lista vacía, cualquier usuario con permiso de escritura sobre usuarios puede nombrar a los primeros (regla que ya existía). | API: `UsersController.UpdateCriticalProcessUsers` ya no responde 400 con la lista vacía. Sin cambios en la BD ni en la pantalla. | CRIT-01 a CRIT-08 (API y pantalla): vaciar la lista responde 204, nadie puede hacer acciones críticas mientras está vacía y se puede volver a nombrar al primero. |
| 2026-12-26 | B9.2 | Cada recurso conserva los modos ya establecidos: Deudores y Solicitudes de pago solo admiten lectura, y Aprobación de pagos solo escritura. La API rechaza un modo que no existe y no guarda nada. | API: `RolesController.UpdatePermissions` responde 400 (`DEBTOR does not support WRITE mode.`) según `PermissionMap`. Sin cambios en la BD ni en la pantalla, que ya ofrecía solo los modos válidos. | ROL-01 a ROL-11 (API y pantalla): los tres modos inválidos responden 400 sin cambiar los permisos previos; los válidos se guardan y el usuario entra a morosos y solicitudes, y puede aprobar. |
| 2026-12-26 | B9.3 | Un rol sin usuarios se borra junto con sus permisos. Un rol con usuarios asignados no se borra y la pantalla lo explica. | BD: `delete_role` borra los permisos y el rol en una transacción. API: `RolesController.DeleteRole` responde 409 si el rol tiene usuarios. Pantalla: "El rol tiene usuarios asignados.". | ROL-01 a ROL-11 (API y pantalla): el rol con permisos se borra; con usuarios responde 409 y conserva sus permisos; un usuario no crítico recibe 403 y un rol inexistente, 404. |
| 2026-12-26 | B10.1 | Un gasto solo existe dentro de su categoría: buscarlo en otra responde "no encontrado". Se puede borrar cualquier tipo de gasto, desde su propia categoría y con usuario crítico. | BD: `get_expense`, `update_expense` y `delete_expense` solo operan sobre gastos generales; los cuatro `update_*_expense` ya no modifican un gasto de otra categoría (antes respondían 404 pero lo cambiaban); nuevos `delete_fuel_expense`, `delete_salary_expense`, `delete_maintenance_expense` y `delete_incident_expense`. API: `DELETE` en los cuatro controladores especiales. Pantalla: botón "Eliminar" en todos los tipos. | `e2e/b101-gas08.mjs` (API y pantalla), los 5 tipos: ver, editar y borrar desde otra categoría responde 404 sin cambios; en la propia funciona; un usuario no crítico recibe 403 al borrar; el mantenimiento y el incidente asociados se conservan. |
| 2026-12-26 | B10.2 | A un chofer con incidentes, gastos de combustible o transportes especiales no se le puede quitar "Es conductor". No se guarda nada y la pantalla explica el motivo. | API: `PUT /employees/{id}` responde 409 (`DriverInUseException`). Pantalla: "No se puede quitar "Es conductor": tiene incidentes, gastos de combustible o transportes especiales registrados.". Sin cambios en BD. | `e2e/b102-empl05.mjs` (API y pantalla), con los 3 tipos de registro: 409 sin cambios; editar sin quitarlo funciona; el formulario conserva lo escrito; la cédula repetida mantiene su propio mensaje; sin historial deja de ser chofer. |
| 2026-12-26 | B10.3 | Un incidente se puede registrar sin vehículo, sin conductor o sin ninguno de los dos. | API: `Incident.VehicleId` y `DriverId` aceptan nulo. Pantalla: los dos campos dejan de ser obligatorios y ofrecen "Sin vehículo" / "Sin conductor". Sin cambios en BD. | `e2e/b103-inc03.mjs` (API y pantalla): crear con ninguno, solo uno o ambos; quitarlos al editar; la lista muestra "—"; asignar y quitar el vehículo desde el detalle; el gasto de incidente ofrece el incidente sin vehículo. |
| 2026-12-26 | B10.4 | Un estudiante no se puede asignar a una ruta inactiva. Los que ya estaban en la ruta cuando se desactivó la conservan y se pueden editar sin cambiarla. | API: `StudentService` revisa la ruta al crear y al editar; responde 409 (`InactiveRouteException`) sin guardar nada. Pantalla: el formulario solo ofrece rutas activas, más la actual del estudiante; si la ruta se desactiva con el formulario abierto, muestra "Esa ruta está inactiva. Elige otra.". Los filtros siguen mostrando todas las rutas. Sin cambios en BD. | `e2e/b104-rut04.mjs` (API y pantalla): crear y mover a una ruta inactiva responde 409 sin cambios; quien ya estaba en ella se edita sin problema; opciones del formulario y de los filtros; ruta desactivada con el formulario abierto. |
| 2026-12-26 | B10.4 (vehículos) | La misma regla para los vehículos: uno inactivo no se puede asignar a incidentes, mantenimientos, transportes especiales ni gastos de combustible. Los registros que ya lo tenían lo conservan y se pueden editar o completar. | API: los cuatro controladores responden 409 (`The vehicle is inactive.`) al crear o al cambiar a un vehículo inactivo, sin guardar nada. Pantalla: los formularios solo ofrecen vehículos activos, más el actual del registro; si se desactiva con el formulario abierto, muestra "Ese vehículo está inactivo. Elige otro.". Los filtros siguen mostrando todos. Sin cambios en BD. | `e2e/b104-veh.mjs` (API y pantalla), en los cuatro tipos de registro. |
| 2026-12-26 | B10.4 (choferes y empleados) | La misma regla para las personas: un chofer inactivo no se puede asignar a incidentes, transportes especiales ni gastos de combustible, y a un empleado inactivo no se le pueden registrar gastos de salario. Los registros que ya los tenían los conservan y se pueden editar o completar. | API: los cuatro controladores responden 409 (`The driver is inactive.` o `The employee is inactive.`) al crear o al cambiar a uno inactivo, sin guardar nada. Pantalla: los formularios solo ofrecen los activos, más el actual del registro; si se desactiva con el formulario abierto, muestra "Ese conductor está inactivo. Elige otro." o "Ese empleado está inactivo. Elige otro.". Los filtros siguen mostrando todos. Sin cambios en BD. | `e2e/b104-empl.mjs` (API y pantalla), en los cuatro tipos de registro. |
