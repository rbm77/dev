# Buslogix Web — Guía de diseño

Decisiones, pautas y preferencias de diseño del frontend. Hay que leerla antes de crear o cambiar una pantalla, y actualizarla cuando se apruebe algo distinto.

- [1. Principios](#1-principios)
- [2. Preferencias: qué sí y qué no](#2-preferencias-qué-sí-y-qué-no)
- [3. Colores](#3-colores)
- [4. Letra, espacios y formas](#4-letra-espacios-y-formas)
- [5. Estructura en celular y computadora](#5-estructura-en-celular-y-computadora)
- [6. Botones](#6-botones)
- [7. Listas, detalles y formularios](#7-listas-detalles-y-formularios)
- [8. Experiencia de usuario](#8-experiencia-de-usuario)
- [9. Piezas que se reutilizan](#9-piezas-que-se-reutilizan)
- [10. Antes de dar por terminado un cambio](#10-antes-de-dar-por-terminado-un-cambio)

---

## 1. Principios

- **Elegante y sobrio.** Nada exagerado ni extravagante.
- **Fácil de usar e intuitivo.**
- **El celular es el uso principal**, y dentro de él, los cobros. La versión de computadora también debe quedar bien.
- **Colores de BM Code:** negro carbón y terracota sobre un blanco casi puro, con el blanco marfil solo en las letras y los íconos que van sobre carbón, en el círculo del usuario y en el fondo de las pestañas.
- **Todo consistente.** Los elementos del mismo tipo miden y se ven igual en todas las pantallas. Solo cambia lo que significa algo distinto, como Rechazar o Eliminar en rojo.
- Ante la duda entre dos opciones, se elige la más sobria y la más fácil de entender.
- Antes de inventar un estilo, se reutiliza uno ya aprobado.

## 2. Preferencias: qué sí y qué no

Salen de las revisiones del rediseño. Lo de la columna "No" ya se probó y se descartó, o se pidió evitarlo.

| Tema | Sí | No |
|---|---|---|
| Fondo | Blanco apenas cálido (`#FEFDFC`), con tarjetas y tablas en blanco puro | Marfil o un blanco cálido que se note |
| Barra superior y menús | Barra superior y menú lateral en el mismo carbón, sin línea que los separe; la opción activa y la del cursor, en un carbón más claro; en celular, la barra inferior y el menú completo usan el mismo carbón | Menú lateral claro o en otro tono oscuro |
| Marfil | Solo letras e íconos sobre carbón, el círculo del usuario y el fondo de las pestañas | Otros fondos, botones, etiquetas o rellenos marfil |
| Encabezado de las listas | Blanco como las filas, con línea fina y sombra leve | Encabezado con fondo de color |
| Botón principal | Terracota pleno siempre | Terracota aclarado o beige cuando está deshabilitado |
| Segunda acción importante | Relleno gris neutro, letra carbón y borde fino | Otro botón terracota, verde o con letra terracota |
| Pestañas y secciones de arriba que no caben en el celular | Mantienen su tamaño dentro de los márgenes y las opciones se deslizan dentro | Una caja o una fila que se sale de la pantalla |
| Opción elegida en el contenido | El estilo ya usado en las pestañas | Rellenos negros o cafés |
| Permisos de un rol | El mismo selector de los formularios, sin colores | Botones segmentados o niveles de colores |
| Botones y etiquetas de las listas | Compactos y exactamente del mismo tamaño | Tamaños según el texto |
| Rechazar | En rojo y sin borde | Con borde como los demás |
| Íconos de las filas al pasar el cursor | Resalta solo el ícono | Relleno blanco o gris detrás |
| Botones rojos al pasar el cursor | Fondo rojo claro `#FBE4E8`, como Eliminar y Cerrar sesión | Fondo gris |
| Textos de ayuda de los botones | Fondo carbón y letra marfil, como la barra superior | Otros colores |
| Pestaña abierta en la barra inferior | Igual que la opción activa del menú: fondo carbón más claro, letra marfil y marca terracota | Ícono y texto en terracota |
| Espera | Una sola pantalla de espera para todo, que bloquea lo demás (sección 8.1) | Giros dentro de los botones, textos como "Guardando…" en el botón, campos deshabilitados o siluetas de carga |
| Modo oscuro | Solo tema claro | Modo oscuro |

## 3. Colores

Están definidos en `src/app/globals.css`, y los de la marca también en `src/lib/brand.ts`. En las pantallas se usan siempre esos nombres (`bg-primary`, `text-muted-foreground`), nunca un color escrito a mano.

### 3.1 Paleta base

| Nombre | Color | Uso |
|---|---|---|
| Blanco de fondo | `#FEFDFC` | Fondo de todas las pantallas; el mismo de la app Android |
| Blanco | `#FFFFFF` | Tarjetas, tablas (también su encabezado), campos y ventanas |
| Gris neutro | `#F5F5F5` | Elementos al pasar el cursor, campos bloqueados y segunda acción importante |
| Marfil | `#F7F0E5` | Letras e íconos sobre carbón, al 70 % en los textos secundarios; círculo de iniciales del usuario; fondo de las pestañas (`bg-tabs`) |
| Línea | `#E8E0D5` | Bordes y divisiones decorativas |
| Borde de campo | `#94826F` | Contorno de campos y controles |
| Gris cálido | `#675A50` | Texto secundario |
| Carbón claro | `#2A221E` | Opción del menú lateral o usuario al pasar el cursor |
| Carbón más claro | `#2E2521` | Opción activa del menú lateral, de la barra inferior y del menú en celular |
| Carbón | `#211A17` | Texto principal, barra superior, menú lateral, barra inferior y menú en celular |
| Terracota | `#B5532C` | Acción principal |
| Terracota oscuro | `#94401F` | Acción principal al pasar el cursor o presionar; enlaces |
| Terracota claro | `#E08A62` | Marca de la opción activa, solo sobre carbón |

### 3.2 Dónde se usa el terracota

Es un acento: indica **qué hacer** o **dónde estás**. Como referencia, no debe ocupar más del 5 % de la pantalla.

| Sí | No |
|---|---|
| El botón principal, uno por pantalla o ventana | Fondos de secciones, encabezados o tarjetas |
| La marca de la opción activa del menú y la pestaña abierta en la barra inferior | Títulos, montos o texto corrido |
| Los enlaces dentro del texto, en terracota oscuro | Todos los íconos de una lista o un menú |
| El contorno del elemento enfocado | Bordes decorativos, degradados o sombras |
| Interruptores activados; apagados van en gris neutro claro `#DCDCDC`, sin borde y con el círculo blanco | Errores, eliminar o deudas: usan rojo |

- En las listas, el nombre que abre el detalle va en carbón, no en terracota.

### 3.3 Colores de estado

Solo para etiquetas y avisos. Siempre llevan texto, nunca solo color. Todas las etiquetas de estado miden lo mismo, sin importar su texto.

| Estado | Texto | Fondo | Ejemplos |
|---|---|---|---|
| Correcto | `#2B6440` | `#E2EEE1` | Activo, Validada, Vigente |
| Atención | `#765000` | `#FAEAC0` | Por validar |
| Peligro | `#A3163A` | `#FBE4E8` | Errores, eliminar, deuda |
| Información | `#2C566B` | `#E1ECF0` | Avisos informativos |
| Neutro | `#675A50` | `#E3DFDB` | Inactivo. Es más oscuro que el gris de la fila al pasar el cursor, para que no se pierda |

El rojo es carmín para que no se confunda con el terracota.

### 3.4 Contraste comprobado

El mínimo es 4,5 para texto y 3 para bordes de controles (WCAG AA).

| Combinación | Contraste |
|---|---|
| Carbón sobre blanco / gris neutro | 17,2 / 15,7 |
| Gris cálido sobre blanco / gris neutro | 6,7 / 6,1 |
| Carbón / gris cálido sobre marfil | 15,2 / 5,9 |
| Marfil sobre carbón / al 70 % | 15,2 / 8,0 |
| Marfil sobre carbón claro / más claro | 13,8 / 13,2 |
| Texto blanco sobre terracota / terracota oscuro | 5,0 / 7,0 |
| Terracota claro sobre carbón / carbón más claro | 6,5 / 5,7 |
| Borde de campo sobre blanco | 3,7 |
| Estados, texto sobre su fondo | 5,0 o más |

## 4. Letra, espacios y formas

**Letra.** Red Hat Display para títulos y Red Hat Text para el resto. Es una familia geométrica cercana a la de BM Code y clara en tamaños pequeños.

| Uso | Celular | Computadora | Grosor |
|---|---|---|---|
| Título de página | 24 px | 28 px | 700 |
| Título de sección | 18 px | 18 px | 600 |
| Texto y campos | 16 px | 15 px | 400 |
| Etiquetas y datos secundarios | 14 px | 14 px | 500 |
| Mínimo permitido | 12 px | 12 px | 500 |

- Títulos y etiquetas con mayúscula inicial, nunca todo en mayúsculas.
- Los montos usan números de ancho fijo y se alinean a la derecha en tablas.

**Espacios.** Múltiplos de 4 px. Márgenes laterales de 16 px en celular y 32 px en computadora. Se separa con espacio antes que con líneas o cajas.

**Formas.** Esquinas de 8 px en botones y campos, 12 px en tarjetas y 16 px en paneles que suben desde abajo. Las tarjetas llevan borde fino, sin sombra; la sombra se reserva para lo que flota: ventanas, menús y el botón de crear. La tarjeta de las pantallas de acceso es igual a la de la app Android: 16 px, sombra leve y sin borde. Las otras excepciones son la sombra leve del encabezado de las listas y la de las tarjetas de Inicio al pasar el cursor.

**Íconos.** Lucide, los que ya se usan, de línea y en gris cálido o carbón. Solo cuando ayudan a reconocer algo.

**Movimiento.** Breve (150 a 200 ms) y solo como respuesta a una acción: abrir, cerrar, confirmar. Sin animaciones de entrada, salvo en Inicio (sección 5.3). Se respeta la opción del sistema de reducir movimiento.

**Mano del cursor.** Todo lo que se presiona muestra la mano: botones, enlaces, filas que abren un detalle, listas desplegables y sus opciones, interruptores y fechas del calendario. Los campos para escribir conservan el cursor de texto. Sale de una regla general en `globals.css`: no hace falta ponerla en cada componente.

**Respuesta al toque.** En pantallas táctiles, al tocar algo que se presiona crece desde el dedo un círculo suave (300 ms) y se desvanece, como en las apps Android. Usa el color de la letra al 10 %, así que sirve sobre blanco, terracota y carbón. No aparece con el mouse, al deslizar la pantalla ni en los enlaces dentro de un texto; con movimiento reducido, solo se tiñe. Lo hace `layout/touch-ripple.tsx` para toda la aplicación. Cuando el toque cierra una ventana (Cancelar, Aplicar, la X) o abre otra página, el cambio espera hasta 200 ms para que el círculo alcance a verse.

## 5. Estructura en celular y computadora

El rasgo propio del diseño es la **barra superior carbón** (en computadora, unida al menú lateral) sobre una pantalla blanca, con una **marca corta terracota** que señala dónde estás. El logo es el nombre Buslogix con el ícono del bus.

### 5.1 Celular

```
┌──────────────────────┐
│ Buslogix         RI  │  barra carbón
├──────────────────────┤
│ Estudiantes          │  título
│ [Buscar…  ] [Filtros]│
│ ┌──────────────────┐ │
│ │ Ana Mora  Activo │ │  filas compactas
│ │ Ruta Norte, 3.º  │ │
│ ├──────────────────┤ │
│ │ Luis Solís       │ │
│ └──────────────────┘ │
│                  (+) │  crear
├──────────────────────┤
│ Inicio Cobros … Menú │  barra inferior
│ ▔▔▔▔▔▔               │  marca terracota
└──────────────────────┘
```

- **Barra inferior:** Inicio, hasta tres grupos y Menú, según los permisos.
- **Secciones del grupo:** tocar "Cobros" abre Solicitudes de pago y, debajo del título, una fila deslizable lleva a las otras secciones del mismo grupo.
- **Barra inferior y menú completo en carbón**, exactamente el mismo de la barra superior. Si la sección abierta no tiene lugar en la barra inferior, se marca Menú.
- **Listas:** el dato principal y el estado arriba, y uno o dos datos secundarios debajo. No se repite el nombre de cada campo cuando el dato se entiende solo.
- **Formularios:** una columna, con Guardar fijo sobre la barra inferior: no se mueve con el scroll ni cambia de lugar si el formulario es corto.
- **Filtros, menús y ventanas:** suben desde abajo, al alcance del pulgar. Al abrirse el teclado, quedan encima de él y se ajustan al espacio libre; si el contenido no cabe, se desliza dentro.

### 5.2 Computadora

```
┌───────────────────────────────────────────────┐
│ Buslogix                             Richard ▾│
├───────────┬───────────────────────────────────┤
│           │ Estudiantes     [Códigos QR][Nuevo]│
│ Inicio    │ [Buscar…] [Ruta] [Grado] [Estado] │
│ Cobros    │ ┌───────────────────────────────┐ │
│  Pagos    │ │ Estudiante  Ruta  Grado Estado│ │
│ ▌Deudores │ │ Ana Mora    Norte 3.º   Activo│ │
│ …         │ └───────────────────────────────┘ │
└───────────┴───────────────────────────────────┘
  carbón       blanco, contenido alineado a la izquierda
```

- **Barra superior carbón**, de lado a lado, con la marca y el usuario.
- **Menú lateral carbón**, fijo y exactamente del mismo color que la barra superior, sin línea que los separe. La opción activa se reconoce por el fondo carbón más claro, la marca terracota y la letra más gruesa. Lleva los mismos grupos y nombres que en el celular.
- **Tablas:** encabezado blanco como las filas, con texto carbón en negrita, una línea fina `#E8E0D5` y una sombra apenas visible debajo (4 px, carbón al 4 %); la última fila sigue el redondeado de la tabla al pasar el cursor, y el botón Validar o Aprobar usa `#EFEDEA` al pasar el cursor, apenas más oscuro que el gris de la fila; filas de 48 px y toda la fila lleva al detalle.
- **Formularios:** ancho limitado y dos columnas solo para campos cortos relacionados.
- **Detalles:** el resumen va arriba, a lo ancho, y el formulario debajo.

### 5.3 Inicio

Es la única página con más diseño y con animaciones de entrada. Lleva, en este orden: bienvenida, pendientes y secciones.

- **Bienvenida:** panel carbón con la fecha, el saludo según la hora y el acceso directo a Registrar pago, si el usuario puede crear pagos. No menciona cosas por hacer. Abajo, una ruta con paradas que el bus recorre una sola vez al entrar.
- **Pendientes:** Solicitudes por validar va en una tarjeta más grande, con el botón Revisar si hay alguna; los demás, en tarjetas pequeñas al lado o, en celular, debajo y sin descripción. Si la cantidad es cero, el número y el nombre van en gris.
- **Secciones:** una tarjeta por grupo, con el ícono marfil sobre un recuadro carbón y los enlaces a sus secciones. En celular van dos por fila, con la cantidad de secciones, y toda la tarjeta abre la primera.
- **Animaciones:** las tarjetas aparecen una tras otra (400 ms) y las cantidades cuentan desde cero (700 ms). Al pasar el cursor, la tarjeta sube 3 px con una sombra leve y muestra una línea terracota abajo; en celular se encoge un poco al tocarla. Nada de esto se mueve si el sistema pide reducir movimiento.

## 6. Botones

| Tipo | Aspecto | Ejemplos |
|---|---|---|
| Principal | Terracota pleno; uno por pantalla o ventana | Guardar cambios, Registrar pago |
| Segunda acción importante | Relleno gris neutro, letra carbón y borde fino | Marcar como completado |
| Secundario | Blanco con borde | Cancelar, Filtros, Imprimir |
| Acción de una fila | Blanco con borde, compacto | Validar, Aprobar |
| Rechazar | Rojo, sin borde ni relleno; fondo rojo claro al pasar el cursor | Rechazar |
| Ícono de una fila | Gris cálido sin relleno; al pasar el cursor, el ícono crece un poco, se engrosa y pasa a carbón, o a rojo si elimina o quita | Editar, Eliminar, Quitar |
| Eliminar | Letra roja con borde; relleno rojo solo en la confirmación | Eliminar |
| Crear | En computadora, arriba a la derecha; en celular, botón redondo flotante | Nuevo estudiante |

El botón principal no se deshabilita: mientras guarda lo cubre la pantalla de espera (sección 8.1). Si falta algo, se deja presionar y se explica qué falta.

## 7. Listas, detalles y formularios

- **Listas compactas**, para ver más registros. Toda la fila abre el detalle.
- **Etiquetas de estado:** siempre con texto y todas del mismo ancho.
- **Montos:** con ₡ y dos decimales, alineados a la derecha en las tablas. El símbolo ₡ va siempre en grosor normal, porque en negrita se ve manchado (pieza `shared/formatted.tsx`).
- **Detalles:** un resumen con lo más importante arriba y el formulario debajo.
- **Rutas y grados:** se crean y editan en una ventana, sin cambiar de pantalla.
- **Fechas:** en pagos, gastos e incidentes se propone la de hoy. Se escriben como dd/mm/aaaa o se eligen en el calendario propio, en español y con los colores de la aplicación: día elegido en terracota y hoy con un punto. En celular, el calendario sale desde abajo. No se usa el del navegador (`type="date"`).
- **Teléfonos:** solo números, sin espacios, guiones ni +. El botón Llamar aparece solo en el celular.
- **Nombres de las acciones:** el botón, el título y el aviso final usan la misma palabra. Por ejemplo, "Registrar pago" termina en "Pago registrado."

## 8. Experiencia de usuario

1. **Una acción principal por pantalla.** Las demás son secundarias o van en un menú.
2. **Lo importante primero.** Lo que se consulta o decide a diario se ve sin bajar.
3. **Mismo lugar, mismo nombre.** Una acción se llama igual en el botón, la confirmación y el mensaje final, y está en el mismo sitio en todos los módulos.
4. **Áreas para tocar de 44 px o más** en celular, con separación entre ellas.
5. **Siempre se sabe dónde se está:** título, sección activa y un regreso claro.
6. **Respuesta inmediata:** toda acción muestra que está en curso, con la pantalla de espera, y cómo terminó.
7. **Errores junto al campo,** con qué pasó y cómo corregirlo. No se pierde lo escrito.
8. **Confirmar solo lo que no se puede deshacer,** diciendo qué se va a eliminar o registrar.
9. **Carga sin saltos:** al filtrar, buscar o cambiar de página, la lista anterior queda visible detrás de la pantalla de espera hasta que llega la nueva.
10. **Vacío con salida:** explica qué irá ahí y ofrece crearlo, si el usuario tiene permiso. Si es por los filtros, ofrece limpiarlos.
11. **Teclado correcto en celular:** numérico para montos, de teléfono para teléfonos y de correo para correos.
12. **Accesible:** uso completo con teclado, foco visible, textos para lectores de pantalla y contraste AA.
13. **Palabras sencillas,** sin términos técnicos cuando haya una forma común de decirlo.

### 8.1 Pantalla de espera

Todo lo que toma tiempo (base de datos, API u otros servicios) usa la misma: guardar, eliminar, iniciar y cerrar sesión, abrir una página, filtrar, buscar y reintentar.

- **Aspecto:** un velo parejo al 50 %, sin desenfoque, que deja ver la pantalla en la que se estaba, y al centro, sin tarjeta ni ícono, un anillo de 72 px con una estela terracota que gira y, debajo, en blanco, lo que está pasando: "Guardando…", "Eliminando…", "Cargando…". Siempre una sola palabra, con una sombra muy sutil solo detrás de ella.
- **Bloqueo:** desde el primer instante no responden los clics, los toques ni el teclado, tampoco en las ventanas abiertas. La única excepción son los campos que buscan mientras se escribe: se puede seguir escribiendo.
- **Tiempos:** se ve a partir de 150 ms, para que lo inmediato no parpadee. Si tarda más, no cambia ni agrega otro mensaje.
- **Cómo se usa** (`shared/busy.tsx`): `useActionForm` y `ConfirmDialog` ya la incluyen; su texto se cambia con `busyLabel`. Para otras acciones, `useBusyAction("Generando…")` en lugar de `useTransition`. Para navegar, `shared/link.tsx` y `useAppRouter` en lugar de los de Next. ESLint marca un error si se usan los otros. No se usa `loading.tsx`: borraría la página actual antes de tener la nueva.

## 9. Piezas que se reutilizan

Están en `src/components`. Usarlas mantiene todo igual.

| Para | Pieza |
|---|---|
| Título, regreso y acciones de la página | `shared/page-header.tsx` |
| Listas (tabla en computadora, filas en celular) | `shared/entity-list.tsx` |
| Búsqueda y filtros | `shared/filter-bar.tsx` |
| Pestañas | `shared/tab-links.tsx` |
| Etiquetas de estado | `shared/status-badge.tsx` |
| Resumen de un detalle | `shared/summary-card.tsx` |
| Enlace a otro registro | `shared/record-link.tsx`, `shared/student-link.tsx` |
| Crear, eliminar y completar | `shared/create-button.tsx`, `shared/delete-button.tsx`, `shared/complete-button.tsx` |
| Confirmaciones | `shared/confirm-dialog.tsx` |
| Barra de guardar | `shared/form-actions.tsx`; `shared/save-bar.tsx` cuando se edita una lista completa. Las dos usan `shared/action-bar.tsx`, que las deja fijas |
| Lista vacía | `shared/list-empty.tsx` |
| Pantalla de espera | `shared/busy.tsx` |
| Enlaces a otra página | `shared/link.tsx` |
| Fecha con calendario | `ui/date-picker.tsx` (en formularios, `DateField` de `forms/fields.tsx`) |
| Secciones y campos de formulario | `forms/form-section.tsx`, `forms/fields.tsx` |

## 10. Antes de dar por terminado un cambio

1. Se probó con la aplicación en marcha, con datos, vacía, cargando y con errores.
2. Se revisó en celular (360 y 390 px), tableta (768 px) y computadora (1280 y 1440 px).
3. No hay desplazamiento horizontal de la página ni texto cortado que impida entender un dato.
4. Se puede usar con teclado, y el texto mantiene el contraste mínimo.
5. Con un usuario de solo lectura no aparecen botones que no puede usar.
6. `npm run lint` y `npm run build` terminan sin errores.
7. Si se aprobó algo distinto a esta guía, se actualizó aquí.
