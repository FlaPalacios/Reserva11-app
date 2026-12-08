import { fail } from '@sveltejs/kit';
import { soloDuenio } from '#lib/server/admin.ts';
import {
	activarCuenta,
	crearCuenta,
	hayLugarParaEncargado,
	listarEncargados,
	restablecerClave
} from '#lib/server/cuenta.ts';
import { anotar } from '#lib/server/registro.ts';
import { MIN_PASSWORD } from '#lib/server/sesion.ts';
import { MAX_ENCARGADOS, MAX_USUARIO, MIN_USUARIO, usuarioDeEncargado } from '#lib/dominio/cuenta.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => {
	const { db, complejo } = await soloDuenio(locals);
	return {
		encargados: await listarEncargados(db, complejo.id),
		prefijo: complejo.prefijo.toLowerCase(),
		maxEncargados: MAX_ENCARGADOS,
		minPassword: MIN_PASSWORD,
		usuario: { min: MIN_USUARIO, max: MAX_USUARIO }
	};
};

const LLENO = {
	error: `Tu cancha puede tener hasta ${MAX_ENCARGADOS} encargados activos. Desactiva uno para dar de alta a otro.`
};

export const actions: Actions = {
	crear: async ({ request, locals }) => {
		const ctx = await soloDuenio(locals);
		const f = await request.formData();
		const texto = (campo: string) => String(f.get(campo) ?? '');
		if (!(await hayLugarParaEncargado(ctx.db, ctx.complejo.id))) return fail(400, LLENO);
		const r = await crearCuenta(ctx.db, {
			complejoId: ctx.complejo.id,
			rol: 'encargado',
			nombre: texto('nombre'),
			usuario: usuarioDeEncargado(ctx.complejo.prefijo, texto('usuario')),
			email: texto('email'),
			telefono: texto('telefono'),
			password: texto('password')
		});
		if ('error' in r) return fail(400, r);
		await anotar(ctx, 'alta_encargado', `Creó la cuenta de ${r.nombre} (${r.usuario})`);
		return { creado: r.usuario };
	},

	activar: async ({ request, locals }) => {
		const ctx = await soloDuenio(locals);
		const f = await request.formData();
		const id = Number(f.get('id'));
		const activo = f.get('activo') === 'si';
		if (activo && !(await hayLugarParaEncargado(ctx.db, ctx.complejo.id, id))) return fail(400, LLENO);
		const r = await activarCuenta(ctx.db, id, 'encargado', activo, ctx.complejo.id);
		if ('error' in r) return fail(400, r);
		await anotar(
			ctx,
			activo ? 'activar_encargado' : 'baja_encargado',
			`${activo ? 'Activó' : 'Desactivó'} la cuenta de ${r.quien}`
		);
		return { ok: true };
	},

	clave: async ({ request, locals }) => {
		const ctx = await soloDuenio(locals);
		const f = await request.formData();
		const id = Number(f.get('id'));
		const r = await restablecerClave(ctx.db, id, 'encargado', String(f.get('password') ?? ''), ctx.complejo.id);
		if ('error' in r) return fail(400, r);
		await anotar(ctx, 'clave_encargado', `Le puso una contraseña nueva a ${r.quien}`);
		return { clave: true };
	}
};
