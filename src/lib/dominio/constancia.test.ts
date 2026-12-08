import { describe, expect, it } from 'vitest';
import { svgConstancia } from './constancia.ts';

const datos = {
	complejo: 'Arena 11 & Club',
	codigo: 'R11-CAE76M',
	cancha: '1',
	dia: 'vie 4 dic',
	hora: '11:00 a 12:00',
	total: 3000,
	aCuenta: 1500,
	estado: 'Yape en revisión'
};

describe('constancia', () => {
	const svg = svgConstancia(datos);

	it('lleva el código y los datos de la reserva', () => {
		expect(svg).toContain('R11-CAE76M');
		expect(svg).toContain('vie 4 dic');
		expect(svg).toContain('Saldo al llegar');
		// El saldo sale de los céntimos, no se lo pasa nadie ya formateado.
		expect(svg).toContain('S/ 15.00');
		expect(svg).toContain('S/ 30.00');
	});

	it('escapa el nombre de la cancha para no romper el SVG', () => {
		expect(svg).toContain('Arena 11 &amp; Club');
		expect(svgConstancia({ ...datos, complejo: '<script>x</script>' })).not.toContain('<script>');
	});

	it('es un SVG cerrado del tamaño esperado', () => {
		expect(svg.startsWith('<svg')).toBe(true);
		expect(svg.trimEnd().endsWith('</svg>')).toBe(true);
		expect(svg).toContain('viewBox="0 0 1080 1080"');
	});
});
