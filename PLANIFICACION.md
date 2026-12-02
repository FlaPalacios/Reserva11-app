# Reserva11 - Planificación del MVP

Piloto: Toto Gol Soccer Club (Camino Real, Cusco). Fecha: 2026-11-16. Meta: piloto funcionando en una semana, construido por una persona con Claude Code.

## 1. Resumen

Reserva11 es una web móvil para reservar canchas de fútbol. Resuelve un problema vivido como jugador: las canchas no contestan el WhatsApp, no se sabe qué horarios están libres ni cuánto cuestan. El competidor real es el WhatsApp y el cuaderno del dueño.

El piloto se hace gratis con Toto Gol para validar el flujo y conseguir el primer caso de éxito. La base de datos nace multi-complejo (columna `complejo_id` en todo) para no rehacer nada si se convierte en SaaS, pero el MVP no tiene panel para crear complejos: la configuración de Toto Gol se carga por semilla.

## 2. Datos del piloto (Toto Gol)

- Horario: 9:00 a 23:00 todos los días.
- Canchas: 1 y 2 son de 5v5 y van por su cuenta. 3 y 4 son las dos mitades del 7v7. "Cancha grande" = 3 y 4 reservadas juntas en una sola acción con tarifa de grande, y es el 7v7 completo.
- Reserva con 50% de adelanto por Yape. Saldo al llegar. Tolerancia de 15 minutos, luego se pierde el adelanto.
- Tarifas por hora:

| Franja | Lun-Vie media | Lun-Vie grande | Sáb-Dom-Feriado media | Sáb-Dom-Feriado grande |
|---|---|---|---|---|
| 9:00-14:00 | 30 | 60 | 40 | 80 |
| 14:00-17:00 | 40 | 80 | 40 | 80 |
| 17:00-23:00 | 50 | 100 | 50 | 100 |

- Boleta física numerada (ej. 000881) con: nombre, teléfono, fecha de reserva, hora inicio y fin, cancha, a cuenta, saldo, total, tipo (fútbol, vóley, evento).
- Feriados: pendiente de confirmar con el dueño. Por ahora se tratan como fin de semana y se cargan a mano en una lista.

## 3. Usuarios y roles

| Rol | Acceso | Qué hace |
|---|---|---|
| Jugador | Sin cuenta. Solo nombre y número de WhatsApp. | Ve disponibilidad y precios, reserva, paga por WhatsApp. |
| Dueño | Una cuenta por cancha con login (email y contraseña). | Confirma o rechaza, reserva manual, bloquea, extiende, marca no llegó, cancela. Solo en su cancha. |
| Super | La cuenta de Reserva11, sin cancha propia. | Ve todas las canchas con sus reservas cobrables del mes y entra al panel de cualquiera para dar soporte. |

No se pide ningún otro dato del jugador. El nombre y el número son datos personales (Ley 29733): se muestra un aviso de privacidad de una línea en el formulario y los datos se usan solo para la reserva.

## 4. Flujos

### 4.1 Jugador reserva

1. Entra a `intigol.pe/totogol` (ruta por complejo; subdominios quedan para después porque requieren DNS comodín).
2. Ve la cuadrícula del día: canchas en columnas, bloques de 30 minutos en filas. Colores: libre, ocupado, pendiente de pago, bloqueado. Arriba, un plano simple del complejo para ubicar las canchas. Cambia de día con flechas o calendario.
3. Toca un bloque libre, elige duración (mínimo 1 hora, pasos de 30 minutos) y, si eligió 3 o 4, puede marcar "cancha grande". El sistema muestra el precio calculado bloque a bloque y el adelanto (50%).
4. Escribe nombre y WhatsApp. Acepta el aviso de privacidad. Confirma.
5. El sistema crea la reserva en estado `pendiente` con un código (ej. R11-0881) y la retiene 30 minutos. Muestra una pantalla con el resumen, el monto del adelanto y un botón "Pagar por WhatsApp" que abre `wa.me` con el mensaje ya escrito:

   > Hola, quiero reservar la cancha 1 el sáb 22/11 de 12:00 a 14:00. Código R11-0881. Adelanto S/ 40.00. Adjunto mi Yape.

