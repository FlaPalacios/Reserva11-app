import { and, eq, gte, inArray, like, lt, lte, ne, or, sql, type SQL } from 'drizzle-orm';
import type { DB } from './db';
import { canchas, complejos, reservaBloques, reservas, tarifas, type Estado, type Origen } from './db/schema';
import { nuevoCodigo } from '../dominio/codigo';
import { adelantoDe, precioReserva } from '../dominio/precio';
import { canchasDeReserva, MINUTOS_MAX, MINUTOS_MIN } from '../dominio/reserva';
import {
	ahoraLima,
	bloquesEntre,
	esFecha,
	horaDe,
	minutosEntre,
	sumarDias,
	sumarMinutos
} from '../dominio/tiempo';

export type Complejo = typeof complejos.$inferSelect;
type Resultado<T> = Promise<T | { error: string }>;

export const DIAS_RESERVA = 7;
const DIAS_RESERVA_ADMIN = 60;
const HORARIO_INVALIDO = { error: 'El horario elegido no es válido.' };

export function diasReservables(): string[] {
	const hoy = ahoraLima().slice(0, 10);
	return Array.from({ length: DIAS_RESERVA }, (_, i) => sumarDias(hoy, i));
}

const limiteRetencion = (c: Complejo) => sumarMinutos(ahoraLima(), -c.minutosRetencion);
const bloquesDe = (db: DB, condicion: ReturnType<typeof and>) =>
	inArray(reservaBloques.reservaId, db.select({ id: reservas.id }).from(reservas).where(condicion));

// Una fila por cancha y bloque con solo 3 parámetros, sea cual sea el tamaño (D1 admite 100 por consulta;
// bloquear 4 canchas todo el día son 112 filas). Si reservaId resulta NULL, la inserción falla y revierte el lote.
const insertarBloques = (db: DB, reservaId: SQL, ids: number[], bloques: string[]) =>
	db
		.insert(reservaBloques)
		// Columnas en el orden de la tabla: id, reserva_id, cancha_id, inicio, activa.
		.select(
			sql`SELECT NULL, ${reservaId}, c.value, b.value, 1 FROM json_each(${JSON.stringify(ids)}) c, json_each(${JSON.stringify(bloques)}) b`
		);

// Toda escritura que toma bloques abre su lote con esto: libera los de las pendientes vencidas.
function expirarVencidas(db: DB, c: Complejo) {
	const vencida = and(
		eq(reservas.complejoId, c.id),
		eq(reservas.estado, 'pendiente'),
		lt(reservas.creadaEn, limiteRetencion(c))
	);
	return [
		db.update(reservaBloques).set({ activa: false }).where(bloquesDe(db, vencida)),
		db.update(reservas).set({ estado: 'expirada' }).where(vencida)
	] as const;
}

// Bloques de un rango dentro de un mismo día y del horario del complejo, o null si no es válido.
// Puerta de entrada de toda escritura; se exporta para probarla.
export function bloquesValidos(c: Complejo, inicio: string, fin: string): string[] | null {
	try {
		const bloques = bloquesEntre(inicio, fin);
		// esFecha descarta días que no existen: el admin manda la fecha a mano y 2026-02-31 pasaría la rejilla.
		const mismoDia = fin.slice(0, 10) === inicio.slice(0, 10) && esFecha(inicio.slice(0, 10));
		return mismoDia && horaDe(inicio) >= c.horaApertura && horaDe(fin) <= c.horaCierre ? bloques : null;
	} catch {
		return null;
	}
}

async function precioDe(db: DB, c: Complejo, inicio: string, fin: string, esGrande: boolean) {
	const delComplejo = await db.select().from(tarifas).where(eq(tarifas.complejoId, c.id));
	try {
		return precioReserva(delComplejo, inicio, fin, esGrande);
	} catch {
		return null; // franja sin tarifa cargada
	}
}

type Insercion = {
	ids: number[];
	bloques: string[];
	inicio: string;
	fin: string;
	estado: 'pendiente' | 'confirmada' | 'bloqueo';
	origen: Origen;
	esGrande: boolean;
	nombre: string | null;
	telefono: string | null;
	total: number;
	pagado: number;
	nota: string | null;
};

