import { describe, expect, it } from 'vitest';
import { adelantoDe, desdePorTamano, horasSinPrecio, precioReserva, precioTramo, soles, type Tarifa } from './precio';
import { bloquesEntre, fechaCorta, minutosEntre, sumarMinutos, tipoDia } from './tiempo';

// Tarifas de la cancha de muestra (céntimos).
const arena: Tarifa[] = [
	{ tipoDia: 'semana', horaInicio: '09:00', horaFin: '14:00', precioMedia: 3000, precioGrande: 6000 },
	{ tipoDia: 'semana', horaInicio: '14:00', horaFin: '17:00', precioMedia: 4000, precioGrande: 8000 },
	{ tipoDia: 'semana', horaInicio: '17:00', horaFin: '23:00', precioMedia: 5000, precioGrande: 10000 },
	{ tipoDia: 'finde', horaInicio: '09:00', horaFin: '17:00', precioMedia: 4000, precioGrande: 8000 },
	{ tipoDia: 'finde', horaInicio: '17:00', horaFin: '23:00', precioMedia: 5000, precioGrande: 10000 }
];

describe('tiempo', () => {
	it('suma minutos cruzando el día', () => {
		expect(sumarMinutos('2026-11-21T23:30', 30)).toBe('2026-11-22T00:00');
	});
	it('parte un rango en bloques de 30 minutos', () => {
		expect(bloquesEntre('2026-11-21T12:00', '2026-11-21T13:30')).toEqual([
			'2026-11-21T12:00',
			'2026-11-21T12:30',
			'2026-11-21T13:00'
		]);
	});
	it('rechaza rangos fuera de la grilla o vacíos', () => {
		expect(() => bloquesEntre('2026-11-21T12:15', '2026-11-21T13:15')).toThrow();
		expect(() => bloquesEntre('2026-11-21T13:00', '2026-11-21T13:00')).toThrow();
	});
	it('distingue semana de fin de semana', () => {
		expect(tipoDia('2026-11-17T10:00')).toBe('semana'); // martes
		expect(tipoDia('2026-11-21T10:00')).toBe('finde'); // sábado
		expect(tipoDia('2026-11-22T10:00')).toBe('finde'); // domingo
	});
	it('formatea la fecha corta en español', () => {
		expect(fechaCorta('2026-11-21T12:00')).toBe('sáb 21 nov');
	});
	it('mide minutos entre dos instantes', () => {
		expect(minutosEntre('2026-11-21T12:00', '2026-11-21T13:30')).toBe(90);
	});
});

describe('precioReserva', () => {
	it('boleta real: sábado 12 a 14, media cancha, S/ 80', () => {
		expect(precioReserva(arena, '2026-11-21T12:00', '2026-11-21T14:00', false)).toBe(8000);
	});
	it('martes 13 a 15 cruza franja: 30 + 40', () => {
		expect(precioReserva(arena, '2026-11-17T13:00', '2026-11-17T15:00', false)).toBe(7000);
	});
	it('hora y media en la noche entre semana', () => {
		expect(precioReserva(arena, '2026-11-17T19:00', '2026-11-17T20:30', false)).toBe(7500);
	});
	it('cancha grande cobra tarifa de grande', () => {
		expect(precioReserva(arena, '2026-11-21T18:00', '2026-11-21T19:00', true)).toBe(10000);
	});
	it('falla fuera del horario', () => {
		expect(() => precioReserva(arena, '2026-11-21T23:00', '2026-11-22T00:00', false)).toThrow();
	});
});

describe('adelanto y formato', () => {
	it('50% de 7500 es 3750', () => {
		expect(adelantoDe(7500, { porcentajeAdelanto: 50, adelantoFijo: null })).toBe(3750);
	});
	it('el monto fijo manda sobre el porcentaje y nunca pasa del total', () => {
		expect(adelantoDe(7500, { porcentajeAdelanto: 50, adelantoFijo: 2000 })).toBe(2000);
		expect(adelantoDe(1500, { porcentajeAdelanto: 50, adelantoFijo: 2000 })).toBe(1500);
	});
	it('formatea soles', () => {
		expect(soles(8000)).toBe('S/ 80.00');
	});
});

// Las cuatro canchas de la muestra: dos medianas sueltas y dos mitades que arman la media grande.
const canchasArena = [
	{ tamano: 'mediana', grupoGrande: null, tamanoGrande: null },
	{ tamano: 'mediana', grupoGrande: null, tamanoGrande: null },
	{ tamano: 'mediana', grupoGrande: 'Cancha grande', tamanoGrande: 'media_grande' },
	{ tamano: 'mediana', grupoGrande: 'Cancha grande', tamanoGrande: 'media_grande' }
] as const;

describe('desde cuánto sale cada tamaño', () => {
	it('entre semana toma la franja más barata de cada columna', () => {
		expect(desdePorTamano(arena, [...canchasArena], '2026-11-17')).toEqual([
			{ tamano: 'mediana', desde: 3000 },
			{ tamano: 'media_grande', desde: 6000 }
		]);
	});

	it('el fin de semana el piso sube', () => {
		expect(desdePorTamano(arena, [...canchasArena], '2026-11-21')).toEqual([
			{ tamano: 'mediana', desde: 4000 },
			{ tamano: 'media_grande', desde: 8000 }
		]);
	});

	it('si el grupo arma el mismo tamaño que una cancha suelta, manda el precio más bajo', () => {
		const canchas = [
			{ tamano: 'mediana' as const, grupoGrande: 'G' as string | null, tamanoGrande: 'mediana' as const }
		];
		expect(desdePorTamano(arena, canchas, '2026-11-17')).toEqual([{ tamano: 'mediana', desde: 3000 }]);
	});

	it('sin tarifas cargadas no promete ningún precio', () => {
		expect(desdePorTamano([], [...canchasArena], '2026-11-17')).toEqual([]);
	});
});

describe('horas sin precio', () => {
	const franja = (horaInicio: string, horaFin: string) => ({ horaInicio, horaFin });

	it('no reclama nada cuando las franjas cubren todo el horario', () => {
		expect(horasSinPrecio([franja('08:00', '17:00'), franja('17:00', '23:00')], '08:00', '23:00')).toEqual(
			[]
		);
	});

	it('marca el hueco del medio y la cola sin cubrir', () => {
		expect(horasSinPrecio([franja('08:00', '12:00'), franja('14:00', '20:00')], '08:00', '23:00')).toEqual([
			{ inicio: '12:00', fin: '14:00' },
			{ inicio: '20:00', fin: '23:00' }
		]);
	});

	it('sin franjas el día entero queda sin precio', () => {
		expect(horasSinPrecio([], '08:00', '23:00')).toEqual([{ inicio: '08:00', fin: '23:00' }]);
	});
});

describe('precioTramo', () => {
	it('cobra cada cuarto de hora con su franja y una hora entera a la tarifa exacta', () => {
		expect(precioTramo(arena, '2026-11-17T19:00', '2026-11-17T19:15', false)).toBe(1250);
		expect(precioTramo(arena, '2026-11-17T16:45', '2026-11-17T17:15', false)).toBe(1000 + 1250);
		expect(precioTramo(arena, '2026-11-17T19:00', '2026-11-17T20:00', true)).toBe(10000);
	});

	it('falla sin tarifa para ese tramo', () => {
		expect(() => precioTramo(arena, '2026-11-21T23:00', '2026-11-21T23:15', false)).toThrow();
	});
});
