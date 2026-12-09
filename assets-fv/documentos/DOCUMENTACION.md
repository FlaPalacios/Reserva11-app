# Documentación de Reserva11

Lo que hay que saber de la plataforma antes de cambiar algo, y dónde mirar cuando algo no cuadra.
Las reglas de trabajo con Claude están en `CLAUDE.md`, cómo correrlo en local en `README.md`, y
lo que queda para después en `FUTURO.md` (esta misma carpeta).

Última revisión: 9 de diciembre de 2026, versión `R11-v1.14`.

## 1. Qué es

Una web donde cada cancha de fútbol tiene su página de reservas (`reserva11.com/arena11`). El
jugador ve los horarios libres, separa uno y yapea el adelanto; el dueño confirma el Yape desde su
panel. No hay app que instalar ni cuenta de jugador.

La cancha de la semilla es **Arena 11** (slug `arena11`, prefijo `AR`), con datos de muestra que no
son de ningún local real. Sirve para que un dueño vea cómo quedaría su página. El código ya no
nombra a ninguna cancha real.

**Base local desde cero** (`npm run db:reset`: `drizzle/reset.mjs`, migraciones y
`drizzle/seed.mjs`). Se niega si `DATABASE_URL` no apunta a localhost. Borra todo, también las
fotos locales de `.wrangler/state/v3/r2` (si `npm run dev` está abierto, se detiene antes de tocar
la base). Crea solo dos cuentas: el super `flaspeed` (Flavio Palacios) y el dueño de Arena 11
`toko` (Toko Arena 11). Las contraseñas salen de `SEED_SUPER_PASS` y `SEED_TOKO_PASS` en
`.dev.vars`, nunca del código. Arena 11 nace con WhatsApp, cuatro canchas y tarifas, así que Toko
no pasa por el asistente. No hay encargados ni reservas: las reservas de muestra del 1 de octubre
al 8 de diciembre de 2026 (confirmadas, pendientes y bloqueos) están en `docs/reservas-demo.sql`,
que se corre a mano una vez sobre la base recién sembrada.

| Parte | Ruta | Quién la usa |
|---|---|---|
| Portada | `/`, `/planes`, `/como-reservar` | Dueños que evalúan contratar |
| Página de la cancha | `/[complejo]` | Jugadores |
| Consulta y boleta | `/[complejo]/reserva`, `/[complejo]/reserva/[codigo]` | Jugadores |
| Panel de la cancha | `/admin/...` | Dueño y encargado |
| Panel interno | `/admin/complejos`, `/admin/usuarios` | Reserva11 (super) |
| Asistente del primer ingreso | `/admin/clave` (paso 1), `/admin/bienvenida?paso=2..4` | Dueño nuevo |
| Fotos | `/fotos/[clave]` | Sirve las fotos del bucket R2 |

## 2. Piezas técnicas

- SvelteKit (Svelte 5, TypeScript) + Tailwind, desplegado en Cloudflare Workers.
- PostgreSQL con Drizzle. En local, clúster propio en `.postgres` (puerto 5433); en producción,
  Supabase (proyecto `Reserva11-DB`, todavía sin conectar).
- Fotos del local en el bucket R2 `reserva11-fotos` (binding `FOTOS`). La base guarda solo la clave.
- Sesión del panel en una cookie firmada con `SESSION_SECRET`.
- Sin cron: lo que vence (reservas separadas) se marca al escribir y se ignora al leer.

Dónde vive cada cosa:

| Carpeta | Qué hay |
|---|---|
| `src/lib/dominio/` | Reglas puras con sus pruebas: precio, adelanto, bloques, estados, cuentas, tiempo |
| `src/lib/server/` | Base de datos y lógica con efectos: reservas, cuentas, canchas, registro, sesión |
| `src/lib/server/db/schema.ts` | Las tablas. Cambiarlo pide `npm run db:generate` |
| `drizzle/migraciones/` | SQL que se aplica en orden. Nunca se edita una ya aplicada |
| `drizzle/seed.mjs` | Arena 11 y las dos cuentas locales (claves en `.dev.vars`) |
| `docs/reservas-demo.sql` | Reservas de muestra de Arena 11, se corren a mano |
| `src/routes/` | Páginas y acciones de formulario |

