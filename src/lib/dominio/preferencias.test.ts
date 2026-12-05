import { describe, expect, it } from 'vitest';
import {
	desdeFormulario,
	escribirPreferencias,
	leerPreferencias,
	POR_DEFECTO
} from './preferencias.ts';

describe('preferencias del panel', () => {
	it('sin cookie usa lo que viene puesto', () => {
		expect(leerPreferencias(undefined)).toEqual(POR_DEFECTO);
		expect(leerPreferencias('')).toEqual(POR_DEFECTO);
	});

	it('lee lo guardado y descarta lo que no existe', () => {
		expect(leerPreferencias('texto=grande&tema=oscuro&bloques=gigante&color=rosado')).toEqual({
			...POR_DEFECTO,
			texto: 'grande',
			tema: 'oscuro'
		});
	});

	it('una cookie vieja con un tema que ya no existe no se lleva lo demás', () => {
		expect(leerPreferencias('tema=sistema&texto=grande')).toEqual({
			...POR_DEFECTO,
			texto: 'grande'
		});
	});

	it('guarda solo lo que se apartó de lo que viene puesto', () => {
		expect(escribirPreferencias(POR_DEFECTO)).toBe('');
		expect(escribirPreferencias({ ...POR_DEFECTO, bloques: 'grande', animaciones: 'no' })).toBe(
			'bloques=grande&animaciones=no'
		);
	});

	it('lo que manda el formulario pasa por el mismo filtro', () => {
		const datos = new FormData();
		datos.set('bloques', 'grande');
		datos.set('tema', 'rosado');
		datos.set('texto', new Blob(['no soy texto']));
		expect(desdeFormulario(datos)).toEqual({ ...POR_DEFECTO, bloques: 'grande' });
	});

	it('lo escrito se vuelve a leer igual', () => {
		const prefs = { ...POR_DEFECTO, texto: 'enorme', tema: 'oscuro', contraste: 'alto' } as const;
		expect(leerPreferencias(escribirPreferencias(prefs))).toEqual(prefs);
	});
});
