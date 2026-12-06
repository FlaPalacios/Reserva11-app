# Notas del sistema

Lo que hay que tener en cuenta de Reserva11 y lo que quedó para después. No es documentación del
código: para eso están `CLAUDE.md` y `PLANIFICACION.md`. Esto es la libreta: decisiones que se
tomaron por algo, límites que conviene recordar, e ideas que todavía no se construyen.

Última revisión: 5 de diciembre de 2026, al empezar la Fase 7.

## Decisiones que conviene recordar

**La plata se guarda en céntimos, como número entero.** S/ 50.00 son 5000. Nunca con decimales:
los decimales de punto flotante pierden céntimos al sumar. `soles()` los muestra.

**Todo el tiempo es texto de Lima, nunca un objeto Date con zona.** Las fechas viajan como
`'2026-12-05T20:00'`. En cuanto se construye un `Date` con la zona del servidor, Cloudflare (que
corre en UTC) corre un día las reservas de la noche. Si algo necesita la hora de ahora, es
`ahoraLima()`.

**El cliente no es una tabla, es un celular.** La persona que reserva se identifica por su número
normalizado. El nombre cambia de una reserva a otra ("Rosa", "Rosa Ccahuana", "la señora Rosa"),
así que el nombre es un dato y el número es la identidad. Si algún día hace falta un cliente de
verdad (notas del dueño, lista negra, saldo a favor), ahí recién se crea la tabla.

**Nunca sale el nombre ni el celular del jugador en una ruta pública.** La boleta pública muestra
la reserva, no a quién pertenece. Lo mismo el calendario: un bloque ocupado dice "ocupado" y nada
más.

**Una reserva que nadie fue a jugar (`no_show`) sí ocupó la cancha.** Cuenta como alquilada y el
adelanto se queda en el local, pero el saldo ya no se cobra: no entra en "falta cobrar" ni se
factura entero.

**El rojo del calendario es solo para "ocupado" en la vista del jugador.** No se usa para alertas
ni para errores en el panel. Los avisos del panel van con el amarillo de la marca.

**La doble reserva la impide la base, no el código.** Hay un índice único parcial
(`ux_bloque_activo`) sobre los bloques de reservas activas. Si alguna vez se cambia la forma de
guardar los bloques, ese índice es lo primero que hay que conservar.

## Límites conocidos

- **Sin RLS.** La aplicación entra a Postgres como dueña de la base, así que la separación entre
  canchas y entre roles vive en el servidor (`contexto`, `soloSuper`, `soloDuenio`) más los
  `CHECK` de las tablas. Separarlo de verdad pediría un usuario de Postgres por rol. Mientras
  tanto, cualquier consulta nueva tiene que filtrar por `complejo_id` a mano.
- **Clientes muestra los 200 más recientes.** Cuando una cancha pase de ahí, toca paginar.
- **Sin Realtime.** Si el dueño tiene el panel abierto y entra una reserva, la ve al recargar.
- **Los feriados se cobran como día de semana.** No hay tabla de feriados.
- **El slug de una cancha no puede repetir el nombre de una ruta.** La web de la cancha cuelga de
  la raíz (`/totogol`), así que una cancha con slug `planes`, `admin`, `como-reservar` o `fotos`
  quedaría tapada por esas páginas. Hoy los slugs se cargan a mano y no hay lista de prohibidos;
  cuando el super pueda crear canchas desde el panel, hay que validarlo ahí.
- **Las fotos en local las guarda miniflare dentro de `.wrangler`.** `npm run db:reset` borra las
  claves de la base pero no los archivos.

## Ideas que todavía no se construyen

Están ordenadas por lo que más parece que va a pedirse primero.

**Reservas que se repiten.** El equipo que juega todos los martes a las 20:00. Hoy hay que
anotarlo semana por semana. Sería una reserva madre con sus hijas, y la regla de qué pasa cuando
una semana cae feriado.

**Aviso por WhatsApp automático.** Hoy el dueño escribe desde el enlace de cada reserva. Con la
API de WhatsApp Business saldría solo el recordatorio del día anterior y la boleta al confirmar.
Cuesta plata por mensaje y pide aprobación de plantillas de Meta; va después del MVP.

**Pago con pasarela.** Yape manual funciona para el piloto pero no escala: alguien tiene que mirar
cada captura. Con Izipay o Culqi el adelanto se confirma solo. El código ya separa adelanto y
saldo, así que el cambio es el paso de la confirmación.

**Lista de espera.** Si un horario está ocupado, el jugador deja su número y le avisan si se cae.