## 3. Reglas que no se rompen

**La plata se guarda en céntimos, como número entero.** S/ 50.00 son 5000. Nunca con decimales:
los decimales de punto flotante pierden céntimos al sumar. `soles()` los muestra.

**Todo el tiempo es texto de Lima, nunca un objeto Date con zona.** Las fechas viajan como
`'2026-12-05T20:00'`. En cuanto se construye un `Date` con la zona del servidor, Cloudflare (que
corre en UTC) corre un día las reservas de la noche. La hora de ahora es `ahoraLima()`.

**La doble reserva la impide la base, no el código.** Cada reserva guarda una fila por cancha y
bloque de 30 minutos en `reserva_bloques`, y el índice único parcial `ux_bloque_activo` no deja
dos filas activas iguales. Si alguna vez se cambia cómo se guardan los bloques, ese índice es lo
primero que hay que conservar. El fin de una reserva puede caer a y cuarto tras un ajuste de
tiempo; sus bloques siempre llegan al de 30 siguiente (`alBloque()`, `bloquesOcupados()` en
`src/lib/dominio/tiempo.ts`). Quien dibuje una reserva desde `inicio` y `fin` usa
`bloquesOcupados()`, no `bloquesEntre()`, que falla fuera de la grilla.

**Nunca sale el nombre ni el celular del jugador en una ruta pública.** La boleta muestra la
reserva, no a quién pertenece. En el calendario, un bloque ocupado dice "ocupado" y nada más.

**Cada consulta filtra por `complejo_id` a mano.** No hay RLS: la app entra a Postgres como dueña
de la base. La separación entre canchas vive en `contexto()`, `soloDuenio()` y `soloSuper()`
(`src/lib/server/admin.ts`). El complejo sale siempre de la sesión, nunca de la URL.

**`reservas.origen` decide el cobro a la cancha.** Vale `web` si la hizo el jugador y `admin` si
la anotó la cancha. Nace en `admin` por defecto para que una fila sin decirlo nunca cobre de más,
y no se toca después de crear la reserva.

**Toda regla de negocio vive en la base o en `src/lib/dominio`.** Nunca copiada en un componente.
Ejemplo: el adelanto sale siempre de `adelantoDe()`, la usan el servidor, la página del jugador y
la reserva manual.

## 4. Reservas

Estados (`src/lib/dominio/reserva.ts`):

- `pendiente` (separada): vence sola a los 15 minutos (`minutos_retencion`).
- `por_verificar`: el jugador escribió el número de operación de Yape. Ya no vence; espera al
  dueño. Nadie comprueba el número contra Yape: la espera que ve el jugador es solo visual.
- `confirmada`: el dueño vio el Yape. Recibe número de boleta correlativo.
- `expirada`, `rechazada`, `cancelada`: ya no ocupan la cancha.
- `no_show`: nadie llegó. Sí ocupó la cancha: el adelanto se queda en el local y el saldo ya no se
  cobra.
- `bloqueo`: la cancha cerrada por el dueño (mantenimiento, torneo), sin cliente.

**El cliente no es una tabla, es un celular.** Se identifica por el número normalizado; el nombre
cambia de una reserva a otra. Si algún día hace falta un cliente de verdad (notas, lista negra),
recién ahí se crea la tabla.

**Código de reserva: `<prefijo>-XXXXXX`** (ej. `AR-UY6GZK`). Las reservas de antes del prefijo
conservan su `R11-XXXXXX`. La consulta del jugador (`codigosPosibles()` en
`src/lib/dominio/codigo.ts`) acepta los dos, con o sin prefijo, en minúsculas o con espacios; si
solo escribe el cuerpo, se prueba con el prefijo de la cancha y con `R11-`.

