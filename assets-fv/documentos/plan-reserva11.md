# Reserva11 como SaaS - Plan para aprobar

Fecha: 2026-12-01. Estado: propuesta, pendiente de que Flavio apruebe.

El MVP de una sola cancha ya funciona. Este documento define en qué se convierte al abrirse
a varias canchas: qué partes tiene, qué hace cada una, qué no vamos a hacer, y en qué orden.

## 1. Qué vendemos y a quién

Reserva11 le da a cada complejo su propia página de reservas dentro de nuestro dominio,
`reserva11.com/totogol`. El jugador entra por un enlace, ve los horarios libres de verdad y
separa el suyo. El dueño deja de contestar "¿está libre a las 8?" cincuenta veces al día.

No somos un buscador de canchas. CanchasYa, que es lo más parecido en Perú, es un marketplace
con app descargable que pelea por el jugador y le cobra al dueño por visibilidad. Nosotros
vendemos la herramienta, no el tráfico: el dueño llega con sus propios clientes, los de su
WhatsApp de siempre, y nosotros le damos la página donde atenderlos sin estar pegado al celular.

Esa diferencia manda en todo el plan. La portada de reserva11.com le habla al **dueño de la
cancha**, que es quien paga. El jugador nunca ve la portada: llega directo a la página de su
cancha por un enlace.

## 2. Las cuatro partes

| Parte | Dirección | Para quién | Hoy |
|---|---|---|---|
| Portada | `reserva11.com` | Dueños de canchas que evalúan contratar | No existe, hoy redirige |
| Página de la cancha | `reserva11.com/totogol` | Jugadores | Hecha |
| Panel de la cancha | `reserva11.com/admin` | Dueño y encargado | Hecho a medias |
| Panel interno | `reserva11.com/super` | Flavio | No existe |

Todo corre en el navegador. No hay aplicación que instalar, ni para el jugador ni para el
dueño, y la web se usa del celular igual de bien que de una computadora. Eso es una ventaja de
venta, no una limitación, y la portada lo dice con esas palabras.

## 3. Quién puede hacer qué

Cuatro papeles. Los tres primeros entran con correo y contraseña; el jugador nunca tiene cuenta.

| | Jugador | Encargado | Dueño | Flavio |
|---|---|---|---|---|
| Ver horarios y reservar | Sí | | | |
| Confirmar o rechazar un Yape | | Sí | Sí | |
| Anotar reserva por teléfono, bloquear, alargar, marcar que no llegó | | Sí | Sí | |
| Ver totales del mes, ingresos y reportes | | No | Sí | Sí |
| Cambiar tarifas, horarios, canchas y datos del complejo | | No | Sí | Sí |
| Crear o quitar usuarios de su complejo | | No | Sí | Sí |
| Dar de alta un complejo nuevo | | | No | Sí |
| Ver todos los complejos y lo que cada uno debe | | | No | Sí |

El encargado existe porque el que atiende el mostrador no suele ser el dueño, y no tiene por
qué ver cuánto factura el negocio ni poder cambiar los precios.

## 4. Lo que hace falta construir

Marcado con qué parte ya existe.

### Página de la cancha (jugador)
- Hecho: cuadrícula por día, elegir horario y duración, cancha grande, precio calculado, separar
  con nombre y celular, enlace a WhatsApp con el mensaje escrito, boleta por enlace.
- Nuevo: filtrar por formato (5v5, 7v7, 11v11) cuando el complejo tenga varios.
- Nuevo: que cada complejo muestre su propio logo y su foto, no los de Toto Gol.
- Nuevo: ficha del complejo. Dirección con enlace al mapa, hasta tres fotos del local, formatos de
  cada cancha y horario de atención. Es la información que hoy el jugador tiene que preguntar por
  WhatsApp, y la razón por la que muchos no reservan.

