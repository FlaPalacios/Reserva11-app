import { contexto } from '#lib/server/admin.ts';
import { listarClientes } from '#lib/server/clientes.ts';
import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals, url }) => {
	const { db, complejo } = await contexto(locals);
	const busca = url.searchParams.get('busca') ?? '';
	return { busca, clientes: await listarClientes(db, complejo, busca) };
};