**Ajuste de tiempo** (ficha de la reserva, solo confirmadas de hoy en adelante): `+15 min`,
`+1 hora` y `−15 min` (`ajustarTiempo()` en `src/lib/server/reservas.ts`).

- Cambia la hora de fin y el total. El precio de los minutos sale de la franja de cada cuarto de
  hora (`precioTramo()`), redondeado una vez por franja: una hora entera cuesta justo la tarifa.
- `reservas.minutos_ajuste` lleva lo sumado. `−15` solo quita lo que se sumó: nunca por debajo de
  lo que se reservó. Tampoco deja el total por debajo de lo ya pagado.
- Sumar ocupa el bloque de 30 siguiente si hace falta; si está tomado, el índice lo rechaza y el
  panel dice "El horario siguiente ya está tomado". Quitar libera el bloque que ya no se usa.
- No pasa del horario de cierre. Cada ajuste queda en `registros` como `ajustar_tiempo`.
- Las reservas alargadas con el botón viejo (+30) tienen `minutos_ajuste` en 0: no se les puede
  quitar ese tiempo.

**El adelanto se congela al crear la reserva.** Se guarda en `reservas.adelanto`. Cambiar el
adelanto de la cancha solo afecta a las reservas que vengan. Si el dueño corrige el total de una
reserva, el adelanto se recalcula con la regla vigente.

## 5. Precio y adelanto

- Las tarifas van por franja horaria y tipo de día (`semana`, `finde`), con precio de media y de
  grande. Una cancha suelta cobra media; un grupo de canchas juntas cobra grande.
- Los feriados se cobran como día de semana. No hay tabla de feriados (decidido: manual).
- El adelanto se elige en **Canchas → Adelanto por Yape**, igual para todas las canchas:
  - Porcentaje del total, de 10% a 50% de 5 en 5. Viene en 50%.
  - O un monto fijo (`complejos.adelanto_fijo`, en céntimos). Si la reserva cuesta menos que ese
    monto, se pide el total. Elegir porcentaje borra el monto fijo.
- La regla está en `adelantoDe()` y `PORCENTAJES_ADELANTO` (`src/lib/dominio/precio.ts`).

## 6. Cuentas, roles y seguridad

Tres roles en la tabla `admins`:

| Rol | Qué hace |
|---|---|
| `super` | La cuenta de Reserva11. Ve todas las canchas, entra a cualquier panel, crea dueños, suspende canchas |
| `duenio` | Administra su cancha: todo el panel, incluidos Análisis, Clientes, Canchas, Mi página, Encargados y Registro |
| `encargado` | Atiende: reservas y cobros completos. No ve el negocio. Lo cierra `soloDuenio()` en el servidor, no el menú |

- **Sin registro público.** Reserva11 crea la cancha y su dueño desde `/admin/complejos`; el
  dueño crea a sus encargados.
- **Prefijo de la cancha** (`complejos.prefijo`): 2 o 3 mayúsculas, único, con un CHECK en la base.
  Encabeza los códigos de reserva y los usuarios de los encargados nuevos (`hj-carlos`): el dueño
  escribe solo lo que va después del guion (`usuarioDeEncargado()` en `src/lib/dominio/cuenta.ts`).
  No se edita después de crear la cancha: ningún formulario lo toca, porque hay códigos y usuarios
  que lo llevan. Los encargados creados antes conservan su usuario. Arena 11 = `AR`.
- **Máximo 2 encargados activos por cancha** (`MAX_ENCARGADOS`). Los desactivados no cuentan.
- Se entra con usuario o correo. El usuario es único en todo Reserva11, no por cancha.
- La cuenta nace con contraseña temporal y la cambia en su primer ingreso. Restablecerla la hace
  el rol de arriba. No hay recuperación por correo.