**Calificación del jugador.** El dueño ya ve cuántas veces no llegó cada cliente. El paso
siguiente sería una marca para no aceptarle reservas por la web.

**Más de una cancha por dueño en serio.** Hoy el super ve todas las canchas y entra a cada panel.
Un dueño con dos locales todavía necesita dos cuentas.

**Tarifas por temporada o por evento.** Hoy la tarifa es por tipo de día y franja horaria. Faltan
el precio de campeonato y el recargo por luz.

**Caja del día.** Un cierre de caja que junte lo cobrado en efectivo, lo de Yape y lo que quedó
debiendo, para cuadrar con lo que hay en el cajón.

**Exportar a Excel.** El Análisis y el Historial en un archivo, para el contador.

## Cuentas, roles y seguridad

Lo que quedó decidido en la Fase 7, para no volver a discutirlo:

- Tres roles: `super` (la cuenta de Reserva11), `duenio` (el administrador de una cancha) y
  `encargado` (quien atiende el local).
- **Sin registro público.** El super crea dueños y cada dueño crea sus encargados.
- Se entra con nombre de usuario o correo, más la contraseña. El celular es opcional y vive en el
  perfil.
- La cuenta nueva nace con una contraseña temporal y la tiene que cambiar en su primer ingreso.
- Restablecer una contraseña lo hace el rol de arriba: el dueño a sus encargados, el super a los
  dueños. No hay recuperación por correo.
- Las cuentas se desactivan, no se borran: lo que esa persona hizo tiene que seguir en el
  registro.
- El ingreso tiene límite de intentos.
- Todo lo que toca plata o reservas queda en el registro de actividad, con quién lo hizo. El
  dueño lo lee; el encargado no.
- El encargado opera reservas y cobros completos, incluso el precio de una reserva, pero no ve
  Análisis, Clientes, Canchas ni Mi página, y el Resumen lo ve sin los montos.
- Cada quien elige su tema y su tamaño de texto: Configuración es de la cuenta, no de la cancha.

Y lo que se decidió sobre la marcha, por si alguna vez se discute:

- **El ingreso dice cuándo una cuenta está desactivada o cerrada por intentos.** Eso le cuenta a
  quien prueba que ese usuario existe. Se eligió igual: son tres personas por cancha, y que alguien
  no sepa por qué no entra cuesta más que ese dato.
- **El límite de intentos es por cuenta, no por quien la prueba.** Cinco fallos seguidos la cierran
  quince minutos y se abre sola. Frenar al que prueba una misma clave contra muchas cuentas es
  trabajo de una regla de Cloudflare sobre `/admin/login`, que todavía no está.
- **El usuario es único en todo Reserva11, no por cancha.** Dos canchas no pueden tener un "jhon"
  cada una. Si eso molesta, la salida es entrar con cancha más usuario.
- **El encargado ve el Resumen sin la cifra de reservas de la web**, que es la cuenta del negocio.
  Los montos de cada reserva sí los ve: es quien revisa el Yape y cobra en la cancha.
- **El registro guarda el nombre de quien hizo cada cosa, copiado del momento.** Si la cuenta se
  renombra, el registro no cambia.
- **El registro se escribe después de que la acción salió bien.** Cuenta lo que pasó, no lo que
  alguien intentó, así que los intentos fallidos no dejan rastro ahí.

## La prueba gratis y los planes

- **Los 14 días de prueba no los controla el sistema.** No hay fecha de vencimiento guardada ni
  panel que se apague solo: al terminar la prueba, Flavio decide y, si no se queda, desactiva la
  cuenta del dueño desde `/admin/complejos`. Cuando haya muchas canchas, lo que falta es una fecha
  de alta en `complejos` y un aviso en el Resumen; recién después tendría sentido bloquear nada.
- **El precio vive en `src/lib/planes.ts`.** La landing y `/planes` leen de ahí, así que un cambio
  de precio es una línea y no puede quedar distinto en dos pantallas.
- **El WhatsApp y el correo de Reserva11 viven en `src/lib/marca.ts`.** Antes estaban escritos a
  mano en cuatro archivos.
- **La cuenta se crea a mano.** No hay registro automático desde la web: el botón "Probar gratis"
  abre WhatsApp con el mensaje armado y Flavio crea al dueño desde `/admin/complejos`.

## Lo que está en manos de Flavio

- Comprar `reserva11.com`.
- Pasar la cuenta de Cloudflare al correo de desarrollo y crear el bucket R2 de producción.
- Crear el proyecto de Supabase.
- Mandar las fotos reales del local del piloto.
