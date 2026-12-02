import { fail, redirect } from '@sveltejs/kit';
import { contexto } from '#lib/server/admin.ts';
import { cerrarReserva, confirmarReserva, reservasDeLaWeb, reservasParaAdmin } from '#lib/server/reservas.ts';
import { ahoraLima } from '#lib/dominio/tiempo.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => {
	const { db, complejo } = await contexto(locals);
	return {
		reservas: await reservasParaAdmin(db, complejo),
		delaWeb: await reservasDeLaWeb(db, complejo, ahoraLima().slice(0, 7))
	};
};

export const actions: Actions = {
	confirmar: async ({ request, locals }) => {
		const { db, complejo } = await contexto(locals);
		const f = await request.formData();
		const operacion = String(f.get('operacion') ?? '').trim().slice(0, 30);
		const r = await confirmarReserva(db, complejo, Number(f.get('id')), operacion);
		return 'error' in r ? fail(400, r) : r;
	},
	rechazar: async ({ request, locals }) => {
		const { db, complejo } = await contexto(locals);
		const r = await cerrarReserva(db, complejo, Number((await request.formData()).get('id')), 'rechazar');
		return 'error' in r ? fail(400, r) : r;
	},
	salir: ({ cookies }) => {
		cookies.delete('sesion', { path: '/' });
		redirect(303, '/admin/login');
	}
};
