import { and, asc, desc, eq, ne, or, sql } from 'drizzle-orm';
import type { DB } from './db';
import { admins, complejos, type Rol } from './db/schema';
import { hashPassword, MIN_PASSWORD, verificarPassword } from './sesion';
import {
	esUsuario,
	MAX_ENCARGADOS,
	MAX_INTENTOS,
	MAX_USUARIO,
	MIN_USUARIO,
	MINUTOS_CIERRE,
	normalizarUsuario
} from '../dominio/cuenta';
import { sumarMinutos } from '../dominio/tiempo';

// Datos de la cuenta del admin: cómo se llama y su contraseña. El correo no se toca desde aquí.
// shortcut: cambiar el correo lo hace Reserva11 en la base; es la llave para entrar y un dedazo
// deja al dueño afuera. Agregarlo con confirmación cuando haya a quién escribirle para recuperarlo.
type Resultado<T> = Promise<T | { error: string }>;

const MAX_NOMBRE = 60;

export async function guardarNombre(db: DB, adminId: number, nombre: string): Resultado<{ ok: true }> {
	nombre = nombre.trim().replace(/\s+/g, ' ');
	if (nombre.length < 2 || nombre.length > MAX_NOMBRE)
		return { error: `Tu nombre va entre 2 y ${MAX_NOMBRE} letras.` };

	await db.update(admins).set({ nombre }).where(eq(admins.id, adminId));
	return { ok: true };
}

export async function cambiarPassword(
	db: DB,
	adminId: number,
	actual: string,
	nueva: string
): Resultado<{ ok: true }> {
	// shortcut: la sesión vieja sigue valiendo hasta 7 días después de cambiar la clave, porque la
	// cookie solo lleva el adminId. Agregar una versión de sesión en `admins` cuando se toque la
	// seguridad, que CLAUDE.md deja para después del MVP.
	if (nueva.length < MIN_PASSWORD)
		return { error: `La contraseña nueva necesita al menos ${MIN_PASSWORD} caracteres.` };
	// Más de esto no lo escribe nadie a mano, y PBKDF2 con un texto enorme es trabajo regalado.
	if (nueva.length > 72) return { error: 'La contraseña nueva es demasiado larga.' };
	if (actual.length > 72) return { error: 'La contraseña de ahora no es esa.' };
	if (nueva === actual) return { error: 'La contraseña nueva tiene que ser distinta de la de ahora.' };

	const [admin] = await db.select().from(admins).where(eq(admins.id, adminId));
	if (!admin || !(await verificarPassword(actual, admin.passwordHash)))
		return { error: 'La contraseña de ahora no es esa.' };

	// Cambiarla apaga el pedido de cambio: es justo lo que se le estaba pidiendo a la cuenta nueva.
	await db
		.update(admins)
		.set({ passwordHash: await hashPassword(nueva), debeCambiar: false })
		.where(eq(admins.id, adminId));
	return { ok: true };
}

// --- Cuentas de otros: el super da de alta dueños y el dueño da de alta encargados. ---

const MAX_EMAIL = 120;
const MAX_PASSWORD = 72;
const MAX_TELEFONO = 15;

const claveValida = (password: string) =>
	password.length >= MIN_PASSWORD && password.length <= MAX_PASSWORD;

// Alta de una cuenta del panel. La contraseña la escribe quien da el alta y se la pasa en persona:
// sin correo saliente no hay forma de mandar un enlace. Por eso nace para cambiarse al entrar.
export async function crearCuenta(
	db: DB,
	datos: {
		complejoId: number;
		rol: Rol;
		nombre: string;
		usuario: string;
		email: string;
		telefono?: string;
		password: string;
	}
): Resultado<{ usuario: string; nombre: string }> {
	const nombre = datos.nombre.trim().replace(/\s+/g, ' ');
	const usuario = normalizarUsuario(datos.usuario);
	const email = datos.email.trim().toLowerCase();
	const telefono = (datos.telefono ?? '').replace(/\D/g, '');

	// Al dueño lo da de alta el super solo con usuario: su nombre lo pone él desde Mi cuenta.
	if ((nombre || datos.rol !== 'duenio') && (nombre.length < 2 || nombre.length > MAX_NOMBRE))
		return { error: `El nombre va entre 2 y ${MAX_NOMBRE} letras.` };
	if (!esUsuario(usuario))
		return {
			error: `El usuario va de ${MIN_USUARIO} a ${MAX_USUARIO} caracteres, en minúsculas y sin espacios ni tildes.`
		};
	// El correo es opcional, pero si lo escriben tiene que servir para entrar.
	if (email && (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email) || email.length > MAX_EMAIL))
		return { error: 'Ese correo no se ve bien. Déjalo en blanco si no tienes.' };
	if (telefono && telefono.length > MAX_TELEFONO) return { error: 'Ese celular no se ve bien.' };
	if (!claveValida(datos.password))
		return { error: `La contraseña temporal necesita entre ${MIN_PASSWORD} y ${MAX_PASSWORD} caracteres.` };

	// Los únicos de usuario y correo deciden: dos altas a la vez no crean la misma cuenta.
	const creados = await db
		.insert(admins)
		.values({
			complejoId: datos.complejoId,
			rol: datos.rol,
			nombre: nombre || null,
			usuario,
			email: email || null,
			telefono: telefono || null,
			passwordHash: await hashPassword(datos.password),
			debeCambiar: true
		})
		.onConflictDoNothing()
		.returning({ usuario: admins.usuario });
	if (!creados.length) return { error: 'Ese usuario o ese correo ya tienen cuenta.' };
	return { usuario, nombre: nombre || usuario };
}

