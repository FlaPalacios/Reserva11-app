// Sesión del admin en una cookie firmada con HMAC, y verificación de contraseña PBKDF2.
// Las funciones reciben el secreto como parámetro para poder probarse sin Cloudflare.
// shortcut: sin revocación por sesión, rotar SESSION_SECRET cierra todas; pasar a tabla de sesiones al haber varios admins
const enc = new TextEncoder();
const b64 = (buf: ArrayBuffer) => btoa(String.fromCharCode(...new Uint8Array(buf)));
const deB64 = (s: string) => Uint8Array.from(atob(s), (c) => c.charCodeAt(0));

export const DIAS_SESION = 7;
export type Sesion = { adminId: number; complejoId: number };

function clave(secreto: string) {
	if (!secreto || secreto.length < 32) throw new Error('SESSION_SECRET ausente o muy corto');
	return crypto.subtle.importKey('raw', enc.encode(secreto), { name: 'HMAC', hash: 'SHA-256' }, false, [
		'sign',
		'verify'
	]);
}

export async function crearSesion(secreto: string, s: Sesion, ahoraMs = Date.now()): Promise<string> {
	const datos = `${s.adminId}.${s.complejoId}.${ahoraMs + DIAS_SESION * 86400_000}`;
	return `${datos}.${b64(await crypto.subtle.sign('HMAC', await clave(secreto), enc.encode(datos)))}`;
}

export async function leerSesion(
	secreto: string,
	cookie: string | undefined,
	ahoraMs = Date.now()
): Promise<Sesion | null> {
	const partes = cookie?.split('.') ?? [];
	if (partes.length !== 4) return null;
	const [adminId, complejoId, expira, firma] = partes;
	const llave = await clave(secreto);
	try {
		const valida = await crypto.subtle.verify(
			'HMAC',
			llave,
			deB64(firma),
			enc.encode(`${adminId}.${complejoId}.${expira}`)
		);
		if (!valida || Number(expira) < ahoraMs) return null;
	} catch {
		return null; // firma con base64 inválido
	}
	return { adminId: Number(adminId), complejoId: Number(complejoId) };
}

// Formato del hash: pbkdf2$iteraciones$salBase64$hashBase64. La semilla lo escribe igual.
const ITERACIONES = 100_000;
export const MIN_PASSWORD = 10;

export async function hashPassword(password: string): Promise<string> {
	const sal = crypto.getRandomValues(new Uint8Array(16));
	const k = await crypto.subtle.importKey('raw', enc.encode(password), 'PBKDF2', false, ['deriveBits']);
	const bits = await crypto.subtle.deriveBits(
		{ name: 'PBKDF2', hash: 'SHA-256', salt: sal, iterations: ITERACIONES },
		k,
		256
	);
	return `pbkdf2$${ITERACIONES}$${b64(sal.buffer as ArrayBuffer)}$${b64(bits)}`;
}

export async function verificarPassword(password: string, guardado: string): Promise<boolean> {
	const [algoritmo, iteraciones, sal, hash] = guardado.split('$');
	if (algoritmo !== 'pbkdf2' || !hash) return false;
	const k = await crypto.subtle.importKey('raw', enc.encode(password), 'PBKDF2', false, ['deriveBits']);
	const bits = new Uint8Array(
		await crypto.subtle.deriveBits(
			{ name: 'PBKDF2', hash: 'SHA-256', salt: deB64(sal), iterations: Number(iteraciones) },
			k,
			256
		)
	);
	const esperado = deB64(hash);
	if (bits.length !== esperado.length) return false;
	let dif = 0;
	for (let i = 0; i < bits.length; i++) dif |= bits[i] ^ esperado[i]; // comparación en tiempo constante
	return dif === 0;
}
