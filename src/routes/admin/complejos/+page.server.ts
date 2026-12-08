import { env } from 'cloudflare:workers';
import { error, fail, redirect } from '@sveltejs/kit';
import { eq } from 'drizzle-orm';
import { salir, soloSuper } from '#lib/server/admin.ts';
import type { DB } from '#lib/server/db/index.ts';
import { complejos } from '#lib/server/db/schema.ts';
import { duenosPorCancha, idValido, resumenSaas } from '#lib/server/reservas.ts';
import { activarCuenta, crearCuenta, restablecerClave } from '#lib/server/cuenta.ts';
import { crearSesion, DIAS_SESION } from '#lib/server/sesion.ts';
import { ahoraLima } from '#lib/dominio/tiempo.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => {
	const { db, admin } = await soloSuper(locals);
	const mes = ahoraLima().slice(0, 7);
	return {
		mes,
		// Igual que en el panel: el nombre recién existe desde Mi cuenta, antes de eso va el usuario.
		quien: admin.nombre || admin.usuario,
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

	// Alta de un dueño. La contraseña la escribe el super y se la pasa por fuera: sin correo
	// saliente no hay forma de mandarle un enlace para que la elija él. Por eso nace para cambiarse.
	duenio: async ({ request, locals }) => {
		const { db } = await soloSuper(locals);
		const f = await request.formData();
		const texto = (campo: string) => String(f.get(campo) ?? '');
		const complejoId = Number(f.get('complejoId'));

		if (!(await existe(db, complejoId))) return fail(400, { error: 'Elige una cancha de la lista.' });
		const r = await crearCuenta(db, {
			complejoId,
			rol: 'duenio',
			nombre: texto('nombre'),
			usuario: texto('usuario'),
			email: texto('email'),
			password: texto('password')
		});
		return 'error' in r ? fail(400, r) : { creado: r.usuario };
	},

	// El rol de arriba es quien repone una contraseña: no hay correo saliente ni preguntas secretas,
	// así que al dueño que la olvidó se la cambia Reserva11 y él elige la suya al entrar.
	clave: async ({ request, locals }) => {
		const { db } = await soloSuper(locals);
		const f = await request.formData();
		const r = await restablecerClave(db, Number(f.get('id')), 'duenio', String(f.get('password') ?? ''));
		return 'error' in r ? fail(400, r) : { clave: r.quien };
	},

	activar: async ({ request, locals }) => {
		const { db } = await soloSuper(locals);
		const f = await request.formData();
		const activo = f.get('activo') === 'si';
		const r = await activarCuenta(db, Number(f.get('id')), 'duenio', activo);
		return 'error' in r ? fail(400, r) : { movido: `${r.quien} ${activo ? 'vuelve a entrar' : 'ya no entra'}` };
	},

	// Suspender cierra la web y el panel de esa cancha sin borrar nada; reactivarla los abre igual
	// que estaban.
	// shortcut: no queda en `registros`, que es el diario de cada cancha y lo lee su dueño; anotarlo
	// cuando exista un registro propio de Reserva11.
	suspender: async ({ request, locals }) => {
		const { db } = await soloSuper(locals);
		const f = await request.formData();
		const id = Number(f.get('complejoId'));
		if (!idValido(id)) return fail(400, { error: 'Esa cancha ya no está.' });
		const activo = f.get('activo') === 'si';
		const [c] = await db
			.update(complejos)
			.set({ activo })
			.where(eq(complejos.id, id))
			.returning({ nombre: complejos.nombre });
		if (!c) return fail(400, { error: 'Esa cancha ya no está.' });
		return { movido: `${c.nombre} ${activo ? 'vuelve a recibir reservas' : 'quedó suspendida: su web y su panel están cerrados'}` };
	},

	salir
};
