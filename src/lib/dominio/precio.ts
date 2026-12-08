import { MINUTOS_MAX } from './reserva';
import { TAMANOS, type Tamano } from './tamano';
import { BLOQUE_MIN, bloquesEntre, horaDe, sumarMinutos, tipoDia } from './tiempo';

// Un sol de piso y mil de techo la hora, en céntimos: fuera de ahí es un dedo que se resbaló al
// teclear. Una reserva entera llega hasta esa tarifa por las horas que dura como máximo.
export const MIN_PRECIO = 100;
export const MAX_PRECIO = 100_000;
export const MAX_TOTAL = (MAX_PRECIO * MINUTOS_MAX) / 60;

export type Tarifa = {
	tipoDia: 'semana' | 'finde';
	horaInicio: string;
	horaFin: string;
	precioMedia: number;
	precioGrande: number;
};

// Precio total en céntimos: cada bloque de 30 minutos paga la mitad de la tarifa por hora de su franja.
export function precioReserva(
	tarifas: Tarifa[],
	inicio: string,
	fin: string,
	esGrande: boolean
): number {
	const dia = tipoDia(inicio);
	let total = 0;
	for (const bloque of bloquesEntre(inicio, fin)) {
		const hora = horaDe(bloque);
		const t = tarifas.find((x) => x.tipoDia === dia && x.horaInicio <= hora && hora < x.horaFin);
		if (!t) throw new Error(`Sin tarifa para ${bloque}`);
		total += Math.round(((esGrande ? t.precioGrande : t.precioMedia) * BLOQUE_MIN) / 60);
	}
	return total;
}

// Lo que el panel deja sumar o quitar al final de una reserva confirmada, en minutos.
export const AJUSTES_TIEMPO = [15, 60, -15] as const;
const PASO_AJUSTE = 15;

// Lo que cuesta un tramo de un mismo día al final de una reserva, por los minutos que caen en cada
// franja. Se redondea una vez por franja: una hora entera cuesta justo la tarifa de la hora.
export function precioTramo(tarifas: Tarifa[], desde: string, hasta: string, esGrande: boolean): number {
	const dia = tipoDia(desde);
	const minutos = new Map<Tarifa, number>();
	for (let t = desde; t < hasta; t = sumarMinutos(t, PASO_AJUSTE)) {
		const hora = horaDe(t);
		const f = tarifas.find((x) => x.tipoDia === dia && x.horaInicio <= hora && hora < x.horaFin);
		if (!f) throw new Error(`Sin tarifa para ${t}`);
		minutos.set(f, (minutos.get(f) ?? 0) + PASO_AJUSTE);
	}
	let total = 0;
	for (const [f, m] of minutos) total += Math.round(((esGrande ? f.precioGrande : f.precioMedia) * m) / 60);
	return total;
}

// El adelanto que se le pide al jugador: un monto fijo si la cancha lo eligió (nunca más que el
// total), o si no un porcentaje del total.
export function adelantoDe(
	total: number,
	c: { porcentajeAdelanto: number; adelantoFijo: number | null }
): number {
	if (c.adelantoFijo !== null) return Math.min(c.adelantoFijo, total);
	return Math.round((total * c.porcentajeAdelanto) / 100);
}

// Lo que el dueño puede elegir para el adelanto: de 10% a 50% de 5 en 5, o un monto fijo.
export const PORCENTAJES_ADELANTO = [10, 15, 20, 25, 30, 35, 40, 45, 50];
export const MAX_ADELANTO_FIJO = 50000;

export function soles(centimos: number): string {
	return `S/ ${(centimos / 100).toFixed(2)}`;
}

// Lo que la reserva lleva pagado: el monto que la cancha confirmó o, mientras no confirme, el
// adelanto que se le pidió al jugador.
export const aCuenta = (r: { pagado: number; adelanto: number }) => r.pagado || r.adelanto;

// Cancha alquilable, mirada desde el precio: la suelta paga media y el grupo entero paga grande.
type Alquilable = { tamano: Tamano; grupoGrande: string | null; tamanoGrande: Tamano | null };

// Desde cuanto sale cada tamano un dia: el precio de una hora en la franja mas barata. Cada
// tamano se queda con el menor, porque el mismo tamano puede salir de una cancha suelta y de un
// grupo, y al jugador le sirve saber el piso.
export function desdePorTamano(
	tarifas: Tarifa[],
	canchas: Alquilable[],
	dia: string
): { tamano: Tamano; desde: number }[] {
	const delDia = tarifas.filter((t) => t.tipoDia === tipoDia(dia));
	if (!delDia.length) return [];
	const barato = (grande: boolean) =>
		Math.min(...delDia.map((t) => (grande ? t.precioGrande : t.precioMedia)));

	const piso = new Map<Tamano, number>();
	const anotar = (tamano: Tamano, precio: number) => {
		const previo = piso.get(tamano);
		if (previo === undefined || precio < previo) piso.set(tamano, precio);
	};
	for (const c of canchas) {
		anotar(c.tamano, barato(false));
		if (c.grupoGrande && c.tamanoGrande) anotar(c.tamanoGrande, barato(true));
	}
	// En el orden del catálogo, de la más chica a la más grande.
	return TAMANOS.flatMap((tamano) => {
		const desde = piso.get(tamano);
		return desde === undefined ? [] : [{ tamano, desde }];
	});
}

// Horas de atención que ninguna franja cubre. Un bloque sin franja no tiene precio y la reserva se
// cae, así que el dueño tiene que verlo antes de que un jugador se tope con el error.
export function horasSinPrecio(
	franjas: { horaInicio: string; horaFin: string }[],
	apertura: string,
	cierre: string
): { inicio: string; fin: string }[] {
	const faltan: { inicio: string; fin: string }[] = [];
	let cursor = apertura;
	for (const f of [...franjas].sort((a, b) => a.horaInicio.localeCompare(b.horaInicio))) {
		if (f.horaInicio > cursor) faltan.push({ inicio: cursor, fin: f.horaInicio });
		if (f.horaFin > cursor) cursor = f.horaFin;
	}
	if (cursor < cierre) faltan.push({ inicio: cursor, fin: cierre });
	return faltan;
}
