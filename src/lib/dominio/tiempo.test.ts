import { describe, expect, it } from 'vitest';
import { alBloque, bloquesOcupados, lunesDe, mesLargo, mesPrimero, porHoras, rangoDeDias, sumarDias } from './tiempo.ts';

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

describe('atajos de rango', () => {
	it('lleva cualquier día a su lunes, y el domingo cierra la semana que empieza el lunes', () => {
		// Del lunes 30 de noviembre al domingo 6 de diciembre de 2026.
		expect(lunesDe('2026-11-30')).toBe('2026-11-30');
		expect(lunesDe('2026-12-03')).toBe('2026-11-30');
		expect(lunesDe('2026-12-06')).toBe('2026-11-30');
		expect(lunesDe('2026-12-07')).toBe('2026-12-07');
	});

	it('salta de mes sin salirse del año', () => {
		expect(mesPrimero('2026-12-05', 0)).toBe('2026-12-01');
		expect(mesPrimero('2026-12-05', 1)).toBe('2027-01-01');
		expect(mesPrimero('2026-01-15', -1)).toBe('2025-12-01');
		// El último día del mes sale del primero del siguiente.
		expect(sumarDias(mesPrimero('2026-02-10', 1), -1)).toBe('2026-02-28');
	});

	it('nombra el mes y solo pone el año cuando no es el de hoy', () => {
		expect(mesLargo('2026-11-01', '2026-12-05')).toBe('noviembre');
		expect(mesLargo('2025-11-01', '2026-12-05')).toBe('noviembre 2025');
	});
});

describe('alBloque', () => {
	it('sube al bloque de 30 siguiente y deja igual lo que ya cae en uno', () => {
		expect(alBloque('2026-03-14T20:15')).toBe('2026-03-14T20:30');
		expect(alBloque('2026-03-14T20:45')).toBe('2026-03-14T21:00');
		expect(alBloque('2026-03-14T20:30')).toBe('2026-03-14T20:30');
		expect(bloquesOcupados('2026-03-14T20:00', '2026-03-14T21:15')).toEqual([
			'2026-03-14T20:00',
			'2026-03-14T20:30',
			'2026-03-14T21:00'
		]);
	});
});
