import { error } from '@sveltejs/kit';
import { eq } from 'drizzle-orm';
import { conectar } from './db';
import { complejos } from './db/schema';

// Base de datos y complejo del admin en sesión. El complejo sale solo de la cookie firmada.
export async function contexto(locals: App.Locals) {
	if (!locals.admin) error(401, 'Sesión requerida.');
	const db = conectar();
	const [complejo] = await db.select().from(complejos).where(eq(complejos.id, locals.admin.complejoId));
	if (!complejo) error(404, 'Complejo no encontrado.');
	return { db, complejo };
}