### Panel de la cancha
- Hecho: confirmar y rechazar pagos, día, semana, reserva manual, bloqueos, alargar, no llegó,
  cancelar, boleta numerada.
- Nuevo: usuarios y papeles, con el encargado viendo menos que el dueño.
- Nuevo: configuración del complejo desde la web (nombre, logo, WhatsApp, horario, canchas,
  tarifas, porcentaje de adelanto, minutos de tolerancia). Hoy eso se carga a mano en la semilla.
- Nuevo: reportes. Cuatro números y un gráfico, nada más: ingresos del mes y saldo por cobrar,
  ocupación por hora y día de la semana, cuántos no llegaron, y cuántas reservas trajo la web.
- Nuevo: subir el logo del complejo y hasta tres fotos del local. Las imágenes van a Cloudinary,
  que se encarga de recortarlas y servirlas en el tamaño que pida cada pantalla; en la base solo
  se guarda el identificador.

### Panel interno
- Nuevo todo: lista de complejos con su estado, alta de un complejo y su primer usuario,
  cuántas reservas de la web tuvo cada uno este mes y cuánto debe, y poder entrar a ver el panel
  de un complejo para dar soporte.

### Portada
- Nueva. La sección 6 la detalla.

## 5. Lo que no vamos a hacer

Escrito para no discutirlo otra vez más adelante.

- Aplicación nativa de iOS o Android. La web responsiva cubre el caso y es el argumento de venta.
- Buscador o mapa de canchas. No somos marketplace.
- Cuentas de jugador, favoritos, reseñas, chat.
- Pagos en línea. El adelanto sigue siendo un Yape que el encargado confirma mirando su app.
  Una pasarela entra recién cuando una cancha lo pida y acepte el costo.
- Equipos fijos o reservas que se repiten solas. El equipo de los martes reserva cada semana, o
  lo anota el dueño.
- Facturación electrónica ante SUNAT. La boleta numerada que ya existe es un comprobante interno.
- Notificaciones automáticas por WhatsApp. La API oficial se paga y por ahora el enlace manual
  resuelve.

## 6. La portada

Le habla al dueño de la cancha. Secciones, en orden:

1. **Cabecera.** Logo de Reserva11 a la izquierda. A la derecha, "Entrar" y un botón "Quiero mi
   página". Se queda pegada arriba al bajar.
2. **Primer golpe.** Titular, una línea de apoyo y el botón. Al costado, la animación de la
   cuadrícula (sección 7). Nada de texto de relleno: el titular dice qué resuelve, no qué somos.
3. **El problema.** Tres frases cortas con lo que hoy le pasa al dueño: el WhatsApp a medianoche,
   el cuaderno que se pierde, la cancha doble vendida. Es lo que hace que siga leyendo.
4. **Cómo funciona.** Tres pasos: nos das los datos de tu cancha, le pasas el enlace a tus
   clientes, confirmas los Yapes desde tu celular.
5. **Qué incluye.** Rejilla de seis puntos concretos: horarios reales sin doble reserva, adelanto
   por Yape con boleta numerada, panel para el que atiende, reportes de ocupación, página propia
   con tu logo, sin instalar nada.
6. **Para tus jugadores.** El celular con la plataforma abierta y la frase de que reservan desde
   el navegador, sin bajar ninguna app ni crear cuenta.
7. **Precios.** Los dos planes de la sección 9, con el cálculo de cuándo conviene cada uno.
8. **Preguntas.** Cinco, cortas: qué pasa si ya uso WhatsApp, quién cobra el adelanto, puedo
   cambiar precios cuando quiera, qué pasa si alguien no llega, cómo me cobran.
9. **Cierre.** Un botón que abre WhatsApp contigo, con el mensaje ya escrito.
10. **Pie.** Enlaces a términos, privacidad y contacto.

## 7. Movimiento

Dos animaciones, no más. La referencia es Headspace: poco movimiento y bien hecho.

