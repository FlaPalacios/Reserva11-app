import { error, fail, redirect } from '@sveltejs/kit';
import { eq } from 'drizzle-orm';
import { conectar } from '#lib/server/db/index.ts';
import { canchas, complejos, tarifas } from '#lib/server/db/schema.ts';
import { crearReserva, diasReservables, ocupacionEntre } from '#lib/server/reservas.ts';
import { ahoraLima } from '#lib/dominio/tiempo.ts';
import { soloActivas } from '#lib/dominio/reserva.ts';
import { clavesDe, enlaceValido, faltantes, mapaIncrustado, serviciosDe } from '#lib/dominio/perfil.ts';
import type { Actions, PageServerLoad } from './$types';

async function buscarComplejo(slug: string) {
	const db = conectar();
	const [complejo] = await db.select().from(complejos).where(eq(complejos.slug, slug));
	if (!complejo) error(404, 'No encontramos esta cancha.');
	if (!complejo.activo) error(410, 'Esta cancha no está tomando reservas por ahora.');
	return { db, complejo };
}

export const load: PageServerLoad = async ({ params, url }) => {
	const { db, complejo } = await buscarComplejo(params.complejo);
	const dias = diasReservables();
	const pedida = url.searchParams.get('fecha') ?? '';
	const fecha = dias.includes(pedida) ? pedida : dias[0];
	const { nombre, direccion, descripcion, whatsapp } = complejo;
	const { horaApertura, horaCierre, porcentajeAdelanto, adelantoFijo, minutosRetencion } = complejo;

	const lasCanchas = soloActivas(
		await db.select().from(canchas).where(eq(canchas.complejoId, complejo.id)).orderBy(canchas.orden)
	);
	const lasTarifas = await db.select().from(tarifas).where(eq(tarifas.complejoId, complejo.id)).orderBy(tarifas.horaInicio);

	return {
		// Una cancha recién creada, a la que el dueño todavía no le puso canchas, tarifas o WhatsApp,
		// muestra su página pero no el calendario.
		reservable: faltantes(complejo, lasCanchas.length, lasTarifas.length).length === 0,
		complejo: {
			slug: complejo.slug,
			nombre,
			direccion,
			descripcion,
			mapaUrl: enlaceValido(complejo.mapaUrl ?? ''),
			// El mapa incrustado solo aparece si el enlace del dueño traía coordenadas.
			mapa: complejo.coordenadas ? mapaIncrustado(complejo.coordenadas) : null,
			servicios: serviciosDe(complejo.servicios),
			fotos: clavesDe(complejo.fotos),
			fotoPerfil: complejo.fotoPerfil,
			fotoPortada: complejo.fotoPortada,
			whatsapp,
			telefono2: complejo.telefono2,
			horaApertura,
			horaCierre,
			porcentajeAdelanto,
			adelantoFijo,
			minutosRetencion,
			reglas: complejo.reglas
		},
		canchas: lasCanchas,
		tarifas: lasTarifas,
		// Toda la ventana de golpe: la cuadrícula muestra varios días a la vez.
		ocupacion: await ocupacionEntre(db, complejo, dias[0], dias.at(-1)!),
		dias,
		fecha,
		ahora: ahoraLima()
	};
};

export const actions: Actions = {
	default: async ({ request, params }) => {
		const { db, complejo } = await buscarComplejo(params.complejo);
		// Sin canchas o sin tarifas la reserva ya falla sola; sin WhatsApp no habría a quién yapear.
		if (!complejo.whatsapp) return fail(400, { error: 'Esta cancha todavía no toma reservas por la web.' });
		const f = await request.formData();
		const nombre = String(f.get('nombre') ?? '').trim();
		const telefono = String(f.get('telefono') ?? '').replace(/\D/g, '');
		const r = await crearReserva(db, complejo, {
			canchaId: Number(f.get('canchaId')),
			esGrande: f.get('esGrande') === 'si',
			inicio: String(f.get('inicio') ?? ''),
			fin: String(f.get('fin') ?? ''),
			nombre,
			telefono
		});
		if ('error' in r) return fail(400, { error: r.error });
		redirect(303, `/${params.complejo}/reserva/${r.codigo}`);
	}
};
