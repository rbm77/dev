# Buslogix — Checklist de casos de prueba de integración (E2E)

> Pruebas **de inicio a fin**: Frontend (Next.js) → API (.NET) → procedimientos almacenados → MySQL, incluyendo los servicios en segundo plano (colas, workers, bot de WhatsApp, lectura de correo/SMS, IA Claude).
> **No son pruebas unitarias.** Cada caso es un *prompt* breve para ejecutar después en otra sesión.
> Marca `[x]` cuando el caso se haya ejecutado y anota el resultado en la columna de notas del resumen final.

---

## 0. Cómo usar este documento

### 0.1 Formato de cada caso

```
- [ ] **ID** <tipo> · Req: <requisitos> — **Título**
  > Prompt: instrucción para ejecutar en otra sesión.
```

| Tipo | Significado |
|---|---|
| ✅ | Camino feliz: debe funcionar. |
| ❌ | Caso negativo: el sistema debe **rechazar** o manejar el error correctamente. |
| ⚠️ | **Posible error de lógica** detectado al leer el código. El prompt pide confirmar el comportamiento real y reportarlo (no asumir que es correcto). |

### 0.2 Convenciones que asumen todos los prompts

- **Verificar siempre en 4 capas** cuando aplique: (1) lo que muestra el Frontend, (2) el código HTTP y cuerpo de la API, (3) las filas en MySQL, (4) la línea correspondiente en `Logs/buslogix-AAAAMMDD.log` (incluye `RequestId` y `CompanyId`).
- **Empresas de prueba:** `Empresa A` (principal) y `Empresa B` (solo para pruebas de aislamiento).
- **Usuarios de prueba** (se crean en SETUP):
  - `admin_a` — rol con **todos** los recursos en escritura + usuario de proceso crítico (Empresa A).
  - `operador_a` — rol con escritura en todo, **no** crítico (Empresa A).
  - `lector_a` — rol solo lectura en todo (Empresa A).
  - `sinrol_a` — rol **sin ningún permiso** (Empresa A).
  - `admin_b` — admin crítico de Empresa B.
- **Simular disparadores externos** (tareas periódicas): llamar el endpoint con `curl`/`Invoke-RestMethod` y el encabezado `X-Api-Key: <clave del servicio>`. **No** crear cron ni tareas programadas. La respuesta esperada es `202 Accepted` y el trabajo ocurre en segundo plano: esperar unos segundos y verificar BD + log del resumen ("... completed: ...").
- **Simular el webhook de WhatsApp**: `POST /whatsapp-webhook` con el cuerpo crudo y el encabezado `X-Hub-Signature-256: sha256=<HMAC-SHA256 en hex minúsculas del cuerpo exacto usando WhatsApp:AppSecret>`. Estructura mínima:
  `{"entry":[{"changes":[{"value":{"metadata":{"phone_number_id":"<ID>"},"messages":[{"from":"<waId>","type":"text","text":{"body":"..."}}]}}]}]}`
  — imagen: `"type":"image","image":{"id":"<mediaId>"}` — botón: `"type":"interactive","interactive":{"type":"button_reply","button_reply":{"id":"confirm"}}` — lista: `"interactive":{"type":"list_reply","list_reply":{"id":"<studentId>"}}`.
- **Simular el paso del tiempo**: cuando un caso dependa de fechas (purga a 3 días, periodos futuros), está permitido ajustar fechas directamente en BD (`UPDATE ... SET extracted_at = NOW() - INTERVAL 4 DAY`, etc.) y dejarlo anotado.
- **Mensajes bancarios de ejemplo** (coinciden con `extraction-patterns.json`):
  - SPEI: `Recibiste una transferencia SPEI por $1,500.00 con referencia ABC123 el 28/11/2026`
  - OXXO: `Depósito en OXXO confirmado: monto $1,500.00, folio XYZ789`

---

## 1. Requisitos previos (habilitar antes de ejecutar)

Cada caso indica en `Req:` qué necesita. Habilita y marca estos primero:

- [x] **R1 — Base de datos**: MySQL 8 con `dev/Database/Schemas/*.sql` cargado (tablas + `buslogix_routines.sql`). Cadena de conexión en `appsettings.json` apuntando a ella.
- [x] **R2 — Datos semilla** (el repo **no** trae inserts): filas en `resource` (los **26** recursos con descripción idéntica a `Common/Auth/Resources.cs`), `maintenance_type` (1 Preventivo, 2 Correctivo, 3 Inspección técnica), `incident_type` (1 Accidente, 2 Avería, 3 Retraso, 4 Infracción, 5 Evento de seguridad), `company` A y B activas, roles, usuarios y `critical_process_user`. **Las contraseñas deben fijarse por SQL** (la API genera contraseñas aleatorias y no las entrega a nadie).
- [x] **R3 — Backend en ejecución** con perfil `https` (`https://localhost:7108`). Certificado de desarrollo confiable (`dotnet dev-certs https --trust`).
- [x] **R4 — Frontend en ejecución** (`npm run dev`) con `API_BASE_URL=https://localhost:7108`. Ojo: usar la URL `http://` del backend provoca un 307 por `UseHttpsRedirection` y el frontend **no sigue redirecciones** → todo falla. Si Node rechaza el certificado, configurar `NODE_EXTRA_CA_CERTS`.
- [x] **R5 — JWT** configurado (`JWT:SecretKey`, `ValidIssuer`, `ValidAudience`).
- [x] **R6 — Claves de servicio**: llenar las 7 claves de `ServiceApiKeys` con valores **distintos** (`SmsIngestionService`, `EmailRetrievalService`, `PaymentMatchingService`, `PaymentAutoApprovalService`, `PaymentPeriodSchedulingService`, `MessageExtractionRetryService`, `MessageExtractionPurgeService`). Hoy están vacías → ningún disparador funciona.
- [ ] **R7 — API de Claude (Anthropic)**: `LlmFallback:ApiKey` con **crédito disponible** (user-secrets o variable `LlmFallback__ApiKey`). Sin la clave el backend **no arranca**; para pruebas sin IA basta una clave cualquiera, pero los casos marcados R7 necesitan una real. Revisar que `LlmFallback:Model` sea un modelo válido.
- [ ] **R8 — WhatsApp Business (Meta)**: app de Meta con número de prueba, `phone_number_id`, token de acceso, `WhatsApp:AppSecret` y `WhatsApp:VerifyToken` configurados, y un teléfono real registrado como destinatario de prueba (para **recibir** las respuestas del bot). Para subir imágenes simuladas: `POST https://graph.facebook.com/<ver>/<phone_number_id>/media` devuelve un `mediaId` utilizable.
- [ ] **R9 — Webhook público** (solo si se prueba con mensajes reales desde el teléfono): túnel HTTPS (ngrok o similar) hacia el backend y webhook suscrito en Meta. No hace falta para simular con `POST` firmado.
- [ ] **R10 — Cuenta Gmail** con IMAP habilitado y **contraseña de aplicación** (la búsqueda usa `X-GM-RAW`, solo funciona con Gmail) + una segunda casilla que puedas usar como "remitente bancario".
- [ ] **R11 — App Android SMS Bridge** instalada en un teléfono con SIM, permiso RECEIVE_SMS y alcance HTTPS al backend (túnel o IP con certificado válido). Opcional: los casos de SMS se pueden simular con `POST /sms-ingestion/receive`.
- [x] **R12 — Acceso a los logs** del backend (`Logs/`) y a un cliente MySQL.

---

## 2. Preparación de datos base (SETUP)

- [x] **SETUP-01** ✅ · Req: R1 R2 — **Verificar catálogos**
  > Prompt: Consulta `resource`, `maintenance_type` e `incident_type`. Confirma que `resource` tiene exactamente los 26 recursos de `Common/Auth/Resources.cs` con la misma escritura (el `AUTO_INCREMENT=26` del dump sugiere que podrían ser solo 25: identifica cuál falta si es así). Confirma que los ids de tipos coinciden con `Enums.cs`.
- [x] **SETUP-02** ✅ · Req: R1 R2 — **Crear empresas, roles y usuarios base**
  > Prompt: Inserta por SQL Empresa A y B (`is_active=1`, `auto_approval_enabled=0`), los roles "Admin", "Operador", "Lector", "SinPermisos" con sus `permission`, los `personal_data` + `user` descritos en §0.2 con contraseñas conocidas (máx. 10 caracteres), y marca `admin_a` y `admin_b` en `critical_process_user`. Verifica con login en el frontend de cada uno.
- [x] **SETUP-03** ✅ · Req: R3 R4 — **Datos operativos mínimos vía frontend**
  > Prompt: Con `admin_a` crea desde el frontend: 2 rutas, 2 grados, 2 vehículos, 2 empleados (uno chofer con licencia), 5 estudiantes activos (con cédulas distintas, uno sin cédula) y 1 inactivo. Anota los ids generados; los demás casos los reutilizan.

---

## 3. Autenticación y sesión (AUTH)

- [x] **AUTH-01** ✅ · Req: R3 R4 — **Login correcto**
  > Prompt: Inicia sesión con `admin_a` en `/login`. Verifica redirección a `/`, cookie httpOnly `buslogix-session`, y que el JWT contenga `cid`, `nameidentifier`, `permissions` (códigos numéricos de `PermissionMap`) y `exp` a 1 hora.
- [x] **AUTH-02** ❌ · Req: R3 R4 — **Contraseña incorrecta**
  > Prompt: Intenta login con contraseña errónea. Esperado: 401 "Invalid credentials." en API y mensaje "Usuario o contraseña incorrectos." en UI; no se crea cookie.
- [x] **AUTH-03** ❌ · Req: R3 R4 — **Usuario inactivo**
  > Prompt: Pon `is_active=0` a `operador_a` en BD e intenta iniciar sesión. Esperado: rechazo igual a credenciales inválidas.
- [x] **AUTH-04** ⚠️ · Req: R3 R4 — **Usuario cuyo rol no tiene permisos**
  > Prompt: Inicia sesión con `sinrol_a` (contraseña correcta). `TokenHandler` no genera token si la lista de permisos está vacía → la API responde 401 "Invalid credentials". Confirma y reporta si el mensaje confunde al usuario (contraseña correcta pero dice credenciales inválidas).
- [x] **AUTH-05** ❌ · Req: R4 — **Validaciones del formulario de login**
  > Prompt: Envía usuario vacío, contraseña vacía y contraseña de 11 caracteres. Esperado: errores de campo en UI sin llamar a la API.
- [x] **AUTH-06** ✅ · Req: R3 R4 — **Logout**
  > Prompt: Cierra sesión desde el menú de usuario. Verifica que la cookie se borre y que navegar a `/students` redirija a `/login?next=/students`.
- [x] **AUTH-07** ✅ · Req: R3 R4 — **Redirección `next` tras login**
  > Prompt: Sin sesión abre `/payments`, inicia sesión y verifica que regrese a `/payments`. Prueba también `next=//evil.com` y `next=/login`: debe ir a `/`.
- [x] **AUTH-08** ✅ · Req: R3 R4 — **Expiración de sesión (1 hora)**
  > Prompt: Modifica la cookie con un JWT expirado (o espera 1 h). Al navegar debe ir a `/login?expired=1`. Si el token es aceptado por el frontend pero la API responde 401, debe pasar por `/session-expired` y limpiar la cookie.
- [x] **AUTH-09** ❌ · Req: R3 R4 — **Token manipulado**
  > Prompt: Altera el payload del JWT (p. ej. cambia `cid` a la Empresa B) sin re-firmar y navega. El frontend lo decodifica sin verificar firma, pero la API debe responder 401 y enviar a `/session-expired`.
- [x] **AUTH-10** ✅ · Req: R3 R4 — **Usuario ya autenticado en páginas de invitado**
  > Prompt: Con sesión válida abre `/login` y `/forgot-password`. Esperado: redirección a `/`.
- [x] **AUTH-11** ✅ · Req: R3 R4 — **Olvidé mi contraseña (usuario existente)**
  > Prompt: En `/forgot-password` envía `lector_a`. Esperado: 202 y mensaje neutro. Verifica en BD que la contraseña cambió a 10 caracteres aleatorios.
- [x] **AUTH-12** ⚠️ · Req: R3 R4 — **La contraseña reseteada no llega a nadie**
  > Prompt: Tras AUTH-11 confirma que no se envía correo/SMS ni se devuelve la contraseña (observación 1 de la documentación): el usuario queda bloqueado. Repórtalo como defecto funcional.
- [x] **AUTH-13** ✅ · Req: R3 R4 — **Olvidé mi contraseña con usuario inexistente o inactivo**
  > Prompt: Envía un usuario que no existe y otro inactivo. Esperado: misma respuesta 202 (no revela existencia) y ningún cambio en BD.
- [x] **AUTH-14** ⚠️ · Req: R3 R4 — **Reset anónimo como vector de bloqueo**
  > Prompt: Sin sesión, llama `POST /users/reset-password` con el usuario `admin_a`. Confirma que cualquiera puede cambiarle la contraseña a otro usuario (y dejarlo sin acceso, ver AUTH-12). Reporta el riesgo.