- **En el primer golpe:** una cuadrícula chica de horarios que se va llenando sola. Entran dos o
  tres bloques en amarillo, uno queda "por confirmar" a rayas y luego pasa a confirmado con su
  número de boleta. Dura unos seis segundos y se repite. Es el producto funcionando, no un
  adorno: en seis segundos el dueño entiende qué compra.
- **Al bajar:** el celular de la sección 6 se mueve un poco más lento que el resto de la página,
  como en Headspace. Nada más.

Las dos se hacen con CSS y SVG, sin librerías ni video, así que no pesan casi nada. Si el
visitante tiene activado "reducir movimiento" en su sistema, se ven quietas en su estado final.

Lo que no vamos a hacer: que cada sección aparezca deslizándose al bajar. Eso es lo que hace que
una página se vea hecha con plantilla.

## 8. Base de datos y alojamiento

**Propuesta: pasar de Cloudflare D1 a Postgres en Supabase, y hacerlo antes de construir lo demás.**

Hoy la base es D1, el SQLite de Cloudflare. Funciona, pero ya nos mordió dos veces: no tiene
transacciones de verdad, solo lotes, y limita a 100 los parámetros por consulta, lo que obligó a
un truco con `json_each` para bloquear un día entero. Para un SaaS con plata de por medio eso
pesa.

Postgres en Supabase nos da transacciones reales, consultas de reportes que en SQLite son un
dolor, un panel donde tú mismo puedes mirar los datos sin pedirme nada, y almacenamiento para los
logos de cada complejo, que vamos a necesitar sí o sí.

Qué cuesta: alrededor de un día de trabajo. Cambia el archivo de esquema, las migraciones y la
conexión. La lógica de negocio y las 27 pruebas no se tocan, porque no saben de base de datos.
Dos partes mejoran al migrar: el truco de `json_each` desaparece y los lotes pasan a ser
transacciones de verdad.

Por qué ahora y no después: cada tabla nueva de papeles, configuración y reportes habría que
escribirla dos veces. Migrar con cuatro tablas es barato; con diez, no.

Seguimos desplegando en Cloudflare Workers y conectamos por Hyperdrive, que es la pieza de
Cloudflare para hablar con un Postgres desde el borde. Si eso da problemas, la salida es mover el
alojamiento a Vercel, y no perdemos nada porque SvelteKit corre igual en los dos.

Lo que no vamos a usar de Supabase por ahora: su sistema de cuentas. El nuestro ya funciona, es
media página de código y no depende de nadie.

## 9. Cómo cobramos

Dos planes, el dueño elige:

- **Plan fijo de 70 soles al mes**, sin importar cuántas reservas sean. Es el que se ofrece
  primero: es más fácil de cobrar y el dueño sabe desde el principio cuánto paga.
- **Comisión del 10%** sobre el total de cada reserva que entró por la web, para canchas chicas o
  que recién empiezan. Una hora de 5v5 a 50 soles deja 5 soles.

El punto donde se cruzan: con el precio promedio de Toto Gol, unas 15 a 20 reservas por web al
mes. Por debajo conviene la comisión; por encima, el plan fijo.

Qué cuenta y qué no, que es donde se pelean estas cosas:
- Solo las reservas con origen `web`. Las que el encargado anota por teléfono no, porque esas las
  trajo la cancha, no nosotros.
- Solo las que llegaron a jugarse: estado confirmada o "no llegó". Una pendiente, vencida,
  rechazada o cancelada no se cobra.
- El mes se cuenta por el día de juego, no por el día en que se reservó.
- Nosotros nunca tocamos la plata del jugador. Se liquida a fin de mes y el dueño paga aparte.

Toto Gol no paga durante el piloto. Es el caso de éxito.

## 10. Orden de trabajo

Cada bloque termina con algo que se puede ver.

1. **Mudanza a Postgres.** Sin cambios visibles, pero con todo lo de hoy funcionando igual.
2. **Papeles y usuarios.** Dueño y encargado con permisos distintos, y el panel interno con el
   alta de complejos.
