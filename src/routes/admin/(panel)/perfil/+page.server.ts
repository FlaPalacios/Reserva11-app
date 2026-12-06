import { fail } from '@sveltejs/kit';
import { contexto } from '#lib/server/admin.ts';
import { cambiarPassword, guardarNombre } from '#lib/server/cuenta.ts';
import { MIN_PASSWORD } from '#lib/server/sesion.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => {
	const { admin } = await contexto(locals);
	return {
		cuenta: { nombre: admin.nombre ?? '', usuario: admin.usuario, correo: admin.email, rol: admin.rol },
		minPassword: MIN_PASSWORD
	};
};

export const actions: Actions = {
	nombre: async ({ request, locals }) => {
		const { db, admin } = await contexto(locals);
		const nombre = String((await request.formData()).get('nombre') ?? '');
		const r = await guardarNombre(db, admin.id, nombre);
		return 'error' in r ? fail(400, r) : { guardado: 'nombre' };
	},

	clave: async ({ request, locals }) => {
		const { db, admin } = await contexto(locals);
		const f = await request.formData();
		const r = await cambiarPassword(
			db,
			admin.id,
			String(f.get('actual') ?? ''),
			String(f.get('nueva') ?? '')
		);
		return 'error' in r ? fail(400, r) : { guardado: 'clave' };
	}
};
