import { error } from '@sveltejs/kit';
import { eq } from 'drizzle-orm';
import { conectar } from '#lib/server/db/index.ts';
import { complejos } from '#lib/server/db/schema.ts';
import { reservaPublica } from '#lib/server/reservas.ts';
import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ params }) => {
	const db = conectar();
	const [complejo] = await db.select().from(complejos).where(eq(complejos.slug, params.complejo));
	const reserva = complejo && (await reservaPublica(db, complejo, params.codigo));
	if (!reserva) error(404, 'No encontramos esta reserva.');
	return {
		reserva,
		complejo: {
			nombre: complejo.nombre,
			whatsapp: complejo.whatsapp,
			minutosTolerancia: complejo.minutosTolerancia
		}
	};
};
