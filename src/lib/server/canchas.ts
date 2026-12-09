import { and, countDistinct, eq, gte, ne } from 'drizzle-orm';
import type { DB } from './db';
import { canchas, complejos, reservaBloques, reservas, tarifas } from './db/schema';
import { crearCuenta } from './cuenta';
import { idValido, type Complejo } from './reservas';
import { esPrefijo } from '../dominio/codigo';
import { faltantes } from '../dominio/perfil';
import { soloActivas } from '../dominio/reserva';
import { MAX_ADELANTO_FIJO, MAX_PRECIO, MIN_PRECIO, PORCENTAJES_ADELANTO } from '../dominio/precio';
import { TAMANOS, type Tamano } from '../dominio/tamano';
import { ahoraLima, esHora } from '../dominio/tiempo';

type Resultado<T> = Promise<T | { error: string }>;

// Topes del piloto. No son límites técnicos, son lo que una cancha de barrio necesita y lo que
// el panel se banca sin volverse un formulario de oficina.
export const MAX_CANCHAS = 12;
const MAX_FRANJAS = 8;

export const listarCanchas = (db: DB, c: Complejo) =>
	db.select().from(canchas).where(eq(canchas.complejoId, c.id)).orderBy(canchas.orden);

// Las que se ofrecen hoy en los selectores y calendarios; `listarCanchas` trae también las apagadas.
export const canchasActivas = async (db: DB, c: Complejo) => soloActivas(await listarCanchas(db, c));

// Cuántas reservas por jugar tiene cada cancha, sin contar bloqueos: lo que el dueño tiene que
// saber antes de apagar una.
export async function futurasPorCancha(db: DB, c: Complejo): Promise<Map<number, number>> {
	const filas = await db
		.select({ canchaId: reservaBloques.canchaId, cuantas: countDistinct(reservaBloques.reservaId) })
		.from(reservaBloques)
		.innerJoin(reservas, eq(reservas.id, reservaBloques.reservaId))
		.where(
			and(
				eq(reservas.complejoId, c.id),
				ne(reservas.estado, 'bloqueo'),
				eq(reservaBloques.activa, true),
				gte(reservaBloques.inicio, ahoraLima())
			)
		)
		.groupBy(reservaBloques.canchaId);
	return new Map(filas.map((f) => [f.canchaId, f.cuantas]));
}

// Apagar o volver a prender una cancha. Sus reservas no se tocan: las futuras se juegan igual.
export async function activarCancha(db: DB, c: Complejo, id: number, activa: boolean): Resultado<{ nombre: string }> {
	if (!idValido(id)) return { error: 'Esa cancha ya no está.' };
	const mias = await listarCanchas(db, c);
	if (!activa && mias.filter((x) => x.activa && x.id !== id).length === 0)
		return { error: 'Tiene que quedarte al menos una cancha activa.' };
	const [fila] = await db
		.update(canchas)
		.set({ activa })
		.where(and(eq(canchas.id, id), eq(canchas.complejoId, c.id)))
		.returning({ nombre: canchas.nombre });
	return fila ?? { error: 'Esa cancha ya no está.' };
}

export const listarTarifas = (db: DB, c: Complejo) =>
	db
		.select()
		.from(tarifas)
		.where(eq(tarifas.complejoId, c.id))
		.orderBy(tarifas.tipoDia, tarifas.horaInicio);

// shortcut: trae las filas solo para contarlas, dos consultas por cada página del panel; pasar a
// count(*) si alguna cancha llega a tener muchas franjas o se nota lento.
export async function faltantesDe(db: DB, c: Complejo) {
	const [cs, ts] = await Promise.all([listarCanchas(db, c), listarTarifas(db, c)]);
	return faltantes(c, cs.length, ts.length);
}

const nombreValido = (nombre: string) => nombre.length >= 2 && nombre.length <= 40;
const esTamano = (t: string): t is Tamano => (TAMANOS as readonly string[]).includes(t);
// Las canchas que se alquilan juntas como "grande" comparten grupo, y el tamaño del grupo vive
// aparte en `tamanoGrande`. Tocar una sola dejaría al jugador viendo una grande que ya no existe.
// shortcut: armar y deshacer grupos grandes no está en el panel, se hace en la semilla; agregarlo
// cuando una cancha quiera partir su grande en dos.
const EN_GRUPO = 'Esta cancha se alquila junta con otra como cancha grande, así que no se toca desde aquí.';

export async function crearCancha(db: DB, c: Complejo, nombre: string, tamano: string): Resultado<{ ok: true }> {
	nombre = nombre.trim();
	if (!nombreValido(nombre)) return { error: 'El nombre de la cancha va entre 2 y 40 letras.' };
	if (!esTamano(tamano)) return { error: 'Elige un tamaño de la lista.' };

	const actuales = await listarCanchas(db, c);
	if (actuales.length >= MAX_CANCHAS)
		return { error: `Por ahora el panel maneja hasta ${MAX_CANCHAS} canchas.` };

	// El número es el que el jugador ve en la cuadrícula. Sale del mayor que haya hoy, así que al
	// borrar la última el número se reusa; no molesta porque solo se borran canchas sin historial.
	const numero = Math.max(0, ...actuales.map((x) => x.numero)) + 1;
	await db.insert(canchas).values({ complejoId: c.id, numero, nombre, tamano, orden: numero });
	return { ok: true };
}

