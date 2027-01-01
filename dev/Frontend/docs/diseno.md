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
| Marfil | Solo letras e íconos sobre carbón, el círculo del usuario y el fondo de las pestañas. En Inicio, también los círculos de los íconos y el relleno de las tarjetas al pasar el cursor | Otros fondos, otros botones, etiquetas o rellenos marfil |
| Encabezado de las listas | Blanco como las filas, con línea fina y sombra leve | Encabezado con fondo de color |
| Botón principal | Terracota pleno siempre | Terracota aclarado o beige cuando está deshabilitado |
| Segunda acción importante | Blanco con borde, igual que los demás botones secundarios | Relleno marfil o gris, u otro botón terracota, verde o con letra terracota |
| Pestañas y secciones de arriba que no caben en el celular | Mantienen su tamaño dentro de los márgenes y las opciones se deslizan dentro | Una caja o una fila que se sale de la pantalla |
| Opción elegida en el contenido | El estilo ya usado en las pestañas | Rellenos negros o cafés |
| Permisos de un rol | El mismo selector de los formularios, sin colores | Botones segmentados o niveles de colores |
| Botones y etiquetas de las listas | Compactos y exactamente del mismo tamaño | Tamaños según el texto |
| Rechazar | En rojo y sin borde | Con borde como los demás |
| Ícono de vehículos y de dinero | Un bus, igual al de la marca; signo de colón | Un automóvil; signo de dólar |
| Íconos de las filas al pasar el cursor | Resalta solo el ícono | Relleno blanco o gris detrás |
| Botones rojos al pasar el cursor | Fondo rojo claro `#FBE4E8`, como Eliminar y Cerrar sesión | Fondo gris |
| Textos de ayuda de los botones | Fondo carbón y letra marfil, como la barra superior | Otros colores |
| Pestaña abierta en la barra inferior | Igual que la opción activa del menú: fondo carbón más claro, letra marfil y marca terracota | Ícono y texto en terracota |
| Espera | El botón presionado dice lo que hace ("Guardando…"), siluetas al abrir una pantalla, cambiar de pestaña o filtrar (sección 8.1) | Pantallas de espera, velos, giros o campos que se ven deshabilitados |
| Modo oscuro | Solo tema claro | Modo oscuro |

## 3. Colores

Están definidos en `src/app/globals.css`, y los de la marca también en `src/lib/brand.ts`. En las pantallas se usan siempre esos nombres (`bg-primary`, `text-muted-foreground`), nunca un color escrito a mano.

### 3.1 Paleta base

| Nombre | Color | Uso |
|---|---|---|
| Blanco de fondo | `#FEFDFC` | Fondo de todas las pantallas; el mismo de la app Android |
| Blanco | `#FFFFFF` | Tarjetas, tablas (también su encabezado), campos y ventanas |
| Gris neutro | `#F5F5F5` | Elementos al pasar el cursor y campos bloqueados |
| Marfil | `#F7F0E5` | Letras e íconos sobre carbón, al 70 % en los textos secundarios; círculo de iniciales del usuario; fondo de las pestañas (`bg-tabs`) |
| Línea | `#E8E0D5` | Bordes y divisiones decorativas |
| Silueta | `#F0E9DF` | Siluetas de carga (`bg-skeleton`) |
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
| La línea inferior del campo en el que se escribe y el contorno de los demás elementos enfocados | Bordes decorativos, degradados o sombras |
| Interruptores activados; apagados van en gris neutro claro `#DCDCDC`, sin borde y con el círculo blanco | Errores, eliminar o deudas: usan rojo |

- En las listas, el nombre que abre el detalle va en carbón, no en terracota.
- **Inicio es la excepción:** usa más terracota (primer acceso, primera tarjeta e íconos), según la sección 5.3.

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

**Formas.** Esquinas de 8 px en botones y campos, 12 px en tarjetas (20 px en Inicio) y 16 px en paneles que suben desde abajo. Las tarjetas llevan borde fino, sin sombra; la sombra se reserva para lo que flota: ventanas, menús y el botón de crear. La tarjeta de las pantallas de acceso es igual a la de la app Android: 16 px, sombra leve y sin borde. Las otras excepciones son la sombra leve del encabezado de las listas y la de las tarjetas de Inicio al pasar el cursor.

