# Buslogix — Decisiones

Por qué el sistema funciona así. Cada punto es una decisión tomada a propósito, no un descuido.
Las decisiones se tomaron entre el 23 y el 29 de diciembre de 2026.

## Acceso y seguridad

- **Las contraseñas se guardan en texto plano, con 10 caracteres como máximo.** Se acepta el riesgo.
- **Quitar permisos o desactivar un usuario tarda hasta 1 hora en aplicarse.** Los permisos viajan en el token y se respetan hasta que vence, también para las acciones críticas. Se acepta el riesgo.
- **Un usuario sin permisos no puede entrar** y ve un mensaje propio, para que no crea que escribió mal la contraseña.
- **Con la empresa inactiva nadie inicia sesión.** Los tokens ya emitidos siguen hasta que vencen.
- **Una empresa puede no tener usuarios críticos.** La lista se puede guardar vacía y no se revisa quién queda en ella. Mientras esté vacía, cualquier usuario con escritura sobre usuarios puede nombrar a los primeros.
- **Deudores y Solicitudes de pago solo admiten lectura; Aprobación de pagos, solo escritura.** Son los únicos modos que existen para esos recursos.
- **Las claves de los 6 servicios son obligatorias y distintas.** Si una falta o se repite, el backend no arranca, para que el error se vea de inmediato.
- **Las claves de WhatsApp son opcionales al arrancar.** No todas las instalaciones usan WhatsApp, así que solo queda una advertencia en el log.

## Datos

- **La cédula y la placa son únicas por empresa, no en todo el sistema.** Dos empresas distintas pueden tener a la misma persona o el mismo vehículo. Los inactivos también cuentan. La cédula del estudiante es opcional.
- **La placa se compara tal como se escribe:** `ABC-101` y `ABC101` son distintas.
- **La referencia de pago es única en todo el sistema.** Una empresa no puede usar una que ya tiene otra. Se acepta que choquen en algún caso.
- **Lo inactivo no se puede asignar a registros nuevos** (rutas, vehículos, choferes y empleados). Los registros que ya lo tenían lo conservan y se pueden editar.
- **Lo que tiene registros asociados no se borra.** La excepción es un rol sin usuarios, que se borra junto con sus permisos.
- **No se le puede quitar "Es conductor" a quien tiene incidentes, gastos de combustible o transportes especiales.** No se guarda ningún cambio de esa edición.
- **Un incidente puede no tener vehículo ni conductor.**
- **Un gasto solo existe dentro de su categoría.** Buscarlo desde otra responde "no encontrado".
- **La API aplica las mismas reglas que la pantalla**, pero una referencia inexistente enviada directamente a la API responde un error genérico. La pantalla solo ofrece opciones válidas.

## Mantenimientos y transportes especiales

- **Sin fecha de realización, está pendiente**, aunque la fecha programada ya haya pasado.
- **La fecha de realización no puede ser futura.**
- **Completar no borra ni cambia la fecha programada.** Queda como registro y solo la cambia el usuario.
- **Se puede completar dos veces**; la segunda fecha reemplaza a la primera.

## Cobros y morosos

- **Un periodo cuenta como deuda desde el día siguiente a su fecha.** El estudiante tiene todo el día del cobro para pagar.
- **Las exoneraciones de un mismo periodo se suman**, con tope de 100 %.
- **Se aceptan pagos adelantados, mayores que la deuda y de estudiantes inactivos.** El saldo a favor no se muestra.
- **Si dos reglas de cobro empiezan el mismo día, vale la última creada.** Así se puede corregir una regla sin borrar la anterior.
- **Una regla debe empezar en la fecha del último periodo**, al crearla y al editarla, para que no queden huecos sin cobrar.

## Solicitudes de pago y conciliación

- **Si la referencia ya está en otro pago, la solicitud vuelve a pendiente.** Así no se reintenta en cada barrido y alguien la revisa.
- **Si la aprobación falla por otra causa, la solicitud queda validada** y el siguiente barrido la reintenta.
- **El barrido `match-pending` solo valida.** El pago se crea en el siguiente `auto-approve`, aunque la empresa tenga aprobación automática.
- **Los avisos del banco sin conciliar se borran a los 3 días.** Si el comprobante llega después, se revisa a mano.

