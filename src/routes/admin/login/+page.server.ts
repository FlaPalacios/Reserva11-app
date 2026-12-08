import { fail, redirect } from '@sveltejs/kit';
import { env } from 'cloudflare:workers';
import { eq } from 'drizzle-orm';
import { conectar } from '#lib/server/db/index.ts';
import { admins, complejos } from '#lib/server/db/schema.ts';
import { anotarFallo, buscarParaEntrar, limpiarIntentos } from '#lib/server/cuenta.ts';
import { crearSesion, DIAS_SESION, verificarPassword } from '#lib/server/sesion.ts';
import { estaCerrada, MINUTOS_CIERRE } from '#lib/dominio/cuenta.ts';
import { ahoraLima } from '#lib/dominio/tiempo.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals, cookies }) => {
	if (!locals.admin) return;
	const [admin] = await conectar()
		.select({ id: admins.id })
		.from(admins)
		.where(eq(admins.id, locals.admin.adminId));
	if (admin) redirect(303, '/admin');
	// La cuenta de la cookie ya no existe: sin esto el panel responde 401 y el login rebota al
	// panel, así que nadie podría volver a entrar.
	cookies.delete('sesion', { path: '/' });
};

// Un hash con el que nadie puede acertar. Está solo para que comprobar la contraseña cueste lo
// mismo cuando el usuario no existe. Es el formato que escribe `hashPassword`, con relleno.
const HASH_DE_RELLENO = `pbkdf2$100000$${'A'.repeat(24)}$${'A'.repeat(44)}`;

export const actions: Actions = {
	// shortcut: el freno de intentos es por cuenta, así que no para a quien prueba una clave contra
	// muchas cuentas, y deja cerrar quince minutos la cuenta de otro fallando tres veces a
	// propósito. Las dos cosas las tapa una regla de rate limiting de Cloudflare sobre /admin/login.
	default: async ({ request, cookies }) => {
		const f = await request.formData();
		const usuario = String(f.get('usuario') ?? '').trim();
		const db = conectar();
		const admin = await buscarParaEntrar(db, usuario);
		const ahora = ahoraLima();
		// El mismo aviso para una cuenta que no existe y para una contraseña errada: así nadie
		// averigua qué usuarios hay probando en el formulario.
		const errado = fail(400, { usuario, error: 'Usuario o contraseña incorrectos.' });

		// La contraseña se comprueba siempre, incluso contra un usuario que no existe: si no, el
		// formulario contestaría más rápido con un usuario inventado y eso también lo delataría.
		const acerto = await verificarPassword(
			String(f.get('password') ?? ''),
			admin?.passwordHash ?? HASH_DE_RELLENO
		);
		if (!admin) return errado;
		if (!acerto) {
			await anotarFallo(db, admin.id, ahora);
			return errado;
		}

		// Recién con la contraseña buena se dice qué pasa: quien tiene la cuenta necesita saber por
		// qué no entra, y a quién pedirle que lo arregle.
		if (!admin.activo)
			return fail(400, { usuario, error: 'Esta cuenta está desactivada. Pídele a tu cancha que la active.' });
		if (estaCerrada(admin, ahora))
			return fail(400, {
				usuario,
				error: `Demasiados intentos seguidos. Prueba de nuevo en ${MINUTOS_CIERRE} minutos.`
			});
		if (admin.complejoId) {
			const [cancha] = await db
				.select({ activo: complejos.activo })
				.from(complejos)
				.where(eq(complejos.id, admin.complejoId));
			if (!cancha?.activo)
				return fail(400, { usuario, error: 'Tu cancha está suspendida. Escríbele a Reserva11 para volver a activarla.' });
		}
		if (admin.intentos || admin.bloqueadoHasta) await limpiarIntentos(db, admin.id);

		// El super no es dueño de ninguna cancha: entra sin complejo y elige uno de la lista.
		const sesion = await crearSesion(env.SESSION_SECRET, {
			adminId: admin.id,
			complejoId: admin.complejoId ?? 0
		});
		cookies.set('sesion', sesion, { path: '/', httpOnly: true, sameSite: 'lax', maxAge: DIAS_SESION * 86400 });
		if (admin.debeCambiar) redirect(303, '/admin/clave');
		redirect(303, admin.rol === 'super' ? '/admin/complejos' : '/admin');
	}
};
