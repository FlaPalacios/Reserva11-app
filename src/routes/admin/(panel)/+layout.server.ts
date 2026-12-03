import { contexto } from '#lib/server/admin.ts';
import type { LayoutServerLoad } from './$types';

export const load: LayoutServerLoad = async ({ locals }) => {
	const { complejo, admin } = await contexto(locals);
	return {
		complejo: { nombre: complejo.nombre, slug: complejo.slug },
		esSuper: admin.rol === 'super',
		admin: admin.email
	};
};
