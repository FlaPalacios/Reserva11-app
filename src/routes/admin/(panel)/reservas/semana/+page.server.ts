import { contexto } from '#lib/server/admin.ts';
import { agenda } from '#lib/server/reservas.ts';
import { ahoraLima, esFecha, sumarDias } from '#lib/dominio/tiempo.ts';
import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals, url }) => {
	const { db, complejo } = await contexto(locals);
	const pedida = url.searchParams.get('desde') ?? '';
	const desde = esFecha(pedida) ? pedida : ahoraLima().slice(0, 10);
	return {
		dias: Array.from({ length: 7 }, (_, i) => sumarDias(desde, i)),
		agenda: await agenda(db, complejo, desde, sumarDias(desde, 6))
	};
};
