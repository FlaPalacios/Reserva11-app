import { redirect } from '@sveltejs/kit';
import type { Handle } from '@sveltejs/kit/hooks';
import { env } from 'cloudflare:workers';
import { COOKIE_PREFS, leerPreferencias, type Preferencias } from '#lib/dominio/preferencias.ts';
import { leerSesion } from '#lib/server/sesion.ts';

// Todo lo que cuelga de /admin exige sesión, incluidas las acciones de formulario.
export const handle: Handle = async ({ event, resolve }) => {
	const ruta = event.url.pathname;
	if (ruta !== '/admin' && !ruta.startsWith('/admin/')) return resolve(event);

	event.locals.admin = await leerSesion(env.SESSION_SECRET, event.cookies.get('sesion'));
	if (!event.locals.admin && ruta !== '/admin/login') redirect(303, '/admin/login');

	// Las preferencias cuelgan del <html> y solo en el panel: ahí el tamaño de letra mueve los rem
	// de todas las pantallas, y el tema oscuro no se asoma a la web del jugador. Van desde el
	// servidor para que la primera pantalla ya salga como la dejó el dueño.
	const prefs = leerPreferencias(event.cookies.get(COOKIE_PREFS));
	return resolve(event, {
		transformPageChunk: ({ html }) => html.replace('<html lang="es-PE">', `<html lang="es-PE" ${atributos(prefs)}>`)
	});
};

const atributos = (prefs: Preferencias) =>
	Object.entries(prefs)
		.map(([ajuste, valor]) => `data-${ajuste}="${valor}"`)
		.join(' ');
