import { afterEach, describe, expect, it, vi } from 'vitest';
import { bloquesValidos, diasReservables, DIAS_RESERVA, type Complejo } from './reservas.ts';
import { sumarDias } from '../dominio/tiempo.ts';

// Toto Gol abre de 09:00 a 23:00. Solo hacen falta esos dos campos para validar un horario.
const totogol = { horaApertura: '09:00', horaCierre: '23:00' } as Complejo;
const dia = (hora: string) => `2026-03-14T${hora}`;

describe('bloquesValidos', () => {
	it('devuelve un bloque por cada media hora', () => {
		expect(bloquesValidos(totogol, dia('19:00'), dia('20:30'))).toEqual([
			dia('19:00'),
			dia('19:30'),
			dia('20:00')
		]);
	});

	it('acepta pegarse a la hora de apertura y a la de cierre', () => {
		expect(bloquesValidos(totogol, dia('09:00'), dia('10:00'))).toHaveLength(2);
		expect(bloquesValidos(totogol, dia('22:00'), dia('23:00'))).toHaveLength(2);
	});

	it('rechaza empezar antes de abrir o terminar después de cerrar', () => {
		expect(bloquesValidos(totogol, dia('08:30'), dia('09:30'))).toBeNull();
		expect(bloquesValidos(totogol, dia('22:30'), dia('23:30'))).toBeNull();
	});

	it('rechaza horas fuera de la rejilla de media hora', () => {
		expect(bloquesValidos(totogol, dia('19:15'), dia('20:15'))).toBeNull();
		// Basta con que uno de los dos extremos se salga: fuera de la rejilla el índice único no protege.
		expect(bloquesValidos(totogol, dia('19:00'), dia('20:15'))).toBeNull();
		expect(bloquesValidos(totogol, dia('19:15'), dia('20:00'))).toBeNull();
	});

	it('rechaza un fin que no es posterior al inicio', () => {
		expect(bloquesValidos(totogol, dia('19:00'), dia('19:00'))).toBeNull();
		expect(bloquesValidos(totogol, dia('20:00'), dia('19:00'))).toBeNull();
	});

	it('rechaza cruzar a otro día', () => {
		expect(bloquesValidos(totogol, dia('22:00'), '2026-03-15T09:00')).toBeNull();
	});

	it('rechaza basura en vez de una fecha', () => {
		expect(bloquesValidos(totogol, '', '')).toBeNull();
		expect(bloquesValidos(totogol, 'mañana', 'pasado')).toBeNull();
		// Lo que de verdad llega de un formulario manipulado: formatos casi correctos.
		expect(bloquesValidos(totogol, '2026-03-14T19:00:00', '2026-03-14T20:00:00')).toBeNull();
		expect(bloquesValidos(totogol, '2026-03-14 19:00', '2026-03-14 20:00')).toBeNull();
		// Día que no existe: lo manda el admin a mano y antes se guardaba una reserva invisible.
		expect(bloquesValidos(totogol, '2026-02-31T10:00', '2026-02-31T11:00')).toBeNull();
	});
});

describe('diasReservables', () => {
	afterEach(() => vi.useRealTimers());
	const enLima = (utc: string) => {
		vi.useFakeTimers();
		vi.setSystemTime(new Date(utc));
		return diasReservables();
	};

	it('da una semana consecutiva', () => {
		const dias = diasReservables();
		expect(dias).toHaveLength(DIAS_RESERVA);
		expect(dias.at(-1)).toBe(sumarDias(dias[0], DIAS_RESERVA - 1));
	});

	it('empieza el día de Lima, no el de UTC', () => {
		// 03:00 UTC del 15 son las 22:00 del 14 en Lima: todavía se juega el 14.
		expect(enLima('2026-03-15T03:00:00Z')[0]).toBe('2026-03-14');
		expect(enLima('2026-03-15T05:10:00Z')[0]).toBe('2026-03-15');
	});

	it('a la medianoche de Lima pasa al día siguiente', () => {
		expect(enLima('2026-03-15T05:00:00Z')[0]).toBe('2026-03-15');
	});
});
