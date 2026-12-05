import { esAlquiler, esCaida, facturaDe, faltaCobrar } from './reserva.ts';
import { diaSemana, horaDe } from './tiempo.ts';

export type FilaAnalisis = {
	estado: string;
	origen: string;
	inicio: string;
	fin: string;
	total: number;
	pagado: number;
	adelanto: number;
};

const suma = (filas: FilaAnalisis[], campo: (f: FilaAnalisis) => number) =>
	filas.reduce((t, f) => t + campo(f), 0);

// Cuántas veces se alquiló cada clave, de la más pedida a la menos.
function ranking(filas: FilaAnalisis[], clave: (f: FilaAnalisis) => string) {
	const cuenta = new Map<string, number>();
	for (const f of filas) cuenta.set(clave(f), (cuenta.get(clave(f)) ?? 0) + 1);
	return [...cuenta]
		.map(([valor, cuantas]) => ({ valor, cuantas }))
		.sort((a, b) => b.cuantas - a.cuantas || a.valor.localeCompare(b.valor));
}

// Las cuentas del rango, a partir de las reservas que ya trajo la base. Todo el dinero en céntimos.
export function resumir(filas: FilaAnalisis[], ahora: string) {
	const alquiladas = filas.filter(esAlquiler);
	const web = alquiladas.filter((f) => f.origen === 'web');
	// Lo que no se alquiló y ya pasó: pendientes que nadie pagó, vencidas, rechazadas y canceladas.
	const caidas = filas.filter((f) => esCaida(f, ahora));
	const facturado = suma(alquiladas, facturaDe);
	const cobrado = suma(alquiladas, (f) => f.pagado);

	return {
		alquiladas: alquiladas.length,
		porLaWeb: web.length,
		aMano: alquiladas.length - web.length,
		faltas: alquiladas.filter((f) => f.estado === 'no_show').length,
		caidas: caidas.length,
		facturado,
		cobrado,
		porCobrar: suma(alquiladas, (f) => faltaCobrar(f, ahora)),
		// Los adelantos por Yape de las reservas de la web, que es plata que ya llegó al celular.
		adelantos: suma(web, (f) => f.adelanto),
		horas: ranking(alquiladas, (f) => horaDe(f.inicio)),
		dias: ranking(alquiladas, (f) => String(diaSemana(f.inicio)))
	};
}