**Íconos.** Lucide, los que ya se usan, de línea y en gris cálido o carbón. Solo cuando ayudan a reconocer algo.

**Movimiento.** Breve (150 a 200 ms) y solo como respuesta a una acción: abrir, cerrar, confirmar. Sin animaciones de entrada, salvo en Inicio (sección 5.3), ni otras que se repitan, salvo las de carga (sección 8.1). Se respeta la opción del sistema de reducir movimiento.

**Barras de desplazamiento.** Las del navegador no se muestran, porque le quitan ancho a la pantalla y la mueven. Mientras se desliza aparece una marca de 3 px, al 25 % del color de la letra, que flota sobre el contenido y se desvanece medio segundo después. No sale al cargar ni al cambiar de página. Lo hace `layout/scroll-hint.tsx` para toda la aplicación.

**Mano del cursor.** Todo lo que se presiona muestra la mano: botones, enlaces, filas que abren un detalle, listas desplegables y sus opciones, interruptores y fechas del calendario. Los campos para escribir conservan el cursor de texto. Sale de una regla general en `globals.css`: no hace falta ponerla en cada componente.

**Respuesta al toque.** En pantallas táctiles, al tocar algo que se presiona crece desde el dedo un círculo suave (300 ms) y se desvanece, como en las apps Android. Usa el color de la letra al 10 %, así que sirve sobre blanco, terracota y carbón. No aparece con el mouse, al deslizar la pantalla ni en los enlaces dentro de un texto; con movimiento reducido, solo se tiñe. Lo hace `layout/touch-ripple.tsx` para toda la aplicación. Cuando el toque cierra una ventana (Cancelar, Aplicar, la X), el cambio espera hasta 200 ms para que el círculo alcance a verse, y hasta 100 ms si abre otra página. Las pestañas y la paginación de la misma página no esperan.

## 5. Estructura en celular y computadora

El rasgo propio del diseño es la **barra superior carbón** (en computadora, unida al menú lateral) sobre una pantalla blanca, con una **marca corta terracota** que señala dónde estás. Arriba va el ícono del bus con el **nombre de la empresa** de la sesión: hasta dos renglones, con letra un poco menor si pasa de 18 caracteres y tres puntos si no cabe. Sin sesión, o si el nombre no llega, dice Buslogix. En celular, el toque abarca 10 px a cada lado del ícono y del nombre, y 44 px de alto.

**Firma de Buslogix.** Cierra el menú lateral y el menú completo del celular. Va después de la última opción y se desliza con ellas, no es una barra fija; si las opciones son pocas, queda al fondo de la pantalla. Es una línea terracota clara que termina en el ícono del bus y, debajo, "Buslogix v1.0.0" a la izquierda, con la letra de las opciones del menú, y "© año BM Code" a la derecha, más pequeño. La versión sale de `package.json`. El año es el actual en Costa Rica y cambia solo. No lleva "Todos los derechos reservados". Es la única línea decorativa en terracota fuera de Inicio (`shared/brand.tsx`).

### 5.1 Celular

```
┌──────────────────────┐
│ Empresa          RI  │  barra carbón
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
│ Empresa                              Richard ▾│
├───────────┬───────────────────────────────────┤
│           │ Estudiantes     [Códigos QR][Nuevo]│
│ Inicio    │ [Buscar…] [Ruta] [Grado] [Estado] │
│ Cobros    │ ┌───────────────────────────────┐ │
│  Pagos    │ │ Estudiante  Ruta  Grado Estado│ │
│ ▌Deudores │ │ Ana Mora    Norte 3.º   Activo│ │
│ …         │ └───────────────────────────────┘ │
│ •──── bus │                                   │
│ Buslogix  │                                   │
└───────────┴───────────────────────────────────┘
  carbón       blanco, contenido alineado a la izquierda
```

