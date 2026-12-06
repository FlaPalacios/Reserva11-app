import { error, fail, redirect } from '@sveltejs/kit';
import { eq } from 'drizzle-orm';
import { conectar } from '#lib/server/db/index.ts';
import { admins } from '#lib/server/db/schema.ts';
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

export const load: PageServerLoad = async ({ locals }) => {
	const { admin } = await quien(locals);
	if (!admin.debeCambiar) redirect(303, admin.rol === 'super' ? '/admin/complejos' : '/admin');
	return { nombre: admin.nombre || admin.usuario, minPassword: MIN_PASSWORD };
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
		redirect(303, admin.rol === 'super' ? '/admin/complejos' : '/admin');
	}
};
