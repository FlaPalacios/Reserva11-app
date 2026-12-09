import { sql } from 'drizzle-orm';
import { boolean, check, index, integer, pgTable, serial, text, uniqueIndex } from 'drizzle-orm/pg-core';
import { ESTADOS } from '../../dominio/reserva';
import { TAMANOS } from '../../dominio/tamano';

// Dinero en céntimos. Fechas y horas como texto en hora de Lima: 'YYYY-MM-DDTHH:MM' y 'HH:MM'.
//
// Todas las tablas llevan RLS activado y ninguna política. En Supabase, lo que vive en el esquema
// public queda publicado por su API con una clave que no es secreta; sin RLS cualquiera podría
// leer teléfonos de jugadores y el hash de la contraseña del admin. La app entra como dueña de la
// base, que no pasa por RLS, así que esto no cambia nada de su lado.

// 'web' la hizo el jugador solo; 'admin' la anotó la cancha. Solo las de la web entran en la comisión.
export const ORIGENES = ['web', 'admin'] as const;
export type Origen = (typeof ORIGENES)[number];

export const complejos = pgTable('complejos', {
	id: serial('id').primaryKey(),
	slug: text('slug').notNull().unique(),
	// 2 o 3 mayúsculas, único. Encabeza los códigos de reserva (AR-UY6GZK) y los usuarios de los
	// encargados (ar-carlos). No se cambia después de crearla: hay códigos y usuarios que lo llevan.
	prefijo: text('prefijo').notNull().unique(),
	nombre: text('nombre').notNull(),
	// Vacío en una cancha recién creada hasta que el dueño lo ponga en el asistente o en Mi página.
	whatsapp: text('whatsapp').notNull(),
	// Un segundo WhatsApp, 9 dígitos sin el 51. Opcional; la página lo muestra solo como texto.
	telefono2: text('telefono_2'),
	direccion: text('direccion').notNull(),
	// Perfil público de la cancha. Vacíos hasta que el dueño los mande; la página los omite.
	descripcion: text('descripcion'),
	mapaUrl: text('mapa_url'),
	// 'lat,lng' sacadas del enlace de arriba, para el mapa que se ve dentro de la página.
	coordenadas: text('coordenadas'),
	// Claves del catálogo de src/lib/dominio/perfil.ts separadas por coma.
	servicios: text('servicios'),
	// Hasta tres claves del bucket de fotos, una por línea.
	fotos: text('fotos'),
	// Claves del bucket para la foto redonda y la portada 3:1 de la página. Nulas: la página usa lo
	// de siempre (las iniciales y la primera foto del local o la foto de muestra).
	fotoPerfil: text('foto_perfil'),
	fotoPortada: text('foto_portada'),
	// Lo que el jugador tiene que saber antes de reservar (lluvia, zapatillas, cancelaciones) y el
	// recado que el dueño le deja en la boleta. Vacíos hasta que los escriba; la página los omite.
	reglas: text('reglas'),
	mensajeBoleta: text('mensaje_boleta'),
	horaApertura: text('hora_apertura').notNull(),
	horaCierre: text('hora_cierre').notNull(),
	minutosRetencion: integer('minutos_retencion').notNull().default(15),
	minutosTolerancia: integer('minutos_tolerancia').notNull().default(15),
	porcentajeAdelanto: integer('porcentaje_adelanto').notNull().default(50),
	// Monto fijo de adelanto en céntimos, igual para todas las canchas. Nulo: manda el porcentaje.
	adelantoFijo: integer('adelanto_fijo'),
	// Lo apaga Reserva11 cuando una cancha deja el servicio: se cierran su web y su panel.
	activo: boolean('activo').notNull().default(true),
	siguienteBoleta: integer('siguiente_boleta').notNull().default(1)
	// shortcut: sin columna tema (logo, colores); el piloto usa la paleta fija. Agregar al abrir el segundo complejo.
}, (t) => [check('ck_complejos_prefijo', sql`${t.prefijo} ~ '^[A-Z]{2,3}$'`)]).enableRLS();