6. El jugador envía la captura de Yape por WhatsApp. No se sube nada a la web.
7. Si el admin no confirma en 30 minutos, la reserva expira y el bloque vuelve a libre. Decisión: se usan 30 minutos y no 15 porque la confirmación depende del admin, no del jugador; con 15 un jugador que ya pagó podría perder el horario mientras el admin revisa. El admin puede recuperar una reserva expirada si el bloque sigue libre.

### 4.2 Admin confirma

1. Entra al panel. Ve la lista de pendientes ordenada por tiempo restante, con nombre, teléfono, cancha, horario y monto esperado.
2. Compara monto y número de operación contra su app de Yape. Toca "Confirmar" (opcionalmente anota el número de operación) o "Rechazar" con motivo.
3. Al confirmar, el sistema asigna el número de boleta correlativo y muestra la boleta en la misma página de la reserva (`/totogol/reserva/R11-0881`), sin nombre ni teléfono. El admin la comparte por WhatsApp como enlace o captura. Sin PDF en el MVP.

### 4.3 Otras acciones del admin

- Reserva manual: para llamadas o presencial. Mismo formulario, nace confirmada, permite marcar "pagó en efectivo".
- Bloqueo: rango de horas y canchas sin cliente (mantenimiento, torneo, vóley, evento). Se guarda como reserva con estado `bloqueo`.
- Extender: desde una reserva confirmada, muestra cuánto puede alargar antes de la siguiente reserva, suma el monto al saldo. Cubre el caso frecuente de "una hora más".
- No llegó: pasada la tolerancia, el admin toca "No llegó". La reserva pasa a `no_show`, se conserva el registro y el adelanto, y la cancha vuelve a libre desde ese momento. Decisión: no se libera sola porque a veces llegan tarde y el dueño decide; el botón deja la decisión en él y mantiene el historial.
- Cancelar: solo el admin, cuando el jugador escribe por WhatsApp. La web muestra una línea: "Para cancelar escribe al WhatsApp de la cancha". Estado `cancelada`, motivo opcional.

### 4.4 Estados de una reserva

- `pendiente` pasa a `confirmada`, `expirada` o `rechazada`.
- `confirmada` pasa a `no_show` o `cancelada`.
- `bloqueo`: sin cliente, creado por el admin.

Ocupan la cuadrícula: `pendiente` (no vencida), `confirmada`, `bloqueo`. El resto no ocupa.

## 5. Alcance

### Dentro del MVP

- Cuadrícula pública por día con precios visibles.
- Reserva sin cuenta, cálculo de precio por bloque y franja, adelanto 50%.
- Retención de 30 minutos y expiración automática.
- Mensaje prellenado a WhatsApp.
- Panel admin con login: pendientes, confirmar, rechazar, reserva manual, bloqueo, extender, no llegó, cancelar.
- Boleta digital con número correlativo.
- Calendario diario y semanal en el admin.
- Imposibilidad de doble reserva garantizada en la base de datos.
- Configuración del complejo en base de datos: nombre, logo, colores, canchas, tarifas, horario, WhatsApp, tolerancia, minutos de retención.

### Fuera del MVP (después)

- Cuentas de jugador, historial, reservas fijas semanales.
- Subida de captura en la web, pasarela de pagos (Culqi, Niubiz, Izipay), centavos únicos por reserva.
- API oficial de WhatsApp, bot con IA, recordatorios automáticos.
- Reportes de ingresos, exportación.
- Panel para crear y personalizar otros complejos, subdominios por complejo.
- Comprobantes electrónicos SUNAT, otros deportes como módulo propio.
- Tiempo real con websockets: la cuadrícula se refresca al cargar y al volver a la pestaña; suficiente para una cancha.

## 6. Requerimientos no funcionales

