import { error, fail } from '@sveltejs/kit';
import { eq } from 'drizzle-orm';
import { conectar } from '#lib/server/db/index.ts';
import { complejos } from '#lib/server/db/schema.ts';
import { marcarPagada, reservaPublica } from '#lib/server/reservas.ts';
import type { Actions, PageServerLoad } from './$types';

async function buscar(slug: string) {
	const db = conectar();
	const [complejo] = await db.select().from(complejos).where(eq(complejos.slug, slug));
	if (!complejo) error(404, 'No encontramos esta cancha.');
	if (!complejo.activo) error(410, 'Esta cancha no está tomando reservas por ahora.');
	return { db, complejo };
}

export const load: PageServerLoad = async ({ params }) => {
	const { db, complejo } = await buscar(params.complejo);
	const reserva = await reservaPublica(db, complejo, params.codigo);
	if (!reserva) error(404, 'No encontramos esta reserva.');
	return {
		reserva,
		complejo: {
			nombre: complejo.nombre,
			whatsapp: complejo.whatsapp,
			minutosTolerancia: complejo.minutosTolerancia,
			// El recado del dueño es para quien ya tiene su horario: antes de eso no se manda.
			mensajeBoleta: reserva.estado === 'confirmada' ? complejo.mensajeBoleta : null
		}
	};
};

export const actions: Actions = {
	default: async ({ request, params }) => {
		const { db, complejo } = await buscar(params.complejo);
		const f = await request.formData();
		const r = await marcarPagada(db, complejo, params.codigo, String(f.get('operacion') ?? ''));
		return 'error' in r ? fail(400, { error: r.error }) : { ok: true };
	}
};
