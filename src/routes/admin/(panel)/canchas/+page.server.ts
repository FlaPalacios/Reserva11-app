import { fail } from '@sveltejs/kit';
import { contexto } from '#lib/server/admin.ts';
import {
	crearCancha,
	editarCancha,
	guardarFranja,
	listarCanchas,
	listarTarifas,
	quitarCancha,
	quitarFranja
} from '#lib/server/canchas.ts';
import { horasSinPrecio } from '#lib/dominio/precio.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => {
	const { db, complejo } = await contexto(locals);
	const { horaApertura, horaCierre } = complejo;
	const [listaCanchas, tarifas] = await Promise.all([
		listarCanchas(db, complejo),
		listarTarifas(db, complejo)
	]);
	const faltan = (tipo: 'semana' | 'finde') =>
		horasSinPrecio(
			tarifas.filter((t) => t.tipoDia === tipo),
			horaApertura,
			horaCierre
		);
	return {
		horario: { horaApertura, horaCierre },
		canchas: listaCanchas,
		tarifas,
		sinPrecio: { semana: faltan('semana'), finde: faltan('finde') }
	};
};

// Los soles del formulario entran como texto y se guardan en céntimos, que es como vive el dinero.
const centimos = (valor: FormDataEntryValue | null) => Math.round(Number(String(valor ?? '')) * 100);

export const actions: Actions = {
	crear: async ({ request, locals }) => {
		const { db, complejo } = await contexto(locals);
		const f = await request.formData();
		const r = await crearCancha(db, complejo, String(f.get('nombre') ?? ''), String(f.get('tamano') ?? ''));
		return 'error' in r ? fail(400, r) : r;
	},

	editar: async ({ request, locals }) => {
		const { db, complejo } = await contexto(locals);
		const f = await request.formData();
		const r = await editarCancha(
			db,
			complejo,
			Number(f.get('id')),
			String(f.get('nombre') ?? ''),
			String(f.get('tamano') ?? '')
		);
		return 'error' in r ? fail(400, r) : r;
	},

	quitar: async ({ request, locals }) => {
		const { db, complejo } = await contexto(locals);
		const r = await quitarCancha(db, complejo, Number((await request.formData()).get('id')));
		return 'error' in r ? fail(400, r) : r;
	},

	franja: async ({ request, locals }) => {
		const { db, complejo } = await contexto(locals);
		const f = await request.formData();
		const id = f.get('id') ? Number(f.get('id')) : null;
		const r = await guardarFranja(db, complejo, {
			id,
			tipoDia: String(f.get('tipoDia') ?? ''),
			horaInicio: String(f.get('horaInicio') ?? ''),
			horaFin: String(f.get('horaFin') ?? ''),
			precioMedia: centimos(f.get('precioMedia')),
			precioGrande: centimos(f.get('precioGrande'))
		});
		return 'error' in r ? fail(400, r) : r;
	},

	quitarFranja: async ({ request, locals }) => {
		const { db, complejo } = await contexto(locals);
		const r = await quitarFranja(db, complejo, Number((await request.formData()).get('id')));
		return 'error' in r ? fail(400, r) : r;
	}
};
