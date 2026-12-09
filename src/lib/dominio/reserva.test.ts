import { describe, expect, it } from 'vitest';
import { etiquetaPago, ordenDeAtencion, seConfirma, soloActivas } from './reserva.ts';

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

describe('nombres del pago y orden de la lista', () => {
	it('una confirmada sin saldo es "Pagado"; con saldo, "Adelanto pagado"', () => {
		expect(etiquetaPago({ estado: 'confirmada', pagado: 6000, total: 6000 }).texto).toBe('Pagado');
		expect(etiquetaPago({ estado: 'confirmada', pagado: 3000, total: 6000 }).texto).toBe('Adelanto pagado');
		expect(etiquetaPago({ estado: 'por_verificar', pagado: 0, total: 6000 }).texto).toBe('Revisar adelanto');
	});

	it('primero los adelantos por revisar, por cuándo separaron; después el resto por hora', () => {
		const r = (id: number, estado: string, inicio: string, creadaEn: string) => ({ id, estado, inicio, creadaEn });
		const lista = [
			r(1, 'confirmada', '2026-12-09T20:00', '2026-12-01T10:00'),
			r(2, 'por_verificar', '2026-12-10T18:00', '2026-12-09T12:00'),
			r(3, 'pendiente', '2026-12-09T18:00', '2026-12-09T09:00'),
			r(4, 'por_verificar', '2026-12-12T18:00', '2026-12-09T08:00')
		];
		expect(ordenDeAtencion(lista).map((x) => x.id)).toEqual([4, 2, 3, 1]);
	});
});
