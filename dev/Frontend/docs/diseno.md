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
- **Colores de BM Code:** blanco marfil, negro carbón y terracota, con leves variaciones.
- **Todo consistente.** Los elementos del mismo tipo miden y se ven igual en todas las pantallas. Solo cambia lo que significa algo distinto, como Rechazar o Eliminar en rojo.
- Ante la duda entre dos opciones, se elige la más sobria y la más fácil de entender.
- Antes de inventar un estilo, se reutiliza uno ya aprobado.

## 2. Preferencias: qué sí y qué no

Salen de las revisiones del rediseño. Lo de la columna "No" ya se probó y se descartó, o se pidió evitarlo.

| Tema | Sí | No |
|---|---|---|
| Fondo | Blanco cálido, casi blanco | Marfil como color predominante |
| Barra superior y menús | Solo la barra superior en carbón; menús claros | Menú completo en negro |
| Encabezado de las listas | Blanco como las filas, con línea fina y sombra leve | Encabezado con fondo de color |
| Botón principal | Terracota pleno siempre, también mientras guarda | Terracota aclarado o beige cuando está deshabilitado |
| Segunda acción importante | Relleno marfil, letra carbón y borde fino | Otro botón terracota, verde o con letra terracota |
| Opción elegida | El estilo ya usado en pestañas y menú | Rellenos negros o cafés |
| Permisos de un rol | El mismo selector de los formularios, sin colores | Botones segmentados o niveles de colores |
| Botones y etiquetas de las listas | Compactos y exactamente del mismo tamaño | Tamaños según el texto |
| Rechazar | En rojo y sin borde | Con borde como los demás |
| Pestaña abierta en la barra inferior | Ícono, texto y marca en terracota | |
| Modo oscuro | Solo tema claro | Modo oscuro |

## 3. Colores

Están definidos en `src/app/globals.css`, y los de la marca también en `src/lib/brand.ts`. En las pantallas se usan siempre esos nombres (`bg-primary`, `text-muted-foreground`), nunca un color escrito a mano.

### 3.1 Paleta base

| Nombre | Color | Uso |
|---|---|---|
| Blanco cálido | `#FDFCFA` | Fondo de la aplicación. Es el tono que predomina |
| Blanco | `#FFFFFF` | Tarjetas, tablas (también su encabezado), formularios y ventanas |
| Marfil | `#F7F0E5` | Solo detalles: pestañas, opción activa del menú, elementos al pasar el cursor |
| Blanco lino | `#FAF6EF` | Campos bloqueados |
| Línea | `#E8E0D5` | Bordes y divisiones decorativas |
| Borde de campo | `#94826F` | Contorno de campos y controles |
| Gris cálido | `#675A50` | Texto secundario |
| Carbón | `#211A17` | Texto principal y barra superior |
| Carbón claro | `#352B26` | Opción activa o señalada sobre carbón |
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
| Interruptores activados | Errores, eliminar o deudas: usan rojo |

- En las listas, el nombre que abre el detalle va en carbón, no en terracota.
- Sobre fondo marfil, el texto usa terracota oscuro: el normal no alcanza el contraste mínimo.

### 3.3 Colores de estado

Solo para etiquetas y avisos. Siempre llevan texto, nunca solo color. Todas las etiquetas de estado miden lo mismo, sin importar su texto.

| Estado | Texto | Fondo | Ejemplos |
|---|---|---|---|
| Correcto | `#2B6440` | `#E2EEE1` | Activo, Validada, Vigente |
| Atención | `#765000` | `#FAEAC0` | Por validar |
| Peligro | `#A3163A` | `#FBE4E8` | Errores, eliminar, deuda |
| Información | `#2C566B` | `#E1ECF0` | Avisos informativos |
| Neutro | `#675A50` | `#F7F0E5` | Inactivo |

El rojo es carmín para que no se confunda con el terracota.

### 3.4 Contraste comprobado

El mínimo es 4,5 para texto y 3 para bordes de controles (WCAG AA).

| Combinación | Contraste |
|---|---|
| Carbón sobre blanco cálido / blanco / marfil | 16,7 / 17,2 / 15,2 |
| Gris cálido sobre blanco cálido / blanco / marfil | 6,5 / 6,7 / 5,9 |
| Texto blanco sobre terracota / terracota oscuro | 5,0 / 7,0 |
| Terracota claro sobre carbón / carbón claro | 6,5 / 5,2 |
| Borde de campo sobre blanco / blanco cálido | 3,7 / 3,6 |
| Estados, texto sobre su fondo | 5,5 o más |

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

**Formas.** Esquinas de 8 px en botones y campos, 12 px en tarjetas y 16 px en paneles que suben desde abajo. Las tarjetas llevan borde fino, sin sombra; la sombra se reserva para lo que flota: ventanas, menús y el botón de crear. La única excepción es la sombra leve del encabezado de las listas.

**Íconos.** Lucide, los que ya se usan, de línea y en gris cálido o carbón. Solo cuando ayudan a reconocer algo.

**Movimiento.** Breve (150 a 200 ms) y solo como respuesta a una acción: abrir, cerrar, confirmar. Sin animaciones de entrada. Se respeta la opción del sistema de reducir movimiento.

## 5. Estructura en celular y computadora

