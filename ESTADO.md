# Estado de Reserva11

Revisión del 8 de diciembre de 2026, sobre `R11-v1.10`.
Fuentes: `PLANIFICACION.md`, `assets-fv/documentos/plan-reserva11.md` (plan SaaS),
`assets-fv/documentos/DOCUMENTACION.md` (antes `NOTAS-DEL-SISTEMA.md`), el historial de git y el
código. Lo pendiente a largo plazo está en `assets-fv/documentos/FUTURO.md`.

Comprobado: `svelte-check` sin errores y las 163 pruebas pasan, incluidas las de base de datos.

## Hecho en v1.10

- Adelanto configurable en Canchas: porcentaje de 10% a 50% de 5 en 5, o monto fijo.
- Máximo 2 encargados activos por cancha.
- El super puede suspender y reactivar una cancha: se cierran su web y su panel.
- Ingreso: 3 intentos fallidos cierran la cuenta 15 minutos. Se arregló que un fallo durante el
  cierre lo levantaba.

## Terminado

Siguiendo el orden de trabajo del plan SaaS (sección 10):

| # | Bloque | Estado | Dónde |
|---|---|---|---|
| 1 | Mudanza de D1 a Postgres | Hecho | `3cc2a21`, `drizzle/`, clúster local en `.postgres` |
| 2 | Roles y usuarios | Hecho | `v0.4`, `v0.6`, `v1.8`: `super`, `duenio`, `encargado`, clave temporal, límite de intentos, registro de actividad |
| 3 | Configuración desde la web | A medias (ver abajo) | Mi página, Canchas, Perfil, Configuración |
| 4 | Portada con animación | Hecho | `v0.7`, `v0.8`, `v1.9`: Toko a pantalla completa, `/planes`, `/como-reservar` |
| 5 | Reportes | Hecho | `v1.6`: Análisis por rango, Clientes, cobro del saldo; `/admin/complejos` con el resumen SaaS del mes |
| 6 | Salir a producción | No empezado | Ver "Siguiente paso" |

Lo que ya hace el producto:

- **Jugador** (`/[complejo]`): perfil de la cancha con fotos, mapa, reglas y servicios; calendario
  por días con bloques de 30 min, media hora en diagonal, libre/ocupado; elegir tamaño de cancha;
  reserva separada que vence a los 15 min; código de operación de Yape; consulta por código;
  boleta en la misma página al confirmarse; constancia para compartir.
- **Panel del dueño/encargado** (`/admin`): Resumen, reservas del día, semana e historial;
  confirmar, rechazar, reserva manual, bloqueo, alargar, no llegó, cancelar, cobrar saldo;
  canchas y franjas de tarifa; Mi página (textos, WhatsApp, mapa, hasta 3 fotos en R2);
  encargados; registro de actividad; Mi cuenta y Configuración (tema, tamaño de texto).
- **Super** (`/admin/complejos`): ver todas las canchas con sus reservas cobrables del mes, entrar a
  cualquier panel, crear dueños, restablecer su clave, activar o desactivar.
- **Regla de oro garantizada en la base**: la doble reserva la impide el índice único parcial
  `ux_bloque_activo`.

## A medias

1. **Configuración del complejo desde la web (bloque 3).** El adelanto ya se configura. El
   horario de atención y los minutos de tolerancia y retención solo se cambian en la base. El logo y los colores propios no existen (`schema.ts:42`, sin columna
   `tema`).
2. **Alta de un complejo nuevo.** Decidido: se hace a mano en la base y luego el super le crea el
   dueño desde `/admin/complejos`. Al hacerlo desde el
   panel hay que validar que el slug no choque con rutas (`admin`, `planes`, `fotos`,
   `como-reservar`).
3. **Grupos de canchas grandes** (3 + 4 = media grande) solo se arman en la semilla
   (`src/lib/server/canchas.ts:30`).
4. **Prueba gratis de 14 días y feriados**: decidido que son manuales.

Hay 27 comentarios `shortcut:` en el código con límites conocidos; los que más pesan para
producción:

- `src/lib/server/db/index.ts:10`: una conexión por petición; falta Hyperdrive.
- `src/routes/[complejo]/reserva/+page.server.ts:22`: la consulta por código no cuenta intentos.
- El freno de intentos del ingreso es por cuenta; falta la regla de Cloudflare sobre `/admin/login`.
- `src/routes/admin/(panel)/mi-pagina/+page.server.ts:123`: las fotos se aceptan por el tipo que
  dice el navegador, sin revisar bytes ni redimensionar.
- `src/lib/server/sesion.ts:3`: sin revocación por sesión.

## Desfases entre documentos

- `PLANIFICACION.md` sigue hablando de D1, 30 min de retención, Vercel e `intigol.pe` en varias
  partes; lo vigente es Postgres, 15 min, Cloudflare y `reserva11.com` (plan SaaS, sección 13).
- El plan SaaS dice fotos en Cloudinary; se hizo con R2 (`FOTOS`).
- El plan SaaS deja fuera las reservas que se repiten; `FUTURO.md` la pone primera en ideas. Es
  una decisión pendiente, no un error.

## Siguiente paso

Decidido con Flavio: primero se termina la web en local y Supabase se conecta al final, junto con
el despliegue. El bucket R2 y el proyecto `Reserva11-DB` ya existen; el dominio se compra al final.

1. Seguir cerrando la web local: horario, tolerancia y retención desde el panel si hacen falta, y
   una pasada completa en celular (reservar, yapear, confirmar, boleta, no llegó).
2. Primer despliegue en el subdominio gratis de Cloudflare (`workers.dev`): Hyperdrive hacia
   Supabase, `DATABASE_URL` y `SESSION_SECRET` como secretos, `npm run db:migrate` contra
   Supabase y datos reales de Toto Gol en lugar de la semilla.
3. Regla de límite de peticiones en Cloudflare para `/admin/login` y la consulta por código.
4. Comprar `reserva11.com` y apuntarlo.
