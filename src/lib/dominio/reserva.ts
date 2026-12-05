// Reglas de una reserva compartidas por la cuadrícula y el servidor.
export const MINUTOS_MIN = 60;

// Cómo se le dice a cada estado en pantalla: lo usa la leyenda del día y también lo que se lee al
// pasar el mouse por media hora o con un lector de pantalla.
export const ESTADO_TEXTO: Record<string, string> = {
	libre: 'Libre',
	confirmada: 'Confirmada',
	pendiente: 'Por confirmar',
	por_verificar: 'Yape por revisar',
	bloqueo: 'Bloqueo',
	pasado: 'Ya pasó',
	ocupado: 'Ocupado',
	elegido: 'Lo que estás anotando'
};

// Los tres estados en los que el dueño todavía espera la plata.
export const ESPERAN_PAGO = ['pendiente', 'por_verificar', 'expirada'] as const;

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

// Cuantas canchas anuncia el perfil: las sueltas mas cada grupo, que se juega como una sola.
// Las dos mitades de una cancha grande son una cancha para el que pregunta cuantas hay.
export function cuantasCanchas(canchas: { grupoGrande: string | null }[]): number {
	const sueltas = canchas.filter((c) => !c.grupoGrande).length;
	const grupos = new Set(canchas.filter((c) => c.grupoGrande).map((c) => c.grupoGrande));
	return sueltas + grupos.size;
}
