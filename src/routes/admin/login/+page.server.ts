import { fail, redirect } from '@sveltejs/kit';
import { env } from 'cloudflare:workers';
import { eq } from 'drizzle-orm';
import { conectar } from '#lib/server/db/index.ts';
import { admins } from '#lib/server/db/schema.ts';
import { crearSesion, DIAS_SESION, verificarPassword } from '#lib/server/sesion.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals, cookies }) => {
	if (!locals.admin) return;
	const [admin] = await conectar()
		.select({ id: admins.id })
		.from(admins)
		.where(eq(admins.id, locals.admin.adminId));
	if (admin) redirect(303, '/admin');
	// La cuenta de la cookie ya no existe: sin esto el panel responde 401 y el login rebota al
	// panel, así que nadie podría volver a entrar.
	cookies.delete('sesion', { path: '/' });
};

export const actions: Actions = {
	// shortcut: sin límite de intentos, agregar regla de rate limiting de Cloudflare sobre /admin/login antes de producción
	default: async ({ request, cookies }) => {
		const f = await request.formData();
		const email = String(f.get('email') ?? '').trim().toLowerCase();
		const [admin] = await conectar().select().from(admins).where(eq(admins.email, email));
		if (!admin || !(await verificarPassword(String(f.get('password') ?? ''), admin.passwordHash)))
			return fail(400, { email, error: 'Correo o contraseña incorrectos.' });

		// El super no es dueño de ninguna cancha: entra sin complejo y elige uno de la lista.
		const sesion = await crearSesion(env.SESSION_SECRET, {
			adminId: admin.id,
			complejoId: admin.complejoId ?? 0
		});
		cookies.set('sesion', sesion, { path: '/', httpOnly: true, sameSite: 'lax', maxAge: DIAS_SESION * 86400 });
		redirect(303, admin.rol === 'super' ? '/admin/complejos' : '/admin');
	}
};
