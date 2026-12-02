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

// Cuantas canchas anuncia el perfil: las sueltas mas cada grupo, que se juega como una sola.
// Las dos mitades de una cancha grande son una cancha para el que pregunta cuantas hay.
export function cuantasCanchas(canchas: { grupoGrande: string | null }[]): number {
	const sueltas = canchas.filter((c) => !c.grupoGrande).length;
	const grupos = new Set(canchas.filter((c) => c.grupoGrande).map((c) => c.grupoGrande));
	return sueltas + grupos.size;
}