- **Barra superior carbón**, de lado a lado, con la marca y el usuario.
- **Menú lateral carbón**, fijo y exactamente del mismo color que la barra superior, sin línea que los separe. La opción activa se reconoce por el fondo carbón más claro, la marca terracota y la letra más gruesa. Lleva los mismos grupos y nombres que en el celular.
- **Tablas:** encabezado blanco como las filas, con texto carbón en negrita, una línea fina `#E8E0D5` y una sombra apenas visible debajo (4 px, carbón al 4 %); la última fila sigue el redondeado de la tabla al pasar el cursor, y el botón Validar o Aprobar usa `#EFEDEA` al pasar el cursor, apenas más oscuro que el gris de la fila; filas de 48 px y toda la fila lleva al detalle.
- **Formularios:** ancho limitado y dos columnas solo para campos cortos relacionados.
- **Detalles:** el resumen va arriba, a lo ancho, y el formulario debajo.

### 5.3 Inicio

"Amanecer en ruta". Es la única página con paisaje, más color y animaciones de entrada. Ocupa todo el ancho junto al menú y lleva, en este orden: paisaje con la fecha y el saludo, accesos, pendientes, y Recaudado con Próximos días.

- **Paisaje:** una foto panorámica de Costa Rica, con el bus en la carretera, de mañana (antes de las 12), de tarde (hasta las 18) o de noche, en hora de Costa Rica. Se descarga una sola imagen, según la hora y el ancho: la de celular hasta 480 px y la ancha en los demás. Mide 122 px de alto a la vista en celular y, en computadora, el 12 % del ancho, con 150 px como mínimo. La fecha y el saludo van arriba, sobre el cielo. El saludo lleva el nombre de la persona, igual que la barra superior, donde el círculo lleva la inicial del nombre y la del primer apellido; el usuario de ingreso solo se ve al abrir su menú.
- **Hoja blanca** con esquinas de 26 px, que monta sobre el paisaje y lleva el resto.
- **Accesos:** círculos marfil con el ícono en terracota oscuro. El primero va lleno de terracota y es la **acción principal** que el usuario puede hacer: Registrar pago o, si no puede, la siguiente de la lista de `features/home/shortcuts.ts`, ordenada por frecuencia de uso. Le siguen sus grupos del menú o, si solo tiene uno, las secciones de ese grupo. A quien solo puede consultar se le llena su primera sección.
- **Pendientes:** Solicitudes por validar, Estudiantes con deuda, Mantenimientos y Transportes especiales, según los permisos. **La primera tarjeta va siempre en terracota, sea cual sea, si hay más de una**; si es la única, va en blanco. En celular y tableta, con más de dos, se deslizan dentro de los márgenes, con dos flechas y una línea de avance sin texto.
- **Recaudado en los últimos 6 meses:** total y gráfico de línea; al señalar un mes sale su monto.
- **Próximos días:** los tres mantenimientos o transportes más cercanos de los próximos 30 días. Barra petróleo `#1F6F78` para mantenimientos y ocre `#B27A10` para transportes.
- **Al pasar el cursor, tocar o llegar con el teclado:** los círculos se llenan de terracota de abajo hacia arriba, el color de la tarjeta la cubre desde su ícono, y el ícono da un saltito, el mismo en todos.
- **Toque en celular:** más sutil que en las demás páginas. En tarjetas y flechas, una luz muy leve cerca del dedo (color de la letra al 4 %, sin borde marcado); el color no cubre la tarjeta. En accesos y Próximos días solo responde el círculo. Nada se tiñe ni deja sombra fuera de los componentes.
- **Entrada:** todo ocurre una vez y queda quieto en unos 5 segundos. El sol o la luna sube, el bus arranca en su lugar, cruzan dos lapas, los bloques aparecen uno tras otro en el lugar de su silueta, sin desplazarse (500 ms) y los números cuentan desde cero (900 ms). Solo CSS, para que sea fluido en equipos modestos. Nada se mueve si el sistema pide reducir movimiento.
- **Datos:** cada bloque se pide y se muestra solo con su permiso. El paisaje y los accesos salen de inmediato; los demás bloques, en silueta hasta que llegan sus datos. La silueta (`features/home/home-skeleton.tsx`) lleva los mismos bloques que ve cada usuario, y los paneles conservan su alto aunque haya pocos datos o ninguno: nada cambia de lugar ni de tamaño. Si uno falla, los otros se muestran igual.

