import { fail } from '@sveltejs/kit';
import { contexto } from '#lib/server/admin.ts';
import {
	cerrarReserva,
	confirmarReserva,
	DIAS_RESERVA,
	reservasEnRango
} from '#lib/server/reservas.ts';
import { ahoraLima, esFecha, sumarDias } from '#lib/dominio/tiempo.ts';
import type { Actions, PageServerLoad } from './$types';

// Por defecto la lista llega un mes para atrás y hasta donde se puede reservar: así la cola de
// pagos por revisar y lo que ya pasó caben en la misma pantalla.
const DIAS_ATRAS = 30;
// Un año es todo lo que se mira de una sentada. Sin tope, un rango escrito a mano en la barra de
// direcciones se trae la tabla entera del complejo, con dos subconsultas por fila.
const DIAS_MAX = 366;

// Los filtros que pidió el dueño, cada uno con los estados que junta.
const FILTROS = {
	todas: [],
	por_revisar: ['por_verificar'],
	pendientes: ['pendiente', 'expirada'],
	pagadas: ['confirmada']
} as const;
type Filtro = keyof typeof FILTROS;
const esFiltro = (f: string): f is Filtro => f in FILTROS;

export const load: PageServerLoad = async ({ locals, url }) => {
	const { db, complejo } = await contexto(locals);
	const hoy = ahoraLima().slice(0, 10);

	const pedidoDesde = url.searchParams.get('desde') ?? '';
	const pedidoHasta = url.searchParams.get('hasta') ?? '';
	let desde = esFecha(pedidoDesde) ? pedidoDesde : sumarDias(hoy, -DIAS_ATRAS);
	let hasta = esFecha(pedidoHasta) ? pedidoHasta : sumarDias(hoy, DIAS_RESERVA);
	// Un rango al revés no devuelve nada y parece que la lista se rompió.
	if (desde > hasta) [desde, hasta] = [hasta, desde];
	if (hasta > sumarDias(desde, DIAS_MAX)) hasta = sumarDias(desde, DIAS_MAX);

	const pedido = url.searchParams.get('estado') ?? '';
	const filtro: Filtro = esFiltro(pedido) ? pedido : 'todas';

	// De la más nueva a la más vieja: lo de hoy es lo que se atiende.
	const todas = (await reservasEnRango(db, complejo, desde, hasta)).reverse();
	const deFiltro = (f: Filtro) =>
		f === 'todas' ? todas : todas.filter((r) => (FILTROS[f] as readonly string[]).includes(r.estado));

	return {
		ahora: ahoraLima(),
		desde,
		hasta,
		filtro,
		conteos: {
			todas: todas.length,
			por_revisar: deFiltro('por_revisar').length,
			pendientes: deFiltro('pendientes').length,
			pagadas: deFiltro('pagadas').length
		},
		reservas: deFiltro(filtro)
	};
};

export const actions: Actions = {
	confirmar: async ({ request, locals }) => {
		const { db, complejo } = await contexto(locals);
		const f = await request.formData();
		const operacion = String(f.get('operacion') ?? '')
			.trim()
			.slice(0, 30);
		const r = await confirmarReserva(db, complejo, Number(f.get('id')), operacion);
		return 'error' in r ? fail(400, r) : r;
	},
	rechazar: async ({ request, locals }) => {
		const { db, complejo } = await contexto(locals);
		const r = await cerrarReserva(db, complejo, Number((await request.formData()).get('id')), 'rechazar');
		return 'error' in r ? fail(400, r) : r;
	}
};
