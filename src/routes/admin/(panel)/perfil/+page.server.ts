import { eq } from 'drizzle-orm';
import { fail } from '@sveltejs/kit';
import { contexto } from '#lib/server/admin.ts';
import { complejos } from '#lib/server/db/schema.ts';
import {
	enlaceValido,
	fotosDe,
	MAX_DESCRIPCION,
	MAX_ENLACE,
	MAX_FOTOS,
	serviciosAGuardar,
	serviciosDe
} from '#lib/dominio/perfil.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => {
	const { complejo } = await contexto(locals);
	const { nombre, direccion, descripcion, mapaUrl, whatsapp } = complejo;
	return {
		perfil: {
			nombre,
			direccion,
			descripcion: descripcion ?? '',
			mapaUrl: mapaUrl ?? '',
			whatsapp: whatsapp.replace(/^51/, ''),
			servicios: serviciosDe(complejo.servicios).map((s) => s.clave as string),
			fotos: fotosDe(complejo.fotos).join('\n')
		}
	};
};

// Postgres rechaza el byte cero dentro de un texto. Un navegador no lo manda; un script sí.
const limpio = (f: FormData, campo: string) =>
	String(f.get(campo) ?? '')
		.replace(/\u0000/g, '')
		.trim();

export const actions: Actions = {
	default: async ({ request, locals }) => {
		const { db, complejo } = await contexto(locals);
		const f = await request.formData();

		const nombre = limpio(f, 'nombre');
		const direccion = limpio(f, 'direccion');
		const descripcion = limpio(f, 'descripcion');
		// Acepta lo que el dueño pegue de su propio WhatsApp: +51 987 654 321 o 987654321.
		const whatsapp = limpio(f, 'whatsapp')
			.replace(/\D/g, '')
			.replace(/^51/, '');
		const mapa = limpio(f, 'mapaUrl');

		if (nombre.length < 2 || nombre.length > 60) return fail(400, { error: 'Escribe el nombre de la cancha.' });
		if (direccion.length < 5 || direccion.length > 120)
			return fail(400, { error: 'Escribe la dirección completa.' });
		if (descripcion.length > MAX_DESCRIPCION)
			return fail(400, { error: `La descripción no puede pasar de ${MAX_DESCRIPCION} caracteres.` });
		if (!/^9\d{8}$/.test(whatsapp))
			return fail(400, { error: 'El WhatsApp debe tener 9 dígitos y empezar con 9.' });
		if (mapa && !enlaceValido(mapa))
			return fail(400, {
				error: `El enlace de la ubicación tiene que empezar con https:// y no pasar de ${MAX_ENLACE} caracteres.`
			});

		const fotos = limpio(f, 'fotos')
			.split('\n')
			.map((l) => l.trim())
			.filter(Boolean);
		if (fotos.length > MAX_FOTOS)
			return fail(400, { error: `Puedes poner hasta ${MAX_FOTOS} fotos, una por línea.` });
		if (fotos.some((l) => !enlaceValido(l)))
			return fail(400, {
				error: `Cada foto tiene que ser un enlace que empiece con https:// y no pase de ${MAX_ENLACE} caracteres.`
			});

		await db
			.update(complejos)
			.set({
				nombre,
				direccion,
				descripcion: descripcion || null,
				mapaUrl: mapa || null,
				// Se guarda con el 51 delante porque así va en los enlaces de wa.me.
				whatsapp: `51${whatsapp}`,
				servicios: serviciosAGuardar(f.getAll('servicios').map(String)) || null,
				fotos: fotos.join('\n') || null
			})
			.where(eq(complejos.id, complejo.id));

		return { ok: true };
	}
};
