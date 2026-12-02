import { sql } from 'drizzle-orm';
import { check, integer, sqliteTable, text, uniqueIndex, index } from 'drizzle-orm/sqlite-core';

// Dinero en céntimos. Fechas y horas como texto en hora de Lima: 'YYYY-MM-DDTHH:MM' y 'HH:MM'.

// Cuántos juegan por lado. Decide el dibujo de la cancha que ve el jugador.
export const FORMATOS = ['5v5', '7v7', '11v11'] as const;
export type Formato = (typeof FORMATOS)[number];

// 'web' la hizo el jugador solo; 'admin' la anotó la cancha. Solo las de la web entran en la comisión.
export const ORIGENES = ['web', 'admin'] as const;
export type Origen = (typeof ORIGENES)[number];

export const complejos = sqliteTable('complejos', {
	id: integer('id').primaryKey({ autoIncrement: true }),
	slug: text('slug').notNull().unique(),
	nombre: text('nombre').notNull(),
	whatsapp: text('whatsapp').notNull(),
	direccion: text('direccion').notNull(),
	horaApertura: text('hora_apertura').notNull(),
	horaCierre: text('hora_cierre').notNull(),
	minutosRetencion: integer('minutos_retencion').notNull().default(30),
	minutosTolerancia: integer('minutos_tolerancia').notNull().default(15),
	porcentajeAdelanto: integer('porcentaje_adelanto').notNull().default(50),
	siguienteBoleta: integer('siguiente_boleta').notNull().default(1)
	// shortcut: sin columna tema (logo, colores); el piloto usa la paleta fija. Agregar al abrir el segundo complejo.
});

export const canchas = sqliteTable('canchas', {
	id: integer('id').primaryKey({ autoIncrement: true }),
	complejoId: integer('complejo_id').notNull().references(() => complejos.id),
	numero: integer('numero').notNull(),
	nombre: text('nombre').notNull(),
	formato: text('formato', { enum: FORMATOS }).notNull().default('5v5'),
	// Las canchas con el mismo grupo se alquilan juntas como "cancha grande".
	grupoGrande: text('grupo_grande'),
	// Formato que resulta al juntar el grupo: dos mitades de 5v5 arman un 7v7.
	formatoGrande: text('formato_grande', { enum: FORMATOS }),
	orden: integer('orden').notNull()
});

export const tarifas = sqliteTable('tarifas', {
	id: integer('id').primaryKey({ autoIncrement: true }),
	complejoId: integer('complejo_id').notNull().references(() => complejos.id),
	tipoDia: text('tipo_dia', { enum: ['semana', 'finde'] }).notNull(),
	horaInicio: text('hora_inicio').notNull(),
	horaFin: text('hora_fin').notNull(),
	precioMedia: integer('precio_media').notNull(),
	precioGrande: integer('precio_grande').notNull()
});

export const ESTADOS = [
	'pendiente',
	'confirmada',
	'expirada',
	'rechazada',
	'cancelada',
	'no_show',
	'bloqueo'
] as const;
export type Estado = (typeof ESTADOS)[number];

export const reservas = sqliteTable(
	'reservas',
	{
		id: integer('id').primaryKey({ autoIncrement: true }),
		complejoId: integer('complejo_id').notNull().references(() => complejos.id),
		codigo: text('codigo').notNull().unique(),
		estado: text('estado', { enum: ESTADOS }).notNull(),
		esGrande: integer('es_grande', { mode: 'boolean' }).notNull().default(false),
		clienteNombre: text('cliente_nombre'),
		clienteTelefono: text('cliente_telefono'),
		inicio: text('inicio').notNull(),
		fin: text('fin').notNull(),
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
		confirmadaEn: text('confirmada_en')
	},
	(t) => [
		index('ix_reservas_complejo_inicio').on(t.complejoId, t.inicio),
		uniqueIndex('ux_boleta').on(t.complejoId, t.numeroBoleta),
		check('ck_reservas_estado', sql`${t.estado} IN (${sql.raw(ESTADOS.map((e) => `'${e}'`).join(', '))})`)
	]
);

// Una fila por cancha y bloque de 30 minutos. El índice único parcial impide la doble reserva.
export const reservaBloques = sqliteTable(
	'reserva_bloques',
	{
		id: integer('id').primaryKey({ autoIncrement: true }),
		reservaId: integer('reserva_id').notNull().references(() => reservas.id),
		canchaId: integer('cancha_id').notNull().references(() => canchas.id),
		inicio: text('inicio').notNull(),
		activa: integer('activa', { mode: 'boolean' }).notNull().default(true)
	},
	(t) => [
		uniqueIndex('ux_bloque_activo').on(t.canchaId, t.inicio).where(sql`activa = 1`),
		index('ix_bloques_reserva').on(t.reservaId)
	]
);

export const admins = sqliteTable('admins', {
	id: integer('id').primaryKey({ autoIncrement: true }),
	complejoId: integer('complejo_id').notNull().references(() => complejos.id),
	email: text('email').notNull().unique(),
	passwordHash: text('password_hash').notNull()
});