- Las cuentas se desactivan, no se borran: lo que hicieron tiene que seguir en el registro.
- **Ingreso: 3 fallos seguidos cierran la cuenta 15 minutos** (`MAX_INTENTOS`, `MINUTOS_CIERRE` en
  `src/lib/dominio/cuenta.ts`). Se abre sola. Seguir fallando durante el cierre no lo levanta.
- El límite es por cuenta, no por quien prueba. Frenar al que prueba muchas cuentas es trabajo de
  una regla de Cloudflare sobre `/admin/login` (pendiente, ver `FUTURO.md`).
- El ingreso dice cuándo una cuenta está desactivada, cerrada por intentos o su cancha suspendida.
  Revela que el usuario existe, pero solo después de acertar la contraseña.
- Todo lo que toca plata o reservas queda en `registros`, con el **usuario** de quien lo hizo (no
  el nombre, que se puede cambiar). La pantalla lo muestra como "Nombre (@usuario)", con el
  nombre de hoy de esa cuenta, y filtra por usuario (por defecto "Todos"). Lo lee el dueño, no el
  encargado. Se escribe después de que la acción salió bien.
- La reserva guarda quién confirmó el pago y cuándo (`confirmada_por` con el usuario,
  `confirmada_en`). Las que anota la cancha nacen confirmadas por quien las anotó; deshacer la
  confirmación borra los dos. La ficha de la reserva lo muestra como "Pago confirmado".
- La sesión vieja sigue valiendo hasta 7 días aunque se cambie la clave; desactivar la cuenta sí
  corta al instante, porque el rol y el estado se leen de la base en cada petición.

## 7. Canchas (complejos) y el panel interno

- **Alta de cancha** (formulario "Nueva cancha" en `/admin/complejos`, `crearComplejo()` en
  `src/lib/server/canchas.ts`): el super escribe nombre provisional, slug, prefijo, y usuario y
  contraseña temporal del dueño. Se crea el complejo vacío (sin WhatsApp, dirección, canchas ni
  tarifas, horario por defecto de 09:00 a 22:00) y el dueño sin nombre. El panel todavía no tiene
  dónde cambiar el horario: por ahora se cambia en la base. Si el dueño no se puede crear, la
  cancha se borra. Al terminar muestra el enlace de ingreso para copiar y el usuario.
- El slug no puede repetir una ruta (`admin`, `planes`, `fotos`, `como-reservar`): quedaría tapado.
- **Asistente del primer ingreso.** Paso 1: cambiar la contraseña temporal (`/admin/clave`, con
  barra de avance). Si a su cancha le falta algo, después sigue a `/admin/bienvenida`:
  2) nombre de la cancha, WhatsApp y un segundo WhatsApp opcional (`telefono_2`, también en Mi
  página; la página pública lo muestra solo como texto en los datos de contacto y el botón de
  WhatsApp sigue yendo al principal); 3) cuántas canchas y el tamaño de cada una; 4) una tarifa básica por hora para todo el
  horario, semana y fin de semana. Del 2 al 4 tienen "Omitir"; el 3 y el 4 tienen "Atrás" (el 2 no,
  porque el 1 ya quedó hecho). Volver a un paso con datos no los duplica: muestra lo que hay.
- **Una cancha sin WhatsApp, sin canchas o sin tarifas no toma reservas** (`faltantes()` en
  `src/lib/dominio/perfil.ts`): su página se ve, pero sin calendario. Mientras falte algo, el panel
  del dueño muestra un aviso amarillo con "Completar ahora", que vuelve al asistente.
- **Panel super:** cada tarjeta lleva arriba a la derecha la etiqueta verde "Activa" o roja
  "Suspendida", filtro Todas / Activas / Suspendidas (`?ver=`), y la sección **Usuarios**
  (`/admin/usuarios`) lista cada cancha con su dueño y sus encargados debajo, con usuario, rol y
  estado, filtrable por cancha y por estado. Solo lee: las acciones sobre dueños siguen en
  Complejos.