El rasgo propio del diseño es la **barra superior carbón** sobre una pantalla clara, con una **marca corta terracota** que señala dónde estás. El logo es el nombre Buslogix con el ícono del bus.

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
- **Barra inferior y menú completo claros.** Si la sección abierta no tiene lugar en la barra inferior, se marca Menú.
- **Listas:** el dato principal y el estado arriba, y uno o dos datos secundarios debajo. No se repite el nombre de cada campo cuando el dato se entiende solo.
- **Formularios:** una columna, con Guardar siempre visible sobre la barra inferior.
- **Filtros, menús y ventanas:** suben desde abajo, al alcance del pulgar.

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
  blanco       blanco cálido, contenido alineado a la izquierda
```

- **Barra superior carbón**, de lado a lado, con la marca y el usuario.
- **Menú lateral claro**, fijo, con los mismos grupos y nombres que en el celular.
- **Tablas:** encabezado blanco como las filas, con texto carbón en negrita, una línea fina `#DDD4C8` y una sombra leve debajo, visible al bajar; filas de 48 px y toda la fila lleva al detalle.
- **Formularios:** ancho limitado y dos columnas solo para campos cortos relacionados.
- **Detalles:** el resumen va arriba, a lo ancho, y el formulario debajo.

### 5.3 Inicio

Primero los pendientes con su cantidad (solicitudes por validar, deudas, mantenimientos y transportes) y después las secciones.

## 6. Botones

| Tipo | Aspecto | Ejemplos |
|---|---|---|
| Principal | Terracota pleno; uno por pantalla o ventana | Guardar cambios, Registrar pago |
| Segunda acción importante | Relleno marfil, letra carbón y borde fino | Marcar como completado |
| Secundario | Blanco con borde | Cancelar, Filtros, Imprimir |
| Acción de una fila | Blanco con borde, compacto | Validar, Aprobar |
| Rechazar | Rojo, sin borde ni relleno | Rechazar |
| Eliminar | Letra roja con borde; relleno rojo solo en la confirmación | Eliminar |
| Crear | En computadora, arriba a la derecha; en celular, botón redondo flotante | Nuevo estudiante |

El botón principal solo se deshabilita mientras guarda. Si falta algo, se deja presionar y se explica qué falta.

## 7. Listas, detalles y formularios

- **Listas compactas**, para ver más registros. Toda la fila abre el detalle.
- **Etiquetas de estado:** siempre con texto y todas del mismo ancho.
- **Montos:** con ₡ y dos decimales, alineados a la derecha en las tablas. El símbolo ₡ va siempre en grosor normal, porque en negrita se ve manchado (pieza `shared/formatted.tsx`).
- **Detalles:** un resumen con lo más importante arriba y el formulario debajo.
- **Rutas y grados:** se crean y editan en una ventana, sin cambiar de pantalla.
- **Fechas:** en pagos, gastos e incidentes se propone la de hoy.
- **Teléfonos:** solo números, sin espacios, guiones ni +. El botón Llamar aparece solo en el celular.
- **Nombres de las acciones:** el botón, el título y el aviso final usan la misma palabra. Por ejemplo, "Registrar pago" termina en "Pago registrado."

## 8. Experiencia de usuario

1. **Una acción principal por pantalla.** Las demás son secundarias o van en un menú.
2. **Lo importante primero.** Lo que se consulta o decide a diario se ve sin bajar.
3. **Mismo lugar, mismo nombre.** Una acción se llama igual en el botón, la confirmación y el mensaje final, y está en el mismo sitio en todos los módulos.
4. **Áreas para tocar de 44 px o más** en celular, con separación entre ellas.
5. **Siempre se sabe dónde se está:** título, sección activa y un regreso claro.
6. **Respuesta inmediata:** toda acción muestra que está en curso y cómo terminó.
7. **Errores junto al campo,** con qué pasó y cómo corregirlo. No se pierde lo escrito.
8. **Confirmar solo lo que no se puede deshacer,** diciendo qué se va a eliminar o registrar.
9. **Carga sin saltos:** la silueta de carga ocupa el mismo espacio que el contenido.
10. **Vacío con salida:** explica qué irá ahí y ofrece crearlo, si el usuario tiene permiso. Si es por los filtros, ofrece limpiarlos.
11. **Teclado correcto en celular:** numérico para montos, de teléfono para teléfonos y de correo para correos.
12. **Accesible:** uso completo con teclado, foco visible, textos para lectores de pantalla y contraste AA.
13. **Palabras sencillas,** sin términos técnicos cuando haya una forma común de decirlo.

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
| Barra de guardar | `shared/form-actions.tsx`; `shared/save-bar.tsx` cuando se edita una lista completa |
| Lista vacía y carga | `shared/list-empty.tsx`, `shared/list-skeleton.tsx` |
| Secciones y campos de formulario | `forms/form-section.tsx`, `forms/fields.tsx` |

## 10. Antes de dar por terminado un cambio

1. Se probó con la aplicación en marcha, con datos, vacía, cargando y con errores.
2. Se revisó en celular (360 y 390 px), tableta (768 px) y computadora (1280 y 1440 px).
3. No hay desplazamiento horizontal de la página ni texto cortado que impida entender un dato.
4. Se puede usar con teclado, y el texto mantiene el contraste mínimo.
5. Con un usuario de solo lectura no aparecen botones que no puede usar.
6. `npm run lint` y `npm run build` terminan sin errores.
7. Si se aprobó algo distinto a esta guía, se actualizó aquí.