export async function editarCancha(
	db: DB,
	c: Complejo,
	id: number,
	nombre: string,
	tamano: string
): Resultado<{ ok: true }> {
	nombre = nombre.trim();
	if (!idValido(id)) return { error: 'Esa cancha ya no está.' };
	if (!nombreValido(nombre)) return { error: 'El nombre de la cancha va entre 2 y 40 letras.' };
	if (!esTamano(tamano)) return { error: 'Elige un tamaño de la lista.' };

	const mia = (await listarCanchas(db, c)).find((x) => x.id === id);
	if (!mia) return { error: 'Esa cancha ya no está.' };
	if (mia.grupoGrande && mia.tamano !== tamano) return { error: EN_GRUPO };

	const filas = await db
		.update(canchas)
		.set({ nombre, tamano })
		.where(and(eq(canchas.id, id), eq(canchas.complejoId, c.id)))
		.returning({ id: canchas.id });
	return filas.length ? { ok: true } : { error: 'Esa cancha ya no está.' };
}

// Borrar una cancha con historial rompería sus reservas y sus boletas, así que no se borra: se
// avisa, y para dejar de alquilarla está el interruptor de activa (`activarCancha`).
export async function quitarCancha(db: DB, c: Complejo, id: number): Resultado<{ ok: true }> {
	if (!idValido(id)) return { error: 'Esa cancha ya no está.' };
	const mias = await listarCanchas(db, c);
	const mia = mias.find((x) => x.id === id);
	if (!mia) return { error: 'Esa cancha ya no está.' };
	if (mias.length === 1) return { error: 'Tiene que quedarte al menos una cancha.' };
	if (mia.grupoGrande) return { error: EN_GRUPO };

	const [usada] = await db
		.select({ id: reservaBloques.id })
		.from(reservaBloques)
		.where(eq(reservaBloques.canchaId, id))
		.limit(1);
	if (usada)
		return { error: 'Esta cancha ya tiene reservas anotadas, así que no se puede borrar. Puedes desactivarla.' };

	await db.delete(canchas).where(and(eq(canchas.id, id), eq(canchas.complejoId, c.id)));
	return { ok: true };
}

export type FranjaNueva = {
	id: number | null;
	tipoDia: string;
	horaInicio: string;
	horaFin: string;
	precioMedia: number;
	precioGrande: number;
};

// Una franja dice cuánto cuesta la hora entre dos horas de un tipo de día. No pueden pisarse:
// el precio de un bloque sale de la única franja que lo contiene.
// shortcut: no se exige que la franja caiga dentro del horario de atención; una franja de más no
// cobra nada porque ahí no hay bloques. Validarlo si el horario pasa a editarse desde el panel.
export async function guardarFranja(db: DB, c: Complejo, f: FranjaNueva): Resultado<{ ok: true }> {
	if (f.id !== null && !idValido(f.id)) return { error: 'Esa franja ya no está.' };
	if (f.tipoDia !== 'semana' && f.tipoDia !== 'finde')
		return { error: 'Elige si la franja es de semana o de fin de semana.' };
	if (!esHora(f.horaInicio) || !esHora(f.horaFin))
		return { error: 'Las horas van en punto o y media, como 09:00 o 14:30.' };
	if (f.horaInicio >= f.horaFin)
		return { error: 'La hora de inicio tiene que ser menor que la de fin.' };
	for (const precio of [f.precioMedia, f.precioGrande])
		if (!Number.isInteger(precio) || precio < MIN_PRECIO || precio > MAX_PRECIO)
			return { error: 'Los precios por hora van entre S/ 1.00 y S/ 1000.00.' };
	if (f.precioGrande < f.precioMedia)
		return { error: 'La cancha grande no puede costar menos que una cancha suelta.' };

	const existentes = await listarTarifas(db, c);
	const otras = existentes.filter((t) => t.tipoDia === f.tipoDia && t.id !== f.id);
	if (otras.some((t) => f.horaInicio < t.horaFin && t.horaInicio < f.horaFin))
		return { error: 'Esa franja se cruza con otra que ya tienes.' };
	if (f.id === null && existentes.length >= MAX_FRANJAS)
		return {
			error: `Por ahora el panel maneja hasta ${MAX_FRANJAS} franjas de precio entre semana y fin de semana.`
		};

	const valores = {
		tipoDia: f.tipoDia,
		horaInicio: f.horaInicio,
		horaFin: f.horaFin,
		precioMedia: f.precioMedia,
		precioGrande: f.precioGrande
	} as const;

	if (f.id === null) {
		await db.insert(tarifas).values({ complejoId: c.id, ...valores });
		return { ok: true };
	}
	const filas = await db
		.update(tarifas)
		.set(valores)
		.where(and(eq(tarifas.id, f.id), eq(tarifas.complejoId, c.id)))
		.returning({ id: tarifas.id });
	return filas.length ? { ok: true } : { error: 'Esa franja ya no está.' };
}

