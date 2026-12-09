import { fail } from '@sveltejs/kit';
import { contexto } from '#lib/server/admin.ts';
import {
	cerrarReserva,
	confirmarReserva,
	DIAS_RESERVA,
	reservasEnRango
} from '#lib/server/reservas.ts';
import { anotar } from '#lib/server/registro.ts';
import { ordenDeAtencion } from '#lib/dominio/reserva.ts';
import { ahoraLima, rangoDeDias, sumarDias } from '#lib/dominio/tiempo.ts';
import type { Actions, PageServerLoad } from './$types';

// Por defecto la lista llega un mes para atrás y hasta donde se puede reservar: así la cola de
// pagos por revisar y lo que ya pasó caben en la misma pantalla.
const DIAS_ATRAS = 30;

// Los filtros que pidió el dueño, con los nombres del pago de `etiquetaPago`.
type Fila = Awaited<ReturnType<typeof reservasEnRango>>[number];
const FILTROS = {
	todas: () => true,
	por_revisar: (r: Fila) => r.estado === 'por_verificar',
	pendientes: (r: Fila) => r.estado === 'pendiente' || r.estado === 'expirada',
	adelanto: (r: Fila) => r.estado === 'confirmada' && r.pagado < r.total,
	pagadas: (r: Fila) => r.estado === 'confirmada' && r.pagado >= r.total
};
type Filtro = keyof typeof FILTROS;
const esFiltro = (f: string): f is Filtro => f in FILTROS;

export const load: PageServerLoad = async ({ locals, url }) => {
	const { db, complejo } = await contexto(locals);
	const hoy = ahoraLima().slice(0, 10);

	const [desde, hasta] = rangoDeDias(
		url.searchParams.get('desde') ?? '',
		url.searchParams.get('hasta') ?? '',
		[sumarDias(hoy, -DIAS_ATRAS), sumarDias(hoy, DIAS_RESERVA)]
	);

	const pedido = url.searchParams.get('estado') ?? '';
	const filtro: Filtro = esFiltro(pedido) ? pedido : 'todas';

	const todas = ordenDeAtencion(await reservasEnRango(db, complejo, desde, hasta));
	const deFiltro = (f: Filtro) => todas.filter(FILTROS[f]);

	return {
		ahora: ahoraLima(),
		desde,
		hasta,
		filtro,
		conteos: Object.fromEntries(
			Object.keys(FILTROS).map((f) => [f, deFiltro(f as Filtro).length])
		) as Record<Filtro, number>,
		reservas: deFiltro(filtro)
	};
};

export const actions: Actions = {
	confirmar: async ({ request, locals }) => {
		const ctx = await contexto(locals);
		const f = await request.formData();
		const operacion = String(f.get('operacion') ?? '')
			.trim()
			.slice(0, 30);
		const id = Number(f.get('id'));
		const r = await confirmarReserva(ctx.db, ctx.complejo, id, operacion, ctx.admin.usuario);
		if ('error' in r) return fail(400, r);
		await anotar(ctx, 'confirmar', `Confirmó el adelanto${operacion ? `, operación ${operacion}` : ''}`, id);
		return r;
	},
	rechazar: async ({ request, locals }) => {
		const ctx = await contexto(locals);
		const id = Number((await request.formData()).get('id'));
		const r = await cerrarReserva(ctx.db, ctx.complejo, id, 'rechazar');
		if ('error' in r) return fail(400, r);
		await anotar(ctx, 'rechazar', 'Rechazó el adelanto', id);
		return r;
	}
};