export const canchas = pgTable('canchas', {
	id: serial('id').primaryKey(),
	complejoId: integer('complejo_id')
		.notNull()
		.references(() => complejos.id),
	numero: integer('numero').notNull(),
	nombre: text('nombre').notNull(),
	tamano: text('tamano', { enum: TAMANOS }).notNull().default('mediana'),
	// Las canchas con el mismo grupo se alquilan juntas como "cancha grande".
	grupoGrande: text('grupo_grande'),
	// Tamaño que resulta al juntar el grupo: dos medianas arman una grande.
	tamanoGrande: text('tamano_grande', { enum: TAMANOS }),
	orden: integer('orden').notNull(),
	// Apagada por el dueño: no se ofrece en ningún selector ni calendario, pero no se borra porque
	// sus reservas siguen en el historial y los reportes.
	activa: boolean('activa').notNull().default(true)
}).enableRLS();

export const tarifas = pgTable('tarifas', {
	id: serial('id').primaryKey(),
	complejoId: integer('complejo_id')
		.notNull()
		.references(() => complejos.id),
	tipoDia: text('tipo_dia', { enum: ['semana', 'finde'] }).notNull(),
	horaInicio: text('hora_inicio').notNull(),
	horaFin: text('hora_fin').notNull(),
	precioMedia: integer('precio_media').notNull(),
	precioGrande: integer('precio_grande').notNull()
}).enableRLS();

// 'por_verificar': el jugador ya puso su código de operación de Yape y el horario deja de vencer;
// espera a que el dueño compare con su app y confirme.
export { ESTADOS, type Estado } from '../../dominio/reserva';

export const reservas = pgTable(
	'reservas',
	{
		id: serial('id').primaryKey(),
		complejoId: integer('complejo_id')
			.notNull()
			.references(() => complejos.id),
		codigo: text('codigo').notNull().unique(),
		estado: text('estado', { enum: ESTADOS }).notNull(),
		esGrande: boolean('es_grande').notNull().default(false),
		clienteNombre: text('cliente_nombre'),
		clienteTelefono: text('cliente_telefono'),
		inicio: text('inicio').notNull(),
		// Puede caer a y cuarto tras un ajuste de tiempo; los bloques llegan hasta el de 30 siguiente.
		fin: text('fin').notNull(),
		// Minutos sumados o quitados desde el panel. Nunca baja de cero: no se le quita al jugador
		// tiempo que reservó.
		minutosAjuste: integer('minutos_ajuste').notNull().default(0),
		total: integer('total').notNull().default(0),
		adelanto: integer('adelanto').notNull().default(0),
		pagado: integer('pagado').notNull().default(0),
		numeroBoleta: integer('numero_boleta'),
		numeroOperacion: text('numero_operacion'),
		// De dónde salió la reserva. Es la base del cobro a la cancha: solo se cobran las de la web.
		// Por defecto 'admin' para no cobrar de más si algún día se inserta una fila sin decirlo.
		origen: text('origen', { enum: ORIGENES }).notNull().default('admin'),
		nota: text('nota'),
		creadaEn: text('creada_en').notNull(),
		// Cuándo se confirmó el pago y el usuario de la cuenta que lo hizo. Las que anota la cancha
		// nacen confirmadas por quien las anotó. Nulos en las que todavía esperan el pago.
		confirmadaEn: text('confirmada_en'),
		confirmadaPor: text('confirmada_por')
	},
	(t) => [
		index('ix_reservas_complejo_inicio').on(t.complejoId, t.inicio),
		uniqueIndex('ux_boleta').on(t.complejoId, t.numeroBoleta),
		check('ck_reservas_estado', sql`${t.estado} IN (${sql.raw(ESTADOS.map((e) => `'${e}'`).join(', '))})`)
	]
).enableRLS();

