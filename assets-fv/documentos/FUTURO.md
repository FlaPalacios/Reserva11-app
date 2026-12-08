# Lo que queda para después

Lo que se decidió no construir todavía, en el orden en que parece que va a tocar. Al hacer algo de
aquí, se borra de esta lista y se anota la decisión en `DOCUMENTACION.md`.

Última revisión: 8 de diciembre de 2026.

## Para salir a producción

Va al final, cuando la web local esté cerrada.

- **Conectar Supabase** (`Reserva11-DB`). Hyperdrive en `wrangler.jsonc`, `DATABASE_URL` y
  `SESSION_SECRET` como secretos, `npm run db:migrate` contra Supabase y cargar los datos reales
  de Toto Gol en lugar de la semilla. Hoy hay una conexión por petición
  (`src/lib/server/db/index.ts`); con Hyperdrive deja de pesar.
- **Primer despliegue en el subdominio gratis de Cloudflare** (`reserva11.<cuenta>.workers.dev`),
  con el bucket R2 que ya existe.
- **Comprar `reserva11.com`** y apuntarlo, al final.
- **Regla de rate limiting de Cloudflare** sobre `/admin/login` y sobre la consulta por código
  (`/[complejo]/reserva`). El freno de intentos actual es por cuenta, no por quien prueba.
- **Revisar las fotos que se suben.** Hoy se confía en el tipo que declara el navegador, sin mirar
  los bytes ni redimensionar.

## Seguridad y registros

- Sistema para ver y manejar los ingresos fallidos y los cierres de cuentas (logs de seguridad).
- Sesiones en tabla, para cerrar una sesión puntual sin rotar `SESSION_SECRET` y para que cambiar
  la clave corte las sesiones abiertas.
- Escribir el registro de actividad en la misma transacción que la acción: hoy, si la base falla
  justo ahí, se pierde esa línea.
- Usuarios de Postgres por rol (RLS), si alguna vez entran más personas a tocar la base.

## Panel interno (super)

- Alta de una cancha desde `/admin/complejos`, validando que el slug no choque con una ruta. Hoy
  se hace a mano en la base y así se queda por ahora.
- Fecha de alta en `complejos` y aviso en el Resumen cuando se acerca el fin de los 14 días de
  prueba. Hoy se controla a mano.
- Cuánto debe cada cancha en soles, no solo cuántas reservas cobrables tuvo.
- Un dueño con dos locales en una sola cuenta. Hoy necesita dos.

## Configuración de la cancha

- Horario de atención, minutos de tolerancia y minutos de retención desde el panel. Las columnas
  existen; hoy se cambian en la base.
- Armar y deshacer grupos de cancha grande (la 3 con la 4) desde el panel.
- Archivar una cancha que dejó de alquilarse sin perder su historial.
- Logo y colores propios por cancha (columna `tema`).
- Tabla de feriados, si el dueño quiere cobrarlos como fin de semana. Hoy son manuales.
- Tarifas por temporada o por evento: precio de campeonato, recargo por luz.

## Para el jugador y el dueño

- **Reservas que se repiten.** El equipo de todos los martes a las 20:00. Reserva madre con sus
  hijas, y la regla de qué pasa cuando una semana cae feriado.
- **Aviso por WhatsApp automático.** Recordatorio del día anterior y boleta al confirmar, con la
  API de WhatsApp Business. Cuesta por mensaje y pide aprobar plantillas de Meta.
- **Pago con pasarela** (Izipay, Culqi o Mercado Pago). El adelanto se confirma solo. Cada cancha
  con su propia cuenta para que la plata caiga en la suya. El código ya separa adelanto y saldo.
- Lista de espera: si un horario está ocupado, el jugador deja su número y le avisan si se cae.
- Marca para no aceptarle reservas por la web a un jugador que no llega.
- Caja del día: efectivo, Yape y lo que quedó debiendo, para cuadrar con el cajón.
- Exportar Análisis e Historial a Excel para el contador.
- Paginar Clientes (hoy los 200 más recientes) y el Registro (hoy los 300 más nuevos del rango).
- Ofrecer horarios que empiezan en y media cuando la hora entera está libre.
- Corregir el monto de una reserva que ya se jugó; hoy se arregla a mano en la base.

## Lo que no se va a hacer

Escrito para no discutirlo otra vez: app nativa, buscador o mapa de canchas (no somos
marketplace), cuentas de jugador, reseñas, chat y facturación electrónica ante SUNAT.
