import { describe, expect, it } from 'vitest';
import { bloquesTomados, huecosLibres } from './huecos.ts';

const dia = (...horas: string[]) => horas.map((h) => `2026-12-03T${h}`);

describe('huecos libres', () => {
	it('junta los bloques seguidos en un solo tramo', () => {
		const bloques = dia('09:00', '09:30', '10:00');
		expect(huecosLibres(bloques, new Set())).toEqual([
			{ inicio: '2026-12-03T09:00', fin: '2026-12-03T10:30' }
		]);
	});

	it('corta el tramo donde hay una reserva', () => {
		const bloques = dia('09:00', '09:30', '10:00', '10:30', '11:00');
		const ocupados = new Set(dia('10:00'));
		expect(huecosLibres(bloques, ocupados)).toEqual([
			{ inicio: '2026-12-03T09:00', fin: '2026-12-03T10:00' },
			{ inicio: '2026-12-03T10:30', fin: '2026-12-03T11:30' }
		]);
	});

	it('un día entero tomado no deja ningún hueco', () => {
		const bloques = dia('09:00', '09:30');
		expect(huecosLibres(bloques, new Set(bloques))).toEqual([]);
	});
});

describe('bloques tomados', () => {
	it('junta por cancha los bloques de cada reserva', () => {
		const tomados = bloquesTomados([
			{ inicio: '2026-12-03T09:00', fin: '2026-12-03T10:00', canchaIds: [1, 2] },
			{ inicio: '2026-12-03T11:00', fin: '2026-12-03T11:30', canchaIds: [1] }
		]);
		expect([...(tomados.get(1) ?? [])]).toEqual(dia('09:00', '09:30', '11:00'));
		expect([...(tomados.get(2) ?? [])]).toEqual(dia('09:00', '09:30'));
		expect(tomados.has(3)).toBe(false);
	});
});
