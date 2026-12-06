import { soloDuenio } from '#lib/server/admin.ts';
import { analisisEnRango } from '#lib/server/analitica.ts';
import { ahoraLima, rangoDeDias, sumarDias } from '#lib/dominio/tiempo.ts';
import type { PageServerLoad } from './$types';

// El mes que acaba de pasar es lo que el dueño mira: desde hace treinta días hasta hoy. Si estira
// el rango hacia adelante, las confirmadas de esos días cuentan como canchas alquiladas, porque ya
// están separadas y pagadas a medias; el saldo de las que no se jugaron no entra en "falta cobrar".
const DIAS_ATRAS = 30;

export const load: PageServerLoad = async ({ locals, url }) => {
	const { db, complejo } = await soloDuenio(locals);
	const hoy = ahoraLima().slice(0, 10);
	const [desde, hasta] = rangoDeDias(
		url.searchParams.get('desde') ?? '',
		url.searchParams.get('hasta') ?? '',
		[sumarDias(hoy, -DIAS_ATRAS), hoy]
	);
	return { hoy, desde, hasta, resumen: await analisisEnRango(db, complejo, desde, hasta) };
};