Los estilos están en `src/app/home.css`, y los movimientos del bus y las lapas en `src/app/home-motion.css`, que se genera con una fórmula.

## 6. Botones

| Tipo | Aspecto | Ejemplos |
|---|---|---|
| Principal | Terracota pleno; uno por pantalla o ventana | Guardar cambios, Registrar pago |
| Secundario | Blanco con borde | Marcar como completado, Registrar gasto, Cancelar, Filtros, Imprimir |
| Acción de una fila | Blanco con borde, compacto | Validar, Aprobar |
| Rechazar | Rojo, sin borde ni relleno; fondo rojo claro al pasar el cursor | Rechazar |
| Ícono de una fila | Gris cálido sin relleno; al pasar el cursor, el ícono crece un poco, se engrosa y pasa a carbón, o a rojo si elimina o quita | Editar, Eliminar, Quitar |
| Eliminar | Letra roja con borde; relleno rojo solo en la confirmación | Eliminar |
| Crear | En computadora, arriba a la derecha; en celular, botón redondo flotante | Nuevo estudiante |

El botón principal no se deshabilita: mientras guarda conserva su color y su tamaño, y cambia el texto (sección 8.1). Si falta algo, se deja presionar y se explica qué falta.

## 7. Listas, detalles y formularios

- **Listas compactas**, para ver más registros. Toda la fila abre el detalle.
- **Etiquetas de estado:** siempre con texto y todas del mismo ancho.
- **Montos:** con ₡ y dos decimales, alineados a la derecha en las tablas. El símbolo ₡ va siempre en grosor normal, porque en negrita se ve manchado (pieza `shared/formatted.tsx`).
- **Detalles:** un resumen con lo más importante arriba y el formulario debajo.
- **Rutas y grados:** se crean y editan en una ventana, sin cambiar de pantalla.
- **Campos de escribir** (texto, números, contraseña, búsqueda, texto largo y fechas): borde fino `#94826F` completo. Al escribir, los 3 px de abajo se rellenan de terracota (200 ms): rectos por arriba y, por debajo, con la curva del campo; los otros lados no cambian. Con un error, el borde y el relleno son rojos y el mensaje va debajo. Los botones de adentro (ver la contraseña, borrar la búsqueda) solo agrandan un poco el ícono, en el mismo gris y sin fondo, para no tapar esa línea; al ver u ocultar la contraseña se sigue escribiendo en el campo. Sale de la clase `typing-line` de `globals.css`.
- **Listas desplegables:** el mismo borde, sin relleno inferior; enfocadas, llevan el contorno terracota completo.
- **Fechas:** en pagos, gastos e incidentes se propone la de hoy. Se escriben como dd/mm/aaaa o se eligen en el calendario propio, en español y con los colores de la aplicación: día elegido en terracota y hoy con un punto. En celular, el calendario sale desde abajo. No se usa el del navegador (`type="date"`).
- **Teléfonos:** solo números, sin espacios, guiones ni +. El botón Llamar aparece solo en el celular.
- **Nombres de las acciones:** el botón, el título y el aviso final usan la misma palabra. Por ejemplo, "Registrar pago" termina en "Pago registrado."
- **Mensajes de resultado:** solo texto, sin botones, enlaces ni X. Se cierran solos o deslizándolos.

## 8. Experiencia de usuario

1. **Una acción principal por pantalla.** Las demás son secundarias o van en un menú.
2. **Lo importante primero.** Lo que se consulta o decide a diario se ve sin bajar.
3. **Mismo lugar, mismo nombre.** Una acción se llama igual en el botón, la confirmación y el mensaje final, y está en el mismo sitio en todos los módulos.
4. **Áreas para tocar de 44 px o más** en celular, con separación entre ellas.
5. **Siempre se sabe dónde se está:** título, sección activa y un regreso claro.
6. **Respuesta inmediata:** toda acción muestra en su botón que está en curso, y al final, cómo terminó. Las pantallas abren al instante, con su silueta.
7. **Errores junto al campo,** con qué pasó y cómo corregirlo. No se pierde lo escrito.
8. **Confirmar solo lo que no se puede deshacer,** diciendo qué se va a eliminar o registrar.
9. **Carga sin saltos:** al cambiar de pestaña, filtrar, buscar o cambiar de página, las filas pasan a silueta en el mismo toque. Las siluetas miden lo mismo que el contenido.
10. **Vacío con salida:** explica qué irá ahí y ofrece crearlo, si el usuario tiene permiso. Si es por los filtros, ofrece limpiarlos.
11. **Teclado correcto en celular:** numérico para montos, de teléfono para teléfonos y de correo para correos.
12. **Accesible:** uso completo con teclado, foco visible, textos para lectores de pantalla y contraste AA.
13. **Palabras sencillas,** sin términos técnicos cuando haya una forma común de decirlo.