// Lote atómico: si un bloque ya está tomado, el índice único revierte todo, incluido el correlativo.
async function insertar(db: DB, c: Complejo, d: Insercion): Resultado<{ codigo: string }> {
	const codigo = nuevoCodigo();
	const reservaId = sql`(SELECT id FROM reservas WHERE codigo = ${codigo})`;
	const conBoleta = d.estado === 'confirmada';
	try {
		await db.batch([
			...expirarVencidas(db, c),
			db.insert(reservas).values({
				complejoId: c.id,
				codigo,
				estado: d.estado,
				origen: d.origen,
				esGrande: d.esGrande,
				clienteNombre: d.nombre,
				clienteTelefono: d.telefono,
				inicio: d.inicio,
				fin: d.fin,
				total: d.total,
				adelanto: adelantoDe(d.total, c.porcentajeAdelanto),
				pagado: d.pagado,
				nota: d.nota,
				numeroBoleta: conBoleta ? sql`(SELECT siguiente_boleta FROM complejos WHERE id = ${c.id})` : null,
				creadaEn: ahoraLima(),
				confirmadaEn: conBoleta ? ahoraLima() : null
			}),
			insertarBloques(db, reservaId, d.ids, d.bloques),
			db
				.update(complejos)
				.set({ siguienteBoleta: sql`${complejos.siguienteBoleta} + 1` })
				.where(and(eq(complejos.id, c.id), sql`${conBoleta ? 1 : 0} = 1`))
		]);
	} catch (e) {
		if (String(e).includes('reserva_bloques')) return { error: 'Ese horario ya está tomado. Elige otro.' };
		throw e;
	}
	return { codigo };
}

// --- Rutas públicas. Nunca devuelven nombre ni teléfono. ---

export function ocupacionDelDia(db: DB, c: Complejo, fecha: string) {
	return db
		.select({ canchaId: reservaBloques.canchaId, inicio: reservaBloques.inicio, estado: reservas.estado })
		.from(reservaBloques)
		.innerJoin(reservas, eq(reservas.id, reservaBloques.reservaId))
		.where(
			and(
				eq(reservas.complejoId, c.id),
				eq(reservaBloques.activa, true),
				like(reservaBloques.inicio, `${fecha}T%`),
				or(ne(reservas.estado, 'pendiente'), gte(reservas.creadaEn, limiteRetencion(c)))
			)
		);
}

export type NuevaReserva = {
	canchaId: number;
	esGrande: boolean;
	inicio: string;
	fin: string;
	nombre: string;
	telefono: string;
};

export async function crearReserva(db: DB, c: Complejo, r: NuevaReserva): Resultado<{ codigo: string }> {
	if (r.nombre.length < 2 || r.nombre.length > 60) return { error: 'Escribe tu nombre.' };
	if (!/^9\d{8}$/.test(r.telefono)) return { error: 'Escribe un celular de 9 dígitos que empiece con 9.' };

	const bloques = bloquesValidos(c, r.inicio, r.fin);
	if (!bloques) return HORARIO_INVALIDO;
	const minutos = minutosEntre(r.inicio, r.fin);
	if (
		!diasReservables().includes(r.inicio.slice(0, 10)) ||
		r.inicio < ahoraLima() ||
		minutos < MINUTOS_MIN ||
		minutos > MINUTOS_MAX
	)
		return HORARIO_INVALIDO;

	const delComplejo = await db.select().from(canchas).where(eq(canchas.complejoId, c.id));
	const cancha = delComplejo.find((x) => x.id === r.canchaId);
	if (!cancha || (r.esGrande && !cancha.grupoGrande)) return { error: 'La cancha elegida no es válida.' };

	const total = await precioDe(db, c, r.inicio, r.fin, r.esGrande);
	if (total === null) return HORARIO_INVALIDO;

	return insertar(db, c, {
		ids: canchasDeReserva(delComplejo, cancha.id, r.esGrande),
		bloques,
		inicio: r.inicio,
		fin: r.fin,
		estado: 'pendiente',
		origen: 'web',
		esGrande: r.esGrande,
		nombre: r.nombre,
		telefono: r.telefono,
		total,
		pagado: 0,
		nota: null
	});
}

