import { salir, soloSuper } from '#lib/server/admin.ts';
import { listarUsuarios } from '#lib/server/cuenta.ts';
import type { Actions, PageServerLoad } from './$types';

const ESTADOS = ['todas', 'activas', 'desactivadas'] as const;

// El filtro va en la URL y se aplica aquí: son pocas cuentas y así funciona sin JavaScript.
export const load: PageServerLoad = async ({ locals, url }) => {
	const { db, admin } = await soloSuper(locals);
	const pedido = url.searchParams.get('estado');
	const estado = ESTADOS.find((e) => e === pedido) ?? 'todas';
	const cancha = Number(url.searchParams.get('cancha')) || 0;

	const todas = await listarUsuarios(db);
	const canchas = [...new Map(todas.map((u) => [u.complejoId, { id: u.complejoId, nombre: u.cancha, prefijo: u.prefijo }])).values()];
	const usuarios = todas.filter(
		(u) => (!cancha || u.complejoId === cancha) && (estado === 'todas' || u.activo === (estado === 'activas'))
	);
	// Agrupadas por cancha: el dueño arriba y sus encargados debajo, como las ordena la consulta.
	const grupos = canchas
		.map((c) => ({ ...c, cuentas: usuarios.filter((u) => u.complejoId === c.id) }))
		.filter((g) => g.cuentas.length);

	return { quien: admin.nombre || admin.usuario, canchas, grupos, filtro: { estado, cancha } };
};

export const actions: Actions = { salir };