- **Suspender una cancha** (botón en `/admin/complejos`) pone `complejos.activo` en falso: su web
  responde "no está tomando reservas" (410), su gente no entra al panel ni puede ingresar, y no se
  borra nada. El super sigue pudiendo entrar a su panel. Reactivar la deja como estaba.
- La prueba gratis de 14 días no la controla el sistema. Al terminar, Flavio decide y suspende la
  cancha o desactiva al dueño.
- Lo que se le cobra a la cancha: reservas con origen `web` en estado `confirmada` o `no_show`,
  contadas por el día de juego. Planes en `src/lib/planes.ts`; contacto de Reserva11 en
  `src/lib/marca.ts`.

- **Cancha activa o inactiva** (`canchas.activa`, interruptor junto a "Quitar" en Canchas, con
  los colores de `Estado.svelte`). Una inactiva no se ofrece en la página pública, en el
  formulario y la cuadrícula de Reservas / Día ni en el calendario del Resumen (`soloActivas()` en
  `src/lib/dominio/reserva.ts`; `crearReserva` y `crearDesdeAdmin` también la rechazan). Sus
  reservas no se tocan y siguen en el historial, el registro y los reportes. Antes de apagarla, el
  panel avisa cuántas reservas por jugar tiene (`futurasPorCancha()`). Si una mitad de la cancha
  grande se apaga, la grande deja de ofrecerse y la otra mitad queda suelta. Siempre queda al menos
  una activa. Se vuelve a prender con el mismo interruptor.
- **Calendario del Resumen**: los próximos 5 días (3 en el celular), una fila por hora del horario
  de atención. Una media hora se pinta si al menos una cancha activa tiene algo, con prioridad
  pendiente > confirmada > bloqueo (`franjasDelComplejo()` en `src/lib/dominio/huecos.ts`), y se
  parte en diagonal como en el selector. Si en una hora hay estados distintos, la esquina lleva un
  punto por cada estado que no pinta y cuántas canchas están ocupadas ("3/4"), con
  `resumenDeLaHora()`. Tocar una hora pintada abre desde abajo una hoja, igual a la de la página
  pública, con qué tiene cada cancha; se cierra con "Cerrar", tocando fuera o con Esc.
- **Desmarcar**: en el selector público y en Reservas / Día solo los bloques mantienen o cambian la
  selección. Cualquier otro toque la suelta (menú, encabezados, espacio entre celdas, fondo del
  formulario o de la tira de acciones), igual que Esc. Los controles del formulario y los botones
  de la tira (Bloquear, Reservar a mano) no la sueltan, para que la acción llegue a ejecutarse; en
  la página pública tampoco la suelta nada dentro del formulario de la hoja. En Día el formulario
  conserva sus valores y vuelve a pintarse al tocar un bloque o cambiar cancha u hora.
- **Nombres del pago**, en todo el panel y en la página del cliente: "Falta adelanto"
  (`pendiente`), "Revisar adelanto" (`por_verificar`), "Adelanto pagado" (`confirmada` con saldo) y
  "Pagado" (`confirmada` sin saldo). Viven en `ESTADO_TEXTO`, `ESTADO_PANEL` y `etiquetaPago()` de
  `src/lib/dominio/reserva.ts`; la base no cambió. El botón del historial es "Confirmar adelanto" y
  el registro anota "Confirmó el adelanto". El filtro viejo `?estado=pagadas` ahora es solo
  "Pagado"; las confirmadas con saldo están en `?estado=adelanto`.
- **Lista de Reservas (historial)**: arriba los "Revisar adelanto", del que separó primero al último
  (`ordenDeAtencion()`); después el resto por hora. El rango tiene el atajo "Hoy" además de "Esta
  semana" y "Semana pasada"; como los otros, solo llena las fechas y se aplica con "Ver".
- **Aviso flotante**: `Toast.svelte` vive una sola vez en el layout del panel y se dispara con
  `avisar()` de `src/lib/toast.svelte.ts`. Dura 3 segundos y se anuncia con `aria-live`. Hoy dice
  "Adelanto confirmado" (historial) y "Saldo cobrado" (ficha de la reserva).