export async function reservaPublica(db: DB, c: Complejo, codigo: string) {
	const [r] = await db
		.select({
			id: reservas.id,
			codigo: reservas.codigo,
			estado: reservas.estado,
			esGrande: reservas.esGrande,
			inicio: reservas.inicio,
			fin: reservas.fin,
			total: reservas.total,
			adelanto: reservas.adelanto,
			pagado: reservas.pagado,
			numeroBoleta: reservas.numeroBoleta,
			creadaEn: reservas.creadaEn
		})
		.from(reservas)
		.where(and(eq(reservas.complejoId, c.id), eq(reservas.codigo, codigo)));
	if (!r || r.estado === 'bloqueo') return null;

	const numeros = await db
		.selectDistinct({ numero: canchas.numero })
		.from(reservaBloques)
		.innerJoin(canchas, eq(canchas.id, reservaBloques.canchaId))
		.where(eq(reservaBloques.reservaId, r.id))
		.orderBy(canchas.numero);

	const venceEn = sumarMinutos(r.creadaEn, c.minutosRetencion);
	const { id: _id, creadaEn: _creada, ...publica } = r;
	return {
		...publica,
		estado: r.estado === 'pendiente' && venceEn < ahoraLima() ? ('expirada' as const) : r.estado,
		canchas: numeros.map((n) => n.numero),
		venceEn
	};
}

// --- Panel del admin. Estas funciones sí devuelven nombre y teléfono: solo se llaman con sesión. ---

const lista = (campo: string) =>
	sql<string>`(SELECT group_concat(DISTINCT ${sql.raw(campo)}) FROM reserva_bloques b JOIN canchas k ON k.id = b.cancha_id WHERE b.reserva_id = reservas.id)`;

async function filasAdmin(db: DB, c: Complejo, condicion: ReturnType<typeof and>) {
	const ahora = ahoraLima();
	const filas = await db
		.select({
			id: reservas.id,
			codigo: reservas.codigo,
			estado: reservas.estado,
			esGrande: reservas.esGrande,
			nombre: reservas.clienteNombre,
			telefono: reservas.clienteTelefono,
			inicio: reservas.inicio,
			fin: reservas.fin,
			total: reservas.total,
			adelanto: reservas.adelanto,
			pagado: reservas.pagado,
			numeroBoleta: reservas.numeroBoleta,
			numeroOperacion: reservas.numeroOperacion,
			nota: reservas.nota,
			creadaEn: reservas.creadaEn,
			canchas: lista('k.numero'),
			canchaIds: lista('k.id')
		})
		.from(reservas)
		.where(and(eq(reservas.complejoId, c.id), condicion))
		.orderBy(reservas.inicio);

	const numeros = (s: string | null) => (s ?? '').split(',').filter(Boolean).map(Number).sort((a, b) => a - b);
	return filas.map(({ creadaEn, ...r }) => {
		const venceEn = sumarMinutos(creadaEn, c.minutosRetencion);
		return {
			...r,
			estado: r.estado === 'pendiente' && venceEn < ahora ? ('expirada' as const) : r.estado,
			canchas: numeros(r.canchas),
			canchaIds: numeros(r.canchaIds),
			venceEn
		};
	});
}

// Estados por los que se le cobra a la cancha. Una que no llegó se cobra igual: el horario se
// ocupó y el adelanto se quedó en la cancha. Pendientes, vencidas, rechazadas y canceladas no.
const ESTADOS_COBRABLES = ['confirmada', 'no_show'] as const;

// Reservas del mes que nacieron en la web y siguen en pie. Es el número del que sale lo que la
// cancha nos paga, así que el mes se cuenta por el día de juego y no por el día en que se reservó.
// Durante el mes sube y baja: una confirmada que luego se cancela deja de contar, y así debe ser.
export async function reservasDeLaWeb(db: DB, c: Complejo, mes: string): Promise<number> {
	const [fila] = await db
		.select({ total: sql<number>`count(*)` })
		.from(reservas)
		.where(
			and(
				eq(reservas.complejoId, c.id),
				eq(reservas.origen, 'web'),
				inArray(reservas.estado, [...ESTADOS_COBRABLES]),
				like(reservas.inicio, `${mes}-%`)
			)
		);
	return fila?.total ?? 0;
}

// Pendientes, expiradas recuperables y confirmadas que aún no terminan.
export const reservasParaAdmin = (db: DB, c: Complejo) =>
	filasAdmin(
		db,
		c,
		and(gte(reservas.fin, ahoraLima()), inArray(reservas.estado, ['pendiente', 'expirada', 'confirmada']))
	);

