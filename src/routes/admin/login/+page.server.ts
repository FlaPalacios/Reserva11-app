import { fail, redirect } from '@sveltejs/kit';
import { env } from 'cloudflare:workers';
import { eq } from 'drizzle-orm';
import { conectar } from '#lib/server/db/index.ts';
import { admins } from '#lib/server/db/schema.ts';
import { crearSesion, DIAS_SESION, verificarPassword } from '#lib/server/sesion.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = ({ locals }) => {
	if (locals.admin) redirect(303, '/admin');
};

export const actions: Actions = {
	// shortcut: sin límite de intentos, agregar regla de rate limiting de Cloudflare sobre /admin/login antes de producción
	default: async ({ request, cookies }) => {
		const f = await request.formData();
		const email = String(f.get('email') ?? '').trim().toLowerCase();
		const [admin] = await conectar().select().from(admins).where(eq(admins.email, email));
		if (!admin || !(await verificarPassword(String(f.get('password') ?? ''), admin.passwordHash)))
			return fail(400, { email, error: 'Correo o contraseña incorrectos.' });

		const sesion = await crearSesion(env.SESSION_SECRET, { adminId: admin.id, complejoId: admin.complejoId });
		cookies.set('sesion', sesion, { path: '/', httpOnly: true, sameSite: 'lax', maxAge: DIAS_SESION * 86400 });
		redirect(303, '/admin');
	}
};
