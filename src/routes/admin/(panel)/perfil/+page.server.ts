import { env } from 'cloudflare:workers';
import { eq } from 'drizzle-orm';
import { fail } from '@sveltejs/kit';
import { contexto, soloDuenio } from '#lib/server/admin.ts';
import { cambiarPassword, guardarNombre } from '#lib/server/cuenta.ts';
import { complejos } from '#lib/server/db/schema.ts';
import { MIN_PASSWORD } from '#lib/server/sesion.ts';
import { claveNueva, MAX_PESO_FOTO, TIPOS_FOTO } from '#lib/dominio/perfil.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => {
	const { admin, complejo } = await contexto(locals);
	return {
		cuenta: { nombre: admin.nombre ?? '', usuario: admin.usuario, correo: admin.email, rol: admin.rol },
		minPassword: MIN_PASSWORD,
		// Las fotos de la página son de la cancha: el encargado no las ve. Mismo criterio que
		// `soloDuenio`, que deja pasar también al super cuando entra al panel de una cancha.
		imagenes:
			admin.rol !== 'encargado' ? { perfil: complejo.fotoPerfil, portada: complejo.fotoPortada } : null
	};
};

// Cada campo sube una foto nueva o quita la que hay. Lo demás queda como estaba.
const CAMPOS = { perfil: 'fotoPerfil', portada: 'fotoPortada' } as const;

export const actions: Actions = {
	nombre: async ({ request, locals }) => {
		const { db, admin } = await contexto(locals);
		const nombre = String((await request.formData()).get('nombre') ?? '');
		const r = await guardarNombre(db, admin.id, nombre);
		return 'error' in r ? fail(400, r) : { guardado: 'nombre' };
	},

	clave: async ({ request, locals }) => {
		const { db, admin } = await contexto(locals);
		const f = await request.formData();
		const r = await cambiarPassword(
			db,
			admin.id,
			String(f.get('actual') ?? ''),
			String(f.get('nueva') ?? '')
		);
		return 'error' in r ? fail(400, r) : { guardado: 'clave' };
	},

	imagenes: async ({ request, locals }) => {
		const { db, complejo } = await soloDuenio(locals);
		const f = await request.formData();
		const nuevas = Object.entries(CAMPOS)
			.map(([campo, columna]) => ({ columna, foto: f.get(campo) }))
			.filter((x): x is { columna: (typeof CAMPOS)[keyof typeof CAMPOS]; foto: File } => x.foto instanceof File && x.foto.size > 0);
		const quitar = Object.entries(CAMPOS)
			.filter(([campo, columna]) => f.get(`quitar-${campo}`) === 'si' && complejo[columna])
			.map(([, columna]) => columna);

		if (nuevas.some(({ foto }) => !Object.hasOwn(TIPOS_FOTO, foto.type)))
			return fail(400, { error: 'Las fotos tienen que ser JPG, PNG o WEBP.' });
		if (nuevas.some(({ foto }) => foto.size > MAX_PESO_FOTO))
			return fail(400, { error: 'Cada foto puede pesar hasta 4 MB.' });

		// Igual que en Mi página: primero sube el archivo y recién después la base lo apunta; si algo
		// falla, lo subido se borra. Las fotos reemplazadas se borran al final.
		// El panel ya las manda recortadas y achicadas (400 × 400 y 1500 × 500, ver Recorte.svelte).
		// shortcut: se confía en el tipo que declara el navegador, sin mirar los bytes. Revisar
		// cuando el panel lo usen dueños que no conozco.
		if (!nuevas.length && !quitar.length) return fail(400, { error: 'Elige una foto para subir.' });
		const cambios: Partial<Record<(typeof CAMPOS)[keyof typeof CAMPOS], string | null>> = {};
		for (const columna of quitar) cambios[columna] = null;
		const subidas: string[] = [];
		try {
			for (const { columna, foto } of nuevas) {
				const clave = claveNueva(complejo.id, foto.type);
				await env.FOTOS.put(clave, await foto.arrayBuffer(), { httpMetadata: { contentType: foto.type } });
				subidas.push(clave);
				cambios[columna] = clave;
			}
			if (Object.keys(cambios).length)
				await db.update(complejos).set(cambios).where(eq(complejos.id, complejo.id));
		} catch (e) {
			if (subidas.length) await env.FOTOS.delete(subidas);
			throw e;
		}
		const viejas = (Object.keys(cambios) as (keyof typeof cambios)[])
			.map((columna) => complejo[columna])
			.filter((c): c is string => !!c);
		if (viejas.length) await env.FOTOS.delete(viejas);
		return { guardado: 'imagenes' };
	}
};