// Lo que ocupa la cuadrícula entre dos fechas (inclusive): confirmadas, bloqueos y pendientes vigentes.
export const agenda = (db: DB, c: Complejo, desde: string, hasta: string) =>
	filasAdmin(
		db,
		c,
		and(
			gte(reservas.inicio, `${desde}T00:00`),
			lt(reservas.inicio, `${sumarDias(hasta, 1)}T00:00`),
			or(
				inArray(reservas.estado, ['confirmada', 'bloqueo']),
				and(eq(reservas.estado, 'pendiente'), gte(reservas.creadaEn, limiteRetencion(c)))
			)
		)
	);

export const reservaAdmin = async (db: DB, c: Complejo, id: number) =>
	(await filasAdmin(db, c, eq(reservas.id, id)))[0] ?? null;

export type DesdeAdmin = {
	tipo: 'manual' | 'bloqueo';
	canchaIds: number[];
	esGrande: boolean;
	inicio: string;
	fin: string;
	nombre: string;
	telefono: string;
	pagado: number; // céntimos
	nota: string;
};

// Reserva manual (nace confirmada, con boleta) o bloqueo de horario. El admin puede registrar horas ya iniciadas.
export async function crearDesdeAdmin(db: DB, c: Complejo, r: DesdeAdmin): Resultado<{ codigo: string }> {
	const bloques = bloquesValidos(c, r.inicio, r.fin);
	const hoy = ahoraLima().slice(0, 10);
	const fecha = r.inicio.slice(0, 10);
	if (!bloques || fecha < hoy || fecha > sumarDias(hoy, DIAS_RESERVA_ADMIN)) return HORARIO_INVALIDO;

	const delComplejo = await db.select().from(canchas).where(eq(canchas.complejoId, c.id));
	const elegidas = [...new Set(r.canchaIds)].filter((id) => delComplejo.some((x) => x.id === id));
	if (!elegidas.length) return { error: 'Elige al menos una cancha.' };
	const base = { bloques, inicio: r.inicio, fin: r.fin, nota: r.nota.slice(0, 120) || null };

	if (r.tipo === 'bloqueo')
		return insertar(db, c, {
			...base,
			ids: elegidas,
			estado: 'bloqueo',
			origen: 'admin',
			esGrande: false,
			nombre: null,
			telefono: null,
			total: 0,
			pagado: 0
		});

	if (r.nombre.length < 2 || r.nombre.length > 60) return { error: 'Escribe el nombre del cliente.' };
	if (r.telefono && !/^9\d{8}$/.test(r.telefono)) return { error: 'El celular debe tener 9 dígitos y empezar con 9.' };
	const cancha = delComplejo.find((x) => x.id === elegidas[0])!;
	if (r.esGrande && !cancha.grupoGrande) return { error: 'Esa cancha no se alquila como grande.' };
	const total = await precioDe(db, c, r.inicio, r.fin, r.esGrande);
	if (total === null) return HORARIO_INVALIDO;
	if (!Number.isInteger(r.pagado) || r.pagado < 0 || r.pagado > total)
		return { error: 'El monto a cuenta debe estar entre 0 y el total.' };

	return insertar(db, c, {
		...base,
		ids: canchasDeReserva(delComplejo, cancha.id, r.esGrande),
		estado: 'confirmada',
		origen: 'admin',
		esGrande: r.esGrande,
		nombre: r.nombre,
		telefono: r.telefono || null,
		total,
		pagado: r.pagado
	});
}

const confirmable = (c: Complejo, id: number) =>
	and(
		eq(reservas.id, id),
		eq(reservas.complejoId, c.id),
		inArray(reservas.estado, ['pendiente', 'expirada']),
		gte(reservas.fin, ahoraLima())
	);

