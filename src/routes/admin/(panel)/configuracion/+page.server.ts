import { contexto } from '#lib/server/admin.ts';
import { COOKIE_PREFS, desdeFormulario, escribirPreferencias } from '#lib/dominio/preferencias.ts';
import type { Actions } from './$types';

// Un año: es cómo quiere ver el panel en este aparato, no una sesión.
const UN_ANIO = 60 * 60 * 24 * 365;

export const actions: Actions = {
	default: async ({ request, cookies, locals }) => {
		await contexto(locals);
		const guardado = escribirPreferencias(desdeFormulario(await request.formData()));
		// Todo como viene de fábrica: no hace falta cargar con la cookie en cada pedido.
		if (guardado)
			cookies.set(COOKIE_PREFS, guardado, {
				path: '/admin',
				httpOnly: true,
				sameSite: 'lax',
				maxAge: UN_ANIO
			});
		else cookies.delete(COOKIE_PREFS, { path: '/admin' });
		return { ok: true };
	}
};