- Web móvil primero (PWA instalable, sin app nativa). Debe verse bien en un celular gama media con 3G.
- Idioma: español de Perú. Moneda: soles con dos decimales. Zona horaria fija: America/Lima.
- Sin emojis ni estética genérica. Paleta Mailchimp (ver CLAUDE.md).
- Seguridad mínima: login del admin con sesión segura, políticas de fila (RLS) para que el público solo lea disponibilidad y nunca nombres ni teléfonos, validación de todo lo que entra por formulario en el servidor.
- Aviso de privacidad (Ley 29733). Los teléfonos no se exponen en ninguna página pública.
- Costo de infraestructura del piloto: cero (planes gratuitos).

## 7. Stack

Restricción del usuario: el deploy es en Cloudflare. Opciones evaluadas para una persona, una semana, costo cero y futuro SaaS:

| Opción | A favor | En contra |
|---|---|---|
| SvelteKit + Cloudflare Workers + D1 + Drizzle | Todo en un proveedor, soporte oficial de Cloudflare, muy ligero en el celular, plan gratuito amplio, se diferencia del Next.js genérico. | D1 es SQLite: sin tipos de rango ni zona horaria nativa; se compensa en el modelo. |
| Next.js en Cloudflare (OpenNext) + Supabase | Lo que más conoce la IA. | Dos proveedores, adaptador con fricción, más pesado. |
| Astro + Hono + D1 | Muy ligero. | Dos frameworks para una app con mucha interacción; más código de pegamento. |

Recomendación: SvelteKit (Svelte 5, TypeScript) + Tailwind + Cloudflare Workers + D1 + Drizzle. Login del admin con cookie firmada (hay una sola cuenta); cuando haya más complejos se pasa a tabla de sesiones sin tocar el resto.

Cambio del 2026-12-01: la base pasó de D1 a PostgreSQL al abrir el SaaS. D1 no tiene transacciones de verdad y limita a 100 los parámetros por consulta, dos cosas que molestaban con dinero y reportes de por medio. El resto del stack no cambió. La sección 11 lo explica.

Decisiones concretas:

- La doble reserva se evita en la base de datos con una tabla `reserva_bloques` (una fila por cancha y bloque de 30 minutos) y un índice único parcial sobre (cancha_id, inicio) para filas activas. Dos reservas que compartan un bloque no pueden existir; funciona en SQLite y en Postgres.
- La reserva y sus bloques se insertan en una sola transacción.
- El precio se calcula en un módulo puro compartido (`src/lib/dominio`) con tests; servidor y boleta usan la misma función.
- La expiración de pendientes no necesita cron: toda escritura sobre reservas (crear, confirmar, bloquear) abre su transacción con un `UPDATE` que marca `expirada` las pendientes vencidas del complejo y desactiva sus bloques. La cuadrícula también ignora pendientes vencidas al leer. "Recuperar expirada" reactiva sus bloques; si otro ya los tomó, el índice único lo rechaza y el admin lo ve.
- Sin políticas de fila: las consultas de rutas públicas seleccionan columnas explícitas y nunca nombre ni teléfono.
- Fechas guardadas como texto ISO en hora de Lima (`2026-11-22T12:00`), sin zona; el servidor convierte con `America/Lima` fijo.

## 8. Entidades

| Tabla | Campos clave |
|---|---|
| complejos | id, slug, nombre, whatsapp, direccion, hora_apertura, hora_cierre, minutos_retencion, minutos_tolerancia, porcentaje_adelanto, siguiente_boleta, tema (json: logo, colores) |
| canchas | id, complejo_id, numero, nombre, grupo_grande (texto nulo; "Cancha grande" en la 3 y la 4), orden |
| tarifas | id, complejo_id, tipo_dia (semana, finde), hora_inicio, hora_fin, precio_media, precio_grande (céntimos) |
| reservas | id, complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, nota, creada_en, confirmada_en |
| reserva_bloques | reserva_id, cancha_id, inicio, activa. Índice único parcial (cancha_id, inicio) donde activa = 1. |
| admins | id, complejo_id, email, hash de contraseña. Sesión en cookie firmada. |

Feriados: fuera del MVP por decisión del usuario; `tipo_dia` solo distingue lunes a viernes de sábado y domingo.

## 9. Módulos y rutas