- [x] **AUTH-15** ⚠️ · Req: R1 — **Contraseñas en texto plano**
  > Prompt: Revisa la tabla `user`: confirma que `password` se guarda sin cifrar y con máximo 10 caracteres (observación 3). Solo documentar.

---

## 4. Autorización transversal (SEC)

### 4.1 Permisos de rol

- [x] **SEC-01** ✅ · Req: R3 R4 — **Menú según permisos**
  > Prompt: Inicia sesión con `lector_a` y `admin_a` y compara el menú lateral/inferior: cada ítem de `lib/navigation.ts` solo aparece si el usuario tiene el permiso. Con `lector_a` no deben verse botones de crear/editar/borrar.
- [x] **SEC-02** ❌ · Req: R3 — **Escritura sin permiso de escritura (API directa)**
  > Prompt: Con el token de `lector_a` llama `POST /vehicles` con un cuerpo válido. Esperado: 403 y ninguna fila nueva.
- [x] **SEC-03** ❌ · Req: R3 R4 — **Acceso por URL a pantalla sin permiso**
  > Prompt: Con un usuario sin `PAYMENT.READ` abre directamente `/payments` y `/payments/new`. Esperado: pantalla "sin acceso" (`no-access`) o 403 manejado, nunca datos.
- [x] **SEC-04** ✅ · Req: R3 — **WRITE implica READ**
  > Prompt: Crea un rol con solo `VEHICLE` en escritura, inicia sesión y llama `GET /vehicles`. Esperado: 200 (el `PermissionHandler` acepta WRITE para requisitos READ).
- [x] **SEC-05** ⚠️ · Req: R3 R4 — **Los cambios de permisos no aplican hasta re-login**
  > Prompt: Con `operador_a` logueado, quita a su rol el permiso `VEHICLE`. Sin cerrar sesión intenta crear un vehículo. Confirma que sigue pudiendo hasta 1 hora (los permisos viajan en el JWT). Igual con desactivar el usuario (`is_active=0`): el token sigue sirviendo. Reportar como riesgo.

### 4.2 Proceso crítico (doble candado)

- [x] **SEC-06** ❌ · Req: R3 R4 — **Borrado por usuario no crítico**
  > Prompt: Con `operador_a` (WRITE, no crítico) intenta borrar un vehículo desde la UI. Esperado: 403 con el mensaje "...requieren un usuario de proceso crítico" y el registro intacto.
- [x] **SEC-07** ✅ · Req: R3 R4 R12 — **Borrado por usuario crítico deja log**
  > Prompt: Con `admin_a` borra un vehículo sin dependencias. Verifica 204, fila eliminada y línea `Warning` "Critical process: deleting Vehicle X by user Y (company Z)".
- [x] **SEC-08** ❌ · Req: R3 — **Recorrido de todas las acciones protegidas**
  > Prompt: Con el token de `operador_a` llama cada endpoint 🔒 del anexo de la documentación (DELETE de usuarios, roles, empleados, salarios, estudiantes, contactos, vehículos, rutas, grados, mantenimientos, incidentes, transportes, gastos, pagos, vacaciones, exoneraciones, reglas de cobro, cuentas de correo, remitentes, cuentas WhatsApp; PUT de usuarios, permisos, pagos, gastos de todos los tipos, vacaciones, exoneraciones, reglas de cobro, transportes especiales). Todos deben dar 403 sin cambios en BD. Anota cualquiera que no lo haga.
- [x] **SEC-09** ✅ · Req: R3 — **Acciones no protegidas permitidas a no críticos**
  > Prompt: Con `operador_a` verifica que sí puede: actualizar estudiante, vehículo, ruta, grado, empleado, rol (descripción), contacto, mantenimiento, incidente, cuentas de correo/WhatsApp, completar mantenimiento/transporte. Confirma que coincide con la tabla de la documentación §4.3.

### 4.3 Aislamiento multiempresa

- [x] **SEC-10** ❌ · Req: R3 — **Leer registro de otra empresa**
  > Prompt: Con `admin_b` llama `GET /students/{id}` usando un id que existe solo en Empresa A (y que no exista en B). Esperado: 404. Repite con vehículos, pagos y solicitudes de pago.
- [x] **SEC-11** ❌ · Req: R3 — **Ids repetidos entre empresas**
  > Prompt: Asegura que Empresa A y B tengan un estudiante con el mismo `id` (ids son por empresa). Con `admin_b` consulta/edita ese id y confirma en BD que solo cambió el de Empresa B.
- [x] **SEC-12** ❌ · Req: R3 — **Empresa ajena por URL**
  > Prompt: Con `admin_a` llama `GET /companies/{idEmpresaB}` y `PUT`. Esperado: 403.
- [x] **SEC-13** ✅ · Req: R3 R4 — **Listas solo muestran la propia empresa**
  > Prompt: Crea datos en B y verifica que ninguna lista ni buscador (combobox de estudiantes/usuarios en `/api/lookups/*`) del frontend de A los muestre.

### 4.4 Claves de servicio

- [x] **SEC-14** ❌ · Req: R3 R6 — **Endpoint de servicio sin clave / con JWT**
  > Prompt: Llama `POST /payment-periods/schedule` sin encabezado y luego con el JWT de `admin_a`. Esperado: 401 en ambos.
- [x] **SEC-15** ❌ · Req: R3 R6 R12 — **Clave inválida**
  > Prompt: Llama un endpoint de servicio con `X-Api-Key: invalida`. Esperado: 401 y log `Warning` "Invalid API key presented."
- [x] **SEC-16** ❌ · Req: R3 R6 — **Clave de otro servicio**
  > Prompt: Llama `POST /email-ingestion/poll` con la clave de `SmsIngestionService`. Esperado: 403. Repite la matriz completa: cada uno de los 7 endpoints de servicio solo acepta su propia clave.
- [x] **SEC-17** ❌ · Req: R3 R6 — **Clave de servicio en endpoints de usuario**
  > Prompt: Llama `GET /students` con una clave de servicio válida. Esperado: 401 (el esquema por defecto es JWT).
- [x] **SEC-18** ⚠️ · Req: R3 R6 — **Claves vacías o duplicadas**
  > Prompt: Deja una clave de servicio vacía y confirma que ese servicio no puede autenticarse. Luego pon dos servicios con la misma clave: confirma que gana el primero de la lista y el otro recibe 403. Documentar como riesgo de configuración.

---

## 5. Empresa (COMP)

- [x] **COMP-01** ✅ · Req: R3 R4 — **Ver y editar empresa**
  > Prompt: En `/settings/company` cambia nombre, teléfono, correo y activa "aprobación automática". Verifica en `company` los cambios y que `is_active` **no** cambió (se re-lee del servidor).
- [x] **COMP-02** ❌ · Req: R4 — **Validaciones**
  > Prompt: Nombre vacío, nombre de 51 caracteres, correo inválido, teléfono con letras o >12 caracteres. Esperado: errores de campo, sin llamada a la API.
- [x] **COMP-03** ❌ · Req: R3 R4 — **Sin permiso de escritura**
  > Prompt: Con `lector_a` verifica que la pantalla es de solo lectura y que `PUT /companies/{id}` directo da 403.
- [x] **COMP-04** ⚠️ · Req: R3 R4 — **Empresa inactiva sigue operando**
  > Prompt: Pon `company.is_active=0` a Empresa A. Verifica: (a) los usuarios aún pueden iniciar sesión y operar (`authenticate_user` no revisa la empresa); (b) `schedule` ya no le genera periodos; (c) `auto-approve` no la aprueba; (d) el bot de WhatsApp y la lectura de correos **siguen** procesando sus mensajes; (e) `match-pending` sigue validando. Reporta si es el comportamiento deseado.

---

## 6. Usuarios y perfil (USR)

- [ ] **USR-01** ✅ · Req: R3 R4 — **Crear usuario nuevo**
  > Prompt: En `/settings/users/new` crea un usuario con cédula nueva y rol Lector. Verifica 201, filas en `personal_data` y `user` con el mismo `id`, contraseña aleatoria de 10 caracteres en BD.
- [ ] **USR-02** ⚠️ · Req: R3 R4 — **El usuario creado no conoce su contraseña**
  > Prompt: Tras USR-01 confirma que la UI no muestra ni envía la contraseña generada; el nuevo usuario no puede entrar sin intervención por SQL (observación 1).
- [ ] **USR-03** ✅ · Req: R3 R4 — **Crear usuario a partir de un empleado existente**
  > Prompt: Crea un usuario con la misma cédula de un empleado existente. Esperado: reutiliza el `personal_data.id` del empleado (verifica `user.id = employee.id`). Confirma que se sobrescribieron nombre/dirección/teléfono/correo del empleado con los del formulario de usuario.
- [ ] **USR-04** ❌ · Req: R3 R4 — **Cédula de un usuario ya existente**
  > Prompt: Crea un usuario con la cédula de `lector_a`. El procedimiento reutiliza el id y el INSERT en `user` choca por PK → 500 genérico. Verifica el mensaje que muestra la UI y que no quedaron datos a medias (rollback; ojo: el UPDATE previo de `personal_data` debe revertirse).
- [ ] **USR-05** ❌ · Req: R3 R4 — **Username duplicado (global)**
  > Prompt: Crea un usuario con el username de un usuario de **Empresa B**. `username` es UNIQUE global → 500. Verifica mensaje en UI y anota que revela que el nombre existe en otra empresa.
- [ ] **USR-06** ❌ · Req: R4 — **Validaciones del formulario**
  > Prompt: Sin rol, cédula >12, nombre vacío, correo inválido, teléfono con letras. Esperado: errores de campo.
- [ ] **USR-07** ✅ · Req: R3 R4 — **Listar y filtrar usuarios**
  > Prompt: Filtra por rol, activo, cédula, nombre y apellido; verifica paginación (pageSize por defecto 20) y que los totales coincidan con un `SELECT COUNT(*)`.
- [ ] **USR-08** ✅ · Req: R3 R4 — **Editar usuario (crítico)**
  > Prompt: Con `admin_a` cambia rol, estado y datos personales de un usuario. Verifica `user` y `personal_data` y el log `Warning` de proceso crítico.
- [ ] **USR-09** ⚠️ · Req: R3 R4 — **Editar cédula a una existente**
  > Prompt: Cambia la cédula de un usuario a la cédula de otro empleado. No hay restricción única → quedan dos `personal_data` con la misma cédula. Luego crea un empleado con esa cédula y observa a cuál id se asocia (`LIMIT 1`). Reportar.
- [ ] **USR-10** ✅ · Req: R3 R4 — **Borrar usuario que no es empleado**
  > Prompt: Borra un usuario sin vínculo de empleado. Verifica que se eliminó de `user` y de `personal_data`.
- [ ] **USR-11** ✅ · Req: R3 R4 — **Borrar usuario que también es empleado**
  > Prompt: Borra el usuario creado en USR-03. Verifica que `personal_data` se conserva y el empleado sigue intacto.
- [ ] **USR-12** ❌ · Req: R3 R4 — **Borrar usuario crítico**
  > Prompt: Intenta borrar un usuario que está en `critical_process_user`. La FK RESTRICT debe impedirlo → 500 genérico. Verifica mensaje en UI y que no se borró nada.
- [ ] **USR-13** ✅ · Req: R3 R4 — **Ver y editar mi perfil**
  > Prompt: En `/profile` cambia nombre, teléfono y username. Verifica BD. Luego cierra sesión e inicia con el nuevo username.
- [ ] **USR-14** ❌ · Req: R3 — **Editar perfil ajeno**
  > Prompt: Con `lector_a` llama `PUT /users/{idDeOtro}/own` y `GET /users/{idDeOtro}/own`. Esperado: 403.
- [ ] **USR-15** ❌ · Req: R3 R4 — **Mi perfil con username ya usado**
  > Prompt: Cambia tu username al de otro usuario. Esperado: 500 por UNIQUE; mensaje genérico, sin cambios en BD.
- [ ] **USR-16** ✅ · Req: R3 R4 — **Cambiar mi contraseña**
  > Prompt: Cambia la contraseña desde el perfil (confirmación igual). Verifica BD y login con la nueva.
- [ ] **USR-17** ❌ · Req: R3 R4 — **Cambio de contraseña inválido**
  > Prompt: Confirmación distinta, contraseña vacía, 11 caracteres; y por API `PUT /users/{otroId}/password` → 403, cuerpo sin contraseña → 400.

---

## 7. Roles y permisos (ROL)

- [ ] **ROL-01** ✅ · Req: R3 R4 — **CRUD de roles**
  > Prompt: Crea, edita la descripción y lista roles con filtro por descripción. Verifica `role`.
- [ ] **ROL-02** ❌ · Req: R4 — **Validaciones de rol**
  > Prompt: Descripción vacía y de 31 caracteres.
- [ ] **ROL-03** ✅ · Req: R3 R4 — **Asignar permisos**
  > Prompt: En `/settings/roles/{id}` asigna lectura a STUDENT y escritura a PAYMENT. Guarda y verifica `permission` (solo los asignados, `is_editable` correcto). Inicia sesión con un usuario de ese rol y comprueba el menú.