// Confirma una pendiente o recupera una expirada. Asigna el número de boleta correlativo en el mismo lote.
export async function confirmarReserva(db: DB, c: Complejo, id: number, numeroOperacion: string): Resultado<{ ok: true }> {
	try {
		const [, , , actualizada] = await db.batch([
			...expirarVencidas(db, c),
			// Reactiva los bloques de una expirada; si otro ya los tomó, el índice único revierte todo.
			db.update(reservaBloques).set({ activa: true }).where(bloquesDe(db, confirmable(c, id))),
			db
				.update(reservas)
				.set({
					estado: 'confirmada',
					pagado: sql`${reservas.adelanto}`,
					numeroBoleta: sql`(SELECT siguiente_boleta FROM complejos WHERE id = ${c.id})`,
					numeroOperacion: numeroOperacion || null,
					confirmadaEn: ahoraLima()
				})
				.where(confirmable(c, id)),
			// Solo avanza el correlativo si la reserva de arriba realmente lo tomó.
			db
				.update(complejos)
				.set({ siguienteBoleta: sql`${complejos.siguienteBoleta} + 1` })
				.where(
					and(
						eq(complejos.id, c.id),
						sql`EXISTS (SELECT 1 FROM reservas WHERE id = ${id} AND complejo_id = ${c.id} AND numero_boleta = ${complejos.siguienteBoleta})`
					)
				)
		]);
		if (!actualizada.meta.changes) return { error: 'Esta reserva ya no se puede confirmar.' };
	} catch (e) {
		if (String(e).includes('reserva_bloques')) return { error: 'Ese horario ya fue tomado por otra reserva.' };
		throw e;
	}
	return { ok: true };
}

// Cierres: desde qué estados se permite cada uno y a cuál lleva. Todos liberan los bloques.
const CIERRES = {
	rechazar: { desde: ['pendiente'], a: 'rechazada' },
	cancelar: { desde: ['pendiente', 'confirmada', 'bloqueo'], a: 'cancelada' },
	no_llego: { desde: ['confirmada'], a: 'no_show' }
} as const satisfies Record<string, { desde: readonly Estado[]; a: Estado }>;
export type Cierre = keyof typeof CIERRES;

// "No llegó" solo vale pasada la tolerancia desde la hora de inicio.
export const limiteNoLlego = (c: Complejo) => sumarMinutos(ahoraLima(), -c.minutosTolerancia);

export async function cerrarReserva(db: DB, c: Complejo, id: number, cierre: Cierre): Resultado<{ ok: true }> {
	const { desde, a } = CIERRES[cierre];
	const aplica = and(
		eq(reservas.id, id),
		eq(reservas.complejoId, c.id),
		inArray(reservas.estado, [...desde]),
		cierre === 'no_llego' ? lte(reservas.inicio, limiteNoLlego(c)) : undefined
	);
	const [, actualizada] = await db.batch([
		db.update(reservaBloques).set({ activa: false }).where(bloquesDe(db, aplica)),
		db.update(reservas).set({ estado: a }).where(aplica)
	]);
	return actualizada.meta.changes ? { ok: true } : { error: 'Esta reserva ya no admite esa acción.' };
}

// Alarga una confirmada. El saldo crece con el precio de los bloques nuevos.
export async function extenderReserva(db: DB, c: Complejo, id: number, minutos: number): Resultado<{ ok: true }> {
	const r = await reservaAdmin(db, c, id);
	// Solo reservas de hoy en adelante: se extiende al terminar de jugar, no días después.
	if (!r || r.estado !== 'confirmada' || ![30, 60].includes(minutos) || r.fin.slice(0, 10) < ahoraLima().slice(0, 10))
		return { error: 'Esta reserva no se puede extender.' };
	const nuevoFin = sumarMinutos(r.fin, minutos);
	const bloques = bloquesValidos(c, r.fin, nuevoFin);
	const extra = bloques && (await precioDe(db, c, r.fin, nuevoFin, r.esGrande));
	if (!bloques || extra == null) return { error: 'No se puede extender más allá del horario de la cancha.' };

	// Si la reserva cambió entre la lectura y este lote, la subconsulta da NULL y la inserción revierte todo.
	const mismaReserva = sql`(SELECT id FROM reservas WHERE id = ${id} AND fin = ${nuevoFin} AND estado = 'confirmada')`;
	try {
		await db.batch([
			...expirarVencidas(db, c),
			db
				.update(reservas)
				.set({ fin: nuevoFin, total: r.total + extra })
				.where(and(eq(reservas.id, id), eq(reservas.estado, 'confirmada'), eq(reservas.fin, r.fin))),
			insertarBloques(db, mismaReserva, r.canchaIds, bloques)
		]);
	} catch (e) {
		const mensaje = String(e);
		if (mensaje.includes('UNIQUE')) return { error: 'El horario siguiente ya está tomado.' };
		if (mensaje.includes('NOT NULL')) return { error: 'Esta reserva no se puede extender.' };
		throw e;
	}
	return { ok: true };
}
