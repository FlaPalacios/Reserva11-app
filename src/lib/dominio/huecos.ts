import { bloquesOcupados, sumarMinutos } from './tiempo.ts';

// Junta los bloques de 30 minutos que están libres en tramos seguidos, para poder decir
// "libre de 9 a 12" en vez de listar seis bloques. `bloques` llega en orden y `ocupados` trae
// los que ya tienen reserva o bloqueo.
export function huecosLibres(bloques: string[], ocupados: Set<string>): { inicio: string; fin: string }[] {
	const tramos: { inicio: string; fin: string }[] = [];
	for (const b of bloques) {
		if (ocupados.has(b)) continue;
		const ultimo = tramos.at(-1);
		if (ultimo && ultimo.fin === b) ultimo.fin = sumarMinutos(b, 30);
		else tramos.push({ inicio: b, fin: sumarMinutos(b, 30) });
	}
	return tramos;
}

// Qué bloques de 30 minutos tiene tomada cada cancha, a partir de lo que devuelve `agenda`. Una
// reserva de cancha grande ocupa las dos canchas del grupo, así que cada una se marca por separado.
export function bloquesTomados(
	reservas: { inicio: string; fin: string; canchaIds: number[] }[]
): Map<number, Set<string>> {
	const tomados = new Map<number, Set<string>>();
	for (const r of reservas)
		for (const id of r.canchaIds)
			for (const b of bloquesOcupados(r.inicio, r.fin)) {
				const suyos = tomados.get(id) ?? new Set<string>();
				suyos.add(b);
				tomados.set(id, suyos);
			}
	return tomados;
}

// Qué tan urgente es cada estado para el calendario del Resumen: lo que espera el pago manda
// sobre lo pagado, y lo pagado sobre un bloqueo. Yape por revisar también espera el pago.
const PRIORIDAD = { pendiente: 3, por_verificar: 3, confirmada: 2, bloqueo: 1 } as const;
type Pinta = 'pendiente' | 'confirmada' | 'bloqueo';

// Cómo se pinta cada media hora del complejo entero: basta que una cancha activa tenga algo para
// que el bloque deje de estar libre, y si hay varios estados se queda el más urgente.
export function franjasDelComplejo(
	reservas: { estado: string; inicio: string; fin: string; canchaIds: number[] }[],
	activas: Set<number>
): Map<string, Pinta> {
	const franjas = new Map<string, Pinta>();
	for (const r of reservas) {
		if (!(r.estado in PRIORIDAD) || !r.canchaIds.some((id) => activas.has(id))) continue;
		const estado: Pinta = r.estado === 'por_verificar' ? 'pendiente' : (r.estado as Pinta);
		for (const b of bloquesOcupados(r.inicio, r.fin)) {
			const previa = franjas.get(b);
			if (!previa || PRIORIDAD[estado] > PRIORIDAD[previa]) franjas.set(b, estado);
		}
	}
	return franjas;
}
