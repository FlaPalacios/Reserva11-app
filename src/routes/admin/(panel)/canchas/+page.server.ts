import { fail } from '@sveltejs/kit';
import { soloDuenio } from '#lib/server/admin.ts';
import {
	activarCancha,
	crearCancha,
	futurasPorCancha,
	editarCancha,
	guardarAdelanto,
	guardarFranja,
	listarCanchas,
	listarTarifas,
	quitarCancha,
	quitarFranja
} from '#lib/server/canchas.ts';
import { anotar } from '#lib/server/registro.ts';
import { horasSinPrecio, PORCENTAJES_ADELANTO, soles } from '#lib/dominio/precio.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => {
	const { db, complejo } = await soloDuenio(locals);
	const { horaApertura, horaCierre, porcentajeAdelanto, adelantoFijo } = complejo;
	const [listaCanchas, tarifas, futuras] = await Promise.all([
		listarCanchas(db, complejo),
		listarTarifas(db, complejo),
		futurasPorCancha(db, complejo)
	]);
	const faltan = (tipo: 'semana' | 'finde') =>
		horasSinPrecio(
			tarifas.filter((t) => t.tipoDia === tipo),
			horaApertura,
			horaCierre
		);
	return {
		horario: { horaApertura, horaCierre },
		canchas: listaCanchas.map((c) => ({ ...c, futuras: futuras.get(c.id) ?? 0 })),
		tarifas,
		adelanto: { porcentajeAdelanto, adelantoFijo, opciones: PORCENTAJES_ADELANTO },
		sinPrecio: { semana: faltan('semana'), finde: faltan('finde') }
	};
};

// Los soles del formulario entran como texto y se guardan en céntimos, que es como vive el dinero.
const centimos = (valor: FormDataEntryValue | null) => Math.round(Number(String(valor ?? '')) * 100);

export const actions: Actions = {
	crear: async ({ request, locals }) => {
		const ctx = await soloDuenio(locals);
		const f = await request.formData();
		const nombre = String(f.get('nombre') ?? '');
		const r = await crearCancha(ctx.db, ctx.complejo, nombre, String(f.get('tamano') ?? ''));
		if ('error' in r) return fail(400, r);
		await anotar(ctx, 'cancha_nueva', `Agregó la cancha ${nombre.trim()}`);
		return r;
	},

	editar: async ({ request, locals }) => {
		const ctx = await soloDuenio(locals);
		const f = await request.formData();
		const nombre = String(f.get('nombre') ?? '');
		const r = await editarCancha(
			ctx.db,
			ctx.complejo,
			Number(f.get('id')),
			nombre,
			String(f.get('tamano') ?? '')
		);
		if ('error' in r) return fail(400, r);
		await anotar(ctx, 'cancha_editada', `Cambió la cancha ${nombre.trim()}`);
		return r;
	},

	activar: async ({ request, locals }) => {
		const ctx = await soloDuenio(locals);
		const f = await request.formData();
		const activa = f.get('activa') === 'si';
		const r = await activarCancha(ctx.db, ctx.complejo, Number(f.get('id')), activa);
		if ('error' in r) return fail(400, r);
		await anotar(
			ctx,
			activa ? 'cancha_activada' : 'cancha_desactivada',
			`${activa ? 'Volvió a activar' : 'Desactivó'} la cancha ${r.nombre}`
		);
		return { ok: true };
	},

	quitar: async ({ request, locals }) => {
		const ctx = await soloDuenio(locals);
		const r = await quitarCancha(ctx.db, ctx.complejo, Number((await request.formData()).get('id')));
		if ('error' in r) return fail(400, r);
		await anotar(ctx, 'cancha_quitada', 'Quitó una cancha');
		return r;
	},

	franja: async ({ request, locals }) => {
		const ctx = await soloDuenio(locals);
		const f = await request.formData();
		const id = f.get('id') ? Number(f.get('id')) : null;
		const r = await guardarFranja(ctx.db, ctx.complejo, {
			id,
			tipoDia: String(f.get('tipoDia') ?? ''),
			horaInicio: String(f.get('horaInicio') ?? ''),
			horaFin: String(f.get('horaFin') ?? ''),
			precioMedia: centimos(f.get('precioMedia')),
			precioGrande: centimos(f.get('precioGrande'))
		});
		if ('error' in r) return fail(400, r);
		await anotar(
			ctx,
			'tarifa',
			`${id ? 'Cambió' : 'Agregó'} la tarifa de ${String(f.get('horaInicio') ?? '')} a ${String(f.get('horaFin') ?? '')}: ${soles(centimos(f.get('precioMedia')))} la media y ${soles(centimos(f.get('precioGrande')))} la grande`
		);
		return r;
	},

	adelanto: async ({ request, locals }) => {
		const ctx = await soloDuenio(locals);
		const f = await request.formData();
		const modo = String(f.get('modo') ?? '');
		const porcentaje = Number(f.get('porcentaje'));
		const fijo = centimos(f.get('fijo'));
		const r = await guardarAdelanto(ctx.db, ctx.complejo, modo, porcentaje, fijo);
		if ('error' in r) return fail(400, r);
		await anotar(
			ctx,
			'adelanto',
			modo === 'fijo' ? `Puso el adelanto fijo en ${soles(fijo)}` : `Puso el adelanto en ${porcentaje}% del total`
		);
		return { adelanto: true };
	},

	quitarFranja: async ({ request, locals }) => {
		const ctx = await soloDuenio(locals);
		const r = await quitarFranja(ctx.db, ctx.complejo, Number((await request.formData()).get('id')));
		if ('error' in r) return fail(400, r);
		await anotar(ctx, 'tarifa_quitada', 'Quitó una franja de precios');
		return r;
	}
};
