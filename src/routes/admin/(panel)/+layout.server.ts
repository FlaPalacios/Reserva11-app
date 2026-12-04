import { contexto } from '#lib/server/admin.ts';
import type { LayoutServerLoad } from './$types';

export const load: LayoutServerLoad = async ({ locals }) => {
	const { complejo, admin } = await contexto(locals);
	return {
		complejo: { nombre: complejo.nombre, slug: complejo.slug },
		esSuper: admin.rol === 'super',
		// El nombre recién existe desde la pantalla de cuenta; antes de eso la barra muestra el correo.
		admin: { nombre: admin.nombre || admin.email, rol: admin.rol }
	};
};
