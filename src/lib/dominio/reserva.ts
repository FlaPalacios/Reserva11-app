// Reglas de una reserva compartidas por la cuadrícula y el servidor.
export const MINUTOS_MIN = 60;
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
