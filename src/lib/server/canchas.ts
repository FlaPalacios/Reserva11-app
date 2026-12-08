import { and, eq } from 'drizzle-orm';
import type { DB } from './db';
import { canchas, complejos, reservaBloques, tarifas } from './db/schema';
import { idValido, type Complejo } from './reservas';
import { MAX_ADELANTO_FIJO, MAX_PRECIO, MIN_PRECIO, PORCENTAJES_ADELANTO } from '../dominio/precio';
import { TAMANOS, type Tamano } from '../dominio/tamano';
import { esHora } from '../dominio/tiempo';

type Resultado<T> = Promise<T | { error: string }>;

// Topes del piloto. No son límites técnicos, son lo que una cancha de barrio necesita y lo que
// el panel se banca sin volverse un formulario de oficina.
const MAX_CANCHAS = 12;
const MAX_FRANJAS = 8;

export const listarCanchas = (db: DB, c: Complejo) =>
	db.select().from(canchas).where(eq(canchas.complejoId, c.id)).orderBy(canchas.orden);

export const listarTarifas = (db: DB, c: Complejo) =>
	db
		.select()
		.from(tarifas)
		.where(eq(tarifas.complejoId, c.id))
		.orderBy(tarifas.tipoDia, tarifas.horaInicio);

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
// avisa. shortcut: sin "archivar" una cancha que dejó de alquilarse; agregarlo si alguna la cierra.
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
	if (usada) return { error: 'Esta cancha ya tiene reservas anotadas, así que no se puede borrar.' };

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
