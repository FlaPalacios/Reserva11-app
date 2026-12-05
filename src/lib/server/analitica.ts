import { and, eq, gte, lt, ne } from 'drizzle-orm';
import type { DB } from './db';
import { reservas } from './db/schema';
import type { Complejo } from './reservas';
import { resumir } from '../dominio/analitica';
import { ahoraLima, sumarDias } from '../dominio/tiempo';

// Las cuentas de un rango, contadas por el día de juego y no por el día en que se reservó, que es
// como el dueño mira su mes. No trae las canchas de cada reserva: aquí solo importan el estado, de
// dónde salió y la plata, y traerlas costaría dos subconsultas por fila.
export async function analisisEnRango(db: DB, c: Complejo, desde: string, hasta: string) {
	const filas = await db
		.select({
			estado: reservas.estado,
			origen: reservas.origen,
			inicio: reservas.inicio,
			fin: reservas.fin,
			total: reservas.total,
			pagado: reservas.pagado,
			adelanto: reservas.adelanto
		})
		.from(reservas)
		.where(
			and(
				eq(reservas.complejoId, c.id),
				// Un bloqueo no es una reserva: no se cobra ni cuenta como cancha alquilada.
				ne(reservas.estado, 'bloqueo'),
				gte(reservas.inicio, `${desde}T00:00`),
				lt(reservas.inicio, `${sumarDias(hasta, 1)}T00:00`)
			)
		);
	return resumir(filas, ahoraLima());
}