3. **Configuración desde la web.** El dueño cambia sus tarifas, horarios, canchas y logo sin
   tocar la base.
4. **Portada con su animación.** Lo que se le muestra al dueño de Toto Gol.
5. **Reportes.** Los cuatro números y el gráfico, en el panel de la cancha y en el interno.
6. **Salir a producción.** Dominio, base real, datos de Toto Gol y la demo.

## 12. Decidido el 2026-12-01

- Plan aprobado.
- Base de datos: Postgres. En local, un clúster del propio proyecto en `.postgres`, sin contraseña
  y sin Docker. En producción, Supabase mientras se prueba; como es Postgres de los dos lados,
  mudarse después a otro servidor no cambia una línea de código.
- Contacto de la portada: WhatsApp 960651744.
- Dominio reserva11.com: disponible, falta comprarlo.
- Cada mitad de la cancha grande de Toto Gol se juega 5v5, como ya está en la semilla.
- Fotos del local: hasta tres, guardadas en Cloudinary.

## 13. Decidido el 2026-12-02

- **Las canchas se nombran por tamaño, no por formato.** Pequeña, mediana, media grande y grande,
  cada una con su "ideal para N por lado". En Cusco casi no hay canchas de 11, así que el formato
  dejó de servir como etiqueta. Toto Gol: canchas 1 a 4 medianas, y la 3 con la 4 juntas arman la
  media grande.
- **La cuadrícula pasó a ser un calendario por días.** Las columnas ya no son las cuatro canchas
  sino los días siguientes: tres en un celular, cuatro en tablet y cinco en pantalla de
  escritorio. Arriba queda la tira de diez días que se arrastra de lado. Al tocar un bloque sale
  qué tamaños hay libres a esa hora, y recién al elegir uno aparecen el nombre y el celular.
- **Ocupado se pinta de rojo** (`#b3261e`, quinto color de la paleta, solo para eso) y libre se
  pinta de blanco para que se despegue del fondo gris.
- **El pago, paso uno.** La reserva nace como "separada" y vence sola a los **15 minutos**. Dentro
  de ese rato el jugador yapea el adelanto y escribe el código de operación (ocho dígitos) en la
  misma página. Ahí la reserva pasa a "por verificar": el horario queda tomado y deja de vencer.
  El dueño compara con su aplicación de Yape y confirma cuando puede. Además se le pide al jugador
  que mande la captura por WhatsApp.
  Nadie comprueba el código contra Yape: la espera de dos segundos que ve el jugador es solo
  visual. Lo que vale es la confirmación del dueño.
- **El pago, paso dos (cuando una cancha lo pida).** Una pasarela peruana (Izipay, Culqi o Mercado
  Pago) acepta Yape y avisa al sistema en el momento. Cuesta entre 3.5% y 4.5% por transacción y
  cada cancha necesita su propia cuenta, para que la plata caiga en la suya y nosotros nunca la
  manejemos.
- **Perfil de la cancha.** La misma página del jugador hace de pequeña landing del cliente:
  nombre, dirección, descripción, enlace de ubicación, WhatsApp y abajo los horarios. Faltan las
  fotos y la pantalla para que el dueño edite todo esto.
- **Cobro a nosotros:** el plan mensual incluye configurarle el WhatsApp Business con la respuesta
  automática que manda el enlace de su página.
- **Cómo se vende hoy:** visita presencial a la cancha. El cobro se coordina por WhatsApp o
  llamada, con Yape o transferencia. No hay cobro automático a las canchas ni hace falta todavía.

## 14. Qué falta decidir

1. Comprar reserva11.com.
2. Crear el proyecto en Supabase cuando toque salir a producción.
3. Generar las imágenes de `prompts-imagenes.md`: el jugador con el celular, la cuarta cancha
   (pequeña) y la laptop con el celular.
