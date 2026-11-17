import { redirect } from '@sveltejs/kit';
import type { Handle } from '@sveltejs/kit/hooks';
import { env } from 'cloudflare:workers';
import { leerSesion } from '#lib/server/sesion.ts';

// Todo lo que cuelga de /admin exige sesión, incluidas las acciones de formulario.
export const handle: Handle = async ({ event, resolve }) => {
	const ruta = event.url.pathname;
	if (ruta === '/admin' || ruta.startsWith('/admin/')) {
		event.locals.admin = await leerSesion(env.SESSION_SECRET, event.cookies.get('sesion'));
		if (!event.locals.admin && ruta !== '/admin/login') redirect(303, '/admin/login');
	}
	return resolve(event);
};
