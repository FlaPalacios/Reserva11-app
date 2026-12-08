import { fail, redirect } from '@sveltejs/kit';
import { eq } from 'drizzle-orm';
import { soloDuenio } from '#lib/server/admin.ts';
import { complejos } from '#lib/server/db/schema.ts';
import { crearCancha, guardarFranja, listarCanchas, listarTarifas, MAX_CANCHAS } from '#lib/server/canchas.ts';
import { celular } from '#lib/dominio/perfil.ts';
import { TAMANO, TAMANOS } from '#lib/dominio/tamano.ts';
import type { Actions, PageServerLoad } from './$types';

// Asistente del primer ingreso del dueño. El paso 1 (la contraseña) es /admin/clave; aquí van del 2
// al 4, y cada uno se puede omitir: lo que falte se completa después desde el panel.
export const load: PageServerLoad = async ({ locals, url }) => {
	const { db, complejo } = await soloDuenio(locals);
	const paso = Math.min(4, Math.max(2, Number(url.searchParams.get('paso')) || 2));
	return {
		paso,
		nombre: complejo.nombre,
		whatsapp: complejo.whatsapp.replace(/^51/, ''),
		telefono2: complejo.telefono2 ?? '',
		horario: `${complejo.horaApertura} a ${complejo.horaCierre}`,
		canchas: await listarCanchas(db, complejo),
		hayTarifas: (await listarTarifas(db, complejo)).length > 0,
		tamanos: TAMANOS.map((t) => ({ clave: t, nombre: `${TAMANO[t].nombre} (${TAMANO[t].ideal})` })),
		maxCanchas: MAX_CANCHAS
	};
};

const centimos = (texto: FormDataEntryValue | null) => Math.round(Number(String(texto ?? '').replace(',', '.')) * 100);

export const actions: Actions = {
	datos: async ({ request, locals }) => {
		const { db, complejo } = await soloDuenio(locals);
		const f = await request.formData();
		const nombre = String(f.get('nombre') ?? '').trim().replace(/\s+/g, ' ');
		const whatsapp = celular(String(f.get('whatsapp') ?? ''));
		const otro = String(f.get('telefono2') ?? '').trim();
		const telefono2 = celular(otro);
		if (nombre.length < 2 || nombre.length > 60) return fail(400, { error: 'Escribe el nombre de tu cancha.' });
		if (!whatsapp) return fail(400, { error: 'El WhatsApp debe tener 9 dígitos y empezar con 9.' });
		if (otro && !telefono2) return fail(400, { error: 'El segundo WhatsApp debe tener 9 dígitos y empezar con 9.' });
		await db
			.update(complejos)
			// Se guarda con el 51 delante porque así va en los enlaces de wa.me, igual que en Mi página.
			.set({ nombre, whatsapp: `51${whatsapp}`, telefono2: telefono2 || null })
			.where(eq(complejos.id, complejo.id));
		redirect(303, '/admin/bienvenida?paso=3');
	},

	canchas: async ({ request, locals }) => {
		const { db, complejo } = await soloDuenio(locals);
		// Volver atrás no las duplica: si ya tiene canchas, se cambian desde Canchas.
		if ((await listarCanchas(db, complejo)).length) redirect(303, '/admin/bienvenida?paso=4');
		const tamanos = (await request.formData()).getAll('tamano').map(String);
		if (!tamanos.length || tamanos.length > MAX_CANCHAS)
			return fail(400, { error: `Elige entre 1 y ${MAX_CANCHAS} canchas.` });
		// Se validan todas antes de crear ninguna: un reintento ve canchas y salta este paso.
		if (tamanos.some((t) => !(TAMANOS as readonly string[]).includes(t)))
			return fail(400, { error: 'Elige un tamaño de la lista para cada cancha.' });
		for (const [i, tamano] of tamanos.entries()) {
			const r = await crearCancha(db, complejo, `Cancha ${i + 1}`, tamano);
			if ('error' in r) return fail(400, r);
		}
		redirect(303, '/admin/bienvenida?paso=4');
	},

	// Una tarifa básica: el mismo precio por hora todo el horario, entre semana y fin de semana.
	// Las franjas por hora se arman después en Canchas.
	tarifas: async ({ request, locals }) => {
		const { db, complejo } = await soloDuenio(locals);
		if ((await listarTarifas(db, complejo)).length) redirect(303, '/admin');
		const f = await request.formData();
		const precioMedia = centimos(f.get('media'));
		const precioGrande = f.get('grande') ? centimos(f.get('grande')) : precioMedia;
		// Las dos franjas llevan los mismos precios y horas: si una no pasa la validación, falla la
		// primera y no queda ninguna guardada a medias.
		for (const tipoDia of ['semana', 'finde']) {
			const r = await guardarFranja(db, complejo, {
				id: null,
				tipoDia,
				horaInicio: complejo.horaApertura,
				horaFin: complejo.horaCierre,
				precioMedia,
				precioGrande
			});
			if ('error' in r) return fail(400, r);
		}
		redirect(303, '/admin');
	}
};
