import { eq } from 'drizzle-orm';
import type { DB } from './db';
import { admins } from './db/schema';
import { hashPassword, MIN_PASSWORD, verificarPassword } from './sesion';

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

	await db.update(admins).set({ passwordHash: await hashPassword(nueva) }).where(eq(admins.id, adminId));
	return { ok: true };
}
