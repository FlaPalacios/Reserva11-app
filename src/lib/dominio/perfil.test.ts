import { describe, expect, it } from 'vitest';
import {
	celular,
	claveNueva,
	clavesDe,
	coordenadasDe,
	enlaceValido,
	faltantes,
	MAX_ENLACE,
	serviciosAGuardar,
	serviciosDe,
	textoLibre,
	tipoDeClave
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
	const clave = claveNueva(1, 'image/webp');

	it('la clave nueva lleva el complejo, un identificador y la extensión del tipo', () => {
		expect(clave).toMatch(/^complejos\/1\/[0-9a-f-]{36}\.webp$/);
		expect(clavesDe(clave)).toEqual([clave]);
	});

	it('acepta hasta tres y descarta cualquier ruta que no tenga esa forma', () => {
		const otra = claveNueva(1, 'image/jpeg');
		const guardado = [
			clave,
			'  ' + otra + '  ',
			'complejos/1/../../secreto.webp',
			'https://otrositio.com/foto.webp',
			'complejos/1/script.svg',
			claveNueva(1, 'image/png'),
			claveNueva(1, 'image/png')
		].join('\n');
		expect(clavesDe(guardado)).toHaveLength(3);
		expect(clavesDe(guardado).slice(0, 2)).toEqual([clave, otra]);
	});

	it('sin fotos devuelve una lista vacía', () => {
		expect(clavesDe(null)).toEqual([]);
		expect(clavesDe('   ')).toEqual([]);
	});

	it('el tipo sale de la clave entera, no solo de la extensión', () => {
		expect(tipoDeClave(clave)).toBe('image/webp');
		expect(tipoDeClave('complejos/1/a.svg')).toBeNull();
		expect(tipoDeClave('complejos/1/a')).toBeNull();
		// Lo que el visitante escriba en la ruta pública no llega a pedirle nada al bucket.
		expect(tipoDeClave('cualquier/cosa.png')).toBeNull();
		expect(tipoDeClave('complejos/1/' + 'z'.repeat(36) + '.png')).toBeNull();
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
	});
});

describe('coordenadas del mapa', () => {
	it('las saca del enlace que Google deja al compartir', () => {
		expect(coordenadasDe('https://www.google.com/maps/search/-13.524206,+-71.944457?entry=tts')).toBe(
			'-13.524206,-71.944457'
		);
		expect(coordenadasDe('https://www.google.com/maps/@-13.524206,-71.944457,17z')).toBe(
			'-13.524206,-71.944457'
		);
	});

	it('sin coordenadas o con un punto imposible no hay mapa', () => {
		expect(coordenadasDe('https://maps.app.goo.gl/E8LVEHoctmp1G9Yk8')).toBeNull();
		expect(coordenadasDe('https://www.google.com/maps/@-913.52426,-71.944457,17z')).toBeNull();
	});
});

describe('lo que escribe el dueño', () => {
	it('los saltos del navegador cuentan como uno solo', () => {
		// El textarea cuenta el tope con \n y al enviarlo manda \r\n: contados así, unas reglas que
		// cabían en el navegador se pasaban del tope en el servidor.
		expect(textoLibre('Primera\r\nSegunda')).toBe('Primera\nSegunda');
	});

	it('el campo de una línea llega como una línea', () => {
		expect(textoLibre('Llega antes\n\n  y pregunta por Beto  ', true)).toBe(
			'Llega antes y pregunta por Beto'
		);
	});

	it('sin texto de verdad no se guarda nada, ni el byte que Postgres rechaza', () => {
		expect(textoLibre('  \n\n  ')).toBe('');
		expect(textoLibre('Techad\u0000a')).toBe('Techada');
	});
});

describe('faltantes', () => {
	it('lista lo que impide reservar y nada cuando está lista', () => {
		expect(faltantes({ whatsapp: '' }, 0, 0)).toEqual(['tu WhatsApp', 'tus canchas', 'tus tarifas']);
		expect(faltantes({ whatsapp: '51987654321' }, 2, 0)).toEqual(['tus tarifas']);
		expect(faltantes({ whatsapp: '51987654321' }, 2, 1)).toEqual([]);
	});
});

describe('celular', () => {
	it('acepta el número con o sin 51 y rechaza lo que no es un celular', () => {
		expect(celular('+51 987 654 321')).toBe('987654321');
		expect(celular('987654321')).toBe('987654321');
		expect(celular('87654321')).toBe('');
		expect(celular('51')).toBe('');
	});
});