### 8.1 Espera

Hay cuatro casos, y ninguno tapa la pantalla.

| Caso | Qué se ve | Qué se puede hacer |
|---|---|---|
| **Acción de un botón** (guardar, eliminar, aprobar, ingresar, generar) | El botón cambia su texto por una sola palabra: "Guardando…", "Eliminando…". No cambia de color ni de tamaño, y nada más cambia | Nada: no responden los toques, los clics ni el teclado hasta que termina y se abre la pantalla siguiente |
| **Abrir una pantalla o una pestaña de un detalle** | El título y las pestañas reales, y el resto en silueta | Todo: el menú sigue activo y se puede ir a otra sección o volver |
| **Cambiar de pestaña, buscar, filtrar o cambiar de página en una lista** | La pestaña y los filtros elegidos, y las filas en silueta | Todo: si se cambia otro filtro, se suma al anterior y vale el último |
| **Actualizar la misma lista** (después de guardar en ella) | La lista atenuada: son los mismos registros | Todo |

- **Siluetas:** color `#F0E9DF`, con la forma y las alturas de cada pantalla, y una luz suave que las recorre cada 1,6 s. La búsqueda dentro de un campo muestra tres filas en su propia lista.
- **Línea:** 3 px bajo la barra superior, con un tramo terracota (`#E08A62`) que avanza sobre un riel del mismo color al 28 %. Se ve en todos los casos, menos en la acción de un botón, hasta que llegan los datos.
- **Tiempos:** todo se ve en el mismo toque, sin esperar al servidor. Solo el atenuado espera 150 ms.
- **Movimiento reducido:** las siluetas y la línea quedan quietas.
- **Si falla:** en una acción, el botón vuelve a su texto, sale el aviso y se conserva lo escrito. En una pantalla, a los 30 s como máximo sale "No se pudo cargar esta sección", con Reintentar, que vuelve a mostrar la silueta.

Cómo se usa:

- **Botones** (`shared/busy.tsx`): `useActionForm` devuelve `busy`, que se pasa a `FormActions` o `FormDialog`; `ConfirmDialog` ya lo incluye. Para otras acciones, `useBusyAction()` en lugar de `useTransition`, con `BusyButton`. El texto sale del verbo del botón (Guardar → Guardando…); si no corresponde, se indica con `busyLabel`.
- **Pantallas** (`shared/skeletons.tsx`): cada `page.tsx` lleva al lado su `loading.tsx`, con el mismo título. Una lista que tiene detalles va en una carpeta `(list)`, para que su silueta no aparezca al abrir un detalle. Al cambiar una pantalla se revisa también su silueta. Una pantalla nueva se agrega además en `layout/page-silhouettes.ts`, para que su silueta salga sin esperar al servidor.
- **Listas** (`shared/list-results.tsx`): `EntityList` ya lo incluye.
- **Pestañas de un detalle:** `shared/tab-panel.tsx`.
- **Navegación** (`shared/navigation.tsx`): `shared/link.tsx` y `useAppRouter` en lugar de los de Next. ESLint marca un error si se usan los otros.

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
| Botones de acciones que toman tiempo | `shared/busy.tsx` |
| Siluetas de carga | `shared/skeletons.tsx`; la de Inicio, `features/home/home-skeleton.tsx`; en las pestañas de un detalle, `shared/tab-panel.tsx` |
| Ícono de recibo, con el signo de colón | `shared/receipt-icon.ts` |
| Enlaces y cambios de página | `shared/link.tsx`, `shared/navigation.tsx` |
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
