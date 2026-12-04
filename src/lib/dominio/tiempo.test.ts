import { describe, expect, it } from 'vitest';
import { porHoras } from './tiempo.ts';

describe('porHoras', () => {
	it('junta las medias horas de a dos', () => {
		expect(porHoras(['2026-12-04T09:00', '2026-12-04T09:30', '2026-12-04T10:00', '2026-12-04T10:30'])).toEqual([
			['2026-12-04T09:00', '2026-12-04T09:30'],
			['2026-12-04T10:00', '2026-12-04T10:30']
		]);
	});

	it('deja sola la media hora que queda suelta al final', () => {
		expect(porHoras(['2026-12-04T22:00', '2026-12-04T22:30', '2026-12-04T23:00'])).toEqual([
			['2026-12-04T22:00', '2026-12-04T22:30'],
			['2026-12-04T23:00']
		]);
	});

	it('sin bloques no arma ninguna fila', () => {
		expect(porHoras([])).toEqual([]);
	});
});