## 8. Diseño

- Paleta en tokens de `:root` (ver `CLAUDE.md`). El rojo `#B3261E` es solo para "ocupado" en el
  calendario del jugador; los avisos del panel van con el amarillo de la marca.
- La etiqueta de estado del panel (`Estado.svelte`) usa verde, naranja y rojo. Además de las
  reservas, pinta activo (verde) y suspendido o desactivado (rojo) en el panel super, con
  `<Estado activo={...} texto={[sí, no]} />`.
- **Excepción a propósito a la regla de colores de `CLAUDE.md`:** los botones de ajuste de tiempo
  de la ficha de la reserva son verdes los que suman y rojo el que resta, con los mismos tokens
  `--estado-verde` y `--estado-rojo`, aguados como la etiqueta. Fuera de esos dos lugares, los
  colores de estado no se usan, salvo en los bloques del calendario.
- **Otra excepción consciente: los bloques del calendario del panel** (día, semana, configuración)
  se pintan por estado: confirmada verde, pendiente naranja rayado, adelanto por revisar naranja lleno,
  bloqueo el negro de la tinta y libre el blanco. Los colores viven en un solo sitio, los tokens
  `--celda-confirmada`, `--celda-pendiente` y `--celda-bloqueo` de `src/routes/layout.css`, que
  usan las reglas de `.celda`. En el Resumen, "Lo que tienes que atender" muestra la fecha y hora
  en que el cliente separó (TODO: evaluar la hora en que escribió el número de Yape).
- **Portada y foto de perfil de la cancha** (`complejos.foto_portada` y `foto_perfil`): se suben en
  Perfil, primero la de perfil y después la de portada, solo el dueño (y el super desde su panel),
  con el bucket `FOTOS`. `src/lib/Recorte.svelte` muestra un marco con la proporción final
  (círculo 1:1 y 3:1) donde la foto se arrastra y se acerca con el deslizador, la rueda o el
  pellizco; nunca deja huecos. Al guardar, el navegador la recorta y la manda ya en 400 × 400 o
  1500 × 500, en WEBP (JPG si el navegador no escribe WEBP); la original no viaja. Sin JavaScript
  no se suben fotos (marcado como `shortcut:`). En la página pública la portada es 3:1 recortada al centro
  con `object-fit: cover`. Desde 48rem es un rectángulo redondeado de hasta 1100 px con la misma
  foto difuminada a los costados; en el celular va a todo el ancho y sin difuminado. Sin portada,
  la primera foto del local o la foto de muestra; sin foto de perfil, las iniciales.
- La página pública abre desde arriba: ya no baja sola a la hora actual. El botón del mapa se
  llama "Ubicación". Arriba van tres botones: "Reservar" en amarillo y primero (baja suave hasta
  "Horarios libres", con `scroll-margin-top`), y WhatsApp y Ubicación como secundarios; en el
  celular Reservar ocupa todo el ancho. En el panel, el bloque de la cuenta de la barra lleva a Perfil. El ajuste de
  Contraste de Configuración se quitó; las cookies viejas con ese valor se ignoran.
- Toko es el personaje de la marca. Cualquier ilustración nueva es él.

## 9. Base de datos: cómo se cambia sin romper

1. Se cambia `src/lib/server/db/schema.ts`.
2. `npx drizzle-kit generate --name <que-cambio>` crea el SQL en `drizzle/migraciones/`.
3. `npm run db:migrate` lo aplica en local. Las pruebas lo aplican solas sobre `reserva11_pruebas`.
4. En producción se corre el mismo `npm run db:migrate` con `DATABASE_URL` apuntando a Supabase.
   Drizzle anota qué migraciones ya aplicó y solo corre las nuevas, así que se puede seguir
   desarrollando en local y subir los cambios a Supabase cuando toque.

