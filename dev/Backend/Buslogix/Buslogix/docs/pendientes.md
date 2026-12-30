# Buslogix — Pendientes

Todo lo que queda pendiente depende de servicios externos: la IA de Anthropic, Gmail, WhatsApp (Meta), la app Android y un servicio de correo saliente.

- [1. Por desarrollar](#1-por-desarrollar)
- [2. Qué hace falta para probar](#2-qué-hace-falta-para-probar)
- [3. Casos de prueba](#3-casos-de-prueba)

---

## 1. Por desarrollar

### 1.1 Enviar por correo la contraseña generada

Al crear un usuario o restablecer su contraseña, el sistema genera una nueva pero no se la entrega a nadie. Hay que enviarla al correo del usuario. Requiere un servicio de correo saliente.

### 1.2 Pedir el correo al restablecer la contraseña

Hoy basta el nombre de usuario, así que cualquiera puede dejar a otro sin acceso. Ya está decidido que se pidan el usuario y el correo: solo si coinciden con los registrados se genera la contraseña y se envía a ese correo. Si no coinciden, no se cambia ni se envía nada.

Falta decidir:

- Qué mensaje se muestra cuando no coinciden.
- Si se ignoran mayúsculas y espacios al comparar el correo.
- Si se limita el número de intentos.

### 1.3 Aviso de Anthropic sin crédito

La documentación de Anthropic dice que la falta de crédito (`billing_error`) llega con HTTP 402, pero `ClaudeChatCompletionClient` solo la reconoce con 403. Con 402 quedaría una advertencia común en el log, no el error que pide recargar. Falta decidir si se corrige; se comprueba con SMS-11.

---

## 2. Qué hace falta para probar

| Servicio | Requisitos |
|---|---|
| IA | Clave de Anthropic con crédito en `LlmFallback:ApiKey` y un modelo válido en `LlmFallback:Model` |
| Gmail | Cuenta con IMAP y contraseña de aplicación, más otra casilla que haga de remitente del banco |
| WhatsApp | App de Meta con número de prueba, `phone_number_id`, token de acceso, `WhatsApp:AppSecret`, `WhatsApp:VerifyToken` y un teléfono registrado como destinatario. Para escribir desde un teléfono real, también una dirección HTTPS pública hacia el backend |
| Android | App SMS Bridge en un teléfono con SIM, vinculado, con permiso para recibir SMS y acceso HTTPS al backend |

**Cómo simular sin el teléfono**

- **SMS:** hace falta un dispositivo SMS vinculado.
  1. Crear el dispositivo en **Integraciones → Dispositivos SMS** y copiar el código de 10 dígitos.
  2. Antes de 3 minutos, `POST /sms-devices/link` con el cuerpo `{"linkCode": "<código>"}`. Responde `smsDeviceId` y `token`, que sirven para todos los envíos siguientes.
  3. `POST /sms-ingestion/receive` con los encabezados `X-Sms-Device-Id` y `X-Sms-Device-Token` y el cuerpo `{"messageText": "..."}`.
- **Revisión de correos:** `POST /email-ingestion/poll` con la clave `EmailRetrievalService`.
- **WhatsApp:** `POST /whatsapp-webhook` con el encabezado `X-Hub-Signature-256: sha256=<HMAC-SHA256 del cuerpo exacto con WhatsApp:AppSecret>`.

  ```json
  {"entry":[{"changes":[{"value":{"metadata":{"phone_number_id":"<ID>"},"messages":[{"from":"<waId>","type":"text","text":{"body":"..."}}]}}]}]}
  ```

  - Imagen: `"type":"image","image":{"id":"<mediaId>"}`
  - Botón: `"type":"interactive","interactive":{"button_reply":{"id":"confirm"}}`
  - Lista: `"type":"interactive","interactive":{"list_reply":{"id":"<studentId>"}}`

**Avisos bancarios de ejemplo** (los reconoce el sistema sin usar la IA)

- SPEI: `Recibiste una transferencia SPEI por $1,500.00 con referencia ABC123 el 28/11/2026`
- OXXO: `Depósito en OXXO confirmado: monto $1,500.00, folio XYZ789`

---

## 3. Casos de prueba

⚠️ = al leer el código se espera un problema o una limitación. Hay que confirmar qué ocurre y decidir si se cambia.

### 3.1 IA de Anthropic

- [ ] **SMS-03 — Aviso con formato desconocido.** Enviar `Abono recibido 2,350.50 Ref: QWE987 fecha 27-11-2026`. La IA extrae monto, referencia y fecha, y se guarda el aviso.
- [ ] **SMS-04 — Aviso sin referencia.** Enviar `Te depositaron $500.00`. Se descarta con una advertencia en el log y no se guarda nada.
- [ ] **SMS-10 ⚠️ — La IA falla.** Enviar un formato desconocido con una clave inválida. La documentación dice que el aviso se guarda para reintentarlo, pero el código solo deja una advertencia y el aviso se pierde.
- [ ] **SMS-11 ⚠️ — Cuenta sin crédito.** Enviar un formato desconocido. El log debe mostrar un error que pida recargar la cuenta (ver 1.3).
- [ ] **SMS-14 ⚠️ — Monto 0 o negativo.** Enviar `Ref ZZZ111 monto pendiente`. No hay validación del monto que devuelve la IA, así que se guardaría.

### 3.2 Gmail

- [ ] **MAIL-01 — Correo de un remitente registrado.** Enviar el aviso SPEI y revisar correos. Se guarda el aviso, el correo queda con la etiqueta `Buslogix/Processed` y se actualiza la fecha de última revisión.
- [ ] **MAIL-02 — Correo ya etiquetado.** Revisar otra vez: 0 mensajes encontrados.
- [ ] **MAIL-03 — Remitente no registrado o inactivo.** El correo no se procesa ni se etiqueta.
- [ ] **MAIL-04 — Correo HTML.** Enviar el aviso con negritas, tablas y `&nbsp;`. Se extraen los datos; anotar si los leyó la plantilla o la IA.
- [ ] **MAIL-05 — Cuenta sin remitentes.** Se omite y no se actualiza su última revisión.
- [ ] **MAIL-06 — Contraseña de aplicación incorrecta.** Con una cuenta mala y otra buena, la mala deja un error en el log y la otra se procesa.
- [ ] **MAIL-07 ⚠️ — Cuenta que no es de Gmail.** La búsqueda solo funciona con Gmail; se espera un error.
- [ ] **MAIL-08 ⚠️ — Primera revisión.** Dejar un correo de ayer sin etiquetar en una cuenta nueva. La primera revisión solo busca desde el día actual (UTC), así que no lo vería.
- [ ] **MAIL-09 — Cuenta inactiva.** No se revisa.
- [ ] **MAIL-10 — Varias empresas.** Una sola revisión procesa las cuentas de ambas y cada aviso queda en su empresa.
- [ ] **MAIL-11 — Revisiones repetidas.** Pedir 5 revisiones seguidas no duplica avisos.

### 3.3 WhatsApp: conversación

- [ ] **WA-05 ⚠️ — Tipos no admitidos.** Enviar audio, sticker, ubicación y un comprobante en **PDF**. Se ignoran sin responderle nada al padre.
- [ ] **WA-06 — Flujo completo.** "hola" → cédula → elegir estudiante → foto → "Sí, procesar". Se crea la solicitud con la empresa, el estudiante, el monto, la referencia y la fecha correctos.
- [ ] **WA-07 — Búsqueda por cédula.** Muestra solo al estudiante con esa cédula en esa empresa, aunque exista la misma en otra.
- [ ] **WA-08 ⚠️ — Nombre completo.** El bot pide el nombre completo, pero solo busca en la columna del nombre. "Juan Pérez" no encontraría a Juan Pérez. Probar también "Juan" y "Pérez".
- [ ] **WA-09 ⚠️ — Cédula con guiones o espacios.** Se busca como si fuera un nombre y no encontraría nada.
- [ ] **WA-10 ⚠️ — 10 o más coincidencias.** La lista tendría 11 filas con "Ninguno" y Meta admite 10: el envío fallaría y el padre no recibiría respuesta.
- [ ] **WA-11 — Sin resultados.** Con una cédula inexistente o un estudiante inactivo, avisa y permite reintentar.
- [ ] **WA-12 — "Ninguno, buscar de nuevo".** Vuelve a pedir los datos y la nueva búsqueda funciona.
- [ ] **WA-13 — Texto con la lista abierta.** Reenvía la misma lista.
- [ ] **WA-14 — Foto primero.** Después de identificar al estudiante pasa directo al resumen.
- [ ] **WA-15 — Segunda foto.** Avisa que usará la primera, y así lo hace.
- [ ] **WA-16 — Texto cuando se espera la foto o la confirmación.** Recuerda que falta la foto, o reenvía el resumen.
- [ ] **WA-17 — Cancelar.** No se crea la solicitud y el siguiente mensaje empieza de cero.
- [ ] **WA-18 — Respuesta fuera de contexto.** Simular un estudiante que no está en la lista y un "confirm" sin conversación. No se registra nada.
- [ ] **WA-19 ⚠️ — Inactividad.** Dejar una conversación 11 minutos sin otra actividad en el servidor. El aviso de cancelación puede no llegar hasta que entre otro mensaje.
- [ ] **WA-20 ⚠️ — Reinicio del backend.** La conversación a medias se pierde y empieza de cero.
- [ ] **WA-21 ⚠️ — Un padre que escribe a dos empresas.** Escribir a la segunda sin terminar con la primera. La conversación se guarda solo por teléfono, así que la solicitud podría quedar en la empresa equivocada.

### 3.4 WhatsApp: lectura del comprobante

- [ ] **WA-22 — Comprobante legible.** Se extraen monto, referencia y fecha, y la solicitud pasa a conciliación.
- [ ] **WA-23 — Sin referencia legible.** Se crea sin referencia y se avisa que la revisará un colaborador.
- [ ] **WA-24 — Sin fecha visible.** Se guarda con la fecha del día y el padre recibe la confirmación.
- [ ] **WA-25 — Comprobante repetido.** El segundo envío se rechaza con un aviso y no se crea nada.
- [ ] **WA-26 ⚠️ — Foto que no es un comprobante.** Debe avisar que no pudo leerla. Si la IA devuelve monto 0, se crearía una solicitud por 0.
- [ ] **WA-27 — IA no disponible.** Con una clave inválida, el padre recibe "No pudimos leer los datos..." y queda registro en el log.
- [ ] **WA-28 ⚠️ — Falla la descarga de la foto.** Probar una imagen de más de 10 MB, un `mediaId` inexistente y un token vencido. El error queda en el log, pero el padre no recibiría respuesta.
- [ ] **WA-29 ⚠️ — Monto distinto a la cuota.** Enviar un comprobante por 700 con cuota de 1.500. Se registra tal cual; revisar el efecto en morosos.
- [ ] **MATCH-02 — Primero el comprobante, después el banco.** Al llegar el SMS con la misma referencia, la solicitud se valida.

### 3.5 Empresa inactiva

- [ ] **COMP-04 ⚠️ — Bot y correos con la empresa inactiva.** El bot y la lectura de correos no revisan si la empresa está activa, así que seguirían procesando sus mensajes.

### 3.6 App Android

La app ya está adaptada a los dispositivos SMS ([sección 8 del diseño](vinculacion-dispositivos.md#8-app-android)) y se comprobó con respuestas simuladas. Estos casos faltan en un teléfono.

- [ ] **AND-01 — Reenvío de un SMS.** El backend guarda el aviso y el SMS desaparece de los pendientes de la app.
- [ ] **AND-02 — Configuración inválida.** Con dirección `http://` o reintento 0, la app no guarda la configuración. Un teléfono sin vincular no puede enviar.
- [ ] **AND-03 — Sin conexión.** Un SMS recibido en modo avión se envía al volver la red.
- [ ] **AND-04 — Rechazo del backend.** Con un rechazo normal (por ejemplo, un `500`), reintenta una sola vez tras los minutos configurados, luego descarta el SMS y sigue con los demás.
- [ ] **AND-05 — Detener el teléfono a distancia.** Deshabilitar el dispositivo SMS en el frontend. En el siguiente envío, la app recibe `403` con `SMS_DEVICE_STOPPED`, deja de guardar y enviar SMS, borra los pendientes y la configuración muestra «Deshabilitado».
- [ ] **AND-06 ⚠️ — SMS personales.** La app no filtra por remitente: un SMS personal llega al backend y a la IA. Revisar el costo y la privacidad.
- [ ] **AND-07 — SMS largo.** Un aviso de más de 160 caracteres se une en orden y se lee bien.
- [ ] **AND-08 — Vincular con el QR.** Leer con la cámara el QR del frontend. La app guarda los datos y abre la configuración. Con el dispositivo habilitado y el permiso de SMS concedido, ya recibe y envía.
- [ ] **AND-09 — Permiso de cámara negado.** La app lo explica y permite escribir el código y la dirección. Si Android ya no vuelve a preguntar, el botón abre los ajustes de la app.
- [ ] **AND-10 — Reanudar.** Después de AND-05, habilitar el dispositivo, pulsar **Generar acceso** y usar el código. La app vuelve a enviar sin otro paso.
- [ ] **AND-11 — Sesión de 10 minutos.** Volver antes de 10 minutos entra sin código; después, pide otro.

### 3.7 Flujos completos

- [ ] **E2E-01 — Cobro automático.** Con aprobación automática: comprobante por WhatsApp y SMS del banco, ambos por 1.500 y con la misma referencia. Se crea el pago y desaparecen la solicitud y el aviso.
- [ ] **MOR-12 — Efecto en morosos.** Tras E2E-01, la deuda del estudiante baja en el monto aprobado.
- [ ] **E2E-02 — Aprobación manual con aviso por correo.** La solicitud queda validada, un usuario la aprueba y se crea el pago.
- [ ] **E2E-03 — Sin aviso del banco.** La solicitud queda pendiente y un usuario la valida y la aprueba.
- [ ] **E2E-04 — Comprobante falso.** Un usuario lo rechaza, no se crea el pago y la referencia se puede volver a usar.
- [ ] **E2E-05 — Montos distintos.** Comprobante por 1.500 y aviso por 1.450: no se concilia, queda una advertencia en el log y se revisa a mano.
- [ ] **E2E-07 — Cobro con un SMS real.** Igual que E2E-01, con el SMS recibido en el teléfono.
