import { describe, expect, it } from 'vitest';
import { porHoras, rangoDeDias } from './tiempo.ts';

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

describe('rangoDeDias', () => {
	const defecto: [string, string] = ['2026-11-05', '2026-12-15'];

	it('toma lo que pide el dueño cuando son fechas', () => {
		expect(rangoDeDias('2026-12-01', '2026-12-31', defecto)).toEqual(['2026-12-01', '2026-12-31']);
	});

	it('cae en el rango de la pantalla cuando no son fechas', () => {
		expect(rangoDeDias('', 'ayer', defecto)).toEqual(defecto);
		expect(rangoDeDias('2026-02-31', '', defecto)).toEqual(defecto);
	});

	it('endereza un rango al revés', () => {
		expect(rangoDeDias('2026-12-31', '2026-12-01', defecto)).toEqual(['2026-12-01', '2026-12-31']);
	});

	it('corta un rango de más de un año', () => {
		expect(rangoDeDias('2020-01-01', '2026-12-31', defecto)).toEqual(['2020-01-01', '2021-01-01']);
	});
});