- [ ] **ROL-04** ✅ · Req: R3 R4 — **Quitar permisos reemplaza el conjunto**
  > Prompt: Pon un recurso en "Sin acceso" y guarda. Verifica que la fila se borró de `permission`.
- [ ] **ROL-05** ⚠️ · Req: R3 R4 — **Guardar sin cambios**
  > Prompt: Guarda los permisos sin cambiar nada vía API directa. `update_permissions` devuelve 0 filas → 404. Confirma que el frontend lo trata como éxito (lo intercepta) y que la API sí devuelve 404 (semántica incorrecta).
- [ ] **ROL-06** ✅ · Req: R3 R4 — **Recursos de modo único**
  > Prompt: Verifica que en el editor DEBTOR y PAYMENT_REQUEST solo ofrecen "Lectura" y PAYMENT_APPROVAL solo "Escritura".
- [ ] **ROL-07** ⚠️ · Req: R3 — **Modo inválido por API**
  > Prompt: Por API asigna DEBTOR con `isEditable=true` y PAYMENT_APPROVAL con `isEditable=false`. Inicia sesión con ese rol: `DEBTOR.WRITE` y `PAYMENT_APPROVAL.READ` no existen en `PermissionMap`, se descartan del token → el usuario **pierde** acceso a morosos y aprobación. Confirmar y reportar (falta validación en backend).
- [ ] **ROL-08** ❌ · Req: R3 — **Recurso inexistente**
  > Prompt: Envía `resourceId: 999`. FK → 500, rollback. Verifica que no se borró ningún permiso previo.
- [ ] **ROL-09** ❌ · Req: R3 R4 — **Editar permisos sin ser crítico**
  > Prompt: Con `operador_a` intenta guardar permisos. Esperado: 403.
- [ ] **ROL-10** ❌ · Req: R3 R4 — **Borrar rol con usuarios asignados**
  > Prompt: Con `admin_a` borra el rol "Lector". FK RESTRICT → 500. Verifica que nada cambió.
- [ ] **ROL-11** ⚠️ · Req: R3 R4 — **Borrar rol sin usuarios pero con permisos**
  > Prompt: Crea un rol, asígnale permisos (sin usuarios) y bórralo. `permission` tiene FK RESTRICT a `role` → probablemente 500. Confirma si se puede borrar un rol que tenga permisos asignados; si no, reportar.

---

## 8. Usuarios de proceso crítico (CRIT)

- [x] **CRIT-01** ✅ · Req: R3 R4 — **Ver lista de críticos**
  > Prompt: Abre `/settings/critical-users` con `admin_a` y compara con `critical_process_user` + nombres de `personal_data`.
- [x] **CRIT-02** ✅ · Req: R3 R4 R12 — **Agregar y quitar críticos**
  > Prompt: Agrega `operador_a` y guarda; verifica BD y log. Luego verifica que `operador_a` ya puede borrar (SEC-06 ahora pasa). Quítalo y verifica.
- [x] **CRIT-03** ✅ · Req: R3 R4 — **Arranque (bootstrap) sin críticos**
  > Prompt: Vacía `critical_process_user` de Empresa A. Con `operador_a` (USER.WRITE, no crítico) asigna los primeros críticos. Esperado: permitido. Después, un no crítico ya no puede cambiar la lista (403).
- [x] **CRIT-04** ❌ · Req: R3 — **Lista vacía**
  > Prompt: `PUT /users/critical-process` con `[]`. Esperado: 400 "At least one critical process user is required."
- [x] **CRIT-05** ⚠️ · Req: R3 R4 — **Quitarse a sí mismo**
  > Prompt: `admin_a` guarda la lista sin incluirse. Confirma que se permite y que pierde de inmediato el doble candado. Si era el único crítico y queda otro, verifica; si deja la lista solo con usuarios inactivos, documentar el riesgo de quedar sin críticos operativos.
- [x] **CRIT-06** ❌ · Req: R3 — **Usuario inexistente o de otra empresa**
  > Prompt: Envía el id de un usuario de Empresa B / un id inexistente. FK → 500, rollback; la lista previa debe quedar intacta.
- [x] **CRIT-07** ⚠️ · Req: R3 R4 — **Guardar sin cambios**
  > Prompt: Igual que ROL-05: guardar la misma lista devuelve 404 desde la API; el frontend lo trata como éxito.
- [x] **CRIT-08** ⚠️ · Req: R3 — **Crítico desactivado**
  > Prompt: Desactiva (`is_active=0`) un usuario crítico con sesión abierta. Confirma que mientras su token viva sigue ejecutando acciones críticas (la verificación de crítico es en vivo, pero no revisa `is_active`).

---

## 9. Empleados, choferes y salarios (EMPL)

- [ ] **EMPL-01** ✅ · Req: R3 R4 — **Crear empleado no chofer**
  > Prompt: Crea un empleado sin licencia. Verifica `personal_data` y `employee`, y que no hay fila en `driver`.
- [ ] **EMPL-02** ✅ · Req: R3 R4 — **Crear empleado chofer**
  > Prompt: Crea un empleado con "Es chofer", número de licencia y vencimiento. Verifica fila en `driver`. Confirma que aparece en los selectores de chofer (incidentes, combustible, transportes).
- [ ] **EMPL-03** ❌ · Req: R4 — **Chofer sin datos de licencia**
  > Prompt: Activa "Es chofer" sin licencia o sin fecha; licencia de 18 caracteres. Esperado: errores de campo.
- [ ] **EMPL-04** ✅ · Req: R3 R4 — **Convertir a chofer y dejar de serlo**
  > Prompt: Edita un empleado para agregarle licencia (debe crear `driver`), cambia la licencia (actualiza), luego quítale "Es chofer" (borra `driver`).
- [ ] **EMPL-05** ⚠️ · Req: R3 R4 — **Quitar chofer con historial**
  > Prompt: A un chofer con incidentes, gastos de combustible o transportes especiales asociados, quítale "Es chofer". El DELETE en `driver` falla por FK → 500 y rollback de **toda** la edición (también los datos personales). Confirma el mensaje y reporta.
- [ ] **EMPL-06** ❌ · Req: R3 R4 — **Empleado con cédula de otro empleado**
  > Prompt: Crea un empleado con la cédula de un empleado existente. Choca PK en `employee` → 500; verifica rollback (el `personal_data` no debe quedar sobrescrito).
- [ ] **EMPL-07** ✅ · Req: R3 R4 — **Empleado con cédula de un usuario**
  > Prompt: Crea un empleado con la cédula de `lector_a`. Debe reutilizar su id y sobrescribir sus datos personales. Verifica `employee.id = user.id`.
- [ ] **EMPL-08** ✅ · Req: R3 R4 — **Listar y filtrar empleados**
  > Prompt: Filtra por activo, cédula, nombre, apellido; verifica paginación.
- [ ] **EMPL-09** ✅ · Req: R3 R4 — **Borrar empleado sin dependencias**
  > Prompt: Con `admin_a` borra un empleado sin salarios ni historial. Verifica que se borró `driver`, `employee` y `personal_data` (si no es usuario).
- [ ] **EMPL-10** ❌ · Req: R3 R4 — **Borrar empleado con salarios / gastos / incidentes**
  > Prompt: Intenta borrar un empleado con salarios o con `salary_expense`, y un chofer con incidentes. FK → 500, rollback. Verifica mensaje.
- [ ] **EMPL-11** ✅ · Req: R3 R4 — **Agregar salarios**
  > Prompt: En el panel de salarios agrega dos montos. Verifica `salary` con ids consecutivos por empleado y `start_date` = hoy (asignado por BD, no editable).
- [ ] **EMPL-12** ❌ · Req: R4 — **Salario inválido**
  > Prompt: Monto 0, negativo, con 3 decimales, mayor a 99,999,999.99.
- [ ] **EMPL-13** ✅ · Req: R3 R4 — **Borrar salario (crítico)**
  > Prompt: Borra un salario con `admin_a` (204) y con `operador_a` (403).
- [ ] **EMPL-14** ❌ · Req: R3 — **Salario de empleado inexistente**
  > Prompt: `POST /employees/9999/salaries`. FK → 500 (o 400). Documentar.

---

## 10. Vehículos (VEH)

- [ ] **VEH-01** ✅ · Req: R3 R4 — **CRUD de vehículos**
  > Prompt: Crea un vehículo con placa en minúsculas; verifica que se guardó en mayúsculas. Edita kilometraje y estado. Lista con filtros de placa (coincidencia exacta), marca, modelo y activo.
- [ ] **VEH-02** ❌ · Req: R4 — **Validaciones**
  > Prompt: Año < 1950 o > año actual+1, capacidad 0 o 1000, kilometraje negativo, placa de 11 caracteres, marca/modelo de 16.
- [ ] **VEH-03** ⚠️ · Req: R3 R4 — **Placas duplicadas**
  > Prompt: Crea dos vehículos con la misma placa. No hay restricción única → se permite. Reportar si debe impedirse.
- [ ] **VEH-04** ❌ · Req: R3 R4 — **Borrar vehículo con historial**
  > Prompt: Borra un vehículo con mantenimientos, incidentes, combustible o transportes. FK → 500. Verifica mensaje.
- [ ] **VEH-05** ✅ · Req: R3 R4 — **Borrar vehículo sin historial**
  > Prompt: Con `admin_a`, 204 y fila eliminada.

---

## 11. Rutas y grados (RUT / GRD)

- [ ] **RUT-01** ✅ · Req: R3 R4 — **CRUD de rutas**
  > Prompt: Crea, edita (nombre, descripción, activa), filtra por nombre/activo en `/routes` (diálogo). Verifica `route`.
- [ ] **RUT-02** ❌ · Req: R4 — **Validaciones de ruta**
  > Prompt: Nombre vacío / 31 caracteres, descripción de 71.
- [ ] **RUT-03** ❌ · Req: R3 R4 — **Borrar ruta con estudiantes**
  > Prompt: FK → 500; verificar mensaje y que la ruta sigue.
- [ ] **RUT-04** ⚠️ · Req: R3 R4 — **Ruta inactiva con estudiantes**
  > Prompt: Desactiva una ruta con estudiantes y verifica si se puede seguir asignando a nuevos estudiantes (no hay validación). Documentar.
- [ ] **GRD-01** ✅ · Req: R3 R4 — **CRUD de grados**
  > Prompt: Crea, edita y filtra grados en `/grades`. Verifica `grade`.
- [ ] **GRD-02** ❌ · Req: R3 R4 — **Validaciones y borrado con estudiantes**
  > Prompt: Descripción vacía/31 caracteres; borrar grado con estudiantes → 500.

---

## 12. Estudiantes, contactos y QR (EST)

- [ ] **EST-01** ✅ · Req: R3 R4 — **Crear estudiante**
  > Prompt: Crea un estudiante con ruta y grado. Verifica `student.entry_date` = fecha de hoy (asignada por BD) y que no es editable desde la UI.
- [ ] **EST-02** ❌ · Req: R4 — **Validaciones**
  > Prompt: Sin ruta/grado, nombre vacío, cédula de 13 caracteres.
- [ ] **EST-03** ❌ · Req: R3 — **Ruta o grado de otra empresa / inexistente**
  > Prompt: Por API crea un estudiante con `routeId` de Empresa B. FK compuesta → 500.
- [ ] **EST-04** ✅ · Req: R3 R4 — **Editar estudiante**
  > Prompt: Cambia ruta, grado y estado. Verifica que `entry_date` no cambia.
- [ ] **EST-05** ⚠️ · Req: R3 R4 — **Cédula duplicada entre estudiantes**
  > Prompt: Crea dos estudiantes activos con la misma cédula. Se permite; verifica el impacto en el bot (WA-07 mostrará ambos).
- [ ] **EST-06** ✅ · Req: R3 R4 — **Listar y filtrar**
  > Prompt: Filtra por activo, cédula (exacta), nombre y apellido (parcial), ruta y grado. Verifica orden por nombre y paginación.
- [ ] **EST-07** ❌ · Req: R3 R4 — **Borrar estudiante con dependencias**
  > Prompt: Borra un estudiante con contactos, pagos, solicitudes de pago o exoneraciones. FK → 500. Verifica mensaje.
- [ ] **EST-08** ✅ · Req: R3 R4 — **Borrar estudiante sin dependencias**
  > Prompt: Con `admin_a` → 204.
- [ ] **EST-09** ✅ · Req: R3 R4 — **Contactos CRUD**
  > Prompt: En el panel de contactos de un estudiante agrega dos teléfonos, edita uno, desactiva otro y borra (crítico). Verifica `contact` con ids por estudiante.
- [ ] **EST-10** ❌ · Req: R4 — **Validaciones de contacto**
  > Prompt: Sin teléfono, teléfono con letras o >12, descripción de 51.
- [ ] **EST-11** ❌ · Req: R3 — **Contacto de estudiante inexistente**
  > Prompt: `POST /students/9999/contacts` → FK 500.
