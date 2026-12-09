import { env } from 'cloudflare:workers';
import { eq } from 'drizzle-orm';
import { fail } from '@sveltejs/kit';
import { soloDuenio } from '#lib/server/admin.ts';
import { complejos } from '#lib/server/db/schema.ts';
import {
	claveNueva,
	celular,
	clavesDe,
	coordenadasDe,
	enlaceValido,
	MAX_DESCRIPCION,
	MAX_ENLACE,
	MAX_FOTOS,
	MAX_MENSAJE_BOLETA,
	MAX_PESO_FOTO,
	MAX_REGLAS,
	serviciosAGuardar,
	serviciosDe,
	textoLibre,
	TIPOS_FOTO
} from '#lib/dominio/perfil.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => {
	const { complejo } = await soloDuenio(locals);
	const { nombre, direccion, descripcion, mapaUrl, whatsapp } = complejo;
	return {
		perfil: {
			nombre,
			direccion,
			descripcion: descripcion ?? '',
			reglas: complejo.reglas ?? '',
			mensajeBoleta: complejo.mensajeBoleta ?? '',
			mapaUrl: mapaUrl ?? '',
			whatsapp: whatsapp.replace(/^51/, ''),
			telefono2: complejo.telefono2 ?? '',
			servicios: serviciosDe(complejo.servicios).map((s) => s.clave as string),
			fotos: clavesDe(complejo.fotos)
		}
	};
};

const limpio = (f: FormData, campo: string, unaLinea = false) =>
	textoLibre(String(f.get(campo) ?? ''), unaLinea);

// Google reparte enlaces cortos que no traen las coordenadas: hay que abrirlos para saber a dónde
// llevan, y solo se abren los suyos. Tarda lo suyo, así que se espera hasta diez segundos y se
// hace una sola vez, cuando el dueño cambia el enlace.
const ACORTADORES = ['maps.app.goo.gl', 'goo.gl'];
async function coordenadasDelEnlace(mapa: string) {
	const directas = coordenadasDe(mapa);
	if (directas) return directas;
	try {
		if (!ACORTADORES.includes(new URL(mapa).hostname)) return null;
		// De la URL final solo se lee un par de números; el cuerpo de la página se descarta.
		const r = await fetch(mapa, { redirect: 'follow', signal: AbortSignal.timeout(10000) });
		await r.body?.cancel();
		return coordenadasDe(r.url);
	} catch {
		return null;
	}
}

export const actions: Actions = {
	default: async ({ request, locals }) => {
		const { db, complejo } = await soloDuenio(locals);
		const f = await request.formData();

		const nombre = limpio(f, 'nombre');
		const direccion = limpio(f, 'direccion');
		const descripcion = limpio(f, 'descripcion');
		// Acepta lo que el dueño pegue de su propio WhatsApp: +51 987 654 321 o 987654321.
		const whatsapp = celular(limpio(f, 'whatsapp'));
		const mapa = limpio(f, 'mapaUrl');
		const reglas = limpio(f, 'reglas');
		const mensajeBoleta = limpio(f, 'mensajeBoleta', true);

		if (nombre.length < 2 || nombre.length > 60)
			return fail(400, { error: 'Escribe el nombre de la cancha.' });
		if (direccion.length < 5 || direccion.length > 120)
			return fail(400, { error: 'Escribe la dirección completa.' });
		if (descripcion.length > MAX_DESCRIPCION)
			return fail(400, { error: `La descripción no puede pasar de ${MAX_DESCRIPCION} caracteres.` });
		if (reglas.length > MAX_REGLAS)
			return fail(400, { error: `Las reglas no pueden pasar de ${MAX_REGLAS} caracteres.` });
		if (mensajeBoleta.length > MAX_MENSAJE_BOLETA)
			return fail(400, {
				error: `El mensaje de la boleta no puede pasar de ${MAX_MENSAJE_BOLETA} caracteres.`
			});
		if (!whatsapp)
			return fail(400, { error: 'El WhatsApp debe tener 9 dígitos y empezar con 9.' });
		const otro = limpio(f, 'telefono2');
		if (otro && !celular(otro))
			return fail(400, { error: 'El segundo WhatsApp debe tener 9 dígitos y empezar con 9.' });
		if (mapa && !enlaceValido(mapa))
			return fail(400, {
				error: `El enlace de la ubicación tiene que empezar con https:// y no pasar de ${MAX_ENLACE} caracteres.`
			});

		const guardadas = clavesDe(complejo.fotos);
		const quitar = f
			.getAll('quitar')
			.map(String)
			.filter((c) => guardadas.includes(c));
		const quedan = guardadas.filter((c) => !quitar.includes(c));
		const nuevas = f.getAll('foto').filter((v): v is File => v instanceof File && v.size > 0);

		if (quedan.length + nuevas.length > MAX_FOTOS)
			return fail(400, {
				error: `Puedes tener hasta ${MAX_FOTOS} fotos. Quita alguna antes de subir otra.`
			});
		if (nuevas.some((foto) => !Object.hasOwn(TIPOS_FOTO, foto.type)))
			return fail(400, { error: 'Las fotos tienen que ser JPG, PNG o WEBP.' });
		if (nuevas.some((foto) => foto.size > MAX_PESO_FOTO))
			return fail(400, { error: 'Cada foto puede pesar hasta 4 MB.' });

		// El mapa se resuelve solo cuando el enlace cambió: si Google no contesta, un guardado
		// cualquiera no puede dejar al dueño sin el mapa que ya tenía.
		const coordenadas = !mapa
			? null
			: mapa === complejo.mapaUrl
				? complejo.coordenadas
				: await coordenadasDelEnlace(mapa);

		// shortcut: se confía en el tipo que declara el navegador, sin mirar los bytes ni
		// redimensionar la imagen. Revisar cuando el panel lo usen dueños que no conozco.
		// Primero suben los archivos, así la base nunca apunta a una foto que no existe. Si algo
		// falla por el camino, lo ya subido se borra para no dejar archivos que nadie muestra.
		const subidas: string[] = [];
		try {
			for (const foto of nuevas) {
				const clave = claveNueva(complejo.id, foto.type);
				await env.FOTOS.put(clave, await foto.arrayBuffer(), {
					httpMetadata: { contentType: foto.type }
				});
				subidas.push(clave);
			}

			await db
				.update(complejos)
				.set({
					nombre,
					direccion,
					descripcion: descripcion || null,
					reglas: reglas || null,
					mensajeBoleta: mensajeBoleta || null,
					mapaUrl: mapa || null,
					coordenadas,
					// Se guarda con el 51 delante porque así va en los enlaces de wa.me.
					whatsapp: `51${whatsapp}`,
					telefono2: celular(otro) || null,
					servicios: serviciosAGuardar(f.getAll('servicios').map(String)) || null,
					fotos: [...quedan, ...subidas].join('\n') || null
				})
				.where(eq(complejos.id, complejo.id));
		} catch (e) {
			if (subidas.length) await env.FOTOS.delete(subidas);
			throw e;
		}

		// Las fotos que salieron del perfil se borran al final: si esto falla solo quedan archivos
		// sueltos en el bucket, que ya nadie muestra.
		if (quitar.length) await env.FOTOS.delete(quitar);

		// Si el enlace no soldó coordenadas, el dueño tiene que enterarse: su página queda sin mapa.
		return { ok: true, sinMapa: !!mapa && !coordenadas };
	}
};
