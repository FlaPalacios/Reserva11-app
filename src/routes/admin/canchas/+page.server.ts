import { env } from 'cloudflare:workers';
import { error, redirect } from '@sveltejs/kit';
import { eq } from 'drizzle-orm';
import { salir, soloSuper } from '#lib/server/admin.ts';
import { complejos } from '#lib/server/db/schema.ts';
import { resumenSaas } from '#lib/server/reservas.ts';
import { crearSesion, DIAS_SESION } from '#lib/server/sesion.ts';
import { ahoraLima } from '#lib/dominio/tiempo.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => {
	const { db } = await soloSuper(locals);
	const mes = ahoraLima().slice(0, 7);
	return { mes, canchas: await resumenSaas(db, mes) };
};

export const actions: Actions = {
	// Entrar al panel de una cancha es volver a firmar la sesión con ese complejo dentro. Nadie que
	// no sea super llega hasta aquí, y el complejo se comprueba contra la lista real.
	entrar: async ({ request, locals, cookies }) => {
		const { db, admin } = await soloSuper(locals);
		const id = Number((await request.formData()).get('complejoId'));
		const [cancha] = await db.select({ id: complejos.id }).from(complejos).where(eq(complejos.id, id));
		if (!cancha) error(404, 'Esa cancha ya no está.');

		const sesion = await crearSesion(env.SESSION_SECRET, { adminId: admin.id, complejoId: id });
		cookies.set('sesion', sesion, { path: '/', httpOnly: true, sameSite: 'lax', maxAge: DIAS_SESION * 86400 });
		redirect(303, '/admin');
	},
	salir
};