- [ ] **EST-12** ✅ · Req: R3 R4 — **Generar QR**
  > Prompt: En `/students/qr` selecciona 3 estudiantes y genera. Verifica que cada QR decodifica al **id interno** del estudiante y que la descripción es "Nombre Apellido".
- [ ] **EST-13** ❌ · Req: R3 R4 — **Límites de QR**
  > Prompt: En UI intenta 21 estudiantes (debe bloquear). Por API envía 25 ids (solo 20 resultados), `size=0` y `size=100` (usa 20 por defecto), ids de Empresa B (se omiten silenciosamente), lista vacía.
- [ ] **EST-14** ✅ · Req: R3 R4 — **QR con permiso solo lectura**
  > Prompt: Con `lector_a` genera QR (requiere solo STUDENT.READ).

---

## 13. Mantenimientos (MANT)

- [ ] **MANT-01** ✅ · Req: R3 R4 — **Crear mantenimiento programado**
  > Prompt: Crea uno de cada tipo con fecha programada. Verifica `maintenance` + `scheduled_maintenance` y que aparece en "pendientes" ordenado por fecha.
- [ ] **MANT-02** ❌ · Req: R4 — **Validaciones**
  > Prompt: Sin vehículo, sin tipo, sin fecha, descripción de 101.
- [ ] **MANT-03** ⚠️ · Req: R3 — **Mantenimiento sin fecha programada (API)**
  > Prompt: Por API crea un mantenimiento con `scheduledDate: null`. No aparece en pendientes (requiere `scheduled_maintenance`) ni en completados → queda invisible. Confirmar y reportar.
- [ ] **MANT-04** ✅ · Req: R3 R4 — **Editar pendiente**
  > Prompt: Cambia fecha programada, tipo y vehículo. Verifica ambas tablas.
- [ ] **MANT-05** ✅ · Req: R3 R4 — **Completar**
  > Prompt: Completa con fecha real. Verifica `completed_date`, que se borró `scheduled_maintenance`, que sale de pendientes, aparece en completados y el contador de inicio baja.
- [ ] **MANT-06** ⚠️ · Req: R3 — **Completar dos veces / fecha futura**
  > Prompt: Completa uno ya completado con otra fecha y completa uno con fecha futura. Ambos se permiten (se sobrescribe). Documentar.
- [ ] **MANT-07** ✅ · Req: R3 R4 — **Editar completado**
  > Prompt: Edita la descripción de uno completado (el formulario envía `scheduledDate` null). Verifica que no se recrea `scheduled_maintenance` y sigue en completados.
- [ ] **MANT-08** ✅ · Req: R3 R4 — **Filtros**
  > Prompt: Filtra pendientes y completados por vehículo y tipo.
- [ ] **MANT-09** ❌ · Req: R3 R4 — **Borrar mantenimiento con gasto asociado**
  > Prompt: Crea un gasto de mantenimiento y borra el mantenimiento. FK RESTRICT → 500 y rollback (el `scheduled_maintenance` no debe perderse).
- [ ] **MANT-10** ✅ · Req: R3 R4 — **Borrar mantenimiento sin gastos**
  > Prompt: Con `admin_a`: borra fila programada y mantenimiento.

---

## 14. Incidentes (INC)

- [ ] **INC-01** ✅ · Req: R3 R4 — **CRUD de incidentes**
  > Prompt: Crea un incidente de cada tipo (1–5) con vehículo, chofer, fecha, descripción y acciones correctivas. Edita uno. Filtra por vehículo, chofer y tipo.
- [ ] **INC-02** ❌ · Req: R4 — **Validaciones**
  > Prompt: Sin fecha, tipo, vehículo o chofer; descripción/acciones de 151.
- [ ] **INC-03** ⚠️ · Req: R3 — **Incidente sin vehículo/chofer (API)**
  > Prompt: La BD permite `vehicle_id` y `driver_id` nulos pero el frontend los exige. Crea uno por API sin ellos y verifica cómo lo muestra el frontend (lista y detalle).
- [ ] **INC-04** ❌ · Req: R3 — **Chofer que no es chofer**
  > Prompt: Usa como `driverId` un empleado sin fila en `driver`. FK → 500.
- [ ] **INC-05** ❌ · Req: R3 R4 — **Borrar incidente con gasto**
  > Prompt: FK RESTRICT → 500. Sin gasto → 204 con `admin_a`.

---

## 15. Transportes especiales (TRE)

- [ ] **TRE-01** ✅ · Req: R3 R4 — **Crear y listar pendientes**
  > Prompt: Crea un transporte con vehículo, chofer, monto, descripción y fecha programada. Verifica `custom_transport` + `scheduled_custom_transport` y contador de inicio.
- [ ] **TRE-02** ❌ · Req: R4 — **Validaciones**
  > Prompt: Monto 0/negativo/3 decimales, sin fecha, sin chofer, descripción de 151.
- [ ] **TRE-03** ✅ · Req: R3 R4 — **Completar**
  > Prompt: Completa con fecha. Pasa a completados; se borra la fila programada.
- [ ] **TRE-04** ✅ · Req: R3 R4 — **Editar (solo crítico)**
  > Prompt: Edita monto y fecha con `admin_a` (log Warning). Con `operador_a` → 403.
- [ ] **TRE-05** ✅ · Req: R3 R4 — **Filtros y borrado**
  > Prompt: Filtra por vehículo y chofer en ambas listas; borra uno (crítico) y verifica ambas tablas.
- [ ] **TRE-06** ⚠️ · Req: R3 — **Sin fecha programada (API)**
  > Prompt: Igual que MANT-03: creado sin `scheduledDate` queda invisible.

---

## 16. Gastos (GAS)

- [ ] **GAS-01** ✅ · Req: R3 R4 — **Gasto general CRUD**
  > Prompt: En `/expenses/general` crea, edita (crítico) y borra (crítico) un gasto. Verifica `expense`.
- [ ] **GAS-02** ✅ · Req: R3 R4 — **Gasto de combustible**
  > Prompt: Crea uno con vehículo, chofer y litros. Verifica `expense` + `fuel_expense` con el mismo id. Edita (crítico). Filtra por fecha, vehículo, chofer.
- [ ] **GAS-03** ✅ · Req: R3 R4 — **Gasto de mantenimiento**
  > Prompt: Crea uno ligado a un mantenimiento; verifica `maintenance_expense`; filtra por mantenimiento.
- [ ] **GAS-04** ✅ · Req: R3 R4 — **Gasto de salario**
  > Prompt: Crea uno ligado a un empleado; verifica `salary_expense`; filtra por empleado.
- [ ] **GAS-05** ✅ · Req: R3 R4 — **Gasto de incidente**
  > Prompt: Crea uno ligado a un incidente; verifica `incident_expense`; filtra por incidente.
- [ ] **GAS-06** ✅ · Req: R3 R4 — **Separación de listas**
  > Prompt: Con gastos de los 5 tipos, verifica que la lista general **no** muestra los especiales y que cada lista especial solo muestra los suyos.
- [ ] **GAS-07** ❌ · Req: R4 — **Validaciones**
  > Prompt: Monto 0, 3 decimales, fecha vacía, litros 0 o decimales, sin vehículo/chofer/mantenimiento/empleado/incidente según el tipo.
- [ ] **GAS-08** ⚠️ · Req: R3 — **Borrar gasto especial vía endpoint general**
  > Prompt: Llama `DELETE /expenses/{idDeUnGastoDeCombustible}` (crítico). El CASCADE borra también el `fuel_expense`. Igual `GET /expenses/{id}` y `PUT /expenses/{id}` sobre un id especial. Documentar si debe impedirse.
- [ ] **GAS-09** ❌ · Req: R3 — **Edición de gasto especial sin ser crítico**
  > Prompt: `PUT /fuel-expenses/{id}` con `operador_a` → 403 (los 5 tipos).

---

## 17. Reglas y periodos de cobro (PER)

Escenario base: Empresa A sin reglas. Usa una fecha de inicio conocida (ej. hoy − 60 días).

- [ ] **PER-01** ✅ · Req: R3 R4 — **Primera regla crea el primer periodo**
  > Prompt: En `/payment-periods/new` crea la regla 1.500 cada 30 días con inicio hoy−60. Verifica `payment_period_request` (id 1) y **un** `payment_period` con `payment_date` = inicio.
- [ ] **PER-02** ❌ · Req: R4 — **Validaciones**
  > Prompt: Monto 0, días 0 o 367, fecha vacía.
- [ ] **PER-03** ✅ · Req: R3 R6 — **Disparar generación (simular disparador)**
  > Prompt: `POST /payment-periods/schedule` con clave `PaymentPeriodSchedulingService` → 202. Verifica que se creó **un** periodo (inicio+30) y el log "Payment period scheduling completed: X processed, 1 scheduled...".
- [ ] **PER-04** ✅ · Req: R3 R6 — **Recuperación de atrasos: un periodo por ejecución**
  > Prompt: Con la regla de hace 60 días, llama `schedule` varias veces (esperando entre llamadas). Cada ejecución agrega como máximo un periodo hasta que exista uno con fecha futura; luego reporta `skipped`. Verifica la secuencia de fechas.
- [ ] **PER-05** ✅ · Req: R3 R6 — **Omitir si ya hay un periodo futuro**
  > Prompt: Con un periodo futuro existente, llama `schedule` → `skipped` para esa empresa, sin filas nuevas.
- [ ] **PER-06** ✅ · Req: R3 R6 — **Empresa sin regla vigente**
  > Prompt: Empresa B sin reglas (o con regla de inicio futuro) → `skipped`.
- [ ] **PER-07** ✅ · Req: R3 R6 — **Empresa inactiva no se procesa**
  > Prompt: Desactiva Empresa B y verifica que no cuenta en `processed`.
- [ ] **PER-08** ✅ · Req: R3 R4 R6 — **Nueva regla (cambio de monto/frecuencia)**
  > Prompt: Crea una regla 1.800 cada 15 días con inicio = fecha del **último** periodo generado. Esperado: 201, sin periodo nuevo inmediato. Al llamar `schedule` (cuando no haya periodo futuro) el siguiente periodo = inicio + 15 y pertenece a la regla nueva (`request_id`). Verifica que el periodo con la fecha de inicio sigue ligado a la regla vieja (monto 1.500).
- [ ] **PER-09** ❌ · Req: R3 R4 — **Nueva regla con fecha distinta al último periodo**
  > Prompt: Crea una regla con inicio ≠ último periodo. Esperado: 400 y ningún cambio. Verifica el mensaje en UI.
- [ ] **PER-10** ⚠️ · Req: R3 R4 — **Dos reglas con la misma fecha de inicio**
  > Prompt: Tras PER-08 (sin llamar `schedule`), crea otra regla con la misma fecha de inicio. `insert_payment_period_request` solo compara con el último periodo → se acepta. Llama `schedule` y observa qué regla elige (orden por `start_date DESC` empatado). Reportar.
- [ ] **PER-11** ✅ · Req: R3 R4 — **Editar regla sin periodos (crítico)**
  > Prompt: Edita la regla creada en PER-08 antes de que genere periodos (cambia monto y días). Verifica BD y log.
- [ ] **PER-12** ❌ · Req: R3 R4 — **Editar regla con periodos**
  > Prompt: Edita la regla 1 (ya generó periodos). Esperado: 404 (el procedimiento no actualiza). Verifica mensaje en UI.
- [ ] **PER-13** ⚠️ · Req: R3 R4 — **Editar regla rompiendo la continuidad**
  > Prompt: Edita la regla sin periodos poniendo una fecha de inicio **posterior** al último periodo pero distinta de él. `update_payment_period_request` solo exige que sea mayor que las otras reglas → se acepta y genera un hueco. Confirmar y reportar (inconsistente con la regla de creación).
- [ ] **PER-14** ❌ · Req: R3 R4 — **Borrar regla con periodos**
  > Prompt: Con `admin_a` borra la regla 1. FK RESTRICT → 500. Verifica mensaje.
- [ ] **PER-15** ✅ · Req: R3 R4 — **Borrar regla sin periodos**
  > Prompt: 204 con `admin_a`; 403 con `operador_a`.
- [ ] **PER-16** ✅ · Req: R3 R4 — **Listar periodos y reglas**
  > Prompt: Verifica orden de periodos por fecha descendente, filtro por regla y paginación en `/payment-periods` y `/payment-periods/{id}`.
- [ ] **PER-17** ✅ · Req: R3 R6 — **Disparos simultáneos**
  > Prompt: Llama `schedule` 5 veces seguidas sin esperar. Todas responden 202; la cola admite 1 en curso + 1 en espera (las demás se descartan) y el `GET_LOCK` evita ejecuciones paralelas. Verifica en BD que no hay periodos duplicados y cuenta las líneas de resumen en el log.

---

## 18. Vacaciones (VAC)

- [ ] **VAC-01** ✅ · Req: R3 R4 — **CRUD de vacaciones**
  > Prompt: Crea un rango que incluya un periodo de cobro existente; edítalo y bórralo (ambos críticos). Verifica `vacation`.
