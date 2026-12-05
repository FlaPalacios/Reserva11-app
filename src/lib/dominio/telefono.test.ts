import { describe, expect, it } from 'vitest';
import { normalizarTelefono, telefonoBonito } from './telefono.ts';

describe('normalizarTelefono', () => {
	it('deja los nueve dígitos tal como se guardan', () => {
		expect(normalizarTelefono('960651744')).toBe('960651744');
	});

	it('quita separadores, el código de país y el cero de marcado', () => {
		expect(normalizarTelefono('960 651 744')).toBe('960651744');
		expect(normalizarTelefono('+51 960-651-744')).toBe('960651744');
		expect(normalizarTelefono('0960651744')).toBe('960651744');
	});

	it('devuelve vacío cuando no es un celular peruano', () => {
		expect(normalizarTelefono('84221234')).toBe('');
		expect(normalizarTelefono('9606517')).toBe('');
		expect(normalizarTelefono('Rosa')).toBe('');
	});
});

describe('telefonoBonito', () => {
	it('separa los nueve dígitos de a tres', () => {
		expect(telefonoBonito('960651744')).toBe('960 651 744');
	});

	it('no toca lo que no tiene nueve dígitos', () => {
		expect(telefonoBonito('84221234')).toBe('84221234');
	});
});
