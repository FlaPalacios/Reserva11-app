import { error, fail, redirect } from '@sveltejs/kit';
import { contexto } from '#lib/server/admin.ts';
import {
	cambiarTotal,
	cerrarReserva,
	cobrarSaldo,
	desconfirmable,
	desconfirmarReserva,
	extenderReserva,
	limiteNoLlego,
	reservaAdmin,
	type Cierre
} from '#lib/server/reservas.ts';
import { ahoraLima } from '#lib/dominio/tiempo.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals, params }) => {
	const { db, complejo } = await contexto(locals);
	const reserva = await reservaAdmin(db, complejo, Number(params.id));
	if (!reserva) error(404, 'No encontramos esta reserva.');
	return {
		reserva,
		ahora: ahoraLima(),
		puedeNoLlego: reserva.estado === 'confirmada' && reserva.inicio <= limiteNoLlego(complejo),
		puedeDesconfirmar: desconfirmable(reserva)
	};
};

const cierre = (tipo: Cierre) =>
	(async ({ locals, params }) => {
		const { db, complejo } = await contexto(locals);
		const antes = await reservaAdmin(db, complejo, Number(params.id));
		const r = await cerrarReserva(db, complejo, Number(params.id), tipo);
		if ('error' in r) return fail(400, r);
		redirect(303, `/admin/reservas/dia?fecha=${antes?.inicio.slice(0, 10) ?? ''}`);
	}) satisfies Actions[string];

export const actions: Actions = {
	extender: async ({ request, locals, params }) => {
		const { db, complejo } = await contexto(locals);
		const minutos = Number((await request.formData()).get('minutos'));
		const r = await extenderReserva(db, complejo, Number(params.id), minutos);
		return 'error' in r ? fail(400, r) : r;
	},
	cobrar: async ({ request, locals, params }) => {
		const { db, complejo } = await contexto(locals);
		const puesto = String((await request.formData()).get('total') ?? '').trim();
		// Vacío no es cero: sin monto no hay nada que cambiar.
		if (puesto === '') return fail(400, { error: 'Escribe cuánto cobras por esta reserva.' });
		const r = await cambiarTotal(db, complejo, Number(params.id), Math.round(Number(puesto) * 100));
		return 'error' in r ? fail(400, r) : { cobrado: true };
	},
	saldo: async ({ locals, params }) => {
		const { db, complejo } = await contexto(locals);
		const r = await cobrarSaldo(db, complejo, Number(params.id));
		return 'error' in r ? fail(400, r) : { saldo: true };
	},
	desconfirmar: async ({ locals, params }) => {
		const { db, complejo } = await contexto(locals);
		const r = await desconfirmarReserva(db, complejo, Number(params.id));
		return 'error' in r ? fail(400, r) : r;
	},
	cancelar: cierre('cancelar'),
	no_llego: cierre('no_llego')
};