- [ ] **VAC-02** ❌ · Req: R4 — **Validaciones**
  > Prompt: Fecha final anterior a la inicial, descripción vacía/51 caracteres.
- [ ] **VAC-03** ⚠️ · Req: R3 — **Rango invertido por API**
  > Prompt: Por API crea vacaciones con `endDate < startDate`. Se acepta (sin validación en backend) y nunca aplica. Reportar.
- [ ] **VAC-04** ✅ · Req: R3 R4 — **Efecto en morosos**
  > Prompt: Ver MOR-03.

---

## 19. Exoneraciones (EXO)

- [ ] **EXO-01** ✅ · Req: R3 R4 — **Exoneración específica CRUD**
  > Prompt: Crea una de 50 % para un estudiante en un periodo concreto; edítala y bórrala (críticos). Filtra por estudiante y periodo.
- [ ] **EXO-02** ✅ · Req: R3 R4 — **Exoneración periódica CRUD**
  > Prompt: Crea una de 25 % con rango de fechas; edítala y bórrala. Filtra por estudiante.
- [ ] **EXO-03** ❌ · Req: R4 — **Validaciones**
  > Prompt: Porcentaje 0, 100.01, 3 decimales; sin estudiante/periodo; fecha final < inicial; descripción vacía/51.
- [ ] **EXO-04** ❌ · Req: R3 — **Periodo de otra empresa o inexistente**
  > Prompt: Por API crea una específica con `paymentPeriodId` inexistente. FK → 500.
- [ ] **EXO-05** ⚠️ · Req: R3 — **Rango invertido por API**
  > Prompt: Periódica con `endDate < startDate` por API: se acepta y no aplica.
- [ ] **EXO-06** ✅ · Req: R3 R4 — **Efecto en morosos**
  > Prompt: Ver MOR-04 a MOR-07.

---

## 20. Pagos manuales (PAG)

- [ ] **PAG-01** ✅ · Req: R3 R4 — **Registrar pago sin referencia**
  > Prompt: En `/payments/new` registra un pago en efectivo (sin referencia). Verifica `payment` y que no hay fila en `payment_receipt_reference`.
- [ ] **PAG-02** ✅ · Req: R3 R4 — **Registrar pago con referencia**
  > Prompt: Registra un pago con referencia `REF001`. Verifica `payment_receipt_reference`. Filtra la lista por estudiante, fecha y referencia.
- [ ] **PAG-03** ❌ · Req: R4 — **Formato de referencia**
  > Prompt: Referencias con espacio, guion, `#`, 51 caracteres. Esperado: error de campo.
- [ ] **PAG-04** ⚠️ · Req: R3 R4 — **Referencia duplicada (mensaje)**
  > Prompt: Registra otro pago con `REF001`. El procedimiento devuelve -1 y la API responde **400** (no 500); el frontend solo traduce el 500 al mensaje de referencia duplicada → muestra "Revisa los datos ingresados". Confirmar y reportar.
- [ ] **PAG-05** ❌ · Req: R3 R4 — **Referencia que existe en una solicitud de pago pendiente**
  > Prompt: Con una solicitud de pago pendiente con referencia `WA111`, registra un pago manual con `WA111`. Esperado: rechazo.
- [ ] **PAG-06** ⚠️ · Req: R3 R4 — **Referencia usada por otra empresa**
  > Prompt: Con `admin_b` registra un pago con `REF001` (usada en A). Se rechaza (unicidad global, observación 7). Documentar.
- [ ] **PAG-07** ✅ · Req: R3 R4 — **Editar pago (crítico)**
  > Prompt: Cambia monto, fecha, estudiante y referencia. Verifica que la referencia vieja se liberó y la nueva quedó en `payment_receipt_reference`. Quitar la referencia también debe liberarla.
- [ ] **PAG-08** ⚠️ · Req: R3 R4 — **Editar con referencia duplicada**
  > Prompt: Edita un pago poniéndole una referencia ya usada. La API responde **404** ("El registro no existe o ya fue modificado"), mensaje engañoso. Confirmar y reportar.
- [ ] **PAG-09** ✅ · Req: R3 R4 — **Borrar pago libera la referencia**
  > Prompt: Borra (crítico) el pago con `REF001`; verifica cascada en `payment_receipt_reference` y que ahora se puede reutilizar `REF001`.
- [ ] **PAG-10** ❌ · Req: R3 — **Pago sin fecha por API**
  > Prompt: `POST /payments` sin `date`. La columna es NOT NULL → 500. Documentar (falta validación en API).
- [ ] **PAG-11** ⚠️ · Req: R3 R4 — **Pago a estudiante inactivo / monto superior a la deuda**
  > Prompt: Registra un pago a un estudiante inactivo y uno que supere la deuda. Ambos se aceptan; verifica cómo queda en morosos (no aparece con saldo negativo).
- [ ] **PAG-12** ❌ · Req: R3 R4 — **Selector de estudiante sin permiso STUDENT**
  > Prompt: Con un rol que tenga PAYMENT.WRITE pero no STUDENT.READ, abre `/payments/new`. Verifica si el combobox de estudiantes falla (usa `/api/lookups/students` que exige STUDENT). Documentar.

---

## 21. Solicitudes de pago — gestión manual (SOL)

Las solicitudes nacen del bot de WhatsApp. Para estos casos puedes crearlas con el flujo WA o insertarlas por SQL (`insert_payment_request`) dejando constancia.

- [ ] **SOL-01** ✅ · Req: R3 R4 — **Listar y filtrar**
  > Prompt: En `/payment-requests` filtra por estado (pendiente/validada), fecha de solicitud y referencia. Verifica el contador "Solicitudes por validar" en inicio.
- [ ] **SOL-02** ✅ · Req: R3 R4 — **Validar manualmente (empresa sin aprobación automática)**
  > Prompt: Valida una pendiente. Verifica `is_validated=1` y que sigue en la lista como validada, sin pago creado.
- [ ] **SOL-03** ✅ · Req: R3 R4 — **Aprobar validada**
  > Prompt: Aprueba la de SOL-02. Verifica: nuevo `payment` con fecha/monto/estudiante de la solicitud, `payment_receipt_reference` con su referencia, y la solicitud **eliminada**. La UI debe llevar o enlazar al pago.
- [ ] **SOL-04** ❌ · Req: R3 R4 — **Aprobar sin validar**
  > Prompt: Aprueba una pendiente. Esperado: 404 y mensaje "La solicitud debe estar validada para aprobarla, o ya no existe." Sin pago.
- [ ] **SOL-05** ✅ · Req: R3 R4 — **Rechazar pendiente y validada**
  > Prompt: Rechaza una pendiente y una validada. Ambas se eliminan sin crear pago. La referencia queda libre para reutilizarse.
- [ ] **SOL-06** ✅ · Req: R3 R4 — **Validar con aprobación automática activa**
  > Prompt: Activa "aprobación automática" en la empresa y valida una pendiente. Esperado: se convierte en pago de inmediato y la solicitud desaparece.
- [ ] **SOL-07** ⚠️ · Req: R3 R4 — **Falla silenciosa de la aprobación automática al validar**
  > Prompt: Con aprobación automática, provoca que la aprobación falle (p. ej. inserta antes por SQL esa referencia en `payment_receipt_reference`). `validate_payment_request` captura el error con un CONTINUE HANDLER: la solicitud queda validada sin pago y la API responde éxito. Confirmar y revisar si queda algún log.
- [ ] **SOL-08** ❌ · Req: R3 — **Ids inexistentes o de otra empresa**
  > Prompt: Validar/aprobar/rechazar un id inexistente o de Empresa B → 404 sin efectos.
- [ ] **SOL-09** ⚠️ · Req: R3 — **Validar dos veces**
  > Prompt: Valida una ya validada. Observa el código (204 o 404 según filas afectadas con `UseAffectedRows=false`) y que no se duplica nada.
- [ ] **SOL-10** ❌ · Req: R3 R4 — **Permisos**
  > Prompt: Con un rol con PAYMENT_REQUEST.READ pero sin PAYMENT_APPROVAL, verifica que ve la lista sin botones y que la API de validar/aprobar/rechazar responde 403.
- [ ] **SOL-11** ✅ · Req: R3 R4 — **Solicitud sin referencia**
  > Prompt: Con una solicitud sin `receipt_reference`, valídala y apruébala manualmente. Verifica pago creado sin fila en `payment_receipt_reference`.

---

## 22. Reporte de morosos — cálculo (MOR)

Escenario: cuota 1.500; estudiante X ingresado antes del primer periodo. Ajusta `entry_date` por SQL si hace falta y anótalo.

- [ ] **MOR-01** ✅ · Req: R3 R4 — **Deuda básica**
  > Prompt: Con 3 periodos aplicables y sin pagos, X debe 4.500 y `periods_count=3`, `payments_count=0` en `/debtors`. Compara con un cálculo manual en SQL.
- [ ] **MOR-02** ✅ · Req: R3 R4 — **Pagos reducen deuda / al día no aparece**
  > Prompt: Registra pagos por 3.000: debe 1.500. Paga 1.500 más: X desaparece del reporte. Con sobrepago tampoco aparece.
- [ ] **MOR-03** ✅ · Req: R3 R4 — **Vacaciones excluyen periodos**
  > Prompt: Crea vacaciones que contengan la fecha de un periodo: la deuda baja 1.500 y `periods_count` baja 1. Prueba bordes: vacaciones que empiezan o terminan exactamente en la fecha del periodo (BETWEEN inclusivo).
- [ ] **MOR-04** ✅ · Req: R3 R4 — **Exoneración específica**
  > Prompt: 50 % en un periodo → la deuda baja 750.
- [ ] **MOR-05** ✅ · Req: R3 R4 — **Exoneración periódica**
  > Prompt: 25 % cubriendo 2 periodos → baja 750 en total. Bordes del rango inclusivos.
- [ ] **MOR-06** ✅ · Req: R3 R4 — **Tope del 100 %**
  > Prompt: Periódica 70 % + específica 50 % en el mismo periodo → ese periodo cuesta 0 (no negativo).
- [ ] **MOR-07** ⚠️ · Req: R3 R4 — **Varias exoneraciones en el mismo periodo (producto cartesiano)**
  > Prompt: En el mismo periodo pon 1 periódica de 10 % y 2 específicas de 10 % cada una. Lo correcto sería 30 %; `get_debtors` hace dos LEFT JOIN y suma la periódica una vez por cada específica → calcula 40 % (y más con más filas). Prueba también 2 periódicas + 2 específicas. Comparar con el cálculo manual y reportar.
- [ ] **MOR-08** ✅ · Req: R3 R4 — **Fecha de ingreso**
  > Prompt: Un estudiante creado hoy no debe periodos anteriores a hoy. Ajusta `entry_date` a la fecha exacta de un periodo y verifica que ese periodo sí cuenta (>=).
- [ ] **MOR-09** ⚠️ · Req: R3 R4 R6 — **Periodos futuros cuentan como deuda**
  > Prompt: `get_debtors` no filtra `payment_date <= hoy`, y `schedule` siempre deja un periodo futuro creado. Verifica si los estudiantes aparecen debiendo el periodo que aún no vence. Reportar si no es lo deseado.
- [ ] **MOR-10** ✅ · Req: R3 R4 — **Cambio de cuota**
  > Prompt: Con periodos de la regla 1 (1.500) y de la regla 2 (1.800), verifica que cada periodo usa el monto de su propia regla.
- [ ] **MOR-11** ✅ · Req: R3 R4 — **Filtros**
  > Prompt: Filtra por ruta, estudiante y activo/inactivo. El contador de inicio usa `isActive=true`. Un estudiante inactivo con deuda aparece solo sin filtro o con `isActive=false`.
- [ ] **MOR-12** ✅ · Req: R3 R4 — **Pago aprobado desde WhatsApp impacta morosos**
  > Prompt: Tras E2E-01, verifica que la deuda del estudiante bajó en el monto aprobado.

---

## 23. Configuración de integraciones (INT)

- [ ] **INT-01** ✅ · Req: R3 R4 — **Cuenta de correo CRUD**
  > Prompt: En `/settings/integrations` crea una cuenta (correo, contraseña de aplicación, host `imap.gmail.com`, puerto 993, activa). Verifica `email_account`. Comprueba que el listado y la API **nunca** devuelven la contraseña. Edita (debe exigir la contraseña de nuevo) y borra (crítico).
- [ ] **INT-02** ❌ · Req: R4 — **Validaciones de cuenta**
  > Prompt: Correo inválido, contraseña vacía o de 31, puerto 0 o 65536, host vacío.
- [ ] **INT-03** ✅ · Req: R3 R4 — **Remitentes CRUD**
  > Prompt: Crea, edita, desactiva y borra remitentes. Verifica `email_sender`.
- [ ] **INT-04** ✅ · Req: R3 R4 — **Cuenta de WhatsApp CRUD**
  > Prompt: Crea una cuenta con `phone_number_id` numérico y token; verifica que el token nunca se lista. Edita y borra (crítico).
