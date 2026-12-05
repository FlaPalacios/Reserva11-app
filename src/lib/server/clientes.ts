import { and, eq, ilike, inArray, isNotNull, like, ne, sql } from 'drizzle-orm';
import type { DB } from './db';
import { reservas } from './db/schema';
import type { Complejo } from './reservas';
import { ALQUILADAS } from '../dominio/reserva';
import { normalizarTelefono } from '../dominio/telefono';
import { ahoraLima } from '../dominio/tiempo';

// No hay tabla de clientes: un cliente es un celular con sus reservas. El nombre cambia de una
// reserva a otra ("Rosa", "Rosa Ccahuana", "la señora Rosa"), así que manda el número y se muestra
// el último nombre que dejó.
// shortcut: salen los 200 más recientes. Cuando una cancha pase de ahí, paginar o buscar siempre.
const LIMITE = 200;

export function listarClientes(db: DB, c: Complejo, busca: string) {
	const texto = busca.trim().slice(0, 60);
	const digitos = texto.replace(/\D/g, '');
	// Con tres dígitos o más el dueño está buscando un celular, aunque lo escriba a medias y con el
	// 51 de Perú delante; si no, es un nombre.
	const filtro =
		texto && digitos.length >= 3
			? like(reservas.clienteTelefono, `%${normalizarTelefono(texto) || digitos.replace(/^51/, '')}%`)
			: undefined;
	// El nombre se busca después de agrupar: filtrándolo antes, de quien reservó como "Rosa" y como
	// "la señora Ccahuana" saldrían solo las reservas del nombre escrito, con cifras recortadas.
	const porNombre =
		texto && digitos.length < 3 ? sql`bool_or(${ilike(reservas.clienteNombre, `%${texto}%`)})` : undefined;

	const alquilada = inArray(reservas.estado, [...ALQUILADAS]);
	const ahora = ahoraLima();
	return db
		.select({
			telefono: sql<string>`${reservas.clienteTelefono}`,
			// El último nombre que dejó, saltando las reservas que el dueño anotó sin nombre.
			nombre: sql<
				string | null
			>`(array_agg(${reservas.clienteNombre} ORDER BY ${reservas.inicio} DESC) FILTER (WHERE ${reservas.clienteNombre} IS NOT NULL))[1]`,
			reservas: sql<number>`count(*)::int`,
			alquiladas: sql<number>`count(*) FILTER (WHERE ${alquilada})::int`,
			faltas: sql<number>`count(*) FILTER (WHERE ${reservas.estado} = 'no_show')::int`,
			// Las que no se jugaron se separan de las que todavía pueden jugarse: una reserva de la
			// semana que viene no es un plantón. Es `esCaida` de `dominio/reserva.ts` en SQL, para
			// contarla sin traerse las filas; si cambia allá, cambia aquí.
			caidas: sql<number>`count(*) FILTER (WHERE NOT (${alquilada}) AND ${reservas.fin} < ${ahora})::int`,
			porJugar: sql<number>`count(*) FILTER (WHERE NOT (${alquilada}) AND ${reservas.fin} >= ${ahora})::int`,
			pagado: sql<number>`coalesce(sum(${reservas.pagado}) FILTER (WHERE ${alquilada}), 0)::int`,
			ultima: sql<string | null>`max(${reservas.inicio}) FILTER (WHERE ${alquilada})`
		})
		.from(reservas)
		.where(
			and(
				eq(reservas.complejoId, c.id),
				// Un bloqueo no tiene cliente, y una reserva anotada a mano puede no tener celular.
				ne(reservas.estado, 'bloqueo'),
				isNotNull(reservas.clienteTelefono),
				filtro
			)
		)
		.groupBy(reservas.clienteTelefono)
		.having(porNombre)
		// Por la reserva más cercana en el tiempo: arriba quedan el que acaba de jugar y el que ya
		// tiene cancha para esta semana, que son los que el dueño reconoce.
		.orderBy(sql`max(${reservas.inicio}) DESC`)
		.limit(LIMITE);
}
