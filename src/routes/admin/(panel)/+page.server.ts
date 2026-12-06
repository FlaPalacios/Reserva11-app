import { contexto, salir } from '#lib/server/admin.ts';
import { listarCanchas } from '#lib/server/canchas.ts';
import { agenda, reservasDeLaWeb, reservasParaAdmin } from '#lib/server/reservas.ts';
import { bloquesTomados, huecosLibres } from '#lib/dominio/huecos.ts';
import { ahoraLima, bloquesEntre, sumarDias } from '#lib/dominio/tiempo.ts';
import type { Actions, PageServerLoad } from './$types';

// Lo primero que ve el dueño al entrar: qué tiene que atender y qué le queda libre hoy y mañana.
export const load: PageServerLoad = async ({ locals }) => {
	const { db, complejo, admin } = await contexto(locals);
	const ahora = ahoraLima();
	const hoy = ahora.slice(0, 10);
	const manana = sumarDias(hoy, 1);

	const [reservas, listaCanchas, programado, delaWeb] = await Promise.all([
		reservasParaAdmin(db, complejo),
		listarCanchas(db, complejo),
		agenda(db, complejo, hoy, manana),
		reservasDeLaWeb(db, complejo, ahora.slice(0, 7))
	]);

	const porAtender = reservas.filter((r) => r.estado !== 'confirmada');
	const tomados = bloquesTomados(programado);

	// Del día de hoy solo interesan las horas que todavía no pasaron.
	const libresDe = (fecha: string) =>
		listaCanchas.map((c) => ({
			nombre: c.nombre,
			huecos: huecosLibres(
				bloquesEntre(`${fecha}T${complejo.horaApertura}`, `${fecha}T${complejo.horaCierre}`).filter(
					(b) => b >= ahora
				),
				tomados.get(c.id) ?? new Set()
			)
		}));

	return {
		ahora,
		porAtender: porAtender.slice(0, 4),
		cuantosPorAtender: porAtender.length,
		confirmadasHoy: programado.filter((r) => r.estado === 'confirmada' && r.inicio.slice(0, 10) === hoy)
			.length,
		// Cuántas trajo la web este mes es cuenta del negocio, no de la atención: el encargado no la ve.
		delaWeb: admin.rol === 'encargado' ? null : delaWeb,
		dias: [
			{ fecha: hoy, titulo: 'Hoy', canchas: libresDe(hoy) },
			{ fecha: manana, titulo: 'Mañana', canchas: libresDe(manana) }
		]
	};
};

export const actions: Actions = { salir };