- [ ] **INT-05** ❌ · Req: R3 R4 — **phone_number_id duplicado entre empresas**
  > Prompt: Con `admin_b` registra el mismo `phone_number_id` que Empresa A. UNIQUE global → 500. Verifica mensaje.
- [ ] **INT-06** ❌ · Req: R4 — **Validaciones WhatsApp**
  > Prompt: `phone_number_id` con letras o 33 dígitos, token vacío o de 513.
- [ ] **INT-07** ❌ · Req: R3 R4 — **Permisos por sección**
  > Prompt: Con un rol que solo tenga EMAIL_SENDER.READ, verifica que la pantalla de integraciones muestra solo esa sección y que las demás APIs dan 403.

---

## 24. Proceso automático: ingesta de SMS (SMS)

Simulación: `POST /sms-ingestion/receive` con `X-Api-Key` de `SmsIngestionService` y cuerpo `{"companyId": <A>, "messageText": "..."}`.

- [ ] **SMS-01** ✅ · Req: R3 R6 — **SMS con formato conocido (SPEI)**
  > Prompt: Envía el SPEI de ejemplo con referencia nueva. Esperado: 202; fila en `message_extraction_result` (monto 1500.00, referencia, fecha 2026-11-28) sin llamar a Claude (verifica en log que no hay llamadas LLM).
- [ ] **SMS-02** ✅ · Req: R3 R6 — **SMS OXXO sin fecha**
  > Prompt: Envía el de OXXO. Verifica `date` NULL en `message_extraction_result`.
- [ ] **SMS-03** ✅ · Req: R3 R6 R7 — **SMS desconocido → IA**
  > Prompt: Envía un aviso con otro formato ("Abono recibido 2,350.50 Ref: QWE987 fecha 27-11-2026"). Esperado: Claude extrae monto/referencia/fecha y se guarda el resultado.
- [ ] **SMS-04** ❌ · Req: R3 R6 R7 R12 — **SMS sin referencia**
  > Prompt: Envía "Te depositaron $500.00". Esperado: se descarta con `Warning` "no valid reference was extracted"; nada en BD.
- [ ] **SMS-05** ❌ · Req: R3 R6 R12 — **Referencia duplicada**
  > Prompt: Reenvía el mismo SMS de SMS-01. Esperado: `Warning` "duplicate reference", sin fila nueva.
- [ ] **SMS-06** ❌ · Req: R3 R6 R12 — **Referencia ya usada en un pago**
  > Prompt: Envía un SMS con la referencia de un pago manual existente. Esperado: descartado como duplicado.
- [ ] **SMS-07** ❌ · Req: R3 R6 — **Cuerpo inválido**
  > Prompt: `messageText` vacío o solo espacios → 400. Clave equivocada → 403. Sin clave → 401.
- [ ] **SMS-08** ⚠️ · Req: R3 R6 R12 — **companyId inexistente u omitido**
  > Prompt: Envía `companyId: 9999` y otro sin `companyId` (queda 0). Responde 202 pero el insert falla por FK; luego el intento de guardar en `message_extraction_failure` **también** falla por FK. Verifica el log de error y que el mensaje se pierde. Reportar.
- [ ] **SMS-09** ⚠️ · Req: R3 R6 — **Suplantación de empresa**
  > Prompt: Con la clave SMS envía un aviso con `companyId` de Empresa B y una referencia que coincida con una solicitud de B → la valida. Confirma la observación 8 (el backend confía en el `companyId` enviado).
- [ ] **SMS-10** ⚠️ · Req: R3 R6 R7 R12 — **Claude no puede extraer → ¿se guarda como fallido?**
  > Prompt: Envía un texto sin sentido o con la clave de Anthropic inválida/sin crédito. La documentación dice que se guarda en `message_extraction_failure` para reintento, pero el cliente de Claude devuelve null en errores de API y el worker solo registra un `Warning` → **no** se guarda. Verifica qué pasa realmente y reporta la discrepancia.
- [ ] **SMS-11** ✅ · Req: R3 R6 R7 R12 — **Error de facturación de Claude**
  > Prompt: Con una cuenta sin crédito, envía un SMS de formato desconocido. Esperado: log de nivel `Error` "billing_error (likely out of API credit...)".
- [ ] **SMS-12** ✅ · Req: R3 R6 — **Montos con separador de miles**
  > Prompt: SPEI con `$12,345.67`: debe guardarse 12345.67.
- [ ] **SMS-13** ⚠️ · Req: R3 R6 — **Fecha inválida en el SMS**
  > Prompt: SPEI con fecha `31/02/2026`. La fecha queda NULL silenciosamente; documentar.
- [ ] **SMS-14** ⚠️ · Req: R3 R6 R7 — **Monto 0 o negativo devuelto por la IA**
  > Prompt: Envía un aviso ambiguo ("Ref ZZZ111 monto pendiente"). Si la IA devuelve monto 0 se guarda igual (no hay validación de monto > 0). Reportar.
- [ ] **SMS-15** ✅ · Req: R3 R6 — **Nuevo patrón sin reiniciar**
  > Prompt: Agrega un patrón nuevo a `extraction-patterns.json` con el backend corriendo y envía un SMS que lo cumpla: debe extraerse por regex (sin IA). Luego agrega un patrón con regex mal formada: debe registrarse `Warning` "Skipping malformed extraction pattern" y los demás seguir funcionando.

---

## 25. Proceso automático: lectura de correos (MAIL)

Simulación del disparador: `POST /email-ingestion/poll` con la clave `EmailRetrievalService`.

- [ ] **MAIL-01** ✅ · Req: R3 R6 R10 — **Correo de remitente registrado**
  > Prompt: Registra la cuenta Gmail (INT-01) y un remitente activo (tu segunda casilla). Desde el remitente envía un correo de texto con el SPEI de ejemplo y referencia nueva. Dispara `poll`. Esperado: fila en `message_extraction_result`, etiqueta `Buslogix/Processed` en Gmail, `email_account.last_checked_at` actualizado, log "Email poll completed: 1 accounts checked, 1 messages found, 1 queued".
- [ ] **MAIL-02** ✅ · Req: R3 R6 R10 — **No reprocesa correos etiquetados**
  > Prompt: Dispara `poll` otra vez: 0 mensajes encontrados.
- [ ] **MAIL-03** ❌ · Req: R3 R6 R10 — **Remitente no registrado o inactivo**
  > Prompt: Envía el aviso desde otra dirección y desde un remitente desactivado. No deben procesarse ni etiquetarse.
- [ ] **MAIL-04** ✅ · Req: R3 R6 R7 R10 — **Correo HTML**
  > Prompt: Envía el aviso en un correo HTML con formato (negritas, tablas, `&nbsp;`, `$` como entidad). Verifica que se extrae; si el regex falla por entidades HTML no decodificadas, debe caer en la IA. Documentar cuál ocurrió.
- [ ] **MAIL-05** ✅ · Req: R3 R6 R10 — **Cuenta sin remitentes**
  > Prompt: Empresa con cuenta activa pero sin remitentes: se omite (no cuenta en `accounts checked`) y **no** actualiza `last_checked_at`.
- [ ] **MAIL-06** ❌ · Req: R3 R6 R10 R12 — **Contraseña de aplicación incorrecta**
  > Prompt: Pon una contraseña errónea en una cuenta y una correcta en otra. Esperado: log `Error` para la mala; la otra se procesa igual.
- [ ] **MAIL-07** ⚠️ · Req: R3 R6 R10 — **Host IMAP no Gmail**
  > Prompt: Configura una cuenta IMAP no Gmail (Outlook u otro). La búsqueda `X-GM-RAW` no es compatible → error. Documentar la limitación.
- [ ] **MAIL-08** ⚠️ · Req: R3 R6 R10 — **Primera revisión solo ve el día de hoy**
  > Prompt: Con `last_checked_at` NULL, deja un correo del remitente de ayer sin etiquetar. El primer `poll` usa `after:<hoy UTC>` → no lo ve. Confirmar y revisar el efecto de la zona horaria (UTC vs local).
- [ ] **MAIL-09** ✅ · Req: R3 R6 R10 — **Cuenta inactiva**
  > Prompt: Desactiva la cuenta y dispara `poll`: no se revisa.
- [ ] **MAIL-10** ✅ · Req: R3 R6 R10 — **Varias empresas**
  > Prompt: Configura cuentas en A y B con remitentes distintos. Un `poll` procesa ambas y cada resultado queda con su `company_id`.
- [ ] **MAIL-11** ✅ · Req: R3 R6 R10 — **Disparos repetidos**
  > Prompt: Llama `poll` 5 veces seguidas: no debe duplicar extracciones (etiqueta + cola de 1 en curso/1 en espera).

---

## 26. Extracción: reintentos y purga (EXT)

- [ ] **EXT-01** ✅ · Req: R3 R6 — **Reintentar fallidos**
  > Prompt: Inserta por SQL 2 filas en `message_extraction_failure` (una con el SPEI válido, otra con texto basura) — o provoca fallos reales deteniendo MySQL un momento durante una ingesta. Dispara `POST /message-extraction/retry-failures` (clave `MessageExtractionRetryService`). Esperado: la tabla queda vacía, el SPEI genera `message_extraction_result`, log "2 failed message(s) requeued".
- [ ] **EXT-02** ✅ · Req: R3 R6 R12 — **Un reintento fallido no se reinserta**
  > Prompt: Provoca que un reintento vuelva a fallar con excepción (p. ej. `company_id` inválido en la fila). Verifica que se registra el error y **no** vuelve a `message_extraction_failure`.
- [ ] **EXT-03** ✅ · Req: R3 R6 — **Reintento sin fallidos**
  > Prompt: Con la tabla vacía → "0 failed message(s) requeued".
- [ ] **EXT-04** ✅ · Req: R3 R6 — **Purga de registros viejos**
  > Prompt: Ajusta por SQL `extracted_at` y `received_at` a hace 4 días en algunas filas y deja otras recientes. Dispara `POST /message-extraction/purge-history` (clave `MessageExtractionPurgeService`). Solo deben borrarse las de más de 3 días; verifica conteos en el log.
- [ ] **EXT-05** ⚠️ · Req: R3 R6 — **Purga de una notificación bancaria pendiente de conciliar**
  > Prompt: Deja un aviso bancario de hace 4 días sin solicitud; púrgalo. Luego llega por WhatsApp el comprobante con esa referencia: ya no se concilia solo y queda para revisión manual. Documentar el efecto.
- [ ] **EXT-06** ❌ · Req: R3 R6 — **Claves equivocadas**
  > Prompt: Llama `retry-failures` con la clave de purga y viceversa → 403.

---

## 27. Conciliación inmediata y barrido (MATCH)

- [ ] **MATCH-01** ✅ · Req: R3 R6 — **Primero banco, después comprobante**
  > Prompt: Envía SMS con `REFM1` por 1.500. Luego crea la solicitud (flujo WA o `insert_payment_request` + encolar) con `REFM1` y 1.500. Esperado: solicitud `is_validated=1` y el `message_extraction_result` borrado.
- [ ] **MATCH-02** ✅ · Req: R3 R6 R8 — **Primero comprobante, después banco**
  > Prompt: Crea la solicitud con `REFM2` vía WhatsApp; luego envía el SMS con `REFM2`. La llegada del SMS dispara la conciliación y valida la solicitud.
- [ ] **MATCH-03** ❌ · Req: R3 R6 R12 — **Montos distintos**
  > Prompt: Solicitud `REFM3` 1.500 y SMS `REFM3` 1.450. Esperado: no concilia, `Warning` "amounts differ - left unmatched", ambas filas quedan.
- [ ] **MATCH-04** ❌ · Req: R3 R6 — **Referencia igual en otra empresa**
  > Prompt: Solicitud en A con `REFM4` y SMS en B con `REFM4`. No concilian (la búsqueda es por empresa). Nota: el segundo insert puede no rechazarse porque `message_extraction_result` no revisa `payment_request`.
- [ ] **MATCH-05** ✅ · Req: R3 R6 — **Solicitud sin referencia nunca concilia**
  > Prompt: Solicitud sin referencia + cualquier SMS → sigue pendiente.
- [ ] **MATCH-06** ✅ · Req: R3 R6 — **Barrido `match-pending`**
  > Prompt: Inserta por SQL un `message_extraction_result` y una solicitud con la misma referencia y monto (sin pasar por la cola). Dispara `POST /payment-requests/match-pending` (clave `PaymentMatchingService`). Esperado: solicitud validada, resultado borrado, log "Payment match sweep completed: 1 matched".
- [ ] **MATCH-07** ⚠️ · Req: R3 R6 — **El barrido no aprueba aunque la empresa tenga aprobación automática**
  > Prompt: Repite MATCH-06 con aprobación automática activa. La solicitud queda validada **sin** pago hasta correr `auto-approve` (el log lo indica). Confirmar y documentar.
- [ ] **MATCH-08** ✅ · Req: R3 R6 — **Conciliación con aprobación automática (inmediata)**
  > Prompt: Con aprobación automática, repite MATCH-01. Esperado: pago creado, referencia en `payment_receipt_reference`, solicitud eliminada.
