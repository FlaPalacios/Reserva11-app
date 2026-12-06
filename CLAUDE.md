# Reserva11

Web móvil de reserva de canchas de fútbol. Piloto: Toto Gol, Cusco. El alcance, los flujos, las entidades y el orden de desarrollo están en `PLANIFICACION.md`; léelo antes de construir y no lo repitas aquí.

## Reglas

- Responde y escribe la interfaz en español de Perú. Sin emojis en la web ni en el código. Sin textos genéricos de plantilla.
- Paleta: amarillo `#FFE01B`, gris claro `#F0F0F0`, café oscuro `#292424` (usar en degradés), negro `#171717`, blanco `#FFFFFF` y rojo `#B3261E` (solo para "ocupado" en el calendario del jugador). Los bloques libres del calendario del jugador usan `#EDEDED` y `#D1D1D1` al pasar el mouse. La etiqueta de estado del panel, y solo ella, usa verde `#22C55E`, naranja `#F97316` y rojo `#EF4444`, aguados contra el papel. Define los colores como tokens en `:root` y no inventes otros.
- El personaje anime de la marca se llama Toko. Es el jugador que aparece en la landing y en la
  pista del número de operación; cualquier ilustración nueva de la marca es él.
- Antes de escribir cualquier interfaz nueva, carga la skill `frontend-design`.
- Antes de cerrar cada bloque de trabajo, ejecuta el agente `revisor-codigo` (`.claude/agents/revisor-codigo.md`) y aplica lo que señale.
- Código mínimo que resuelva el caso completo. Sin abstracciones, opciones ni "para después". Si algo queda como atajo, déjalo marcado con un comentario `shortcut: <límite>, <cuándo mejorar>`.
- Toda regla de negocio (precio, estados, solapamiento, retención) vive en la base de datos o en un módulo compartido, nunca duplicada en componentes.
- Zona horaria fija `America/Lima`. Dinero en soles con dos decimales, guardado como entero en céntimos.
- Nunca exponer nombre ni teléfono del jugador en rutas públicas.
- Seguridad avanzada, pasarelas, WhatsApp API y multi-complejo real quedan fuera hasta terminar el MVP.
- Cada cambio o fase importante se cierra con un commit `R11-v0.x [cambio que se hizo]` en
  https://github.com/FlaPalacios/Reserva11-app.git, subiendo hasta llegar a la v1.0.

## Stack

SvelteKit (Svelte 5, TypeScript) + Tailwind, desplegado en Cloudflare Workers. Base de datos PostgreSQL con Drizzle: en local un clúster propio del proyecto en `.postgres`, en producción Supabase. Login con cookie firmada, entrando con usuario o correo, y tres roles en la tabla `admins`: `duenio`, que administra su cancha; `encargado`, que atiende esa misma cancha y no ve el negocio (lo cierra `soloDuenio` en el servidor, no el menú); y `super`, la cuenta de Reserva11, que ve todas las canchas en `/admin/complejos` y entra al panel de cualquiera. Sin registro público: el super crea dueños y el dueño crea encargados, con clave temporal que se cambia al primer ingreso. Lo que toca plata o reservas se anota en `registros`, que solo lee el dueño. Las fotos del local van a un bucket R2 de
Cloudflare (binding `FOTOS`) y las sirve la ruta `/fotos/[clave]`. Sin Realtime en el MVP. Pruebas
con Vitest y datos simulados.

## Carpetas

- `assets-fv/` material fuente de Flavio, ordenado en `logo/`, `imagenes/`, `documentos/` y
  `referencias/`, con su propio `LEEME.md`. El código nunca lee de ahí: lo que la web usa vive
  recortado y comprimido en `src/lib/assets` y `static`.
- `drizzle/` migraciones SQL generadas y semilla.
- `src/lib/server/` base de datos y lógica de negocio. `src/lib/dominio/` reglas puras (precio, bloques, estados) con sus tests al lado.
- `src/routes/` páginas.

## Notas técnicas

- Los bindings y variables de Cloudflare se leen con `import { env } from 'cloudflare:workers'` (adaptador 8), no con `event.platform`. La conexión llega en `DATABASE_URL`.
- Los imports con alias llevan extensión: `#lib/dominio/precio.ts`.
- Instalar dependencias con `npm install --legacy-peer-deps`; sin el flag npm falla con estas versiones.
- Probar en local: `npm run db:start`, `npm run db:reset` y luego `npm run dev`. Admin de prueba en `drizzle/seed.mjs`.
- Las pruebas de `reservas.db.test.ts` corren contra la base local; sin ella fallan con la instrucción de levantarla.
- La sesión del admin necesita `SESSION_SECRET`: en local lo crea `node drizzle/secreto.mjs` en `.dev.vars`; en producción se carga con `wrangler secret put SESSION_SECRET`.
- Las fotos del local se suben desde `/admin/perfil` y la base guarda solo su clave. En local las
  guarda miniflare dentro de `.wrangler`; al tocar `wrangler.jsonc` hay que reiniciar el dev para
  que el binding exista, y `npm run db:reset` borra las claves pero no los archivos.
- La boleta es la misma página pública `/[complejo]/reserva/[codigo]` cuando la reserva está confirmada; no hay ruta `/boleta` aparte.
