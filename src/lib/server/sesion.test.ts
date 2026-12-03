import { describe, expect, it } from 'vitest';
import { crearSesion, DIAS_SESION, hashPassword, leerSesion, verificarPassword } from './sesion';

const secreto = 'secreto-de-prueba-con-mas-de-32-caracteres';

describe('sesión firmada', () => {
	it('lee una cookie válida', async () => {
		const c = await crearSesion(secreto, { adminId: 1, complejoId: 7 });
		expect(await leerSesion(secreto, c)).toEqual({ adminId: 1, complejoId: 7 });
	});
	it('rechaza una cookie manipulada, vencida, de otro secreto o basura', async () => {
		const c = await crearSesion(secreto, { adminId: 1, complejoId: 7 }, 0);
		expect(await leerSesion(secreto, c.replace(/^1\./, '2.'), 1)).toBeNull();
		expect(await leerSesion(secreto, c, DIAS_SESION * 86400_000 + 1)).toBeNull();
		expect(await leerSesion('otro-secreto-distinto-tambien-de-32-caracteres', c, 1)).toBeNull();
		expect(await leerSesion(secreto, 'a.b.c.%%%')).toBeNull();
		expect(await leerSesion(secreto, undefined)).toBeNull();
	});
	it('exige un secreto largo', async () => {
		await expect(crearSesion('corto', { adminId: 1, complejoId: 1 })).rejects.toThrow();
	});
});

describe('contraseña', () => {
	it('acepta la correcta y rechaza la incorrecta', async () => {
		const sal = new Uint8Array(16);
		const k = await crypto.subtle.importKey('raw', new TextEncoder().encode('clave-correcta'), 'PBKDF2', false, [
			'deriveBits'
		]);
		const bits = await crypto.subtle.deriveBits({ name: 'PBKDF2', hash: 'SHA-256', salt: sal, iterations: 1000 }, k, 256);
		const b64 = (u: Uint8Array) => btoa(String.fromCharCode(...u));
		const guardado = `pbkdf2$1000$${b64(sal)}$${b64(new Uint8Array(bits))}`;
		expect(await verificarPassword('clave-correcta', guardado)).toBe(true);
		expect(await verificarPassword('clave-incorrecta', guardado)).toBe(false);
		expect(await verificarPassword('clave-correcta', 'formato-roto')).toBe(false);
	});
});

describe('hash de contraseña', () => {
	it('el hash que genera el panel lo acepta el login', async () => {
		const guardado = await hashPassword('clave-del-dueno');
		expect(guardado.startsWith('pbkdf2$100000$')).toBe(true);
		expect(await verificarPassword('clave-del-dueno', guardado)).toBe(true);
		expect(await verificarPassword('otra-clave', guardado)).toBe(false);
	});

	it('la misma clave dos veces da hashes distintos, porque la sal cambia', async () => {
		expect(await hashPassword('clave-del-dueno')).not.toBe(await hashPassword('clave-del-dueno'));
	});
});
