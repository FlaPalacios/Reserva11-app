import { env } from 'cloudflare:workers';
import { error, fail, redirect } from '@sveltejs/kit';
import { eq } from 'drizzle-orm';
import { salir, soloSuper } from '#lib/server/admin.ts';
import type { DB } from '#lib/server/db/index.ts';
import { admins, complejos } from '#lib/server/db/schema.ts';
import { duenosPorCancha, resumenSaas } from '#lib/server/reservas.ts';
import { crearSesion, DIAS_SESION, hashPassword, MIN_PASSWORD } from '#lib/server/sesion.ts';
import { ahoraLima } from '#lib/dominio/tiempo.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => {
	const { db, admin } = await soloSuper(locals);
	const mes = ahoraLima().slice(0, 7);
	return {
		mes,
		// Igual que en el panel: el nombre recién existe desde Mi cuenta, antes de eso va el correo.
		quien: admin.nombre || admin.email,
		canchas: await resumenSaas(db, mes),
		duenos: await duenosPorCancha(db)
	};
};

const existe = async (db: DB, id: number) => {
	const [cancha] = await db.select({ id: complejos.id }).from(complejos).where(eq(complejos.id, id));
	return !!cancha;
};

export const actions: Actions = {
	// Entrar al panel de una cancha es volver a firmar la sesión con ese complejo dentro. Nadie que
	// no sea super llega hasta aquí, y el complejo se comprueba contra la lista real.
	entrar: async ({ request, locals, cookies }) => {
		const { db, admin } = await soloSuper(locals);
		const id = Number((await request.formData()).get('complejoId'));
		if (!(await existe(db, id))) error(404, 'Esa cancha ya no está.');

		const sesion = await crearSesion(env.SESSION_SECRET, { adminId: admin.id, complejoId: id });
		cookies.set('sesion', sesion, { path: '/', httpOnly: true, sameSite: 'lax', maxAge: DIAS_SESION * 86400 });
		redirect(303, '/admin');
	},

	// Alta de un dueño. La contraseña la escribe el super y se la pasa al dueño por fuera: sin
	// correo saliente en el MVP, no hay forma de mandarle un enlace para que la elija él.
	// shortcut: el dueño no puede cambiar su contraseña desde el panel; agregarlo al salir del piloto.
	duenio: async ({ request, locals }) => {
		const { db } = await soloSuper(locals);
		const f = await request.formData();
		const complejoId = Number(f.get('complejoId'));
		const email = String(f.get('email') ?? '')
			.trim()
			.toLowerCase();
		const password = String(f.get('password') ?? '');

		if (!(await existe(db, complejoId))) return fail(400, { error: 'Elige una cancha de la lista.' });
		if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email) || email.length > 120)
			return fail(400, { error: 'Escribe un correo válido.' });
		// El tope es el mismo maxlength del formulario: nada entra aquí sin medirse en el servidor.
		if (password.length < MIN_PASSWORD || password.length > 72)
			return fail(400, { error: `La contraseña necesita entre ${MIN_PASSWORD} y 72 caracteres.` });

		// El único del correo decide: dos envíos a la vez no pueden crear la misma cuenta, y el
		// segundo recibe el aviso en vez de un error del servidor.
		const creados = await db
			.insert(admins)
			.values({ complejoId, email, passwordHash: await hashPassword(password), rol: 'duenio' })
			.onConflictDoNothing()
			.returning({ id: admins.id });
		if (!creados.length) return fail(400, { error: 'Ese correo ya tiene una cuenta.' });
		return { creado: email };
	},

	salir
};
