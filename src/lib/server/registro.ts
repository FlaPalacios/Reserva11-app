import { and, asc, desc, eq, gte, lt } from 'drizzle-orm';
import type { DB } from './db';
import { admins, registros, type Rol } from './db/schema';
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
		// El usuario y no el nombre: el nombre de perfil se cambia, el usuario no.
		usuario: ctx.admin.usuario,
		rol: ctx.admin.rol,
		accion,
		detalle,
		reservaId: reservaId ?? null,
		creadoEn: ahoraLima()
	});
}

// shortcut: trae las 300 más nuevas del rango; cuando una cancha llene eso en un mes, paginar.
const LIMITE = 300;

// Vacío trae a todos; un usuario trae solo lo que hizo esa cuenta.
export const listarRegistros = (db: DB, complejoId: number, desde: string, hasta: string, usuario: string) =>
	db
		.select({
			id: registros.id,
			usuario: registros.usuario,
			nombre: admins.nombre,
			rol: registros.rol,
			detalle: registros.detalle,
			reservaId: registros.reservaId,
			creadoEn: registros.creadoEn
		})
		.from(registros)
		.innerJoin(admins, eq(admins.id, registros.adminId))
		.where(
			and(
				eq(registros.complejoId, complejoId),
				gte(registros.creadoEn, `${desde}T00:00`),
				lt(registros.creadoEn, `${sumarDias(hasta, 1)}T00:00`),
				usuario ? eq(registros.usuario, usuario) : undefined
			)
		)
		.orderBy(desc(registros.creadoEn))
		.limit(LIMITE);

// Los que alguna vez anotaron algo en esta cancha, para el filtro. El super también aparece si
// entró a tocar algo.
export const usuariosDelRegistro = (db: DB, complejoId: number) =>
	db
		.selectDistinct({ usuario: registros.usuario, nombre: admins.nombre })
		.from(registros)
		.innerJoin(admins, eq(admins.id, registros.adminId))
		.where(eq(registros.complejoId, complejoId))
		.orderBy(asc(registros.usuario));