// Las dos siguientes solo alcanzan al rol que se les pide, y dentro de una cancha cuando se les
// pasa: el dueño mueve a sus encargados y el super, a los dueños. Nadie se toca a sí mismo ni al
// super, porque el rol va en el mismo UPDATE. Devuelven a quién tocaron, para el registro.
const aQuien = (filas: { nombre: string | null; usuario: string }[]) =>
	filas.length ? { quien: filas[0].nombre || filas[0].usuario } : null;

const alcance = (id: number, rol: Rol, complejoId?: number) =>
	and(
		eq(admins.id, id),
		eq(admins.rol, rol),
		complejoId === undefined ? undefined : eq(admins.complejoId, complejoId)
	);

const FUERA = { error: 'Esa cuenta ya no está donde la buscas.' };

export async function restablecerClave(
	db: DB,
	id: number,
	rol: Rol,
	password: string,
	complejoId?: number
): Resultado<{ quien: string }> {
	if (!claveValida(password))
		return { error: `La contraseña temporal necesita entre ${MIN_PASSWORD} y ${MAX_PASSWORD} caracteres.` };
	const filas = await db
		.update(admins)
		.set({ passwordHash: await hashPassword(password), debeCambiar: true, intentos: 0, bloqueadoHasta: null })
		.where(alcance(id, rol, complejoId))
		.returning({ nombre: admins.nombre, usuario: admins.usuario });
	return aQuien(filas) ?? FUERA;
}

export async function activarCuenta(
	db: DB,
	id: number,
	rol: Rol,
	activo: boolean,
	complejoId?: number
): Resultado<{ quien: string }> {
	const filas = await db
		.update(admins)
		// Volver a activarla la deja lista para entrar: los intentos fallidos no la siguen cerrando.
		.set({ activo, intentos: 0, bloqueadoHasta: null })
		.where(alcance(id, rol, complejoId))
		.returning({ nombre: admins.nombre, usuario: admins.usuario });
	return aQuien(filas) ?? FUERA;
}

export const listarEncargados = (db: DB, complejoId: number) =>
	db
		.select({
			id: admins.id,
			nombre: admins.nombre,
			usuario: admins.usuario,
			email: admins.email,
			telefono: admins.telefono,
			activo: admins.activo,
			debeCambiar: admins.debeCambiar
		})
		.from(admins)
		.where(and(eq(admins.complejoId, complejoId), eq(admins.rol, 'encargado')))
		.orderBy(admins.nombre);

// Todas las cuentas de las canchas para el panel super: cada cancha con su dueño primero y sus
// encargados debajo. El super no sale: no es de ninguna cancha.
export const listarUsuarios = (db: DB) =>
	db
		.select({
			id: admins.id,
			nombre: admins.nombre,
			usuario: admins.usuario,
			rol: admins.rol,
			activo: admins.activo,
			complejoId: complejos.id,
			cancha: complejos.nombre,
			prefijo: complejos.prefijo
		})
		.from(admins)
		.innerJoin(complejos, eq(admins.complejoId, complejos.id))
		.orderBy(
			asc(complejos.nombre),
			sql`CASE WHEN ${admins.rol} = 'duenio' THEN 0 ELSE 1 END`,
			desc(admins.activo),
			asc(admins.usuario)
		);

// Los encargados que hoy pueden entrar. Los desactivados no cuentan para el tope: siguen en la base
// por el registro, pero ya no ocupan lugar. `aparte` es la cuenta que se va a activar: si ya estaba
// activa, no se cuenta contra sí misma.
// shortcut: contar y luego escribir no es atómico; dos altas al mismo tiempo pueden dejar tres. Con
// un solo dueño por panel no pasa; meterlo en una transacción si algún día lo usan varios a la vez.
export async function hayLugarParaEncargado(db: DB, complejoId: number, aparte = 0) {
	const [fila] = await db
		.select({ total: sql<number>`count(*)::int` })
		.from(admins)
		.where(and(eq(admins.complejoId, complejoId), eq(admins.rol, 'encargado'), eq(admins.activo, true), ne(admins.id, aparte)));
	return (fila?.total ?? 0) < MAX_ENCARGADOS;
}

// --- Ingreso ---

// Se entra con el usuario o con el correo: el dueño se acuerda de uno de los dos.
export async function buscarParaEntrar(db: DB, texto: string) {
	const limpio = normalizarUsuario(texto).slice(0, MAX_EMAIL);
	if (!limpio) return undefined;
	const [admin] = await db
		.select()
		.from(admins)
		.where(or(eq(admins.usuario, limpio), eq(admins.email, limpio)));
	return admin;
}

// Un fallo más. Al tercero la cuenta queda cerrada un rato y el contador vuelve a empezar. La cuenta
// se lleva en la base y no en memoria: con dos pedidos a la vez, leer y después escribir dejaría el
// contador en uno y el freno no saltaría nunca. Un fallo durante el cierre no lo levanta.
export const anotarFallo = (db: DB, id: number, ahora: string) =>
	db
		.update(admins)
		.set({
			intentos: sql`CASE WHEN ${admins.intentos} + 1 >= ${MAX_INTENTOS} THEN 0 ELSE ${admins.intentos} + 1 END`,
			bloqueadoHasta: sql`CASE WHEN ${admins.intentos} + 1 >= ${MAX_INTENTOS} THEN ${sumarMinutos(ahora, MINUTOS_CIERRE)} WHEN ${admins.bloqueadoHasta} > ${ahora} THEN ${admins.bloqueadoHasta} ELSE NULL END`
		})
		.where(eq(admins.id, id));

export const limpiarIntentos = (db: DB, id: number) =>
	db.update(admins).set({ intentos: 0, bloqueadoHasta: null }).where(eq(admins.id, id));