- [ ] **MATCH-09** ✅ · Req: R3 R6 — **Concurrencia**
  > Prompt: Envía en ráfaga 10 SMS distintos con solicitudes correspondientes ya creadas. Verifica que todas se validan una sola vez, sin deadlocks en el log (2 consumidores + orden fijo de bloqueos).

---

## 28. Aprobación automática (AUTO)

- [ ] **AUTO-01** ✅ · Req: R3 R6 — **Barrido aprueba validadas pendientes**
  > Prompt: Con aprobación automática **desactivada**, valida 3 solicitudes. Actívala y dispara `POST /payment-requests/auto-approve` (clave `PaymentAutoApprovalService`). Esperado: 3 pagos, 3 solicitudes borradas, log "3 processed, 3 approved, 0 failed".
- [ ] **AUTO-02** ✅ · Req: R3 R6 — **No aprueba empresas sin la opción o inactivas**
  > Prompt: Empresa B con validadas, sin aprobación automática (o inactiva) → no se tocan.
- [ ] **AUTO-03** ✅ · Req: R3 R6 — **No aprueba pendientes**
  > Prompt: Solicitudes sin validar no se convierten en pago.
- [ ] **AUTO-04** ⚠️ · Req: R3 R6 — **Una falla no detiene el resto**
  > Prompt: Provoca la falla de una (referencia ya en `payment_receipt_reference` por SQL). Esperado: `failed_count=1`, las demás aprobadas. Verifica que la fallida queda validada y cómo se entera alguien (solo el conteo del log).

---

## 29. Bot de WhatsApp (WA)

Requiere R8. Puedes usar mensajes reales desde el teléfono (R9) o simular el webhook firmado (§0.2). Las respuestas del bot deben llegar al teléfono de prueba.

### 29.1 Webhook

- [ ] **WA-01** ✅ · Req: R3 R8 — **Verificación del webhook**
  > Prompt: `GET /whatsapp-webhook?hub.mode=subscribe&hub.verify_token=<token>&hub.challenge=123` → 200 con cuerpo `123`. Con token erróneo, sin challenge o modo distinto → 403. Con `VerifyToken` vacío en configuración y token vacío: verificar qué pasa.
- [ ] **WA-02** ❌ · Req: R3 R8 R12 — **Firma inválida o ausente**
  > Prompt: POST sin `X-Hub-Signature-256`, con firma de otro cuerpo y con `AppSecret` vacío en configuración. Esperado: 401 y `Warning` de firma inválida.
- [ ] **WA-03** ✅ · Req: R3 R8 R12 — **JSON inválido con firma válida**
  > Prompt: Firma correctamente un cuerpo no JSON. Esperado: 200 (para que Meta no reintente) y `Warning` de payload.
- [ ] **WA-04** ✅ · Req: R3 R8 R12 — **Número no registrado o inactivo**
  > Prompt: Mensaje con `phone_number_id` desconocido y con una cuenta desactivada. Esperado: 200, sin respuesta al padre, `Warning` "no active WhatsAppAccount".
- [ ] **WA-05** ⚠️ · Req: R3 R8 — **Tipos no soportados**
  > Prompt: Envía audio, sticker, ubicación y un **PDF** del comprobante. Se ignoran sin responder nada al padre. Reportar especialmente el PDF (caso común de comprobantes).

### 29.2 Conversación

- [ ] **WA-06** ✅ · Req: R3 R8 R7 — **Flujo completo: identificar primero, foto después**
  > Prompt: Escribe "hola" → pide cédula o nombre. Escribe la cédula de un estudiante activo → lista con nombre y "Cédula terminada en XXXX" + "Ninguno, buscar de nuevo". Elige al estudiante → pide foto. Envía la foto de un comprobante legible con referencia → resumen con botones. Pulsa "Sí, procesar" → "¡Gracias!..." y luego "¡Listo! Registramos tu comprobante...". Verifica `payment_request` (empresa, estudiante, monto, referencia, fecha, `requested_at`).
- [ ] **WA-07** ✅ · Req: R3 R8 — **Búsqueda por cédula con varios resultados**
  > Prompt: Con dos estudiantes con la misma cédula (EST-05), verifica que la lista muestra ambos.
- [ ] **WA-08** ⚠️ · Req: R3 R8 — **Búsqueda por nombre completo**
  > Prompt: El bot pide "nombre completo", pero busca el texto solo en la columna `name` con LIKE. Escribe "Juan Pérez" para un estudiante con name=Juan, last_name=Pérez. Probablemente responde "No encontramos ningún estudiante". Prueba también solo "Juan" y solo "Pérez". Reportar.
- [ ] **WA-09** ⚠️ · Req: R3 R8 — **Cédula con guiones o espacios**
  > Prompt: Escribe la cédula como "1-2345-6789" o con espacios: no es solo dígitos → se busca como nombre → sin resultados. Documentar.
- [ ] **WA-10** ⚠️ · Req: R3 R8 — **10 o más coincidencias**
  > Prompt: Crea 10+ estudiantes activos cuyo nombre contenga "Ana". Busca "Ana": se arma una lista de 10 estudiantes + "Ninguno" = 11 filas; Meta permite máximo 10 → el envío falla y el padre no recibe nada. Confirmar con el log y reportar.
- [ ] **WA-11** ✅ · Req: R3 R8 — **Sin resultados**
  > Prompt: Busca una cédula inexistente y un estudiante inactivo → "No encontramos...". Puede reintentar.
- [ ] **WA-12** ✅ · Req: R3 R8 — **"Ninguno, buscar de nuevo"**
  > Prompt: En la lista elige "Ninguno" → vuelve a pedir cédula o nombre; una nueva búsqueda funciona.
- [ ] **WA-13** ✅ · Req: R3 R8 — **Texto mientras hay lista pendiente**
  > Prompt: Con la lista mostrada, escribe texto → se reenvía la misma lista con el aviso de reinicio (no busca el texto nuevo).
- [ ] **WA-14** ✅ · Req: R3 R8 R7 — **Foto primero, identificación después**
  > Prompt: Conversación nueva enviando primero la foto → "Recibimos tu comprobante 📎...". Identifica al estudiante → pasa directo al resumen.
- [ ] **WA-15** ✅ · Req: R3 R8 — **Segunda foto**
  > Prompt: Tras enviar una foto, envía otra → aviso de que se usará la primera; verifica que se procesa la primera.
- [ ] **WA-16** ✅ · Req: R3 R8 — **Texto esperando foto / esperando confirmación**
  > Prompt: Con estudiante elegido y sin foto, escribe texto → "Todavía necesitamos la foto". En el resumen escribe "sí" (texto, no botón) → se reenvía el resumen con el aviso de reinicio.
- [ ] **WA-17** ✅ · Req: R3 R8 — **Cancelar**
  > Prompt: En el resumen pulsa "Cancelar" → mensaje de cancelado; no se crea solicitud; un nuevo "hola" empieza de cero.
- [ ] **WA-18** ❌ · Req: R3 R8 — **Respuesta interactiva fuera de contexto**
  > Prompt: Simula un `list_reply` con un id de estudiante que no está en la lista, y un `button_reply` "confirm" sin conversación iniciada. Esperado: reenvía la lista / pide identificación; nada se registra.
- [ ] **WA-19** ⚠️ · Req: R3 R8 — **Expiración por inactividad (10 min)**
  > Prompt: Deja una conversación a medias 11 minutos **sin ninguna otra actividad** en el servidor. El `MemoryCache` solo revisa expiraciones cuando se accede a él, así que el aviso "Tu solicitud fue cancelada por inactividad" puede no llegar hasta que entre otro mensaje. Mide cuándo llega y reportar.
- [ ] **WA-20** ⚠️ · Req: R3 R8 — **Reinicio del servidor**
  > Prompt: Con una conversación a medias, reinicia el backend y envía un mensaje: empieza de cero (estado en memoria, observación 6). Documentar.
- [ ] **WA-21** ⚠️ · Req: R3 R8 — **Mismo padre escribiendo a dos empresas**
  > Prompt: El estado se guarda por `waId` sin el número de la empresa. Con el mismo teléfono escribe al número de A y, sin terminar, al número de B: verifica si la conversación de B continúa la de A (y registra la solicitud en la empresa equivocada). Reportar.

### 29.3 Procesamiento del comprobante (IA)

- [ ] **WA-22** ✅ · Req: R3 R7 R8 — **Comprobante legible con referencia**
  > Prompt: Verifica que Claude extrae monto, referencia (solo letras y números) y fecha, y que la solicitud se envía a conciliación inmediata (ver E2E-01).
- [ ] **WA-23** ✅ · Req: R3 R7 R8 — **Comprobante sin referencia legible**
  > Prompt: Imagen con referencia tapada → solicitud con `receipt_reference` NULL y mensaje "...un colaborador lo revisará manualmente".
- [ ] **WA-24** ⚠️ · Req: R3 R7 R8 R12 — **Comprobante sin fecha visible**
  > Prompt: Imagen de comprobante sin fecha. La IA devuelve `date: null`, pero `payment_request.date` es NOT NULL → el insert falla, el error solo queda en el log y el padre **no** recibe el mensaje final (solo el "¡Gracias!..."). Confirmar y reportar.
- [ ] **WA-25** ❌ · Req: R3 R7 R8 — **Referencia duplicada**
  > Prompt: Envía el mismo comprobante dos veces (dos conversaciones). La segunda → "No pudimos registrar tu comprobante... comunicate con un colaborador" y ninguna fila nueva.
- [ ] **WA-26** ❌ · Req: R3 R7 R8 — **Imagen que no es comprobante**
  > Prompt: Envía una foto cualquiera. Verifica qué devuelve Claude: si no hay datos → "No pudimos leer los datos..."; si devuelve monto 0 se crearía una solicitud con monto 0 (reportar).
- [ ] **WA-27** ❌ · Req: R3 R7 R8 R12 — **Claude no disponible**
  > Prompt: Con clave de Anthropic inválida o sin crédito, confirma un comprobante → "No pudimos leer los datos..." y log `Warning`/`Error` correspondiente.
- [ ] **WA-28** ❌ · Req: R3 R8 R12 — **Imagen mayor a 10 MB / mediaId inválido / token vencido**
  > Prompt: Provoca fallas de descarga (mediaId inexistente o token de la cuenta inválido). El error queda en el log y el padre no recibe respuesta final. Documentar.
- [ ] **WA-29** ⚠️ · Req: R3 R7 R8 — **Monto del comprobante distinto a la cuota**
  > Prompt: Comprobante por 700 (cuota 1.500). Se registra tal cual; verifica cómo impacta morosos al aprobarse.

---

## 30. Flujos completos de extremo a extremo (E2E)

- [ ] **E2E-01** ✅ · Req: R3 R4 R6 R7 R8 — **Cobro automático completo (aprobación automática)**
  > Prompt: Con aprobación automática activa: (1) el padre envía comprobante por WhatsApp con referencia `E2E001` por 1.500; (2) simula el SMS bancario SPEI con `E2E001` y 1.500; (3) verifica que se creó el `payment`, se borró la solicitud y el aviso, la referencia quedó en `payment_receipt_reference`; (4) en el frontend el pago aparece en `/payments` y la deuda del estudiante bajó en `/debtors`.
- [ ] **E2E-02** ✅ · Req: R3 R4 R6 R7 R8 R10 — **Cobro con aprobación manual vía correo**
  > Prompt: Sin aprobación automática: comprobante por WhatsApp + aviso bancario por **correo** (poll). La solicitud queda validada; un usuario con PAYMENT_APPROVAL la aprueba en `/payment-requests`; verifica pago y morosos.
- [ ] **E2E-03** ✅ · Req: R3 R4 R6 R8 — **Comprobante sin aviso bancario → validación manual**
  > Prompt: Comprobante por WhatsApp sin aviso del banco: queda pendiente; el usuario lo valida y aprueba manualmente.
- [ ] **E2E-04** ✅ · Req: R3 R4 R6 R8 — **Comprobante falso rechazado**
  > Prompt: Comprobante sin aviso bancario; el usuario lo rechaza. Verifica que no hay pago y que el padre puede volver a enviar uno válido con esa misma referencia.
- [ ] **E2E-05** ✅ · Req: R3 R4 R6 R7 R8 — **Montos no coinciden → revisión manual**
  > Prompt: Comprobante 1.500 y aviso 1.450 con la misma referencia: no concilia; el usuario valida/rechaza manualmente. Verifica el `Warning` y que el aviso se purga a los 3 días.
- [ ] **E2E-06** ✅ · Req: R3 R4 R6 — **Ciclo de cobro de un mes**
  > Prompt: Crea la regla, ejecuta `schedule` hasta tener 3 periodos, agrega vacaciones y exoneraciones, registra pagos manuales y por solicitudes, y compara el reporte de morosos de 3 estudiantes con un cálculo manual en hoja de cálculo.
- [ ] **E2E-07** ✅ · Req: R3 R4 R6 R11 — **Cobro con SMS real desde la app Android**
  > Prompt: Igual que E2E-01 pero con un SMS real recibido en el teléfono con SMS Bridge (ver AND-01).