Columnas nuevas: siempre con valor por defecto o nulas, para que las filas viejas sigan valiendo.

## 10. Cuando algo se rompe

| Síntoma | Dónde mirar |
|---|---|
| Las pruebas de base fallan con "No hay base de pruebas" | `npm run db:start` |
| Error de columna que no existe | Falta `npm run db:migrate` |
| El panel rebota al login sin parar | Falta `SESSION_SECRET` en `.dev.vars` (`node drizzle/secreto.mjs`) |
| Las fotos no suben en local | Reiniciar `npm run dev` después de tocar `wrangler.jsonc` |
| Una reserva salió con un día corrido | Alguien armó un `Date` con zona; usar el texto de Lima |
| El adelanto sale raro | `adelantoDe()` y las columnas `porcentaje_adelanto`, `adelanto_fijo` de la cancha |
| Un dueño no puede entrar | `admins.activo`, `bloqueado_hasta`, y `complejos.activo` de su cancha |
| "Rango inválido" al dibujar una reserva | Se usó `bloquesEntre()` con un fin a y cuarto; va `bloquesOcupados()` |
| La página de una cancha no muestra horarios | Le falta WhatsApp, canchas o tarifas (`faltantes()`) |
| "Ese enlace o ese prefijo ya los usa otra cancha" | `complejos.slug` y `complejos.prefijo` son únicos |
| Un jugador no encuentra su código viejo | Debe empezar con `R11-`; `codigosPosibles()` |
| Un encargado ve algo del negocio | Esa ruta no llama a `soloDuenio()` |
| Se ven datos de otra cancha | Una consulta sin filtro por `complejo_id` |
| `db:reset` dice que las fotos están en uso | Cerrar `npm run dev` y volver a correrlo |
| `db:seed` dice "Falta SEED_..." | Poner `SEED_SUPER_PASS` y `SEED_TOKO_PASS` en `.dev.vars`, 10 caracteres o más |

Las pruebas (`npm test`) cubren precio, tiempo, estados, sesión, cuentas, adelanto, códigos con
prefijo, alta de cancha, ajuste de tiempo y la doble reserva contra la base real. `npm run check` revisa tipos y plantillas. Las dos deben pasar antes
de cada commit.

## 11. Decisiones que conviene recordar

- La base pasó de D1 a Postgres (1 de diciembre de 2026) por transacciones reales y reportes.
- Cada cancha vive en una ruta, no en un subdominio: no necesita DNS comodín.
- Las canchas se nombran por tamaño, no por formato, y son tres (`src/lib/dominio/tamano.ts`):
  pequeña (5v5, 25 a 40 m por 15 a 20 m), mediana (6v6 a 8v8, 45 a 65 m por 25 a 45 m) y grande
  (9v9 a 11v11, 70 a 105 m por 45 a 68 m). "Media grande" se quitó en la migración 0011: la cancha
  suelta de 7 pasó a mediana y dos canchas juntas pasan a grande.
- El calendario del jugador va por días, no por canchas; se elige la cancha después de la hora.
- Las fotos van a R2, no a Cloudinary como decía el plan original.
- El encargado ve los montos de cada reserva (revisa el Yape y cobra), pero no el Resumen de la
  web ni el negocio.
- Configuración (tema, tamaño de texto) es de cada cuenta, no de la cancha.
- El prefijo va en la cancha y no en la cuenta: dos canchas no se pelean por el mismo "carlos" y el
  código de reserva dice de qué cancha es.
- El ajuste de tiempo guarda el fin exacto (a y cuarto) pero ocupa bloques de 30: así no se toca
  `reserva_bloques` ni su índice, y la cuadrícula sigue siendo de media hora.
- La consulta por código no cuenta intentos: con 32^6 combinaciones no vale la pena todavía.
- Los atajos con límite conocido están en el código como `shortcut: <límite>, <cuándo mejorar>`.
  Para verlos todos: `grep -rn "shortcut:" src`.