export async function quitarFranja(db: DB, c: Complejo, id: number): Resultado<{ ok: true }> {
	if (!idValido(id)) return { error: 'Esa franja ya no está.' };
	const todas = await listarTarifas(db, c);
	const esa = todas.find((t) => t.id === id);
	if (!esa) return { error: 'Esa franja ya no está.' };
	// Sin ninguna franja de su tipo de día, ese día entero se queda sin precio y nadie puede reservar.
	if (!todas.some((t) => t.id !== id && t.tipoDia === esa.tipoDia))
		return { error: 'Tiene que quedarte al menos una franja de precio para esos días.' };

	await db.delete(tarifas).where(and(eq(tarifas.id, id), eq(tarifas.complejoId, c.id)));
	return { ok: true };
}

// El adelanto se elige para toda la cancha: un porcentaje de la lista o un monto fijo en céntimos.
// Solo toca las reservas que vengan; las que ya existen guardan el adelanto con el que nacieron.
export async function guardarAdelanto(
	db: DB,
	c: Complejo,
	modo: string,
	porcentaje: number,
	fijo: number
): Resultado<{ ok: true }> {
	if (modo === 'porcentaje') {
		if (!PORCENTAJES_ADELANTO.includes(porcentaje))
			return { error: 'El porcentaje va de 10% a 50%, de 5 en 5.' };
		await db
			.update(complejos)
			.set({ porcentajeAdelanto: porcentaje, adelantoFijo: null })
			.where(eq(complejos.id, c.id));
		return { ok: true };
	}
	if (modo === 'fijo') {
		if (!Number.isInteger(fijo) || fijo < 100 || fijo > MAX_ADELANTO_FIJO)
			return { error: `El monto fijo va de S/ 1.00 a S/ ${MAX_ADELANTO_FIJO / 100}.00.` };
		await db.update(complejos).set({ adelantoFijo: fijo }).where(eq(complejos.id, c.id));
		return { ok: true };
	}
	return { error: 'Elige porcentaje o monto fijo.' };
}

// Rutas propias de la web: una cancha con ese slug quedaría tapada por ellas.
const RUTAS_PROPIAS = ['admin', 'planes', 'fotos', 'como-reservar'];

// Alta de una cancha nueva desde el panel super: el complejo vacío y su dueño. El dueño completa lo
// demás (teléfonos, canchas, tarifas) en el asistente de su primer ingreso; mientras le falten
// canchas o tarifas, su página no toma reservas.
// shortcut: el horario nace de 09:00 a 22:00, el acordado, y por ahora solo se cambia en la base:
// el panel todavía no tiene dónde editarlo. Sumar ese campo a Mi página cuando una cancha lo pida.
export async function crearComplejo(
	db: DB,
	d: { nombre: string; slug: string; prefijo: string; usuario: string; password: string }
): Resultado<{ usuario: string; slug: string }> {
	const nombre = d.nombre.trim().replace(/\s+/g, ' ');
	const slug = d.slug.trim().toLowerCase();
	const prefijo = d.prefijo.trim().toUpperCase();
	if (nombre.length < 2 || nombre.length > 60)
		return { error: 'El nombre de la cancha va entre 2 y 60 letras.' };
	if (!/^[a-z0-9-]{3,30}$/.test(slug) || RUTAS_PROPIAS.includes(slug))
		return {
			error: 'El enlace va de 3 a 30 letras minúsculas, números o guiones, y no puede ser una ruta de Reserva11.'
		};
	if (!esPrefijo(prefijo)) return { error: 'El prefijo son 2 o 3 letras, como HJ o ARE.' };

	// Los únicos de slug y prefijo deciden: dos altas a la vez no se quedan con el mismo.
	const [nuevo] = await db
		.insert(complejos)
		.values({ slug, prefijo, nombre, whatsapp: '', direccion: '', horaApertura: '09:00', horaCierre: '22:00' })
		.onConflictDoNothing()
		.returning({ id: complejos.id });
	if (!nuevo) return { error: 'Ese enlace o ese prefijo ya los usa otra cancha.' };

	const r = await crearCuenta(db, {
		complejoId: nuevo.id,
		rol: 'duenio',
		nombre: '',
		usuario: d.usuario,
		email: '',
		password: d.password
	});
	if ('error' in r) {
		// La cancha recién nacida no tiene nada colgado: se borra para que el super pueda reintentar.
		await db.delete(complejos).where(eq(complejos.id, nuevo.id));
		return r;
	}
	return { usuario: r.usuario, slug };
}
