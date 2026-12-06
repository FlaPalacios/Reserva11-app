import { soloDuenio } from '#lib/server/admin.ts';
import { listarRegistros } from '#lib/server/registro.ts';
import { ahoraLima, rangoDeDias, sumarDias } from '#lib/dominio/tiempo.ts';
import type { PageServerLoad } from './$types';

// Un mes para atrás: lo que se mira es lo de ayer y lo de la semana pasada.
const DIAS_ATRAS = 30;

export const load: PageServerLoad = async ({ locals, url }) => {
	const { db, complejo } = await soloDuenio(locals);
	const hoy = ahoraLima().slice(0, 10);
	const [desde, hasta] = rangoDeDias(
		url.searchParams.get('desde') ?? '',
		url.searchParams.get('hasta') ?? '',
		[sumarDias(hoy, -DIAS_ATRAS), hoy]
	);
	return { hoy, desde, hasta, registros: await listarRegistros(db, complejo.id, desde, hasta) };
};
