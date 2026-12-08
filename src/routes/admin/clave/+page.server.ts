import { error, fail, redirect } from '@sveltejs/kit';
import { eq } from 'drizzle-orm';
import { conectar, type DB } from '#lib/server/db/index.ts';
import { admins, complejos } from '#lib/server/db/schema.ts';
import { faltantesDe } from '#lib/server/canchas.ts';
import { salir } from '#lib/server/admin.ts';
import { cambiarPassword } from '#lib/server/cuenta.ts';
import { MIN_PASSWORD } from '#lib/server/sesion.ts';
import type { Actions, PageServerLoad } from './$types';

// Fuera del panel a propósito: aquí llega la cuenta que todavía tiene la contraseña temporal, y el
// panel la rebota a esta pantalla. Por eso no pasa por `contexto`, que la rebotaría de vuelta.
async function quien(locals: App.Locals) {
	if (!locals.admin) error(401, 'Sesión requerida.');
	const db = conectar();
	const [admin] = await db.select().from(admins).where(eq(admins.id, locals.admin.adminId));
	if (!admin || !admin.activo) error(401, 'Sesión requerida.');
	return { db, admin };
}

// El dueño de una cancha a medio armar sigue al asistente: este es su paso 1. Si la cancha ya está
// lista (por ejemplo, le repusieron la clave), entra directo.
async function armando(db: DB, admin: { rol: string; complejoId: number | null }) {
	if (admin.rol !== 'duenio' || !admin.complejoId) return false;
	const [c] = await db.select().from(complejos).where(eq(complejos.id, admin.complejoId));
	return !!c && (await faltantesDe(db, c)).length > 0;
}

export const load: PageServerLoad = async ({ locals }) => {
	const { db, admin } = await quien(locals);
	if (!admin.debeCambiar) redirect(303, admin.rol === 'super' ? '/admin/complejos' : '/admin');
	return { nombre: admin.nombre || admin.usuario, minPassword: MIN_PASSWORD, asistente: await armando(db, admin) };
};

export const actions: Actions = {
	// Quien no se acuerda de la contraseña que le pasaron necesita poder salir: sin esto queda
	// dando vueltas en esta pantalla, porque el panel entero lo manda de vuelta aquí.
	salir,

	cambiar: async ({ request, locals }) => {
		const { db, admin } = await quien(locals);
		const f = await request.formData();
		const r = await cambiarPassword(
			db,
			admin.id,
			String(f.get('actual') ?? ''),
			String(f.get('nueva') ?? '')
		);
		if ('error' in r) return fail(400, r);
		if (await armando(db, admin)) redirect(303, '/admin/bienvenida');
		redirect(303, admin.rol === 'super' ? '/admin/complejos' : '/admin');
	}
};