- `/[complejo]` cuadrícula pública y flujo de reserva.
- `/[complejo]/reserva/[codigo]` resumen y botón de WhatsApp.
- La boleta digital es la página de reserva en estado confirmada.
- `/admin/login`, `/admin` (pendientes y día), `/admin/semana`, `/admin/reserva/[id]`.
- Lógica compartida: cálculo de precio, generación de código, estados.

## 10. Orden de desarrollo (una semana)

| Día | Entregable |
|---|---|
| 1 | Proyecto Next.js, Supabase, esquema SQL con restricción de exclusión, función de precio, semilla de Toto Gol. Prueba: dos reservas solapadas fallan. |
| 2 | Cuadrícula pública, selección de bloque y duración, cálculo de precio, formulario, creación de pendiente, pantalla con WhatsApp. |
| 3 | Login admin, lista de pendientes, confirmar y rechazar, numeración y página de boleta. |
| 4 | Reserva manual, bloqueos, extender, no llegó, cancelar, vista semanal. |
| 5 | Diseño con la skill frontend-design, plano del complejo, PWA, pulido móvil. Revisión de código con el agente revisor. |
| 6 | Deploy en Vercel, pruebas con casos reales (cruce de franja, grande contra 3 y 4, expiración). |
| 7 | Margen y demo preparada para el dueño. |

## 11. Modelo de SaaS

Decidido el 2026-12-01, cuando el proyecto pasó a llamarse Reserva11.

- Cada complejo vive en una ruta, `reserva11.com/totogol`, no en un subdominio. Es lo que ya hace el código y no necesita DNS comodín ni certificados por cliente.
- Al dueño de la cancha se le cobra de una de dos formas, a fin de mes: una comisión por reserva o un monto fijo mensual (del orden de 70 soles) sin importar cuántas sean. Ambas necesitan el mismo dato.
- Ese dato es `reservas.origen`. Vale `web` cuando la hizo el jugador solo y `admin` cuando la anotó la cancha. Solo las de la web entran en el cobro, y solo las que llegaron a jugarse: estado `confirmada` o `no_show`. Una pendiente, vencida, rechazada o cancelada no se cobra. La columna nace con `admin` por defecto para que una fila insertada sin decirlo nunca cobre de más.
- El mes se cuenta por la fecha de juego (`inicio`), no por la fecha en que se reservó.
- Sin equipos fijos ni reservas repetidas: el equipo que juega todos los martes reserva cada vez, o lo anota el dueño desde su panel.
- Formatos de cancha: `5v5`, `7v7` y `11v11`, en `canchas.formato`. Un grupo de canchas que se alquila junto lleva además `formato_grande`, porque dos mitades de 5v5 arman un 7v7.
- El panel se mantiene simple. Reportes de ocupación por hora y día quedan para una segunda etapa.

## 12. Riesgos y alertas

- Aún no se habló con el dueño. El piloto puede chocar con reglas que no están en la boleta (descuentos, horarios de limpieza, clientes fijos). Mostrar la demo lo antes posible.
- Adopción: si al señor que atiende le toma más tiempo que el cuaderno, lo abandona. El panel debe resolver cada caso en uno o dos toques.
- Retención de 30 minutos: un jugador que pagó puede perder el bloque si el admin no mira el panel. Mitigación: el admin puede recuperar expiradas; a futuro, notificación al admin.
- Capturas de Yape falsas: el admin compara contra su app. Los centavos únicos quedan como mejora si aparece el problema.
- Feriados y cambios de tarifa: viven en la base de datos, no en el código.
- Datos personales: solo nombre y teléfono, nunca públicos, con aviso de privacidad.
- Camino a SaaS: la ruta por `slug` y el `complejo_id` en todas las tablas bastan por ahora; el panel de configuración se agrega sin tocar el modelo.
- Con varios complejos, una consulta que olvide filtrar por `complejo_id` filtra los clientes de un negocio a otro. El complejo sale siempre de la cookie firmada, nunca de la URL.
- El cobro depende de `reservas.origen`. Cualquier escritura que lo pise después de creada la reserva cobra mal. No se toca fuera de la inserción.