// Una fila por cancha y bloque de 30 minutos. El índice único parcial impide la doble reserva.
export const reservaBloques = pgTable(
	'reserva_bloques',
	{
		id: serial('id').primaryKey(),
		reservaId: integer('reserva_id')
			.notNull()
			.references(() => reservas.id),
		canchaId: integer('cancha_id')
			.notNull()
			.references(() => canchas.id),
		inicio: text('inicio').notNull(),
		activa: boolean('activa').notNull().default(true)
	},
	(t) => [
		uniqueIndex('ux_bloque_activo').on(t.canchaId, t.inicio).where(sql`activa`),
		index('ix_bloques_reserva').on(t.reservaId)
	]
).enableRLS();

// 'duenio' administra su cancha y nada más. 'encargado' atiende esa misma cancha: opera reservas y
// cobros, pero no ve el negocio ni toca la configuración del local. 'super' es la cuenta de
// Reserva11: ve todas las canchas, entra al panel de cualquiera y no es dueño de ninguna.
export const ROLES = ['duenio', 'super', 'encargado'] as const;
export type Rol = (typeof ROLES)[number];

export const admins = pgTable(
	'admins',
	{
		id: serial('id').primaryKey(),
		// Nulo solo para el super. La restricción de abajo no deja ninguna otra combinación.
		complejoId: integer('complejo_id').references(() => complejos.id),
		// Cómo se llama quien entra, para saludarlo y para el redondo de la barra. Nulo en las
		// cuentas creadas antes de que existiera el campo: ahí se muestra el usuario.
		nombre: text('nombre'),
		// Con lo que entra al panel. El correo también sirve para entrar, pero es opcional: un
		// encargado puede no tener uno, y sin correo saliente tampoco hace falta para recuperarlo.
		usuario: text('usuario').notNull().unique(),
		email: text('email').unique(),
		telefono: text('telefono'),
		passwordHash: text('password_hash').notNull(),
		rol: text('rol', { enum: ROLES }).notNull().default('duenio'),
		// Las cuentas se desactivan, nunca se borran: lo que hicieron sigue en el registro.
		activo: boolean('activo').notNull().default(true),
		// La cuenta nace con una clave temporal que puso el rol de arriba; hasta que la cambie, el
		// panel no la deja entrar a ninguna otra pantalla.
		debeCambiar: boolean('debe_cambiar').notNull().default(false),
		// Intentos fallidos seguidos y hasta cuándo queda cerrada esta cuenta por pasarse.
		intentos: integer('intentos').notNull().default(0),
		bloqueadoHasta: text('bloqueado_hasta')
	},
	(t) => [
		check('ck_admins_rol', sql`${t.rol} IN (${sql.raw(ROLES.map((r) => `'${r}'`).join(', '))})`),
		// Un dueño sin cancha no puede administrar nada y un super con cancha sería juez y parte.
		check('ck_admins_complejo', sql`(${t.rol} = 'super') = (${t.complejoId} IS NULL)`)
	]
).enableRLS();

// Quién hizo qué en una cancha. Lo lee el dueño; el encargado no entra aquí. Guarda el usuario,
// que no cambia nunca; el nombre se lee de la cuenta al mostrarlo.
export const registros = pgTable(
	'registros',
	{
		id: serial('id').primaryKey(),
		complejoId: integer('complejo_id')
			.notNull()
			.references(() => complejos.id),
		adminId: integer('admin_id')
			.notNull()
			.references(() => admins.id),
		usuario: text('usuario').notNull(),
		rol: text('rol', { enum: ROLES }).notNull(),
		accion: text('accion').notNull(),
		detalle: text('detalle').notNull(),
		reservaId: integer('reserva_id').references(() => reservas.id),
		creadoEn: text('creado_en').notNull()
	},
	(t) => [index('ix_registros_complejo').on(t.complejoId, t.creadoEn)]
).enableRLS();
