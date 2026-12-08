import { error, fail, redirect } from '@sveltejs/kit';
import { eq } from 'drizzle-orm';
import { codigosPosibles } from '#lib/dominio/codigo.ts';
import { conectar } from '#lib/server/db/index.ts';
import { complejos } from '#lib/server/db/schema.ts';
import { reservaPublica } from '#lib/server/reservas.ts';
import type { Actions, PageServerLoad } from './$types';

async function buscar(slug: string) {
	const db = conectar();
	const [complejo] = await db.select().from(complejos).where(eq(complejos.slug, slug));
	if (!complejo) error(404, 'No encontramos esta cancha.');
	if (!complejo.activo) error(410, 'Esta cancha no está tomando reservas por ahora.');
	return { db, complejo };
}

export const load: PageServerLoad = async ({ params }) => {
	const { complejo } = await buscar(params.complejo);
	return {
		complejo: { nombre: complejo.nombre, slug: complejo.slug, whatsapp: complejo.whatsapp, prefijo: complejo.prefijo }
	};
};

export const actions: Actions = {
	// shortcut: nadie cuenta los intentos, así que se pueden probar códigos de a uno. Con 32^6
	// combinaciones no vale la pena hoy; ponerle freno por IP junto con la seguridad posterior al MVP.
	default: async ({ request, params }) => {
		const { db, complejo } = await buscar(params.complejo);
		const f = await request.formData();
		let reserva = null;
		for (const codigo of codigosPosibles(String(f.get('codigo') ?? ''), complejo.prefijo))
			reserva ??= await reservaPublica(db, complejo, codigo);
		// El mismo mensaje para un código mal escrito y para uno de otra cancha: así nadie usa esta
		// pantalla para averiguar qué códigos existen.
		if (!reserva)
			return fail(404, {
				codigo: String(f.get('codigo') ?? ''),
				error: 'No encontramos ninguna reserva con ese código en esta cancha. Revisa que esté completo.'
			});
		redirect(303, `/${complejo.slug}/reserva/${reserva.codigo}`);
	}
};
