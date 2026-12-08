import { error, redirect, type RequestEvent } from '@sveltejs/kit';
import { eq } from 'drizzle-orm';
import { conectar } from './db';
import { admins, complejos } from './db/schema';

// El rol se lee de la base en cada petición y no de la cookie: quitarle el super a una cuenta, o
// desactivarla, tiene efecto al instante, sin esperar a que su sesión venza.
async function sesion(locals: App.Locals) {
	if (!locals.admin) error(401, 'Sesión requerida.');
	const db = conectar();
	const [admin] = await db.select().from(admins).where(eq(admins.id, locals.admin.adminId));
	if (!admin || !admin.activo) error(401, 'Sesión requerida.');
	// Con la contraseña temporal puesta no se llega a ninguna otra pantalla del panel. Va aquí, que
	// es por donde pasan todas: ponerlo en cada `load` dejaría alguna acción suelta.
	if (admin.debeCambiar) redirect(303, '/admin/clave');
	return { db, admin, elegido: locals.admin.complejoId };
}

// Solo la cuenta de Reserva11 ve la lista de canchas y entra a los paneles ajenos.
export async function soloSuper(locals: App.Locals) {
	const s = await sesion(locals);
	if (s.admin.rol !== 'super') error(403, 'Esta parte es solo de Reserva11.');
	return s;
}

// Base de datos y complejo del admin en sesión. El dueño y el encargado entran siempre al suyo,
// diga lo que diga la cookie; el super, al que eligió en su lista.
export async function contexto(locals: App.Locals) {
	const { db, admin, elegido } = await sesion(locals);
	const id = admin.rol === 'super' ? elegido : admin.complejoId;
	if (!id) redirect(303, '/admin/complejos');
	const [complejo] = await db.select().from(complejos).where(eq(complejos.id, id));
	if (!complejo) error(404, 'Complejo no encontrado.');
	// Una cancha suspendida por Reserva11 cierra el panel a su gente; el super sigue entrando.
	if (!complejo.activo && admin.rol !== 'super')
		error(410, 'Tu cancha está suspendida.');
	return { db, complejo, admin };
}

// El negocio de la cancha es del dueño: análisis, clientes, canchas, la página pública, las
// cuentas de los encargados y el registro de actividad. El encargado atiende, no administra, y
// esconderle el enlace no alcanza: esto se llama en cada `load` y en cada acción de esas partes.
export async function soloDuenio(locals: App.Locals) {
	const ctx = await contexto(locals);
	if (ctx.admin.rol === 'encargado') error(403, 'Esta parte es solo del dueño de la cancha.');
	return ctx;
}

// Cerrar sesión es igual desde el panel de una cancha y desde la lista del super.
export const salir = ({ cookies }: Pick<RequestEvent, 'cookies'>) => {
	cookies.delete('sesion', { path: '/' });
	redirect(303, '/admin/login');
};
