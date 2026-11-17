import { BLOQUE_MIN, bloquesEntre, horaDe, tipoDia } from './tiempo';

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

export function adelantoDe(total: number, porcentaje: number): number {
	return Math.round((total * porcentaje) / 100);
}

export function soles(centimos: number): string {
	return `S/ ${(centimos / 100).toFixed(2)}`;
}