---

## 31. App Android SMS Bridge (AND) — opcional

- [ ] **AND-01** ✅ · Req: R3 R6 R11 — **Reenvío de SMS**
  > Prompt: Configura URL HTTPS, clave `SmsIngestionService`, companyId y minutos de reintento; activa la app. Envía al teléfono un SMS con el SPEI de ejemplo. Verifica el 202 en el backend, la fila en `message_extraction_result` y que el SMS desaparece de pendientes en la app.
- [ ] **AND-02** ❌ · Req: R11 — **Configuración inválida**
  > Prompt: URL `http://`, clave vacía, companyId 0, reintento 0: la app no debe permitir activarse.
- [ ] **AND-03** ✅ · Req: R3 R11 — **Sin conexión**
  > Prompt: Modo avión, recibe un SMS, reactiva red: se envía al recuperar conexión (no cuenta como intento).
- [ ] **AND-04** ✅ · Req: R3 R11 — **Rechazo y un solo reintento**
  > Prompt: Usa una clave incorrecta (403): la app reintenta una vez tras los minutos configurados y luego descarta el SMS.
- [ ] **AND-05** ✅ · Req: R11 — **Desactivar**
  > Prompt: Desactiva la app: no guarda ni envía SMS nuevos y borra los pendientes.
- [ ] **AND-06** ⚠️ · Req: R3 R6 R7 R11 — **Reenvía todos los SMS (no solo del banco)**
  > Prompt: Envía al teléfono un SMS personal. La app no filtra remitente → llega al backend, cae en la IA (costo) y se descarta por falta de referencia. Documentar costo/privacidad.
- [ ] **AND-07** ✅ · Req: R3 R11 — **SMS largo en varias partes**
  > Prompt: Envía un aviso de más de 160 caracteres: se concatena en orden y se extrae correctamente.

---

## 32. Frontend transversal (UI)

- [ ] **UI-01** ✅ · Req: R3 R4 — **Inicio: contadores**
  > Prompt: Verifica los 4 contadores (solicitudes por validar, estudiantes activos con deuda, mantenimientos y transportes pendientes) contra BD, que cada uno enlaza a su lista filtrada y que no se muestran si el usuario no tiene el permiso.
- [ ] **UI-02** ✅ · Req: R3 R4 — **Paginación y filtros en URL**
  > Prompt: En una lista con >20 registros navega páginas; recarga y comparte la URL: se conservan página y filtros. Página fuera de rango → lista vacía sin error.
- [ ] **UI-03** ✅ · Req: R3 R4 — **Mensajes de error amigables**
  > Prompt: Provoca 400, 403, 404, 500 y caída del backend (detén la API). Verifica los mensajes de `lib/errors.ts` y que nunca se muestra el error crudo del backend.
- [ ] **UI-04** ✅ · Req: R4 — **Ids inválidos en la URL**
  > Prompt: Abre `/students/abc`, `/students/-1`, `/students/999999`. Esperado: página "no encontrado" sin llamadas inseguras a la API.
- [ ] **UI-05** ✅ · Req: R3 R4 — **Doble envío de formularios**
  > Prompt: Haz doble clic rápido en "Guardar" al crear un vehículo y un pago. No deben crearse duplicados (botón deshabilitado mientras envía).
- [ ] **UI-06** ✅ · Req: R4 — **Confirmación antes de borrar**
  > Prompt: Todo borrado/rechazo muestra diálogo de confirmación; cancelar no llama a la API.
- [ ] **UI-07** ✅ · Req: R3 R4 — **Vista móvil**
  > Prompt: A 375 px de ancho recorre menú inferior, formularios, listas y diálogos; sin scroll horizontal.
- [ ] **UI-08** ✅ · Req: R4 — **PWA y modo sin conexión**
  > Prompt: Verifica manifest e íconos, instalación, registro del service worker y que sin red se muestra `/offline`.
- [ ] **UI-09** ✅ · Req: R4 — **Cabeceras de seguridad**
  > Prompt: Revisa que cada respuesta incluya CSP con nonce, `frame-ancestors 'none'`, y que la consola no tenga violaciones de CSP.
- [ ] **UI-10** ✅ · Req: R3 R4 — **Buscadores (combobox)**
  > Prompt: En formularios con selección de estudiante/usuario busca por texto; verifica resultados, límite de longitud de búsqueda y respuesta sin sesión de `/api/lookups/students` (debe rechazar).
- [ ] **UI-11** ✅ · Req: R3 R4 — **Timeout de API**
  > Prompt: Simula una API lenta (>15 s, p. ej. bloqueando una tabla con `LOCK TABLES`). El frontend debe mostrar el mensaje de error de red, no quedarse colgado.

---

## 33. Logs y manejo de errores (LOG)

- [ ] **LOG-01** ✅ · Req: R3 R12 — **Formato y trazabilidad**
  > Prompt: Ejecuta una operación y verifica en el log la fecha, nivel, `RequestId` y `CompanyId`. Una tarea en segundo plano debe tener su propio `RequestId`.
- [ ] **LOG-02** ✅ · Req: R3 R12 — **Error inesperado**
  > Prompt: Provoca un 500 (p. ej. FK). La respuesta debe ser `{"Message":"An unexpected error occurred."}` y el detalle solo en el log.
- [ ] **LOG-03** ✅ · Req: R3 R12 — **Rotación**
  > Prompt: Verifica un archivo por día y la retención de 30 archivos (`FileLogging`).
- [ ] **LOG-04** ✅ · Req: R3 R12 — **Resumen de cada tarea automática**
  > Prompt: Confirma que las 6 tareas periódicas escriben su línea de resumen y que un error dentro de una tarea queda como "Trigger worker error: ..." sin tumbar el servicio.

---

## 34. Robustez y concurrencia (CONC)

- [ ] **CONC-01** ✅ · Req: R3 R4 — **Altas simultáneas (ids por empresa)**
  > Prompt: Crea en paralelo 10 estudiantes (o pagos) de la misma empresa con scripts concurrentes. Verifica ids consecutivos sin colisiones (`MAX(id)+1 ... FOR UPDATE`) y ningún 500.
- [ ] **CONC-02** ✅ · Req: R3 R6 — **Todas las tareas periódicas a la vez**
  > Prompt: Dispara los 6 endpoints periódicos al mismo tiempo varias veces. Verifica que todos responden 202, que no hay deadlocks y que los resultados en BD son consistentes.
- [ ] **CONC-03** ✅ · Req: R3 R6 — **Reinicio con trabajo en cola**
  > Prompt: Encola muchos SMS y reinicia el backend antes de que terminen. Documentar qué se pierde (las colas son en memoria) y qué se recupera con `match-pending`/`retry-failures`.
- [ ] **CONC-04** ✅ · Req: R1 R3 — **Base de datos caída**
  > Prompt: Detén MySQL y usa el frontend y un SMS. Esperado: mensajes de error controlados, SMS guardado como fallido (si la BD vuelve) o error en log; al volver la BD todo se recupera sin reiniciar el backend.

---

## 35. Resumen de posibles errores de lógica a confirmar (⚠️)

| # | Caso | Descripción breve |
|---|---|---|
| 1 | AUTH-04 | Usuario sin permisos recibe "credenciales inválidas". |
| 2 | AUTH-12 / USR-02 | Contraseñas generadas no se entregan a nadie. |
| 3 | AUTH-14 | Cualquiera puede resetear la contraseña de otro usuario. |
| 4 | SEC-05 / CRIT-08 | Permisos revocados o usuario inactivo siguen activos hasta 1 h. |
| 5 | COMP-04 | Empresa inactiva: login, bot y correo siguen funcionando. |
| 6 | ROL-05 / CRIT-07 | Guardar sin cambios devuelve 404 desde la API. |
| 7 | ROL-07 | Modos inválidos (DEBTOR escritura, PAYMENT_APPROVAL lectura) quitan el acceso. |
| 8 | ROL-11 | Posible imposibilidad de borrar roles con permisos asignados. |
| 9 | USR-09 | Cédulas duplicadas en `personal_data` al editar. |
| 10 | EMPL-05 | Quitar rol de chofer con historial falla y revierte toda la edición. |
| 11 | MANT-03 / TRE-06 | Registros sin fecha programada quedan invisibles. |
| 12 | GAS-08 | El endpoint de gasto general borra/edita gastos especiales. |
| 13 | PER-10 | Dos reglas de cobro con la misma fecha de inicio. |
| 14 | PER-13 | Editar una regla permite huecos en los periodos. |
| 15 | VAC-03 / EXO-05 | Rangos de fechas invertidos aceptados por la API. |
| 16 | PAG-04 / PAG-08 | Referencia duplicada muestra mensajes 400/404 engañosos. |
| 17 | SOL-07 / AUTO-04 | Fallas de aprobación automática silenciosas. |
| 18 | MOR-07 | Exoneraciones múltiples en el mismo periodo se cuentan de más. |
| 19 | MOR-09 | Periodos futuros ya cuentan como deuda. |
| 20 | SMS-08 / SMS-09 | `companyId` del SMS inexistente se pierde / se puede suplantar. |
| 21 | SMS-10 | Fallo de la IA no se guarda para reintento (difiere de la documentación). |
| 22 | SMS-14 / WA-26 | Montos 0 o negativos aceptados. |
| 23 | MAIL-07 / MAIL-08 | Solo Gmail; la primera revisión solo ve correos de hoy (UTC). |
| 24 | MATCH-07 | El barrido de conciliación no aprueba automáticamente. |
| 25 | WA-05 | Comprobantes en PDF ignorados sin respuesta. |
| 26 | WA-08 / WA-09 | Búsqueda por nombre completo o cédula con guiones no encuentra al estudiante. |
| 27 | WA-10 | Con 10+ coincidencias la lista excede el límite de Meta. |
| 28 | WA-19 | El aviso de inactividad puede no enviarse a tiempo. |
| 29 | WA-21 | Estado de conversación compartido entre empresas para el mismo teléfono. |
| 30 | WA-24 | Comprobante sin fecha: falla el registro y el padre no recibe respuesta. |
| 31 | AND-06 | La app Android reenvía todos los SMS. |

---

## 36. Control de avance

| Sección | Casos | Ejecutados | OK | Falló | Notas |
|---|---|---|---|---|---|
| 2 SETUP | 3 | 3 | 3 | 0 | SETUP-01: faltaba WHATSAPP_ACCOUNT (id 26), agregado como dato. Ids: rutas 1-2, grados 1-2, vehículos 1-2, empleados 5 (conductor) y 6, estudiantes 1-5 activos (5 sin cédula), 6 inactivo. |
| 3 AUTH | 15 | 15 | 11 | 0 | ⚠️ confirmados: AUTH-04, AUTH-12, AUTH-14, AUTH-15. |
| 4 SEC | 18 | 18 | 16 | 0 | SEC-09 falló (15 procedimientos con COMMIT devolvían 404 al guardar); corregido con aprobación y re-ejecutado OK. ⚠️ confirmados: SEC-05, SEC-18 (con clave duplicada gana el primer servicio en orden alfabético). Hallazgo al cerrar SEC: solo corría 1 de los 6 TriggerWorker (corregido, pendiente de aprobación). |
| 5 COMP | 4 | 4 | 3 | 0 | ⚠️ COMP-04 confirmado en (a) login y operación con empresa inactiva y (e) match-pending sigue validando; (b) y (c) correctos. Inciso (d) no ejecutado (externo). Hallazgo previo: solo corría 1 de 6 TriggerWorker (corregido con aprobación). |
| 6 USR | 17 | | | | |
| 7 ROL | 11 | | | | |
| 8 CRIT | 8 | 8 | 6 | 0 | ⚠️ confirmados: CRIT-05 (quitarse a sí mismo; lista solo con inactivos aceptada), CRIT-08. ⚠️ CRIT-07 NO reproducido: la API responde 204 (UseAffectedRows=false). |
| 9 EMPL | 14 | | | | |
| 10 VEH | 5 | | | | |
| 11 RUT/GRD | 6 | | | | |
| 12 EST | 14 | | | | |
| 13 MANT | 10 | | | | |
| 14 INC | 5 | | | | |
| 15 TRE | 6 | | | | |
| 16 GAS | 9 | | | | |
| 17 PER | 17 | | | | |
| 18 VAC | 4 | | | | |
| 19 EXO | 6 | | | | |
| 20 PAG | 12 | | | | |
| 21 SOL | 11 | | | | |
| 22 MOR | 12 | | | | |
| 23 INT | 7 | | | | |
| 24 SMS | 15 | | | | |
| 25 MAIL | 11 | | | | |
| 26 EXT | 6 | | | | |
| 27 MATCH | 9 | | | | |
| 28 AUTO | 4 | | | | |
| 29 WA | 29 | | | | |
| 30 E2E | 7 | | | | |
| 31 AND | 7 | | | | |
| 32 UI | 11 | | | | |
| 33 LOG | 4 | | | | |
| 34 CONC | 4 | | | | |
| **Total** | **321** | | | | |
