import { describe, expect, it } from 'vitest';
import { seConfirma, soloActivas } from './reserva.ts';

const AHORA = '2026-12-03T21:00';

describe('seConfirma', () => {
	it('deja confirmar lo que todavía no termina', () => {
		expect(seConfirma({ estado: 'pendiente', fin: '2026-12-03T22:00' }, AHORA)).toBe(true);
		expect(seConfirma({ estado: 'por_verificar', fin: '2026-12-05T21:00' }, AHORA)).toBe(true);
		expect(seConfirma({ estado: 'expirada', fin: '2026-12-03T21:00' }, AHORA)).toBe(true);
	});

	it('no deja confirmar un horario ya jugado', () => {
		expect(seConfirma({ estado: 'pendiente', fin: '2026-12-03T20:30' }, AHORA)).toBe(false);
	});

	it('no deja confirmar lo que ya está cerrado', () => {
		for (const estado of ['confirmada', 'cancelada', 'rechazada', 'no_show', 'bloqueo'])
			expect(seConfirma({ estado, fin: '2026-12-04T10:00' }, AHORA)).toBe(false);
	});
});

describe('soloActivas', () => {
	const c = (id: number, activa: boolean, grupoGrande: string | null = null) => ({ id, activa, grupoGrande });

	it('saca las inactivas y deja las demás como estaban', () => {
		expect(soloActivas([c(1, true), c(2, false), c(3, true, 'G'), c(4, true, 'G')])).toEqual([
			c(1, true),
			c(3, true, 'G'),
			c(4, true, 'G')
		]);
	});

	it('con una mitad apagada, la grande no se arma y la otra mitad queda suelta', () => {
		expect(soloActivas([c(3, true, 'G'), c(4, false, 'G')])).toEqual([c(3, true)]);
	});
});
