import { describe, expect, it } from 'vitest';
import { codigosPosibles, esPrefijo, nuevoCodigo } from './codigo.ts';

describe('codigosPosibles', () => {
	it('deja igual el código tal como se entrega, nuevo o de antes del prefijo', () => {
		expect(codigosPosibles('HJ-VH6C43', 'HJ')).toEqual(['HJ-VH6C43']);
		expect(codigosPosibles('R11-VH6C43', 'HJ')).toEqual(['R11-VH6C43']);
	});

	it('acepta minúsculas, espacios y el código sin su prefijo', () => {
		expect(codigosPosibles('  hj vh6c43 ', 'HJ')).toEqual(['HJ-VH6C43']);
		expect(codigosPosibles('  r11 vh6c43 ', 'HJ')).toEqual(['R11-VH6C43']);
		expect(codigosPosibles('vh6c43', 'HJ')).toEqual(['HJ-VH6C43', 'R11-VH6C43']);
	});

	it('no le quita al cuerpo las letras que coinciden con el prefijo', () => {
		expect(codigosPosibles('hjq7zk', 'HJ')).toEqual(['HJ-HJQ7ZK', 'R11-HJQ7ZK']);
	});

	it('devuelve vacío cuando no quedó nada que buscar', () => {
		expect(codigosPosibles('   ', 'HJ')).toEqual([]);
		expect(codigosPosibles('R11-', 'HJ')).toEqual([]);
	});

	it('normaliza lo que acaba de generar', () => {
		const codigo = nuevoCodigo('ARX');
		expect(codigo).toMatch(/^ARX-[A-Z2-9]{6}$/);
		expect(codigosPosibles(codigo.toLowerCase(), 'ARX')).toEqual([codigo]);
	});
});

describe('esPrefijo', () => {
	it('acepta 2 o 3 mayúsculas y nada más', () => {
		expect(esPrefijo('AR')).toBe(true);
		expect(esPrefijo('ARX')).toBe(true);
		expect(esPrefijo('A')).toBe(false);
		expect(esPrefijo('ar')).toBe(false);
		expect(esPrefijo('AR1')).toBe(false);
		expect(esPrefijo('ARXY')).toBe(false);
	});
});
