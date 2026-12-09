// Reglas de una reserva compartidas por la cuadrícula y el servidor.
export const MINUTOS_MIN = 60;

// Los estados que puede tener una reserva. Viven aquí, con las reglas que los leen; el esquema
// los importa para el enum de la columna y para su CHECK.
export const ESTADOS = [
	'pendiente',
	'por_verificar',
	'confirmada',
	'expirada',
	'rechazada',
	'cancelada',
	'no_show',
	'bloqueo'
] as const;
export type Estado = (typeof ESTADOS)[number];

// Cómo se le dice a cada estado en pantalla: lo usa la leyenda del día y también lo que se lee al
// pasar el mouse por media hora o con un lector de pantalla.
export const ESTADO_TEXTO: Record<string, string> = {
	libre: 'Libre',
	confirmada: 'Adelanto pagado',
	pendiente: 'Falta adelanto',
	por_verificar: 'Revisar adelanto',
	bloqueo: 'Bloqueo',
	pasado: 'Ya pasó',
	ocupado: 'Ocupado',
	elegido: 'Lo que estás anotando'
};

// Cómo se ve cada estado en el panel: el texto y el color de su etiqueta. Vive aquí para que el
// Resumen y el Historial no muestren la misma reserva de dos maneras distintas.
export const ESTADO_PANEL: Record<Estado, { texto: string; tono: 'verde' | 'naranja' | 'rojo' | 'gris' }> = {
	confirmada: { texto: 'Adelanto pagado', tono: 'verde' },
	pendiente: { texto: 'Falta adelanto', tono: 'naranja' },
	por_verificar: { texto: 'Revisar adelanto', tono: 'naranja' },
	expirada: { texto: 'Se le venció el plazo', tono: 'rojo' },
	rechazada: { texto: 'Rechazada', tono: 'rojo' },
	cancelada: { texto: 'Cancelada', tono: 'rojo' },
	no_show: { texto: 'No llegó', tono: 'gris' },
	bloqueo: { texto: 'Bloqueado', tono: 'gris' }
};

// Los nombres del pago: una confirmada ya tiene el adelanto, y con el saldo cobrado (o si pagó todo
// de una vez) pasa a "Pagado". Lo demás se lee tal cual su estado.
export const etiquetaPago = (r: { estado: Estado; pagado: number; total: number }) =>
	r.estado === 'confirmada' && r.pagado >= r.total
		? { texto: 'Pagado', tono: 'verde' as const }
		: ESTADO_PANEL[r.estado];

// El orden de la lista de Reservas: arriba los adelantos por revisar, del que separó primero al
// último, porque son los que esperan respuesta; después todo lo demás por su hora.
export const ordenDeAtencion = <R extends { estado: string; inicio: string; creadaEn: string }>(lista: R[]) => {
	const revisar = (r: R) => r.estado === 'por_verificar';
	return [...lista].sort((a, b) =>
		revisar(a) !== revisar(b)
			? Number(revisar(b)) - Number(revisar(a))
			: revisar(a)
				? a.creadaEn.localeCompare(b.creadaEn)
				: a.inicio.localeCompare(b.inicio)
	);
};

// Los tres estados en los que el dueño todavía espera la plata.
export const ESPERAN_PAGO = ['pendiente', 'por_verificar', 'expirada'] as const;

// Estados en los que la cancha se alquiló de verdad: la pagada y la que no llegó, porque el
// horario se ocupó igual y el adelanto se quedó en la cancha. De aquí salen el cobro a la cancha,
// el análisis del dueño y las veces que vino cada cliente.
export const ALQUILADAS = ['confirmada', 'no_show'] as const;
export const esAlquiler = (r: { estado: string }) =>
	(ALQUILADAS as readonly string[]).includes(r.estado);

// Lo que dejó esa cancha: el precio entero, salvo cuando nadie llegó, que ahí se queda solo el
// adelanto porque el saldo se cobra en la cancha y nunca se cobró.
export const facturaDe = (r: { estado: string; total: number; pagado: number }) =>
	r.estado === 'no_show' ? r.pagado : r.total;

// El saldo que ya debía estar en la caja: la cancha se jugó, se cobra al terminar y nadie la marcó
// como cobrada. Lo de esta noche todavía no falta, y en un no_show ya no se va a cobrar.
export const faltaCobrar = (r: { estado: string; fin: string; total: number; pagado: number }, ahora: string) =>
	r.estado === 'confirmada' && r.fin < ahora ? r.total - r.pagado : 0;

// Un horario que se perdió: no se alquiló y ya pasó. Lo de un día que no llega todavía puede
// confirmarse. `clientes.ts` repite esta misma condición en SQL para contarla sin traer las filas.
export const esCaida = (r: { estado: string; fin: string }, ahora: string) =>
	!esAlquiler(r) && r.fin < ahora;

// Una vez jugado el horario ya no se confirma nada: es la misma condición que `confirmable` pone
// en la consulta, y aquí sirve para no ofrecer un botón que siempre va a fallar.
export const seConfirma = (r: { estado: string; fin: string }, ahora: string) =>
	(ESPERAN_PAGO as readonly string[]).includes(r.estado) && r.fin >= ahora;
export const MINUTOS_MAX = 240;

// Canchas que ocupa una reserva: la elegida, o todo su grupo si es cancha grande.
export function canchasDeReserva<C extends { id: number; grupoGrande: string | null }>(
	canchas: C[],
	canchaId: number,
	esGrande: boolean
): number[] {
	const grupo = canchas.find((c) => c.id === canchaId)?.grupoGrande;
	return esGrande && grupo ? canchas.filter((c) => c.grupoGrande === grupo).map((c) => c.id) : [canchaId];
}

// Las canchas que hoy se alquilan. Una cancha inactiva no se ofrece en ningún selector, pero sus
// reservas siguen en el historial. Si una mitad de la cancha grande está apagada, la grande ya no
// se arma y la otra mitad queda como cancha suelta.
export function soloActivas<C extends { activa: boolean; grupoGrande: string | null }>(canchas: C[]): C[] {
	const rotos = new Set(canchas.filter((c) => !c.activa && c.grupoGrande).map((c) => c.grupoGrande));
	return canchas
		.filter((c) => c.activa)
		.map((c) => (c.grupoGrande && rotos.has(c.grupoGrande) ? { ...c, grupoGrande: null } : c));
}

// Cuantas canchas anuncia el perfil: las sueltas mas cada grupo, que se juega como una sola.
// Las dos mitades de una cancha grande son una cancha para el que pregunta cuantas hay.
export function cuantasCanchas(canchas: { grupoGrande: string | null }[]): number {
	const sueltas = canchas.filter((c) => !c.grupoGrande).length;
	const grupos = new Set(canchas.filter((c) => c.grupoGrande).map((c) => c.grupoGrande));
	return sueltas + grupos.size;
}
