import { contexto } from '#lib/server/admin.ts';
import { faltantesDe } from '#lib/server/canchas.ts';
import { COOKIE_PREFS, leerPreferencias } from '#lib/dominio/preferencias.ts';
import type { LayoutServerLoad } from './$types';

export const load: LayoutServerLoad = async ({ locals, cookies }) => {
	const { db, complejo, admin } = await contexto(locals);
	return {
		// Van en el HTML desde el servidor: así la pantalla no parpadea con el tema de fábrica.
		prefs: leerPreferencias(cookies.get(COOKIE_PREFS)),
		complejo: { nombre: complejo.nombre, slug: complejo.slug },
		esSuper: admin.rol === 'super',
		// Lo que el dueño omitió en el asistente. El encargado no puede completarlo: a él no se le avisa.
		falta: admin.rol === 'encargado' ? [] : await faltantesDe(db, complejo),
		puedeAdministrar: admin.rol !== 'encargado',
		// El nombre recién existe desde la pantalla de cuenta; antes de eso la barra muestra el usuario.
		admin: { nombre: admin.nombre || admin.usuario, rol: admin.rol }
	};
};
