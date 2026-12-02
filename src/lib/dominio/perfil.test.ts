import { describe, expect, it } from 'vitest';
import {
	enlaceValido,
	fotosDe,
	MAX_ENLACE,
	serviciosAGuardar,
	serviciosDe
} from './perfil.ts';

describe('servicios', () => {
	it('guarda solo las claves del catálogo y en su orden', () => {
		expect(serviciosAGuardar(['balon', 'techo', 'inventado'])).toBe('techo,balon');
	});

	it('lee de vuelta lo guardado con su nombre', () => {
		expect(serviciosDe('techo,balon').map((s) => s.nombre)).toEqual([
			'Cancha techada',
			'Alquiler de balón'
		]);
	});

	it('una clave que no existe no devuelve nada', () => {
		expect(serviciosDe('otro')).toEqual([]);
		expect(serviciosDe(null)).toEqual([]);
	});

	it('no confunde una clave con el pedazo de otra', () => {
		expect(serviciosDe('balones')).toEqual([]);
	});
});

describe('fotos', () => {
	it('acepta hasta tres y solo https', () => {
		const texto = [
			'https://res.cloudinary.com/a.webp',
			'  https://res.cloudinary.com/b.webp  ',
			'http://inseguro.com/c.webp',
			'javascript:alert(1)',
			'https://res.cloudinary.com/d.webp',
			'https://res.cloudinary.com/e.webp'
		].join('\n');
		expect(fotosDe(texto)).toEqual([
			'https://res.cloudinary.com/a.webp',
			'https://res.cloudinary.com/b.webp',
			'https://res.cloudinary.com/d.webp'
		]);
	});

	it('sin fotos devuelve una lista vacía', () => {
		expect(fotosDe(null)).toEqual([]);
		expect(fotosDe('   ')).toEqual([]);
	});
});

describe('enlaces', () => {
	it('solo deja pasar https', () => {
		expect(enlaceValido('https://maps.app.goo.gl/abc')).toBe('https://maps.app.goo.gl/abc');
		expect(enlaceValido('javascript:alert(1)')).toBeNull();
		expect(enlaceValido('http://maps.google.com')).toBeNull();
	});

	it('un enlace demasiado largo se rechaza, no se recorta', () => {
		const largo = 'https://maps.app.goo.gl/' + 'a'.repeat(MAX_ENLACE);
		expect(enlaceValido(largo)).toBeNull();
		expect(fotosDe(largo)).toEqual([]);
	});
});
