import { describe, expect, it } from 'vitest';
import { esUsuario, estaCerrada, normalizarUsuario } from './cuenta.ts';

describe('usuario', () => {
	it('acepta lo que se puede dictar por teléfono', () => {
		expect(esUsuario('beto')).toBe(true);
		expect(esUsuario('beto.alvarez')).toBe(true);
		expect(esUsuario('cancha_11')).toBe(true);
	});

	it('rechaza espacios, tildes, mayúsculas y lo muy corto', () => {
		expect(esUsuario('beto alvarez')).toBe(false);
		expect(esUsuario('josé')).toBe(false);
		expect(esUsuario('Beto')).toBe(false);
		expect(esUsuario('be')).toBe(false);
		expect(esUsuario('b'.repeat(21))).toBe(false);
	});

	it('normaliza lo que escriben al entrar', () => {
		expect(normalizarUsuario('  Beto  ')).toBe('beto');
	});
});

describe('cierre por intentos', () => {
	const ahora = '2026-12-05T20:00';

	it('queda cerrada hasta que pase la hora', () => {
		expect(estaCerrada({ bloqueadoHasta: '2026-12-05T20:10' }, ahora)).toBe(true);
		expect(estaCerrada({ bloqueadoHasta: '2026-12-05T19:50' }, ahora)).toBe(false);
		expect(estaCerrada({ bloqueadoHasta: null }, ahora)).toBe(false);
	});
});
