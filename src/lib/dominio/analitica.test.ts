import { describe, expect, it } from 'vitest';
import { resumir, type FilaAnalisis } from './analitica.ts';

const AHORA = '2026-12-05T18:00';

// Una hora de juego cualquiera, con lo justo para que las cuentas tengan sentido.
const fila = (f: Partial<FilaAnalisis> & { inicio: string }): FilaAnalisis => ({
	estado: 'confirmada',
	origen: 'web',
	fin: `${f.inicio.slice(0, 11)}${String(Number(f.inicio.slice(11, 13)) + 1).padStart(2, '0')}:00`,
	total: 5000,
	pagado: 2500,
	adelanto: 2500,
	...f
});

describe('resumir', () => {
	it('separa lo alquilado por la web de lo anotado a mano', () => {
		const r = resumir(
			[
				fila({ inicio: '2026-12-01T19:00' }),
				fila({ inicio: '2026-12-02T19:00', origen: 'admin', adelanto: 0, pagado: 5000 }),
				fila({ inicio: '2026-12-03T19:00', estado: 'no_show' })
			],
			AHORA
		);
		expect(r.alquiladas).toBe(3);
		expect(r.porLaWeb).toBe(2);
		expect(r.aMano).toBe(1);
		expect(r.faltas).toBe(1);
	});

	it('no cuenta como alquiler lo cancelado, lo rechazado ni lo que nadie pagó', () => {
		const r = resumir(
			[
				fila({ inicio: '2026-12-01T19:00', estado: 'cancelada' }),
				fila({ inicio: '2026-12-02T19:00', estado: 'rechazada' }),
				fila({ inicio: '2026-12-03T19:00', estado: 'pendiente', pagado: 0 })
			],
			AHORA
		);
		expect(r.alquiladas).toBe(0);
		expect(r.caidas).toBe(3);
		expect(r.facturado).toBe(0);
	});

	it('deja fuera de las caídas lo que todavía puede confirmarse', () => {
		const r = resumir([fila({ inicio: '2026-12-20T19:00', estado: 'pendiente', pagado: 0 })], AHORA);
		expect(r.caidas).toBe(0);
	});

	it('suma el dinero: facturado, cobrado, lo que falta y los adelantos de la web', () => {
		const r = resumir(
			[
				fila({ inicio: '2026-12-01T19:00', total: 6000, pagado: 3000, adelanto: 3000 }),
				fila({ inicio: '2026-12-02T19:00', total: 6000, pagado: 6000, adelanto: 3000 }),
				fila({ inicio: '2026-12-03T19:00', origen: 'admin', total: 4000, pagado: 4000, adelanto: 0 })
			],
			AHORA
		);
		expect(r.facturado).toBe(16000);
		expect(r.cobrado).toBe(13000);
		expect(r.porCobrar).toBe(3000);
		expect(r.adelantos).toBe(6000);
	});

	it('no pone en "falta cobrar" el saldo de un no_show ni el de una cancha que no se jugó', () => {
		const r = resumir(
			[
				// Nadie llegó: queda el adelanto y el saldo ya no se cobra.
				fila({ inicio: '2026-12-01T19:00', estado: 'no_show' }),
				// Confirmada para la noche de hoy: el saldo se cobra cuando lleguen a jugar.
				fila({ inicio: '2026-12-05T20:00' })
			],
			AHORA
		);
		expect(r.alquiladas).toBe(2);
		expect(r.facturado).toBe(7500);
		expect(r.cobrado).toBe(5000);
		expect(r.porCobrar).toBe(0);
	});

	it('ordena las horas y los días por cuántas veces se alquilaron', () => {
		const r = resumir(
			[
				// 1 y 8 de diciembre de 2026 son martes; el 5, sábado.
				fila({ inicio: '2026-12-01T19:00' }),
				fila({ inicio: '2026-12-08T19:00' }),
				fila({ inicio: '2026-12-05T20:00' })
			],
			AHORA
		);
		expect(r.horas[0]).toEqual({ valor: '19:00', cuantas: 2 });
		expect(r.horas[1]).toEqual({ valor: '20:00', cuantas: 1 });
		expect(r.dias[0]).toEqual({ valor: '2', cuantas: 2 });
		expect(r.dias[1]).toEqual({ valor: '6', cuantas: 1 });
	});
});
