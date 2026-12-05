import { describe, expect, it } from 'vitest';
import { normalizarCodigo, nuevoCodigo } from './codigo.ts';

describe('normalizarCodigo', () => {
	it('deja igual el código tal como se entrega', () => {
		expect(normalizarCodigo('R11-VH6C43')).toBe('R11-VH6C43');
	});

	it('acepta minúsculas, espacios y el código sin su prefijo', () => {
		expect(normalizarCodigo('  r11 vh6c43 ')).toBe('R11-VH6C43');
		expect(normalizarCodigo('vh6c43')).toBe('R11-VH6C43');
	});

	it('devuelve vacío cuando no quedó nada que buscar', () => {
		expect(normalizarCodigo('   ')).toBe('');
		expect(normalizarCodigo('R11-')).toBe('');
	});

	it('normaliza lo que acaba de generar', () => {
		const codigo = nuevoCodigo();
		expect(normalizarCodigo(codigo.toLowerCase())).toBe(codigo);
	});
});
