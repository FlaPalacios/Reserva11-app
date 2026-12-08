import { fail } from '@sveltejs/kit';
import { eq } from 'drizzle-orm';
import { contexto } from '#lib/server/admin.ts';
import { anotar } from '#lib/server/registro.ts';
import { canchas, tarifas } from '#lib/server/db/schema.ts';
import { agenda, crearDesdeAdmin, quitarBloqueos } from '#lib/server/reservas.ts';
import { ahoraLima, esFecha } from '#lib/dominio/tiempo.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals, url }) => {
	const { db, complejo } = await contexto(locals);
	const pedida = url.searchParams.get('fecha') ?? '';
	const fecha = esFecha(pedida) ? pedida : ahoraLima().slice(0, 10);
	const { horaApertura, horaCierre, porcentajeAdelanto, adelantoFijo } = complejo;
	return {
		fecha,
		ahora: ahoraLima(),
		horario: { horaApertura, horaCierre, porcentajeAdelanto, adelantoFijo },
		canchas: await db.select().from(canchas).where(eq(canchas.complejoId, complejo.id)).orderBy(canchas.orden),
		tarifas: await db.select().from(tarifas).where(eq(tarifas.complejoId, complejo.id)),
		agenda: await agenda(db, complejo, fecha, fecha)
	};
};

export const actions: Actions = {
	crear: async ({ request, locals }) => {
		const ctx = await contexto(locals);
		const f = await request.formData();
		const texto = (campo: string) => String(f.get(campo) ?? '').trim();
		const esBloqueo = texto('tipo') === 'bloqueo';
		const r = await crearDesdeAdmin(ctx.db, ctx.complejo, {
			tipo: esBloqueo ? 'bloqueo' : 'manual',
			canchaIds: f.getAll('canchas').map(Number),
			esGrande: f.get('esGrande') === 'on',
			inicio: texto('inicio'),
			fin: texto('fin'),
			nombre: texto('nombre'),
			telefono: texto('telefono').replace(/\D/g, ''),
			pagado: Math.round(Number(texto('pagado') || 0) * 100),
			// Vacío quiere decir "lo que dice la tarifa"; con monto, se cobra eso en esta reserva.
			total: texto('total') === '' ? undefined : Math.round(Number(texto('total')) * 100),
			nota: texto('nota'),
			por: ctx.admin.usuario
		});
		if ('error' in r) return fail(400, r);
		await anotar(
			ctx,
			esBloqueo ? 'bloquear' : 'reserva_mano',
			esBloqueo
				? `Bloqueó ${texto('inicio').slice(11)} a ${texto('fin').slice(11)} del ${texto('inicio').slice(0, 10)}`
				: `Anotó a mano la reserva ${r.codigo} de ${texto('nombre') || 'alguien sin nombre'}`
		);
		return { ok: true };
	},

	desbloquear: async ({ request, locals }) => {
		const ctx = await contexto(locals);
		const ids = (await request.formData()).getAll('id').map(Number);
		const r = await quitarBloqueos(ctx.db, ctx.complejo, ids);
		if ('error' in r) return fail(400, r);
		await anotar(ctx, 'desbloquear', ids.length === 1 ? 'Quitó un bloqueo' : `Quitó ${ids.length} bloqueos`);
		return { ok: true };
	}
};
