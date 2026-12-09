import { error, fail, redirect } from '@sveltejs/kit';
import { eq } from 'drizzle-orm';
import { admins } from '#lib/server/db/schema.ts';
import { contexto } from '#lib/server/admin.ts';
import {
	cambiarTotal,
	cerrarReserva,
	cobrarSaldo,
	desconfirmable,
	desconfirmarReserva,
	ajustarTiempo,
	limiteNoLlego,
	reservaAdmin,
	type Cierre
} from '#lib/server/reservas.ts';
import { anotar } from '#lib/server/registro.ts';
import { soles } from '#lib/dominio/precio.ts';
import { ahoraLima } from '#lib/dominio/tiempo.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals, params }) => {
	const { db, complejo } = await contexto(locals);
	const reserva = await reservaAdmin(db, complejo, Number(params.id));
	if (!reserva) error(404, 'No encontramos esta reserva.');
	// El nombre de hoy de quien confirmó; la reserva guarda su usuario, que no cambia.
	const [confirmador] = reserva.confirmadaPor
		? await db.select({ nombre: admins.nombre }).from(admins).where(eq(admins.usuario, reserva.confirmadaPor))
		: [];
	return {
		reserva,
		confirmador: confirmador?.nombre ?? null,
		ahora: ahoraLima(),
		puedeNoLlego: reserva.estado === 'confirmada' && reserva.inicio <= limiteNoLlego(complejo),
		puedeDesconfirmar: desconfirmable(reserva)
	};
};

const cierre = (tipo: Cierre) =>
	(async ({ locals, params }) => {
		const ctx = await contexto(locals);
		const { db, complejo } = ctx;
		const antes = await reservaAdmin(db, complejo, Number(params.id));
		const r = await cerrarReserva(db, complejo, Number(params.id), tipo);
		if ('error' in r) return fail(400, r);
		await anotar(
			ctx,
			tipo,
			tipo === 'cancelar' ? 'Canceló la reserva' : 'Marcó que no llegaron a jugar',
			Number(params.id)
		);
		redirect(303, `/admin/reservas/dia?fecha=${antes?.inicio.slice(0, 10) ?? ''}`);
	}) satisfies Actions[string];

export const actions: Actions = {
	ajustar: async ({ request, locals, params }) => {
		const ctx = await contexto(locals);
		const minutos = Number((await request.formData()).get('minutos'));
		const r = await ajustarTiempo(ctx.db, ctx.complejo, Number(params.id), minutos);
		if ('error' in r) return fail(400, r);
		const cuanto = Math.abs(minutos) === 60 ? '1 hora' : `${Math.abs(minutos)} minutos`;
		await anotar(ctx, 'ajustar_tiempo', `${minutos > 0 ? 'Sumó' : 'Quitó'} ${cuanto} a la reserva`, Number(params.id));
		return r;
	},
	cobrar: async ({ request, locals, params }) => {
		const ctx = await contexto(locals);
		const puesto = String((await request.formData()).get('total') ?? '').trim();
		// Vacío no es cero: sin monto no hay nada que cambiar.
		if (puesto === '') return fail(400, { error: 'Escribe cuánto cobras por esta reserva.' });
		const total = Math.round(Number(puesto) * 100);
		const r = await cambiarTotal(ctx.db, ctx.complejo, Number(params.id), total);
		if ('error' in r) return fail(400, r);
		await anotar(ctx, 'precio', `Cobró ${soles(total)} por esta reserva`, Number(params.id));
		return { cobrado: true };
	},
	saldo: async ({ locals, params }) => {
		const ctx = await contexto(locals);
		const antes = await reservaAdmin(ctx.db, ctx.complejo, Number(params.id));
		const r = await cobrarSaldo(ctx.db, ctx.complejo, Number(params.id));
		if ('error' in r) return fail(400, r);
		await anotar(
			ctx,
			'saldo',
			`Cobró en la cancha el saldo de ${soles((antes?.total ?? 0) - (antes?.pagado ?? 0))}`,
			Number(params.id)
		);
		return { saldo: true };
	},
	desconfirmar: async ({ locals, params }) => {
		const ctx = await contexto(locals);
		const r = await desconfirmarReserva(ctx.db, ctx.complejo, Number(params.id));
		if ('error' in r) return fail(400, r);
		await anotar(ctx, 'desconfirmar', 'Deshizo la confirmación del adelanto', Number(params.id));
		return r;
	},
	cancelar: cierre('cancelar'),
	no_llego: cierre('no_llego')
};
