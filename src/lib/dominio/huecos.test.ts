import { describe, expect, it } from 'vitest';
import { bloquesTomados, franjasDelComplejo, huecosLibres, resumenDeLaHora } from './huecos.ts';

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

describe('franjas del complejo', () => {
	const r = (id: number, estado: string, inicio: string, fin: string, canchaIds = [1]) => ({
		id,
		estado,
		inicio: `2026-12-03T${inicio}`,
		fin: `2026-12-03T${fin}`,
		canchaIds
	});

	it('manda pendiente sobre confirmada y confirmada sobre bloqueo', () => {
		const f = franjasDelComplejo(
			[r(1, 'bloqueo', '18:00', '19:00'), r(2, 'confirmada', '18:00', '19:00', [2]), r(3, 'por_verificar', '18:30', '19:00', [3])],
			new Set([1, 2, 3])
		);
		expect(f.get('2026-12-03T18:00')).toBe('confirmada');
		expect(f.get('2026-12-03T18:30')).toBe('pendiente');
	});

	it('resume una hora con estados mezclados: el urgente primero y las canchas ocupadas', () => {
		const reservas = [r(1, 'bloqueo', '18:00', '19:00'), r(2, 'confirmada', '18:00', '19:00', [2]), r(3, 'por_verificar', '18:30', '19:00', [3]), r(4, 'pendiente', '20:00', '21:00', [4])];
		expect(resumenDeLaHora(reservas, new Set([1, 2, 3, 4]), dia('18:00', '18:30'))).toEqual({
			estados: ['pendiente', 'confirmada', 'bloqueo'],
			ocupadas: 3
		});
		// Una cancha apagada no cuenta.
		expect(resumenDeLaHora(reservas, new Set([1, 2]), dia('18:00', '18:30'))).toEqual({
			estados: ['confirmada', 'bloqueo'],
			ocupadas: 2
		});
	});

	it('ignora las canchas inactivas y lo que ya no ocupa', () => {
		const f = franjasDelComplejo([r(1, 'confirmada', '18:00', '19:00', [9]), r(2, 'cancelada', '20:00', '21:00')], new Set([1]));
		expect(f.size).toBe(0);
	});

	it('un fin a y cuarto ocupa hasta la media hora siguiente', () => {
		const f = franjasDelComplejo([r(1, 'confirmada', '18:00', '18:15')], new Set([1]));
		expect([...f.keys()]).toEqual(['2026-12-03T18:00']);
	});
});
