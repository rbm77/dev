# Buslogix — Vinculación de dispositivos (diseño)

**Estado:** terminado en la base de datos, el API, el frontend, la app Android y los documentos (2026-12-29). Falta comprobar en un teléfono lo que indica la [sección 8](#8-app-android).

La app Android (SMS Bridge) ya no usa una clave de API escrita a mano y común a todos los teléfonos. Cada teléfono se vincula desde el frontend, recibe su propio token y se puede detener a distancia. El mismo mecanismo reemplaza al PIN para entrar a la configuración de la app.

**Alcance:**

| Componente | Situación |
|---|---|
| Base de datos, API y frontend | Hecho |
| App Android | Hecho ([sección 8](#8-app-android)) |

**Cómo leer este documento:**

- Describe cómo quedaron la base de datos, el API, el frontend y la app Android.
- No quedan decisiones pendientes. Las tomadas están en la [sección 11](#11-decisiones-tomadas).
- Los mensajes exactos están en la [sección 5](#5-paso-a-paso-con-los-mensajes) y las reglas de desarrollo, en la [sección 12](#12-reglas-de-desarrollo).

---

## 1. Cómo funcionaba antes

| Componente | Situación anterior |
|---|---|
| Android | Se escriben a mano la dirección de la API, la clave, el ID de la empresa y los minutos de reintento. La clave viaja en `X-Api-Key` y la empresa, en el cuerpo. |
| Android, acceso | Se entra a la configuración con un PIN fijo en el código, igual para todos los teléfonos. Dentro se puede editar todo. |
| API | `POST /sms-ingestion/receive` compara la clave con `ServiceApiKeys:SmsIngestionService`, una sola para todas las empresas. |
| Base de datos | No sabe qué teléfonos existen. |
| Frontend | No tiene nada sobre teléfonos. |

Consecuencias que este cambio corrigió:

- Quien tuviera la clave podía enviar avisos a nombre de cualquier empresa, porque el API confiaba en el `companyId` que recibía.
- No se podía detener un teléfono sin cambiar la clave de todos.
- Ante cualquier respuesta distinta de 202, la app reintentaba una vez, descartaba ese SMS y **seguía enviando los siguientes**.

## 2. Requisitos

1. Un usuario crea el dispositivo en el frontend con una descripción libre (nombre, marca, etc.).
2. El API lo guarda, genera su ID y un **código temporal de 10 dígitos** que vence a los **3 minutos**.
3. El ID es la **clave primaria (PK)** de la tabla, consecutivo en todo el sistema. La tabla tiene además una clave foránea a la empresa.
4. El código se forma así: ID de la empresa + ID del dispositivo + dígitos aleatorios hasta completar 10.
5. El frontend muestra el ID y el código, como QR y como texto.
6. La app lee el QR o recibe el código escrito, y lo envía a un endpoint nuevo.
7. Si el código existe y no ha vencido, el API genera un **token aleatorio de 16 letras y números**, habilita el dispositivo y devuelve a la app el token y el estado.
8. La app guarda esos datos y con cada SMS envía el **ID del dispositivo y su token**. No envía el ID de la empresa.
9. Al recibir un SMS, el API valida que el token sea el de ese dispositivo y que esté habilitado.
10. Si no lo es, responde un código específico y la app **detiene por completo** el envío.
11. Cada vez que llega un SMS de un dispositivo, el API guarda en él la fecha y la hora de llegada, **aunque el SMS se rechace** porque el dispositivo está deshabilitado.

**Generar acceso: el mismo mecanismo para entrar a la configuración de la app**

12. Para entrar a la configuración de la app hay que leer un QR o escribir un código. Reemplaza al PIN fijo. Mientras se vean las pantallas de la app no se pide otro código; al dejar de verlas empiezan a contar **10 minutos** y, si se vuelve después, se pide otro.
13. En la administración de dispositivos se elige uno ya creado y se pulsa **Generar acceso**. Se genera otro código, con el mismo formato y otros 3 minutos de vigencia.
14. Generar acceso **no cambia** el token ni el estado del dispositivo. Cuando la app envía el código, el API devuelve los datos que ya existen.
15. La app actualiza con ellos lo que tiene guardado y permite entrar a la configuración.
16. En la configuración de la app se pueden editar **solo** la dirección del API y los minutos de reintento. El ID de la empresa y el ID del dispositivo se muestran sin poder editarse. El token nunca se muestra. Ver y eliminar los mensajes guardados sigue igual.

**Dirección del API**

17. Una tabla nueva guarda la configuración global de todo el sistema, no por empresa. Uno de sus campos es la dirección del API.
18. El QR lleva esa dirección además del código, para que la app llame al API de una vez.
19. Si no se usa el QR, la app muestra un campo para escribir la dirección a mano.

## 3. Diagramas generales

### Flujo completo

```mermaid
sequenceDiagram
    actor U as Usuario
    participant F as Frontend
    participant A as API
    participant D as Base de datos
    participant M as App Android

    rect rgb(240, 240, 240)
    Note over U,D: Paso 1. Crear el dispositivo
    U->>F: Escribe la descripción
    F->>A: POST /sms-devices
    A->>D: Lee la dirección del API
    A->>D: insert_sms_device
    D-->>A: ID, código, segundos de vigencia
    A-->>F: 201 con ID, código, dirección y QR
    F-->>U: Muestra ID, QR y código (3 minutos)
    end

    rect rgb(240, 240, 240)
    Note over U,M: Paso 2. Vincular el teléfono
    U->>M: Escanea el QR o escribe el código
    M->>A: POST /sms-devices/link
    A->>D: link_sms_device
    D-->>A: ID, empresa, token y estado
    A-->>M: 200 con ID, empresa, token y estado
    M->>M: Guarda token y estado
    end

    rect rgb(240, 240, 240)
    Note over A,M: Paso 3. Enviar cada SMS
    M->>A: POST /sms-ingestion/receive con ID y token
    A->>D: get_sms_device_by_credentials
    D-->>A: Empresa y estado
    A->>D: update_sms_device_last_sms (fecha y hora)
    A-->>M: 202
    end

    rect rgb(240, 240, 240)
    Note over U,M: Pasos 4 y 5. Detener a distancia
    U->>F: Deshabilita el dispositivo
    F->>A: PUT /sms-devices/{id}
    A->>D: update_sms_device
    A-->>F: 204
    M->>A: POST /sms-ingestion/receive con ID y token
    A->>D: get_sms_device_by_credentials
    D-->>A: Deshabilitado
    A->>D: update_sms_device_last_sms (fecha y hora)
    A-->>M: Código de detención
    M->>M: Detiene el envío por completo
    end
```

### Entrar a la configuración de la app (generar acceso)

```mermaid
sequenceDiagram
    actor U as Usuario
    participant F as Frontend
    participant A as API
    participant D as Base de datos
    participant M as App Android

    U->>M: Abre la app
    M-->>U: Pide QR o código (ya no hay PIN)
    U->>F: Elige el dispositivo y pulsa Generar acceso
    F->>A: POST /sms-devices/{id}/link-code
    A->>D: Lee la dirección del API
    A->>D: renew_sms_device_link_code
    Note over D: Cambian solo el código y su vencimiento
    A-->>F: 200 con código, dirección y QR
    F-->>U: Muestra QR y código (3 minutos)
    U->>M: Escanea el QR, o escribe código y dirección
    M->>A: POST /sms-devices/link
    A->>D: link_sms_device
    Note over D: Borra el código. Token y estado no cambian
    D-->>A: ID, empresa, token y estado ya existentes
    A-->>M: 200 con ID, empresa, token y estado
    M->>M: Actualiza lo guardado
    M-->>U: Abre la configuración
```

### Estados del dispositivo

```mermaid
stateDiagram-v2
    state "Pendiente de vincular" as P
    state "Código vencido" as V
    state "Habilitado" as H
    state "Deshabilitado" as X

    [*] --> P: Crear dispositivo
    P --> V: Pasan 3 minutos
    V --> P: Vincular dispositivo (otro código)
    P --> H: Vincular con código vigente
    H --> X: Deshabilitar en el frontend
    X --> H: Habilitar en el frontend
    H --> H: Generar acceso
    X --> X: Generar acceso
```

El estado no es una columna; se deduce de las que hay:

| Estado | `token` | `is_enabled` | `link_code_expires_at` |
|---|---|---|---|
| Pendiente de vincular | Nulo | 0 | Futuro |
| Código vencido | Nulo | 0 | Pasado |
| Habilitado | Con valor | 1 | No influye |
| Deshabilitado | Con valor | 0 | No influye |

Generar acceso no cambia el estado. También se puede usar con un dispositivo deshabilitado: permite entrar a la configuración, pero no enviar.

### Qué hace el API con cada código

```mermaid
flowchart TD
    S[Llega un código] --> C{¿Existe y está vigente?}
    C -- No --> N[404, código no válido o vencido]
    C -- Sí --> B[Borra el código]
    B --> T{¿El dispositivo ya tenía token?}
    T -- "No: Vincular dispositivo" --> G[Guarda el token nuevo y habilita]
    T -- "Sí: Generar acceso" --> E[No cambia el token ni el estado]
    G --> R[200 con ID, empresa, token y estado]
    E --> R
```

Todo ocurre en una sola transacción. Si dos teléfonos envían el mismo código a la vez, solo uno lo recibe.

### Qué hace el API con cada SMS

```mermaid
flowchart TD
    S[Llega un SMS] --> T{¿El token es el de ese dispositivo?}
    T -- No --> X[403 de detención]
    T -- Sí --> G[Guarda fecha y hora de llegada]
    G --> E{¿Dispositivo habilitado?}
    E -- No --> X
    E -- Sí --> V{¿Trae texto?}
    V -- No --> B[400]
    V -- Sí --> C{¿Empresa activa?}
    C -- No --> D[202 y se descarta]
    C -- Sí --> Q[Se pone en cola y responde 202]
    S -. Falla interna o de base de datos .-> F[500, la app NO se detiene]
```

### Piezas del sistema

```mermaid
flowchart LR
    subgraph Frontend
        UI["Pestaña Dispositivos SMS"] --> ACT["actions.ts"] --> FAPI["api.ts"]
    end
    subgraph API
        DC["SmsDevicesController"] --> DS["SmsDeviceService"]
        DS --> DR["SmsDeviceRepository"]
        DS --> SCR["SystemConfigurationRepository"]
        DS --> QR["QrCodeService (ya existe)"]
        AH["SmsDeviceAuthenticationHandler"] --> DR
        AH --> SMS["SmsIngestionController"]
        SMS --> Q["Cola de mensajes (ya existe)"]
    end
    subgraph MySQL
        SP["Procedimientos almacenados"] --> T1[("sms_device")]
        SP --> T2[("system_configuration")]
    end
    APP["App Android"]
    FAPI --> DC
    APP -- código --> DC
    APP -- "ID, token y SMS" --> AH
    DR --> SP
    SCR --> SP
```

## 4. Base de datos

### Tabla nueva `sms_device`

```mermaid
erDiagram
    company ||--o{ sms_device : "tiene"
    company {
        int id PK
    }
    sms_device {
        int id PK "Consecutivo en todo el sistema"
        int company_id FK
        varchar description "50"
        char link_code UK "10 dígitos"
        datetime link_code_expires_at
        char token "16 letras y números"
        tinyint is_enabled
        datetime last_sms_at
    }
```

| Columna | Tipo | Nulo | Para qué |
|---|---|---|---|
| `id` | `int`, `AUTO_INCREMENT` | No | Clave primaria. Consecutivo en todo el sistema. |
| `company_id` | `int` | No | Empresa dueña. Clave foránea a `company(id)`. |
| `description` | `varchar(50)` | No | Descripción libre. Se puede repetir. |
| `link_code` | `char(10)` | Sí | Código temporal. Es texto, no número. |
| `link_code_expires_at` | `datetime` | Sí | Hora de generación + 3 minutos. |
| `token` | `char(16)`, `ascii_bin` | Sí | Token del dispositivo. Nulo hasta que se vincula; después no cambia. Se guarda en texto plano. |
| `is_enabled` | `tinyint(1)` | No | Empieza en 0 y pasa a 1 al vincular. |
| `last_sms_at` | `datetime` | Sí | Fecha y hora del último SMS que llegó de este dispositivo, aceptado o rechazado. Nulo hasta el primero. |

Definición, con el mismo estilo de las tablas actuales:

```sql
CREATE TABLE `sms_device` (
  `id` int NOT NULL AUTO_INCREMENT,
  `company_id` int NOT NULL,
  `description` varchar(50) NOT NULL,
  `link_code` char(10) DEFAULT NULL,
  `link_code_expires_at` datetime DEFAULT NULL,
  `token` char(16) CHARACTER SET ascii COLLATE ascii_bin DEFAULT NULL,
  `is_enabled` tinyint(1) NOT NULL DEFAULT '0',
  `last_sms_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_sms_device_link_code` (`link_code`),
  KEY `fk_sms_device_company` (`company_id`),
  CONSTRAINT `fk_sms_device_company` FOREIGN KEY (`company_id`) REFERENCES `company` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
```

- Las demás tablas de cada empresa usan clave primaria `(company_id, id)`. Esta es distinta por decisión tomada (P1).
- Como el ID no depende de la empresa, **los procedimientos que usa el frontend también filtran por `company_id`**. Así una empresa no puede ver ni cambiar dispositivos de otra adivinando el ID.
- El índice único garantiza que no se repitan los códigos. Si el código generado ya existe, se genera otro.
- El token **no** es único ni lleva índice: nunca se busca solo por él. Se busca el dispositivo por su ID y se compara el token.
- `ascii_bin` es necesario: la comparación normal de la base de datos no distingue mayúsculas de minúsculas, y `aB3…` y `Ab3…` serían el mismo token.
- El vencimiento se calcula y se compara siempre con la hora de la base de datos.

### Tabla nueva `system_configuration`

Configuración global de todo el sistema. No tiene empresa y siempre tiene **una sola fila**.

| Columna | Tipo | Nulo | Para qué |
|---|---|---|---|
| `id` | `tinyint` | No | Clave primaria. Siempre 1; una restricción impide más filas. |
| `api_url` | `varchar(200)` | No | Dirección base del API, con `https` y sin barra final. Ejemplo: `https://api.ejemplo.com` |

```sql
CREATE TABLE `system_configuration` (
  `id` tinyint NOT NULL,
  `api_url` varchar(200) NOT NULL,
  PRIMARY KEY (`id`),
  CONSTRAINT `chk_system_configuration_single_row` CHECK ((`id` = 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
```

- Es la dirección **base**. La app le agrega `/sms-devices/link` o `/sms-ingestion/receive`.
- Se cambia directamente en la base de datos; no hay pantalla. Los teléfonos ya vinculados siguen con la dirección anterior hasta que lean un QR nuevo o se edite a mano en la app.

### Procedimientos nuevos

| Procedimiento | Recibe | Devuelve | Qué hace |
|---|---|---|---|
| `insert_sms_device` | empresa, descripción, dígitos aleatorios | ID, código, segundos de vigencia | En una transacción: inserta la fila, obtiene el ID y con él arma y guarda el código |
| `get_sms_devices` | empresa, estado (opcional), página, tamaño | Lista y total | Lista, sin código ni token. El filtro por estado es el mismo de las otras pestañas |
| `renew_sms_device_link_code` | empresa, ID, dígitos aleatorios | Código, segundos de vigencia | Genera otro código y reemplaza al anterior. No toca el token ni el estado |
| `link_sms_device` | código, token nuevo | ID, empresa, token y estado | En una sola operación: busca el código vigente y lo borra. **Si el dispositivo no tenía token**, guarda el nuevo y habilita. **Si ya tenía**, ignora el nuevo y devuelve el existente |
| `get_system_configuration` | — | Dirección del API | Lee la configuración global |
| `get_sms_device_by_credentials` | ID, token | Empresa y estado | Se usa con cada SMS. Solo devuelve datos si el token es el de ese dispositivo |
| `update_sms_device_last_sms` | ID | — | Guarda en `last_sms_at` la hora de la base de datos |
| `update_sms_device` | empresa, ID, descripción, estado | Filas cambiadas | Cambia la descripción y el estado. Sin token, el estado se queda en 0 |
| `delete_sms_device` | empresa, ID | Filas borradas | Borra el dispositivo |

**Quién genera los valores aleatorios:** el API, con el generador criptográfico que ya usa (`RandomGenerator`). El de MySQL es predecible. El API envía 10 dígitos aleatorios y el procedimiento usa solo los que hacen falta después de la empresa y el ID.

**Si un código ya existe:** el índice único rechaza el guardado, y el API lo intenta de nuevo con otro valor, hasta 5 veces. Si los 5 intentos chocan, no se guarda nada y el API responde `503`: «No se pudo generar el código. Inténtalo de nuevo.». El frontend muestra ese mensaje y el usuario repite la acción. Un dispositivo existente conserva su código anterior, su token y su estado.

### Datos iniciales

| Tabla | Fila | Nota |
|---|---|---|
| `resource` | 27, `SMS_DEVICE` | Permiso de **lectura** (52) y de **escritura** (51), siguiendo la numeración actual |
| `system_configuration` | 1, dirección del API | Se carga con la dirección local de pruebas |

Los archivos de esquema no guardan datos, así que estas filas se documentan en `documentacion-backend.md` para las instalaciones nuevas. Después, cada empresa asigna el permiso a sus roles desde **Roles y permisos**.

### El código de 10 dígitos

Ejemplo con empresa 3 y dispositivo 12: `3` + `12` + `4850917` = `3124850917`.

Se identifica completo; nunca se separa en partes. Cuanto más crecen los ID, menos dígitos aleatorios quedan:

| Empresa | Dispositivo | Dígitos aleatorios | Combinaciones |
|---|---|---|---|
| 3 | 12 | 7 | 10.000.000 |
| 25 | 140 | 5 | 100.000 |
| 150 | 1200 | 3 | 1.000 |

El endpoint de vinculación es público, así que su protección son esos dígitos y los 3 minutos. El API no limita los intentos (P4); el límite está solo en la app.

## 5. Paso a paso con los mensajes

Los valores son de ejemplo. Los errores usan el formato actual del API: `{ "message": "…" }`.

| Paso | Quién llama | Mensaje |
|---|---|---|
| 1 | Frontend | `POST /sms-devices` |
| 2 | App | `POST /sms-devices/link` |
| 3 | App | `POST /sms-ingestion/receive`, aceptado |
| 4 | Frontend | `PUT /sms-devices/{id}` |
| 5 | App | `POST /sms-ingestion/receive`, detenido |
| 6 | Frontend y app | Generar acceso: `POST /sms-devices/{id}/link-code` y `POST /sms-devices/link` |
| 7 | Frontend | `GET /sms-devices` |
| 8 | Frontend | `DELETE /sms-devices/{id}` |

### Paso 1. Crear el dispositivo

El usuario escribe la descripción y pulsa crear. La empresa sale de su sesión.

```http
POST /sms-devices
Authorization: Bearer <sesión del usuario>
Content-Type: application/json

{ "description": "Samsung A15 oficina" }
```

Respuesta `201`:

```json
{
  "id": 12,
  "linkCode": "3124850917",
  "expiresInSeconds": 180,
  "apiUrl": "https://api.ejemplo.com",
  "qrCodeBase64": "iVBORw0KGgo…"
}
```

La fila queda así:

| id | company_id | description | link_code | link_code_expires_at | token | is_enabled | last_sms_at |
|---|---|---|---|---|---|---|---|
| 12 | 3 | Samsung A15 oficina | 3124850917 | 10:03:00 | nulo | 0 | nulo |

- Descripción vacía o demasiado larga: `400`. Sin permiso: `403`.
- El vencimiento viaja en segundos, no como hora: el API convierte hoy todas las fechas a solo día, y así tampoco influye el reloj del navegador.
- `apiUrl` sale de `system_configuration`. El frontend la muestra como texto junto al código, para quien la tenga que escribir a mano.
- Si la dirección no está configurada: `409` con «Falta configurar la dirección del API.» y no se crea el dispositivo. El frontend explica que falta configurar la dirección del API.
- El QR lo genera el API con la librería que ya usa para estudiantes. Contiene:

```json
{ "url": "https://api.ejemplo.com", "code": "3124850917" }
```

### Paso 2. Vincular el teléfono

La app toma la dirección y el código del QR. Sin QR, la persona escribe los dos. No lleva autenticación: el código es la prueba.

```http
POST /sms-devices/link
Content-Type: application/json

{ "linkCode": "3124850917" }
```

Respuesta `200`:

```json
{
  "smsDeviceId": 12,
  "companyId": 3,
  "token": "aB3xK9mQ2pL7wR4t",
  "isEnabled": true
}
```

La fila queda así:

| id | company_id | description | link_code | link_code_expires_at | token | is_enabled | last_sms_at |
|---|---|---|---|---|---|---|---|
| 12 | 3 | Samsung A15 oficina | nulo | nulo | aB3xK9mQ2pL7wR4t | 1 | nulo |

- `companyId` sirve para mostrarlo en la configuración de la app y para saber si el teléfono cambió de empresa. No se envía con los SMS.
- El código se borra al usarlo, aunque no hayan pasado los 3 minutos. No sirve dos veces.
- Si se corta la conexión justo cuando el API responde, el código ya quedó usado y hay que generar otro.
- Código inexistente, vencido o ya usado: `404`, siempre con el mismo mensaje, para no dar pistas a quien pruebe códigos al azar.

```json
{ "message": "El código no es válido o ya venció." }
```

- El API no limita los intentos. La app sí, localmente: 4 fallidos y 10 minutos de espera ([sección 8](#8-app-android)).

### Paso 3. Enviar un SMS

```http
POST /sms-ingestion/receive
X-Sms-Device-Id: 12
X-Sms-Device-Token: aB3xK9mQ2pL7wR4t
Content-Type: application/json

{ "messageText": "Recibiste $150.000 de Ana…" }
```

Respuesta `202`, sin cuerpo.

- El ID y el token reemplazan a `X-Api-Key`, y el API comprueba que correspondan al mismo dispositivo. La empresa sale de la fila del dispositivo; ya no se envía `companyId`.
- Si la empresa está inactiva, responde `202` igual, pero descarta el SMS. El teléfono no se detiene.
- Todo viaja por HTTPS: los encabezados y el cuerpo van cifrados. La app solo acepta direcciones `https`. El API no debe escribir el token en sus registros (logs).
- El API guarda en `last_sms_at` la fecha y la hora de llegada apenas comprueba el ID y el token, antes de validar lo demás. También cuentan los SMS rechazados.
- Si el ID y el token no corresponden, no se guarda nada: no hay certeza de que el SMS venga de ese dispositivo.
- Si falla el guardado de esa fecha, se registra el error y el SMS se procesa igual.

### Paso 4. Deshabilitar o habilitar

```http
PUT /sms-devices/12
Authorization: Bearer <sesión del usuario>
Content-Type: application/json

{ "description": "Samsung A15 oficina", "isEnabled": false }
```

Respuesta `204`, sin cuerpo.

- Solo se puede habilitar o deshabilitar un dispositivo ya vinculado. Si aún no lo está, el API ignora `isEnabled` y solo cambia la descripción; se habilita al vincularse.
- El token no se borra: queda guardado, pero deja de servir mientras `is_enabled` sea 0.
- Al habilitarlo de nuevo, el teléfono no se reanuda solo: hay que usar **Generar acceso** para que reciba el estado actual. Sigue con el mismo token.
- El dispositivo no existe o es de otra empresa: `404`.

### Paso 5. El teléfono intenta enviar y se detiene

La app envía el mismo mensaje del paso 3. El API responde el código de detención:

```http
403 Forbidden
Content-Type: application/json

{
  "code": "SMS_DEVICE_STOPPED",
  "message": "El dispositivo no está autorizado para enviar."
}
```

- La app se detiene solo si recibe **las dos cosas**: el `403` y `"code": "SMS_DEVICE_STOPPED"`. Un `403` sin ese código, por ejemplo de un cortafuegos, es un rechazo normal.
- Al detenerse, apaga el envío por completo y borra los SMS pendientes.
- Solo hay dos motivos: el ID y el token no corresponden, o el dispositivo está deshabilitado. Una falla interna responde `500` y **no** detiene la app; si no, una caída pasajera apagaría todos los teléfonos.
- La detención no es inmediata: ocurre cuando el teléfono intenta enviar el siguiente SMS. Ese SMS no se procesa.
- El intento rechazado también actualiza `last_sms_at`. Si la fecha sigue avanzando en un dispositivo deshabilitado, ese teléfono no se detuvo.

### Paso 6. Generar acceso

Son dos acciones distintas para el usuario, aunque usan el mismo mensaje:

| Botón | Cuándo aparece | Para qué |
|---|---|---|
| **Vincular dispositivo** | El dispositivo aún no se ha vinculado | Generar otro código si el primero venció. Al usarlo se crea el token (paso 2) |
| **Generar acceso** | El dispositivo ya está vinculado | Entrar a la configuración de la app. El token y el estado no cambian |

Los ejemplos siguientes son de **Generar acceso**.

**6a. El frontend pide otro código:**

```http
POST /sms-devices/12/link-code
Authorization: Bearer <sesión del usuario>
```

Respuesta `200`, con los mismos campos del paso 1:

```json
{
  "id": 12,
  "linkCode": "3127304486",
  "expiresInSeconds": 180,
  "apiUrl": "https://api.ejemplo.com",
  "qrCodeBase64": "iVBORw0KGgo…"
}
```

Solo cambian dos columnas de la fila:

| id | company_id | description | link_code | link_code_expires_at | token | is_enabled | last_sms_at |
|---|---|---|---|---|---|---|---|
| 12 | 3 | Samsung A15 oficina | **3127304486** | **15:23:00** | aB3xK9mQ2pL7wR4t | 1 | 14:52:10 |

**6b. La app envía el código.** Es el mismo mensaje del paso 2:

```http
POST /sms-devices/link
Content-Type: application/json

{ "linkCode": "3127304486" }
```

Respuesta `200`, con el token y el estado **que ya existían**:

```json
{
  "smsDeviceId": 12,
  "companyId": 3,
  "token": "aB3xK9mQ2pL7wR4t",
  "isEnabled": true
}
```

- Si la dirección no está configurada: `409` en 6a, igual que al crear, y el código anterior no cambia.
- El código se borra; el token y el estado siguen igual.
- La app guarda lo recibido y abre la configuración.
- Mientras tanto, el teléfono sigue enviando SMS con normalidad.
- Si `isEnabled` es `false`, la app abre la configuración pero no envía.
- Si el teléfono lee el código de **otro** dispositivo, pasa a ser ese otro, porque reemplaza lo que tenía guardado. Si es de otra empresa, la app borra antes los SMS pendientes.
- Otro teléfono puede leer el código y recibe el mismo token. Sirve para reemplazar un teléfono. Si el anterior sigue encendido, los dos envían como el mismo dispositivo, y al deshabilitarlo se detienen ambos.

### Paso 7. Ver la lista

```http
GET /sms-devices?isEnabled=true&page=1&pageSize=20
Authorization: Bearer <sesión del usuario>
```

Respuesta `200`:

```json
{
  "items": [
    { "id": 12, "description": "Samsung A15 oficina", "isLinked": true, "isEnabled": true, "lastSmsAt": "2026-12-29T14:52:10" }
  ],
  "totalCount": 1,
  "page": 1,
  "pageSize": 20
}
```

- `isEnabled` es opcional; sin él se listan todos.
- Nunca incluye el código ni el token.
- `lastSmsAt` lleva hora. Como el API convierte hoy todas las fechas a solo día, este campo necesita un formato propio. No se envía si aún no ha llegado ningún SMS.

### Paso 8. Borrar

```http
DELETE /sms-devices/12
Authorization: Bearer <sesión del usuario>
```

Respuesta `204`. Si ese teléfono intenta enviar después, su token ya no existe y recibe el código de detención del paso 5.

- Requiere un usuario de proceso crítico. Si no lo es: `403`. Queda registrado quién borró, como en WhatsApp y correo.

## 6. Cambios en el API

### Archivos nuevos

| Archivo | Qué es |
|---|---|
| `Features/SmsDevices/SmsDevice.cs` | Modelo, con sus validaciones |
| `Features/SmsDevices/SmsDeviceSummary.cs` | Lo que ve el frontend en la lista: sin código ni token |
| `Features/SmsDevices/SmsDeviceLinkCode.cs` | Respuesta al crear y al generar acceso |
| `Features/SmsDevices/LinkSmsDeviceRequest.cs`, `LinkedSmsDevice.cs` | Mensaje y respuesta de `POST /sms-devices/link` |
| `Features/SmsDevices/ISmsDeviceRepository.cs`, `SmsDeviceRepository.cs` | Llamadas a los procedimientos |
| `Features/SmsDevices/ISmsDeviceService.cs`, `SmsDeviceService.cs` | Lógica: valores aleatorios, reintentos si se repiten, dirección y QR |
| `Features/SmsDevices/LinkCodeInUseException.cs` | El código generado ya lo tiene otro dispositivo; tras 5 intentos produce el `503` |
| `Features/SmsDevices/SmsDevicesController.cs` | Endpoints |
| `Features/SmsDevices/SmsDeviceAuthenticationHandler.cs` | Valida el ID y el token en cada SMS |
| `Features/SmsDevices/ServiceCollectionExtensions.cs` | Registro, `AddSmsDevices()` |
| `Features/SystemConfigurations/` | Modelo, repositorio, registro y la excepción que produce el `409` cuando falta la dirección |
| `Common/Shared/DateTimeJsonConverter.cs` | Fecha con hora, solo para el campo que la necesita. Las demás fechas no cambian |

### Archivos que cambian

| Archivo | Cambio |
|---|---|
| `Common/Auth/Resources.cs`, `PermissionMap.cs` | Permiso `SMS_DEVICE`, códigos 51 y 52 |
| `Common/Auth/ServiceApiKeys.cs` | Se quita `SmsIngestionService`. Las otras 6 claves no cambian |
| `Common/Shared/RandomGenerator.cs` | Método nuevo para generar solo dígitos |
| `Features/MessageExtraction/SmsIngestionController.cs` | Usa la autenticación del dispositivo y toma de ahí la empresa |
| `Features/MessageExtraction/SmsMessageDto.cs` | Se quita `CompanyId` |
| `Program.cs`, `GlobalUsings.cs` | Registro de lo nuevo |
| `appsettings.json`, `appsettings.Development.json` | Se quita la clave de SMS. El segundo no se sube al repositorio |

### Detalles que hay que cuidar

- `SmsDeviceAuthenticationHandler` funciona como el actual `ApiKeyAuthenticationHandler`, pero solo se aplica a `POST /sms-ingestion/receive`. Comprueba el ID y el token, guarda la fecha del SMS y, si no está habilitado, responde `403` con `SMS_DEVICE_STOPPED`.
- Encabezados vacíos o un ID que no es número cuentan como credenciales incorrectas: `403` con `SMS_DEVICE_STOPPED`. También un token que no tenga exactamente 16 letras o números del alfabeto inglés: se rechaza sin consultar la base de datos, que con esos valores daría un error y no una respuesta vacía. Si un encabezado trae caracteres que no son del inglés, el propio servidor web responde `400` sin cuerpo antes de llegar al API; con la app no ocurre, porque el token solo tiene letras y números.
- `POST /sms-devices/link` es el único endpoint nuevo sin autenticación.
- Ni el token ni el código se escriben en los registros (logs).

**Se parte de cero:** no queda nada del mecanismo anterior ni compatibilidad con él. La versión anterior de la app no puede enviar SMS; hay que instalar la nueva.

## 7. Cambios en el frontend

### Qué ve el usuario

- Pestaña nueva **Dispositivos SMS** en Integraciones, después de WhatsApp.
- Lista con descripción, ID, último SMS (fecha y hora) y estado. Filtro por estado, como en las otras pestañas. El filtro usa `isEnabled`, así que «Inactivo» incluye también los que están por vincular.
- La hora se muestra en formato de 24 horas, como en la app: `29/12/2026 14:52`.

| Estado en la lista | Cuándo |
|---|---|
| Por vincular | Aún no tiene token |
| Activo | Vinculado y habilitado |
| Inactivo | Vinculado y deshabilitado |

Se usan «Activo» e «Inactivo» porque son las etiquetas de todas las demás listas.

- Formulario de creación con un solo campo: descripción. Al guardar se abre la ventana del código.
- Ventana con el QR, el código, el ID, la dirección del API y la cuenta regresiva de 3 minutos. Es la misma en ambos casos; el título dice «Vincular dispositivo» o «Generar acceso». **Se cierra manualmente**: no consulta al API ni avisa si el teléfono usó el código. Al cerrarla se recarga la lista. Si el código vence con la ventana abierta, dice «Vencido» y explica cómo obtener otro.
- El estado solo se puede cambiar en un dispositivo ya vinculado. El formulario recuerda que, al activarlo de nuevo, hay que usar **Generar acceso**.
- Acciones por dispositivo: editar (descripción y estado), **Vincular dispositivo** (si aún no está vinculado) o **Generar acceso** (si ya lo está) y borrar.
- El resumen de canales de la parte superior incluye también **Dispositivos SMS**.
- Permiso nuevo **Dispositivos SMS** en la pantalla de roles, dentro de Administración.

### Ventana del código

```text
┌──────────────────────────────────┐
│  Vincular dispositivo          ✕ │
│  Samsung A15 oficina · ID 12     │
│                                  │
│          ┌────────────┐          │
│          │     QR     │          │
│          └────────────┘          │
│                                  │
│  Código          3124850917      │
│  Dirección       https://api...  │
│  Vence en        2:41            │
│                                  │
│                      [ Cerrar ]  │
└──────────────────────────────────┘
```

### Archivos

| Archivo | Cambio |
|---|---|
| `features/integrations/types.ts`, `schema.ts`, `api.ts`, `actions.ts` | Se agregan los dispositivos, junto a los otros canales |
| `features/integrations/components/integration-dialogs.tsx` | Crear, editar y acciones de la fila |
| `features/integrations/components/sms-device-code-dialog.tsx` | Nuevo: ventana del código |
| `features/integrations/components/channel-status.tsx` | Dispositivos SMS en el resumen |
| `app/(app)/settings/integrations/page.tsx` | Pestaña nueva |
| `lib/permissions.ts`, `lib/navigation.ts`, `features/roles/permission-areas.ts` | Permiso `SMS_DEVICE` |
| `lib/db-limits.ts` | Límite de 50 caracteres |
| `lib/dates.ts`, `components/shared/formatted.tsx` | Mostrar fecha con hora |
| `components/shared/row-action.tsx` | Muestra que la acción está en curso mientras se genera el código |
| `lib/qr-image.ts`, `features/students/actions.ts` | La validación de la imagen del QR, que ya existía en estudiantes, pasa a un archivo compartido |

Al editar un dispositivo aún sin vincular se envía `isEnabled: true`. El API lo ignora, pero así, si el teléfono se vinculó después de cargar la lista, guardar la descripción no lo deshabilita.

## 8. App Android

### Entrada a la configuración

- Una pantalla pide leer el QR o escribir el código **y la dirección del API**. Es la misma para la primera vinculación y para las siguientes entradas. Ya no hay PIN.
- **QR:** lo lee la propia app con la cámara, sin Google Play. Si se niega el permiso, se puede escribir el código.
- **Código escrito:** la dirección aparece con la última guardada y se puede cambiar. Solo se acepta `https`.
- **Al recibir la respuesta:** la app reemplaza la dirección, el ID del dispositivo, el ID de la empresa, el token y el estado, y abre la configuración. Los minutos de reintento no cambian.
- **Sin conexión no se puede entrar**, porque el código se valida en el API. El envío de SMS no depende de esa pantalla.
- **Límite de intentos:** tras 4 códigos rechazados hay que esperar 10 minutos. Cuenta cualquier respuesta `404`, no las fallas de conexión ni otros errores. El contador vuelve a cero al vincular o al cumplirse la espera, y cerrar la app no lo borra.
- **Sesión:** la configuración nunca se cierra mientras se vean las pantallas de la app. Al dejar de verlas empiezan a contar 10 minutos. Si se vuelve antes, se entra sin código y el tiempo se reinicia; si se vuelve después, se pide otro. Vale igual si la app se cerró. Solo se comparan marcas de tiempo; no queda nada corriendo.

### Configuración

| Dato | En pantalla |
|---|---|
| Estado (sección Dispositivo) | Visible, no editable: «Habilitado» o «Deshabilitado» |
| Dirección del API | Editable |
| Minutos de reintento | Editable; 3 por defecto |
| ID de la empresa | Visible, no editable |
| ID del dispositivo | Visible, no editable |
| Token | No se muestra, ni siquiera oculto con puntos |

- **Guardar configuración** aplica lo editado.
- **Actualizar** abre directamente la cámara para leer el QR, con la opción de digitar el código, y trae otra vez los datos del sistema. No pasa por la pantalla de acceso: al salir de la cámara se vuelve a la configuración. Si hay que esperar por intentos fallidos, la hora se avisa en la configuración.
- Se mantienen los botones para conceder el permiso de SMS, el de notificaciones y la exclusión de batería, y la pantalla para ver y eliminar los mensajes guardados.

### Envío y detención

Recibir y enviar depende **solo del estado del dispositivo en el sistema**. La app no tiene un interruptor propio.

- **Primera vez:** al vincular un dispositivo habilitado, la app queda lista para recibir y enviar. Falta conceder el permiso de SMS en la configuración: sin él, Android no le entrega los mensajes.
- **Envío:** cada SMS lleva `X-Sms-Device-Id` y `X-Sms-Device-Token`, sin el ID de la empresa.
- **Detención:** con el `403` y `SMS_DEVICE_STOPPED`, la app deja de recibir y enviar, borra los SMS pendientes y muestra «Deshabilitado». Pasa lo mismo si al enviar un código el API responde `isEnabled: false`.
- **Reanudar:** se habilita el dispositivo en el frontend, se pulsa **Generar acceso** y se usa el código en la app, que se reanuda sola.
- **Respuestas atrasadas:** si llega una detención de una vinculación que ya se reemplazó, no detiene la nueva.
- **Cambio de empresa:** al vincular a otra empresa se borran los SMS pendientes. Si es otro dispositivo de la misma empresa, se conservan y se envían.
- **Actualización desde la versión anterior:** se borra una sola vez todo lo guardado (configuración, clave y SMS pendientes), y hay que vincular el teléfono.

### Qué se comprobó

Con respuestas simuladas del backend, sin teléfono: la condición de envío, los códigos `202`, `403` y `500`, la detención y sus respuestas atrasadas, el cambio de empresa, los 4 intentos y la espera, la sesión, los datos del QR y el recorrido de las pantallas.

Falta comprobar en un teléfono: leer un QR real con la cámara, el permiso de cámara concedido y negado, y la llegada de un SMS real. Los casos están en [pendientes.md](pendientes.md#36-app-android).

## 9. Documentos actualizados

- `decisiones.md`: «Hay una sola clave de SMS para todas las empresas» y «Las claves de los 7 servicios…» se reemplazaron por las decisiones nuevas.
- `documentacion-backend.md`: secciones 4.2, 4.3, 4.4, 5.12, 7.2, 10, 11 (punto 8) y 12. Incluye los datos iniciales de la sección 4.
- `pendientes.md`: cómo simular un SMS y los casos de la app Android.

## 10. Decisiones pendientes

Ninguna.

## 11. Decisiones tomadas

| # | Fecha | Decisión |
|---|---|---|
| **P1** | 2026-12-29 | El ID del dispositivo es la clave primaria, consecutivo en todo el sistema. La tabla lleva clave foránea a la empresa. |
| **P12** | 2026-12-29 | Al detenerse la app se borran los SMS pendientes, para que no se envíen después. |
| — | 2026-12-29 | El código de 10 dígitos se genera una vez y se identifica completo. No importa que no se pueda separar en partes. |
| — | 2026-12-29 | Se acepta que la detención ocurra en el siguiente intento de envío y no al instante. |
| — | 2026-12-29 | La base de datos, el API y el frontend se cambian primero. La app Android se adapta después, en otra sesión. |
| — | 2026-12-29 | El mismo mecanismo del código reemplaza al PIN fijo para entrar a la configuración de la app. |
| **P5** | 2026-12-29 | Para un dispositivo ya creado se genera otro código, con otros 3 minutos. El token y el estado no cambian, y el API devuelve los existentes. La primera vez la acción se llama **Vincular dispositivo**; una vez vinculado, **Generar acceso**. |
| **P11** | 2026-12-29 | El QR lleva el código y la dirección del API, que sale de una tabla nueva de configuración global. Sin QR, la dirección se escribe a mano en la app. |
| — | 2026-12-29 | En la configuración de la app solo se editan la dirección del API y los minutos de reintento. El ID de la empresa y el del dispositivo solo se ven. El token nunca se muestra. Los mensajes guardados siguen igual. |
| **P2** | 2026-12-29 | La descripción admite hasta 50 caracteres y se puede repetir entre dispositivos. |
| **P3** | 2026-12-29 | La app se detiene al recibir un 403 con el código propio `SMS_DEVICE_STOPPED` en el cuerpo. |
| **P25** | 2026-12-29 | La configuración no se cierra mientras se vean las pantallas de la app. Los 10 minutos empiezan al dejar de verlas; si se vuelve antes, se entra sin código y el tiempo se reinicia. Se controla localmente con marcas de tiempo, sin nada corriendo de fondo. |
| **P4** | 2026-12-29 | El API no limita los intentos de vinculación. La app sí, localmente: 4 intentos fallidos y 10 minutos de espera. Cuenta cualquier respuesta `404`, no las fallas de conexión ni otros errores, y cerrar la app no reinicia la cuenta. |
| **P18** | 2026-12-29 | Se guarda en el dispositivo la fecha y la hora del último SMS que llegó, aunque se haya rechazado, y se muestra en la lista del frontend. No se guarda la fecha de vinculación. |
| **P6** | 2026-12-29 | El código temporal sirve una sola vez: se borra al usarlo. |
| **P7** | 2026-12-29 | Con cada SMS la app envía el ID del dispositivo y su token. No envía el ID de la empresa. |
| **P8** | 2026-12-29 | La clave de API de SMS se elimina ahora. Se parte de cero: no queda nada del mecanismo anterior ni compatibilidad con él. |
| **P9** | 2026-12-29 | Los dispositivos se pueden deshabilitar y también borrar. |
| **P20** | 2026-12-29 | Borrar un dispositivo requiere un usuario de proceso crítico. Las demás acciones, solo el permiso normal. |
| **P10** | 2026-12-29 | La pantalla es una pestaña en Integraciones llamada **Dispositivos SMS**, con permiso propio. |
| **P15** | 2026-12-29 | Si la empresa está inactiva, el API responde 202 y descarta el SMS. Los teléfonos no se detienen. |
| **P17** | 2026-12-29 | La ventana del QR solo muestra el código y la cuenta regresiva, y se cierra manualmente. No consulta si el teléfono ya lo usó. Al cerrarla se recarga la lista. |
| **P19** | 2026-12-29 | El token se guarda en texto plano, como el de WhatsApp. |
| **P21** | 2026-12-29 | Se permite que otro teléfono use el código de un dispositivo ya vinculado. Recibe el mismo token. |
| **P22** | 2026-12-29 | La dirección del API se cambia directamente en la base de datos. No hay pantalla. |
| **P23** | 2026-12-29 | Los minutos de reintento se siguen editando en la app. |
| **P14** | 2026-12-29 | Al volver a habilitar un dispositivo, el teléfono se reanuda con **Generar acceso** y el mismo token. |
| — | 2026-12-29 | Sin dirección del API configurada no se crean dispositivos ni se genera acceso. Si falla el guardado de la fecha del último SMS, el SMS se procesa igual. El mensaje de código no válido no distingue si no existe o si venció. |
| — | 2026-12-29 | Se respetan los patrones y buenas prácticas que ya usa el sistema. La base de datos se cambia directamente y también en los archivos de esquema. |
| — | 2026-12-29 | Se crea el permiso **Dispositivos SMS** con lectura y escritura, y se asigna a los roles desde Roles y permisos. |
| — | 2026-12-29 | Los estados de la lista son «Por vincular», «Activo» e «Inactivo», y el resumen de canales incluye Dispositivos SMS. |
| — | 2026-12-29 | El token no tiene que ser único: siempre se valida junto con el ID del dispositivo. Solo el código temporal es único. |
| — | 2026-12-29 | Si los 5 intentos de generar el código chocan, el API responde `503` con un mensaje claro y no guarda nada. |
| — | 2026-12-29 | En inglés, todo se nombra «SMS device» y no solo «device»: tabla, procedimientos, archivos, clases, endpoints, encabezados, permiso y código de detención. |
| **P13** | 2026-12-29 | El QR se lee con una librería incluida en la app y una pantalla de cámara propia, para que funcione en cualquier teléfono, sin Google Play. Si se niega el permiso de cámara, siempre se puede escribir el código. |
| **P16** | 2026-12-29 | Vincular guarda los datos y abre la configuración, donde la persona concede los permisos. Si el dispositivo está habilitado, la app recibe y envía desde ese momento, sin otro paso. |
| **P24** | 2026-12-29 | Se quitó de la app el interruptor «Recibir y enviar mensajes». Recibir y enviar depende solo del estado del dispositivo en el sistema. |
| — | 2026-12-29 | Tras habilitar el dispositivo y usar **Generar acceso**, la app se reanuda sola. |
| — | 2026-12-29 | La detención solo se ve en la configuración, como «Habilitado» o «Deshabilitado». No hay notificación ni aviso en la pantalla de acceso. |
| — | 2026-12-29 | Al vincular el teléfono a otra empresa se borran los SMS pendientes. Si es otro dispositivo de la misma empresa, se conservan y se envían. |
| — | 2026-12-29 | La configuración tiene la opción «Actualizar», que abre directamente la cámara y pide un código para traer otra vez los datos sin esperar a que se cierre la sesión. Salir vuelve a la configuración, sin pasar por la pantalla de acceso. |
| — | 2026-12-29 | Al escribir el código a mano, la dirección aparece con la última guardada y se puede cambiar. |
| — | 2026-12-29 | Al actualizar desde la versión anterior de la app se borra todo lo que tenía guardado. |

## 12. Reglas de desarrollo

El cambio debe parecer escrito por la misma mano que el resto del sistema. Antes de crear algo se busca si ya existe, y no se agregan librerías ni patrones nuevos sin aprobarlo.

### Base de datos

- Cada cambio se aplica **directamente en MySQL** y en los archivos de `dev/Database/Schemas`, y al final se compara que sean idénticos.
- Un archivo por tabla, como hasta ahora: se agregan `buslogix_sms_device.sql` y `buslogix_system_configuration.sql`. Los procedimientos van en `buslogix_routines.sql`, en su orden alfabético. En `buslogix_resource.sql` avanza el consecutivo. No se crean archivos de migración.
- Nombres en minúscula con guion bajo; parámetros `p_`, variables `v_`, índices `uq_`, claves foráneas `fk_` y restricciones `chk_`.
- Todo acceso es por procedimiento almacenado. Los que cambian varias cosas usan transacción y deshacen todo si hay un error.
- Las listas devuelven la página y el total, igual que las actuales.

### API

- Una carpeta por funcionalidad en `Features`, con controlador, servicio, repositorio e interfaces. Lo compartido va en `Common`.
- El controlador solo recibe y responde; la lógica va en el servicio y el acceso a datos, en el repositorio.
- La empresa sale siempre de la sesión, nunca de lo que envía el cliente.
- Permisos con las políticas actuales. Borrar usa el mismo control de proceso crítico de WhatsApp y correo.
- Código y comentarios en inglés, como el resto del backend.

### Frontend

- Se siguen `docs/diseno.md` y `AGENTS.md`: componentes existentes, colores por nombre y celular primero.
- Las llamadas al API se hacen solo desde el servidor. Cada acción valida los datos y el permiso.
- El navegador nunca recibe el token del dispositivo.

### Orden de trabajo

| # | Etapa | Prueba de la etapa | Prueba de integración |
|---|---|---|---|
| 1 | Base de datos | Cada tabla, restricción y procedimiento en MySQL, con casos correctos y de error. Los archivos de esquema son idénticos a la base | No aplica: es la primera etapa |
| 2 | API | Compila sin advertencias nuevas. Cada dirección responde los códigos y mensajes de la sección 5 | API + base de datos: el flujo completo llamando al API y revisando lo que queda guardado |
| 3 | Frontend | Compila y pasa el revisor de código. Cada pantalla y mensaje, en celular y computadora | Frontend + API + base de datos: el flujo completo desde el navegador, simulando el teléfono con llamadas al API |
| 4 | Documentos | Lo escrito coincide con lo que quedó hecho | Repaso final de toda la lista de pruebas, con las tres partes juntas |

En cada etapa:

1. Se programa solo lo de esa etapa.
2. Se prueba la etapa por separado y luego junto con las anteriores.
3. Se compara el resultado con este documento. Lo que falle o se salga de lo estipulado se corrige, aunque sea de una etapa anterior, y se repiten las pruebas afectadas.
4. Si surge una duda o algo que este documento no cubre, se consulta al usuario antes de decidir. Lo que se acuerde se anota aquí.
5. Al terminar, se informa qué se hizo, qué se probó, qué se corrigió y qué quedó sin probar. **No se pasa a la siguiente etapa hasta que el usuario lo autorice.**

### Pruebas

Estas pruebas se hicieron antes de adaptar la app Android, así que sus mensajes se simularon llamando al API directamente. Las de la app están en la [sección 8](#8-app-android). Cada punto se prueba en cuanto existe la etapa que lo permite y se repite en las pruebas de integración siguientes.

- [x] Crear un dispositivo: el código empieza con empresa e ID, tiene 10 dígitos y vence a los 3 minutos.
- [x] El QR contiene la dirección y el código correctos.
- [x] Vincular: devuelve un token de 16 caracteres y habilita el dispositivo.
- [x] Un código usado, vencido o inexistente responde siempre el mismo `404`.
- [x] Dos llamadas simultáneas con el mismo código: solo una funciona.
- [x] Generar acceso: devuelve el mismo token y el mismo estado, también con el dispositivo deshabilitado.
- [x] SMS correcto: `202`, se procesa y actualiza la fecha.
- [x] SMS de un dispositivo deshabilitado: `403` con `SMS_DEVICE_STOPPED`, y también actualiza la fecha.
- [x] SMS con token incorrecto, con mayúsculas cambiadas o con el token de otro dispositivo: `403` con `SMS_DEVICE_STOPPED`, sin cambiar la fecha.
- [x] Falla de la base de datos: `500`, sin `SMS_DEVICE_STOPPED`.
- [x] Empresa inactiva: `202` y se descarta.
- [x] Un usuario de otra empresa no puede ver, cambiar ni borrar el dispositivo.
- [x] Borrar sin ser usuario de proceso crítico: `403`.
- [x] Sin dirección del API configurada: `409` al crear y al generar acceso.
- [x] Cinco códigos repetidos seguidos: `503` con el mensaje, sin crear ni cambiar el dispositivo.
- [x] La clave anterior `X-Api-Key` ya no sirve para enviar SMS, y los otros 6 servicios siguen funcionando.