## SMS, correos y comprobantes

- **Cada teléfono tiene su propio token y la empresa sale del dispositivo SMS.** Un teléfono no puede enviar avisos a nombre de otra empresa y se puede detener sin afectar a los demás. No hay una clave común.
- **El token se guarda en texto plano y nunca llega al navegador.** No tiene que ser único, porque siempre se valida junto con el ID del dispositivo SMS.
- **El código para vincular dura 3 minutos y sirve una sola vez.** El API no limita los intentos; la app sí: tras 4 códigos rechazados hay que esperar 10 minutos.
- **Otro teléfono puede usar el código de un dispositivo ya vinculado** y recibe el mismo token. Sirve para reemplazar un teléfono.
- **Un teléfono deshabilitado se detiene en su siguiente envío, no al instante.** Al habilitarlo de nuevo hay que usar **Generar acceso** para que se reanude.
- **La app envía solo si el dispositivo está habilitado en el sistema y su interruptor está encendido.** Son independientes: detener el dispositivo no mueve el interruptor, y vincular el teléfono no lo activa.
- **Al vincular un teléfono a otra empresa se borran sus SMS pendientes**, para que no lleguen a la empresa equivocada.
- **La app lee el QR con una librería propia**, sin depender de Google Play, para que funcione en cualquier teléfono.
- **La configuración de la app se abre con un código y no se cierra mientras se esté viendo.** Los 10 minutos cuentan desde que se deja de ver.
- **La fecha del último SMS también cuenta los rechazados.** Si sigue avanzando en un dispositivo deshabilitado, ese teléfono no se detuvo.
- **La dirección del API se cambia directamente en la base de datos.** No hay pantalla.
- **Un SMS de una empresa inactiva se descarta**, pero se responde 202 para que el teléfono no lo reintente ni se detenga. El log no guarda el texto del SMS.
- **Un mensaje sin fecha válida se guarda con la fecha en que se lee** (hora de Costa Rica). Nunca se descarta por la fecha.
- **La cola de SMS y correos vive en memoria.** Si el backend se cae, lo que estaba en cola se pierde y esas solicitudes se revisan a mano. Se acepta porque un SMS conocido se procesa casi al instante.

## Pantallas

- **Las búsquedas usan una sola columna, elegida por el usuario.** No se busca en varias a la vez. La columna inicial (apellidos o placa) se define solo en el frontend.
- **Una página de lista que ya no existe lleva a la última que sí existe.**
- **La pantalla "Página no encontrada" de un registro responde HTTP 200, no 404.** Next.js empieza a enviar la página antes de saber si el registro existe. No afecta al usuario ni a los buscadores.
- **No hay protección contra varios clics en el mismo instante hechos por un programa.** Con clics reales el botón se bloquea y no se duplica nada.

## Técnicas

- **El tiempo de espera es de 30 segundos en el frontend, la API y la base de datos.** Deben ser iguales para que la pantalla no se rinda antes que el servidor. WhatsApp, el correo y la IA tienen sus propios tiempos.
- **Con la base de datos caída, cada petición tarda unos segundos en fallar.** Se considera aceptable; el sistema se recupera solo.
- **Las altas de una misma empresa se hacen de una en una.** El procedimiento bloquea la fila de la empresa, porque el id se calcula con `MAX(id) + 1` y las altas simultáneas chocaban. Se resolvió en la base de datos y no con reintentos en el backend.
- **Los errores del log llevan el stack trace, sin repetir mensajes ni líneas.** Las advertencias ocupan una sola línea.
- **El backend usa .NET 11.** .NET 9 dejó de tener soporte el 10 de noviembre de 2026; .NET 11 lo tiene hasta el 14 de noviembre de 2028.
- **`Microsoft.Bcl.Cryptography` está fijada en `Buslogix.csproj`** porque `JwtBearer` trae una versión vulnerable.

Las decisiones de diseño de los procesos en segundo plano están en [worker-design-notes.md](worker-design-notes.md) y las de los dispositivos SMS, completas, en [vinculacion-dispositivos.md](vinculacion-dispositivos.md#11-decisiones-tomadas).
