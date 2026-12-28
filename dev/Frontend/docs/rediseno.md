# Buslogix Web — Rediseño visual

Guía y plan del cambio de diseño del frontend. Se trabaja por etapas: cada una se termina, se prueba y se aprueba antes de empezar la siguiente.

- [1. Qué se pidió](#1-qué-se-pidió)
- [2. Alcance](#2-alcance)
- [3. Colores](#3-colores)
- [4. Letra, espacios y formas](#4-letra-espacios-y-formas)
- [5. Estructura en celular y computadora](#5-estructura-en-celular-y-computadora)
- [6. Reglas de experiencia de usuario](#6-reglas-de-experiencia-de-usuario)
- [7. Etapas](#7-etapas)
- [8. Cuándo una etapa está terminada](#8-cuándo-una-etapa-está-terminada)
- [9. Decisiones](#9-decisiones)

---

## 1. Qué se pidió

- Cambiar por completo el aspecto del frontend, porque el actual no gusta.
- Usar los colores de BM Code: **blanco marfil, negro carbón y terracota**. Pueden variar levemente.
- Un diseño **elegante y sobrio**, sin nada exagerado ni extravagante.
- **Cuidar dónde se usa el terracota.**
- **El blanco marfil no debe predominar.** La mayor parte de la pantalla usa un tono más claro (pedido al revisar la etapa 0).
- Que sea **fácil de usar e intuitivo**, con buenas prácticas modernas de experiencia de usuario.
- **El celular es el uso principal**, pero la versión de computadora también debe ser buena. Todo lo anterior aplica a ambas.
- Avanzar por etapas, agrupando módulos o rutas.

Cuando haya duda entre dos opciones, se elige la más sobria y la más fácil de entender.

## 2. Alcance

**Cambia:** colores, letra, espacios, formas, distribución de cada pantalla, navegación visible, estados vacíos, de carga y de error, e íconos de la aplicación.

**No cambia:** direcciones (URL), permisos, validaciones, llamadas a la API, base de datos ni reglas del negocio. Si una mejora visual necesitara tocar algo de esto, se consulta antes.

Se mantienen Next.js, Tailwind y shadcn/ui. Solo hay tema claro; no se hará modo oscuro.

## 3. Colores

Los tonos parten de los colores medidos en las dos imágenes de BM Code, ajustados para que el texto se lea bien.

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
| La marca de la opción activa del menú, y el ícono y texto de la pestaña abierta en la barra inferior | Títulos, montos o texto corrido |
| Los enlaces dentro del texto, en terracota oscuro | Todos los íconos de una lista o un menú |
| El contorno del elemento enfocado | Bordes decorativos, degradados o sombras |
| Casillas e interruptores activados | Errores, eliminar o deudas: usan rojo |

- Los botones secundarios son neutros: blanco con borde, o sin fondo.
- En las listas, el nombre que abre el detalle va en carbón, no en terracota. Así una tabla de 20 filas no se llena de color.
- Las acciones repetidas en cada fila (Validar, Aprobar) son botones neutros con borde. Rechazar va sin borde y en rojo. Todos son compactos y miden exactamente lo mismo.
- **Todo se ve consistente:** los elementos del mismo tipo miden y se ven igual en todas las pantallas. Solo cambia lo que significa algo distinto, como Rechazar o Eliminar en rojo.
- El botón principal siempre va en terracota pleno, también mientras dice "Guardando…". No se aclara ni cambia de color.
- El negro no se usa para marcar una opción elegida. El nivel de cada permiso se elige con el mismo selector de los formularios, sin colores.
- Sobre fondo marfil, el terracota normal no alcanza el contraste mínimo para texto: ahí se usa terracota oscuro.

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

**Letra.** Red Hat Display para títulos y Red Hat Text para el resto. Es una familia geométrica cercana a la de las imágenes y clara en tamaños pequeños. Reemplaza a Inter. Se comprobó que sus números se alinean bien en columnas de montos.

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

**Formas.** Esquinas de 8 px en botones y campos, 12 px en tarjetas y 16 px en paneles que suben desde abajo. Las tarjetas llevan borde fino, sin sombra; la sombra se reserva para lo que flota: ventanas, menús y el botón de crear.

**Íconos.** Lucide, los que ya se usan, de línea y en gris cálido o carbón. Solo cuando ayudan a reconocer algo.

**Movimiento.** Breve (150 a 200 ms) y solo como respuesta a una acción: abrir, cerrar, confirmar. Sin animaciones de entrada. Se respeta la opción del sistema de reducir movimiento.

## 5. Estructura en celular y computadora

El rasgo propio del diseño es la **barra superior carbón** sobre una pantalla clara, con una **marca corta terracota** que señala dónde estás. Lo demás se mantiene discreto.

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
- **Tablas:** encabezado blanco como las filas, con texto carbón en negrita, una línea fina `#DDD4C8` y una sombra leve debajo, visible al bajar (elegido después de la etapa 3); filas de 48 px y toda la fila lleva al detalle.
- **Formularios:** ancho limitado y dos columnas solo para campos cortos relacionados.
- **Detalles:** se aprovecha el ancho con el contenido principal y una columna lateral de resumen, cuando haya datos que lo justifiquen.

### 5.3 Tamaños de prueba

Celular de 360 y 390 px, tableta de 768 px y computadora de 1280 y 1440 px.

## 6. Reglas de experiencia de usuario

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

## 7. Etapas

El orden va de lo que afecta a todo hacia lo más específico, y pone antes lo que más se usa. Las listas y los formularios comparten componentes, así que las etapas 0 y 1 ya cambian el aspecto de casi todas las pantallas; las siguientes ajustan cada una a su contenido.

| Etapa | Contenido | Pantallas | Estado |
|---|---|---|---|
| 0 | Base visual y componentes | — | Aprobada |
| 1 | Navegación, inicio y pantallas del sistema | 1 | Aprobada |
| 2 | Acceso y perfil | 3 | Aprobada |
| 3 | Cobros diarios | 5 | Aprobada |
| 4 | Estudiantes, rutas y grados | 6 | Aprobada |
| 5 | Configuración de cobros | 12 | Aprobada |
| 6 | Flota | 12 | Aprobada |
| 7 | Personal y gastos | 6 | Aprobada |
| 8 | Administración | 8 | Aprobada |
| 9 | Revisión final | Todas | Aprobada |

Estados: Pendiente, En curso, En revisión, Aprobada.

### Etapa 0 — Base visual y componentes

- [x] Colores, letra y esquinas en `src/app/globals.css` y `src/app/layout.tsx`.
- [x] Color de marca en `src/lib/brand.ts` e íconos de la aplicación en `src/lib/app-icon.tsx`.
- [x] Controles básicos en `src/components/ui`: botones, campos, selectores, casillas, tarjetas, tablas, ventanas, menús y avisos.
- [x] Listas, filtros, paginación, pestañas, encabezado de página y etiquetas de estado en `src/components/shared`.
- [x] Campos, secciones y ventanas de formulario en `src/components/forms`.
- [x] Quitar los colores escritos a mano en `status-badge.tsx`, inicio y deudores, para que todo salga de la paleta.

### Etapa 1 — Navegación, inicio y pantallas del sistema

| Ruta | Pantalla | Enfoque |
|---|---|---|
| — | Menú lateral, barra superior, barra inferior y menú de usuario | Barra superior carbón, menús claros, marca de opción activa y secciones del grupo en celular |
| `/` | Inicio | Primero los pendientes con cantidad; después, accesos a las secciones, más compactos en celular |
| — | Cargando, error, no encontrado, sin acceso y sin conexión (`/offline`) | Mensaje claro y una salida |

### Etapa 2 — Acceso y perfil

| Ruta | Pantalla | Enfoque |
|---|---|---|
| `/login` | Iniciar sesión | Primera impresión de la marca; formulario directo y cómodo con el teclado abierto |
| `/forgot-password` | Restablecer contraseña | Mismo diseño que el acceso |
| `/profile` | Mi perfil | Datos personales y cambio de contraseña bien separados |

### Etapa 3 — Cobros diarios

| Ruta | Pantalla | Enfoque |
|---|---|---|
| `/payment-requests` | Solicitudes de pago | Monto, estudiante y referencia visibles para decidir; Validar o Aprobar fácil de tocar y Rechazar separado |
| `/payments` | Pagos | Monto y fecha fáciles de recorrer |
| `/payments/new` | Registrar pago | Pocos pasos desde el celular |
| `/payments/[id]` | Detalle del pago | Resumen del monto y del estudiante arriba |
| `/debtors` | Deudores | Monto adeudado destacado, sin llenar la pantalla de rojo |

### Etapa 4 — Estudiantes, rutas y grados

| Ruta | Pantalla | Enfoque |
|---|---|---|
| `/students` | Estudiantes | Búsqueda rápida; ruta y grado bajo el nombre |
| `/students/new` | Nuevo estudiante | Campos agrupados por tema |
| `/students/[id]` | Detalle, con pestañas Datos y Contactos | Nombre, ruta y grado arriba; llamar a un contacto con un toque |
| `/students/qr` | Códigos QR | Selección clara; conservar la hoja de impresión |
| `/routes` | Rutas | Lista simple con edición en ventana |
| `/grades` | Grados | Lista simple con edición en ventana |

### Etapa 5 — Configuración de cobros

| Ruta | Pantalla | Enfoque |
|---|---|---|
| `/payment-periods` | Periodos de cobro | Monto y frecuencia como dato principal |
| `/payment-periods/new` | Nueva configuración | Formulario corto |
| `/payment-periods/[id]` | Detalle y fechas generadas | Fechas en una lista fácil de recorrer |
| `/exemptions/specific` | Exenciones específicas | Cambio claro entre específicas y periódicas |
| `/exemptions/specific/new` | Nueva exención específica | Estudiante y fecha de cobro primero |
| `/exemptions/specific/[id]` | Detalle | Igual que al crearla |
| `/exemptions/periodic` | Exenciones periódicas | Descuento visible en la lista |
| `/exemptions/periodic/new` | Nueva exención periódica | Estudiante y descuento primero |
| `/exemptions/periodic/[id]` | Detalle | Igual que al crearla |
| `/vacations` | Vacaciones | Desde y hasta leídos como un solo rango |
| `/vacations/new` | Nuevas vacaciones | Formulario corto |
| `/vacations/[id]` | Detalle | Igual que al crearlas |

`/exemptions` solo redirige a una de las dos listas.

### Etapa 6 — Flota

| Ruta | Pantalla | Enfoque |
|---|---|---|
| `/vehicles` | Vehículos | Placa como identificador principal |
| `/vehicles/new` | Nuevo vehículo | Campos agrupados |
| `/vehicles/[id]` | Detalle | Placa y estado arriba |
| `/maintenances` | Mantenimientos | Distinguir los pendientes de los realizados |
| `/maintenances/new` | Nuevo mantenimiento | Vehículo y tipo primero |
| `/maintenances/[id]` | Detalle | Completar como acción principal cuando esté pendiente |
| `/incidents` | Incidentes | Fecha y vehículo visibles |
| `/incidents/new` | Nuevo incidente | Cómodo para registrar desde la calle |
| `/incidents/[id]` | Detalle | Resumen arriba |
| `/custom-transports` | Transportes especiales | Distinguir los pendientes de los realizados |
| `/custom-transports/new` | Nuevo transporte | Campos agrupados |
| `/custom-transports/[id]` | Detalle | Completar como acción principal cuando esté pendiente |

### Etapa 7 — Personal y gastos

| Ruta | Pantalla | Enfoque |
|---|---|---|
| `/employees` | Empleados | Nombre y puesto como datos principales |
| `/employees/new` | Nuevo empleado | Campos agrupados por tema |
| `/employees/[id]` | Detalle y salarios | Salario vigente destacado y los anteriores como historial |
| `/expenses/[kind]` | Gastos por tipo | Cambio de tipo claro; monto y fecha fáciles de recorrer |
| `/expenses/[kind]/new` | Nuevo gasto | Monto primero |
| `/expenses/[kind]/[id]` | Detalle | Resumen del monto arriba |

`/expenses` solo redirige a los gastos generales.

### Etapa 8 — Administración

| Ruta | Pantalla | Enfoque |
|---|---|---|
| `/settings/company` | Empresa | Ajustes agrupados, con una explicación breve |
| `/settings/users` | Usuarios | Nombre, rol y estado |
| `/settings/users/new` | Nuevo usuario | Datos de acceso separados de los personales |
| `/settings/users/[id]` | Detalle | Acciones delicadas separadas de la edición |
| `/settings/roles` | Roles y permisos | Lista simple |
| `/settings/roles/[id]` | Permisos del rol | Permisos agrupados por área, como en el menú; nivel actual fácil de distinguir |
| `/settings/critical-users` | Proceso crítico | Explicar para qué sirve y advertir si la lista queda vacía |
| `/settings/integrations` | Integraciones: correo, remitentes y WhatsApp | Estado de cada canal visible |

### Etapa 9 — Revisión final

- [x] Recorrer todas las pantallas en los tamaños de la sección 5.3 y comparar que sean coherentes entre sí.
- [x] Probar con un rol de pocos permisos: menús, inicio y botones ocultos.
- [x] Revisar uso con teclado, contraste, texto ampliado al 200 % y movimiento reducido.
- [x] Revisar en el navegador el ícono, el color de la barra y la pantalla sin conexión.
- [ ] Revisar la aplicación instalada en un teléfono real.
- [x] Revisar la impresión de los códigos QR.
- [x] Eliminar estilos y componentes que ya no se usen.

## 8. Cuándo una etapa está terminada

1. Las pantallas siguen las secciones 3 a 6, incluida la regla del terracota.
2. Se probaron con la aplicación en marcha, en celular y computadora, con datos, vacías, cargando y con errores.
3. Crear, editar, eliminar, filtrar y paginar funcionan igual que antes.
4. No hay desplazamiento horizontal de la página ni texto cortado que impida entender un dato.
5. `npm run lint` y `npm run build` terminan sin errores.
6. Se revisaron las capturas y se aprobó el resultado.
7. Se actualizó el estado en la tabla de la sección 7.

## 9. Decisiones

Confirmadas el 27 de diciembre de 2026. Las secciones 2 a 8 quedan aprobadas como se propusieron.

| Tema | Decisión |
|---|---|
| Menú y barra superior | Solo la barra superior va en carbón; el menú va claro (cambio pedido al revisar la etapa 1) |
| Listas | Compactas, para ver más registros |
| Inicio | Primero los pendientes (solicitudes por validar, deudas, mantenimientos y transportes) y luego las secciones |
| Barra inferior del celular | Inicio, hasta tres grupos según los permisos y Menú. Con todos los permisos: Inicio, Cobros, Estudiantes, Flota y Menú |
| Logo | Nombre Buslogix con el ícono del bus, en los colores nuevos |
| Letra | Parecida a la de las imágenes: Red Hat Display y Red Hat Text |
| Modo oscuro | No, solo tema claro |
| Prioridad en el celular | Cobros |
| Teléfonos | Solo números, sin espacios, guiones ni +. El botón Llamar aparece solo en el celular |
| Orden de las etapas | El de la sección 7 |

No se indicó qué disgusta en concreto del diseño actual ni una aplicación de referencia. Por eso el resultado de las etapas 0 y 1 se revisa con especial cuidado antes de seguir con los módulos.
