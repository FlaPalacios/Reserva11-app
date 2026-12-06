import { and, desc, eq, gte, lt } from 'drizzle-orm';
import type { DB } from './db';
import { registros, type Rol } from './db/schema';
import { ahoraLima, sumarDias } from '../dominio/tiempo';

// Quién hizo qué en la cancha. Se anota después de que la acción salió bien: el registro cuenta lo
// que pasó, no lo que alguien intentó. El dueño lo lee; el encargado no entra.
type Actor = {
	db: DB;
	complejo: { id: number };
	admin: { id: number; nombre: string | null; usuario: string; rol: Rol };
};

// Si esta línea no se puede escribir, la acción ya pasó: tumbarla aquí dejaría al dueño creyendo
// que no cobró, y cobrando de nuevo. Se avisa por consola y sigue.
// shortcut: un fallo de la base pierde esa línea del registro; meterla en la misma transacción que
// la acción cuando el servidor pase a transacciones.
export async function anotar(ctx: Actor, accion: string, detalle: string, reservaId?: number) {
	try {
		await insertar(ctx, accion, detalle, reservaId);
	} catch (e) {
		console.error('No se pudo anotar en el registro', accion, e);
	}
}

function insertar(ctx: Actor, accion: string, detalle: string, reservaId?: number) {
	return ctx.db.insert(registros).values({
		complejoId: ctx.complejo.id,
		adminId: ctx.admin.id,
		// Copiado, no unido: si mañana la cuenta se renombra, el registro sigue diciendo quién fue.
		quien: ctx.admin.nombre || ctx.admin.usuario,
		rol: ctx.admin.rol,
		accion,
		detalle,
		reservaId: reservaId ?? null,
		creadoEn: ahoraLima()
	});
}

// shortcut: trae las 300 más nuevas del rango; cuando una cancha llene eso en un mes, paginar.
const LIMITE = 300;

export const listarRegistros = (db: DB, complejoId: number, desde: string, hasta: string) =>
	db
		.select()
		.from(registros)
		.where(
			and(
				eq(registros.complejoId, complejoId),
				gte(registros.creadoEn, `${desde}T00:00`),
				lt(registros.creadoEn, `${sumarDias(hasta, 1)}T00:00`)
			)
		)
		.orderBy(desc(registros.creadoEn))
		.limit(LIMITE);
