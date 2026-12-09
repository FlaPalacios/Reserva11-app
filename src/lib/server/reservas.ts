import { and, eq, gte, inArray, like, lt, lte, ne, notInArray, or, sql } from 'drizzle-orm';
import type { DB } from './db';
import { admins, canchas, complejos, reservaBloques, reservas, tarifas, type Estado, type Origen } from './db/schema';
import { nuevoCodigo } from '../dominio/codigo';
import { adelantoDe, AJUSTES_TIEMPO, MAX_TOTAL, precioReserva, precioTramo, soles } from '../dominio/precio';
import { ALQUILADAS, canchasDeReserva, ESPERAN_PAGO, MINUTOS_MAX, MINUTOS_MIN, soloActivas } from '../dominio/reserva';
import {
	ahoraLima,
	alBloque,
	bloquesEntre,
	esFecha,
	horaDe,
	minutosEntre,
	sumarDias,
	sumarMinutos
} from '../dominio/tiempo';

export type Complejo = typeof complejos.$inferSelect;
type Resultado<T> = Promise<T | { error: string }>;

export const DIAS_RESERVA = 10;
const DIAS_RESERVA_ADMIN = 60;
const HORARIO_INVALIDO = { error: 'El horario elegido no es válido.' };

export function diasReservables(): string[] {
	const hoy = ahoraLima().slice(0, 10);
	return Array.from({ length: DIAS_RESERVA }, (_, i) => sumarDias(hoy, i));
}

// Un id que no sea entero positivo llega a Postgres como NaN y revienta la consulta en vez de
// devolver cero filas. Se filtra aquí, que es por donde pasan todas las rutas.
export const idValido = (id: number) => Number.isSafeInteger(id) && id > 0;

// Postgres rechaza el byte cero dentro de un texto. Un navegador no lo manda; un script sí.
const sinNulos = (texto: string) => texto.replace(/\u0000/g, '');

// Una reserva que ya declaró su Yape deja de correr contra el reloj corto, pero tampoco puede
// quedarse tomada para siempre: sin tope, un script con códigos inventados llena el calendario.
const MINUTOS_VERIFICACION = 12 * 60;
export const plazoDe = (c: Complejo, estado: string) =>
	estado === 'por_verificar' ? MINUTOS_VERIFICACION : c.minutosRetencion;

const limiteRetencion = (c: Complejo) => sumarMinutos(ahoraLima(), -c.minutosRetencion);
const limiteVerificacion = () => sumarMinutos(ahoraLima(), -MINUTOS_VERIFICACION);

// Reservas que todavía ocupan su horario. Las que esperan pago o revisión solo cuentan dentro de
// su plazo, aunque ninguna escritura las haya expirado aún.
const vigente = (c: Complejo) =>
	or(
		notInArray(reservas.estado, ['pendiente', 'por_verificar']),
		and(eq(reservas.estado, 'pendiente'), gte(reservas.creadaEn, limiteRetencion(c))),
		and(eq(reservas.estado, 'por_verificar'), gte(reservas.creadaEn, limiteVerificacion()))
	);
const filasDeBloques = (reservaId: number, ids: number[], bloques: string[]) =>
	ids.flatMap((canchaId) => bloques.map((inicio) => ({ reservaId, canchaId, inicio })));

// El único choque que el usuario puede provocar: dos reservas sobre el mismo bloque. Drizzle
// envuelve el error del driver, así que hay que seguir la cadena de causas hasta el de Postgres.
function chocaronBloques(e: unknown): boolean {
	for (let causa = e; causa; causa = (causa as { cause?: unknown }).cause)
		if ((causa as { constraint_name?: string }).constraint_name === 'ux_bloque_activo') return true;
	return false;
}

// Toma el correlativo de boleta y lo avanza en una sola sentencia, así dos confirmaciones
// simultáneas nunca reciben el mismo número.
async function tomarBoleta(tx: DB, c: Complejo): Promise<number> {
	const [fila] = await tx
		.update(complejos)
		.set({ siguienteBoleta: sql`${complejos.siguienteBoleta} + 1` })
		.where(eq(complejos.id, c.id))
		.returning({ numero: sql<number>`siguiente_boleta - 1` });
	return fila.numero;
}

// Apaga los bloques de las reservas que el UPDATE anterior acaba de tocar, y solo de esas.
// Va por los ids devueltos y no por una subconsulta: si otra transacción confirmó la reserva
// mientras esperábamos, el UPDATE de arriba no la devuelve y aquí no se apaga nada suyo.
async function apagarBloquesDe(tx: DB, tocadas: { id: number }[]) {
	if (!tocadas.length) return;
	await tx
		.update(reservaBloques)
		.set({ activa: false })
		.where(inArray(reservaBloques.reservaId, tocadas.map((r) => r.id)));
}

// Toda transacción que toma bloques empieza por aquí: libera las que se pasaron de su plazo.
async function expirarVencidas(tx: DB, c: Complejo) {
	const vencidas = await tx
		.update(reservas)
		.set({ estado: 'expirada' })
		.where(
			and(
				eq(reservas.complejoId, c.id),
				or(
					and(eq(reservas.estado, 'pendiente'), lt(reservas.creadaEn, limiteRetencion(c))),
					and(eq(reservas.estado, 'por_verificar'), lt(reservas.creadaEn, limiteVerificacion()))
				)
			)
		)
		.returning({ id: reservas.id });
	await apagarBloquesDe(tx, vencidas);
}

// Bloques de un rango dentro de un mismo día y del horario del complejo, o null si no es válido.
// Puerta de entrada de toda escritura; se exporta para probarla.
export function bloquesValidos(c: Complejo, inicio: string, fin: string): string[] | null {
	try {
		const bloques = bloquesEntre(inicio, fin);
		// esFecha descarta días que no existen: el admin manda la fecha a mano y 2026-02-31 pasaría la rejilla.
		const mismoDia = fin.slice(0, 10) === inicio.slice(0, 10) && esFecha(inicio.slice(0, 10));
		return mismoDia && horaDe(inicio) >= c.horaApertura && horaDe(fin) <= c.horaCierre ? bloques : null;
	} catch {
		return null;
	}
}

async function precioDe(db: DB, c: Complejo, inicio: string, fin: string, esGrande: boolean) {
	const delComplejo = await db.select().from(tarifas).where(eq(tarifas.complejoId, c.id));
	try {
		return precioReserva(delComplejo, inicio, fin, esGrande);
	} catch {
		return null; // franja sin tarifa cargada
	}
}

type Insercion = {
	ids: number[];
	bloques: string[];
	inicio: string;
	fin: string;
	estado: 'pendiente' | 'confirmada' | 'bloqueo';
	origen: Origen;
	esGrande: boolean;
	nombre: string | null;
	telefono: string | null;
	total: number;
	pagado: number;
	nota: string | null;
	// Usuario de la cuenta que la anotó; nulo en las de la web, que nacen esperando el pago.
	por: string | null;
};

// Si un bloque ya está tomado, el índice único revierte la transacción entera, correlativo incluido.
async function insertar(db: DB, c: Complejo, d: Insercion): Resultado<{ codigo: string }> {
	const codigo = nuevoCodigo(c.prefijo);
	const ahora = ahoraLima();
	const conBoleta = d.estado === 'confirmada';
	try {
		await db.transaction(async (tx) => {
			await expirarVencidas(tx, c);
			const [fila] = await tx
				.insert(reservas)
				.values({
					complejoId: c.id,
					codigo,
					estado: d.estado,
					origen: d.origen,
					esGrande: d.esGrande,
					clienteNombre: d.nombre,
					clienteTelefono: d.telefono,
					inicio: d.inicio,
					fin: d.fin,
					total: d.total,
					adelanto: adelantoDe(d.total, c),
					pagado: d.pagado,
					nota: d.nota,
					numeroBoleta: conBoleta ? await tomarBoleta(tx, c) : null,
					creadaEn: ahora,
					confirmadaEn: conBoleta ? ahora : null,
					confirmadaPor: conBoleta ? d.por : null
				})
				.returning({ id: reservas.id });
			await tx.insert(reservaBloques).values(filasDeBloques(fila.id, d.ids, d.bloques));
		});
	} catch (e) {
		if (chocaronBloques(e)) return { error: 'Ese horario ya está tomado. Elige otro.' };
		throw e;
	}
	return { codigo };
}

// --- Rutas públicas. Nunca devuelven nombre ni teléfono. ---

// Bloques tomados entre dos fechas, ambas incluidas. Solo dice qué cancha y a qué hora: el
// estado de la reserva no sale a la ruta pública porque el jugador no tiene por qué saberlo.
export function ocupacionEntre(db: DB, c: Complejo, desde: string, hasta: string) {
	return db
		.select({ canchaId: reservaBloques.canchaId, inicio: reservaBloques.inicio })
		.from(reservaBloques)
		.innerJoin(reservas, eq(reservas.id, reservaBloques.reservaId))
		.where(
			and(
				eq(reservas.complejoId, c.id),
				eq(reservaBloques.activa, true),
				gte(reservaBloques.inicio, `${desde}T00:00`),
				lt(reservaBloques.inicio, `${sumarDias(hasta, 1)}T00:00`),
				vigente(c)
			)
		);
}

// Un código de operación de Yape tiene ocho dígitos.
export const OPERACION_YAPE = /^\d{8}$/;

// El jugador declara el código de su Yape. No se verifica contra Yape: detiene el reloj corto y
// le avisa al dueño, que compara con su aplicación antes de confirmar. Se puede volver a llamar
// para corregir un código mal tecleado, mientras el dueño no haya cerrado la reserva.
// shortcut: nadie comprueba que el código exista de verdad. Lo que limita el daño es el plazo de
// verificación y que un mismo código no sirva dos veces. Con una pasarela esto desaparece.
export async function marcarPagada(db: DB, c: Complejo, codigo: string, operacion: string): Resultado<{ ok: true }> {
	operacion = sinNulos(operacion).trim();
	codigo = sinNulos(codigo);
	if (!OPERACION_YAPE.test(operacion)) return { error: 'El código de operación de Yape tiene 8 dígitos.' };

	const fuera = { texto: 'Este horario ya venció. Vuelve a elegirlo o escribe al WhatsApp de la cancha.' };
	await db.transaction(async (tx) => {
		// Si ya se le pasó el plazo, aquí mismo vence y el update de abajo no encuentra nada.
		await expirarVencidas(tx, c);
		const [repetida] = await tx
			.select({ id: reservas.id })
			.from(reservas)
			.where(
				and(
					eq(reservas.complejoId, c.id),
					eq(reservas.numeroOperacion, operacion),
					ne(reservas.codigo, codigo),
					inArray(reservas.estado, ['por_verificar', 'confirmada'])
				)
			);
		if (repetida) {
			fuera.texto = 'Ese código de operación ya se usó en otra reserva. Revisa tu constancia de Yape.';
			return;
		}
		const filas = await tx
			.update(reservas)
			.set({ estado: 'por_verificar', numeroOperacion: operacion })
			.where(
				and(
					eq(reservas.complejoId, c.id),
					eq(reservas.codigo, codigo),
					inArray(reservas.estado, ['pendiente', 'por_verificar'])
				)
			)
			.returning({ id: reservas.id });
		if (filas.length) {
			fuera.texto = '';
			return;
		}
		const [actual] = await tx
			.select({ estado: reservas.estado })
			.from(reservas)
			.where(and(eq(reservas.complejoId, c.id), eq(reservas.codigo, codigo)));
		// Si la cancha la confirmó mientras el jugador escribía, no hay nada que corregir.
		if (actual?.estado === 'confirmada') fuera.texto = '';
		else if (actual?.estado === 'rechazada' || actual?.estado === 'cancelada')
			fuera.texto = 'Esta reserva fue anulada. Escribe al WhatsApp de la cancha.';
	});
	return fuera.texto ? { error: fuera.texto } : { ok: true };
}

export type NuevaReserva = {
	canchaId: number;
	esGrande: boolean;
	inicio: string;
	fin: string;
	nombre: string;
	telefono: string;
};

export async function crearReserva(db: DB, c: Complejo, r: NuevaReserva): Resultado<{ codigo: string }> {
	r = { ...r, nombre: sinNulos(r.nombre) };
	if (r.nombre.length < 2 || r.nombre.length > 60) return { error: 'Escribe tu nombre.' };
	if (!/^9\d{8}$/.test(r.telefono)) return { error: 'Escribe un celular de 9 dígitos que empiece con 9.' };

	const bloques = bloquesValidos(c, r.inicio, r.fin);
	if (!bloques) return HORARIO_INVALIDO;
	const minutos = minutosEntre(r.inicio, r.fin);
	if (
		!diasReservables().includes(r.inicio.slice(0, 10)) ||
		r.inicio < ahoraLima() ||
		minutos < MINUTOS_MIN ||
		minutos > MINUTOS_MAX
	)
		return HORARIO_INVALIDO;

	// Una cancha apagada no toma reservas nuevas, ni de la web ni a mano.
	const delComplejo = soloActivas(await db.select().from(canchas).where(eq(canchas.complejoId, c.id)));
	const cancha = delComplejo.find((x) => x.id === r.canchaId);
	if (!cancha || (r.esGrande && !cancha.grupoGrande)) return { error: 'La cancha elegida no es válida.' };

	const total = await precioDe(db, c, r.inicio, r.fin, r.esGrande);
	if (total === null) return HORARIO_INVALIDO;

	return insertar(db, c, {
		ids: canchasDeReserva(delComplejo, cancha.id, r.esGrande),
		bloques,
		inicio: r.inicio,
		fin: r.fin,
		estado: 'pendiente',
		origen: 'web',
		esGrande: r.esGrande,
		nombre: r.nombre,
		telefono: r.telefono,
		total,
		pagado: 0,
		nota: null,
		por: null
	});
}

export async function reservaPublica(db: DB, c: Complejo, codigo: string) {
	const [r] = await db
		.select({
			id: reservas.id,
			codigo: reservas.codigo,
			estado: reservas.estado,
			esGrande: reservas.esGrande,
			inicio: reservas.inicio,
			fin: reservas.fin,
			total: reservas.total,
			adelanto: reservas.adelanto,
			pagado: reservas.pagado,
			numeroBoleta: reservas.numeroBoleta,
			numeroOperacion: reservas.numeroOperacion,
			creadaEn: reservas.creadaEn
		})
		.from(reservas)
		.where(and(eq(reservas.complejoId, c.id), eq(reservas.codigo, sinNulos(codigo))));
	if (!r || r.estado === 'bloqueo') return null;

	const numeros = await db
		.selectDistinct({ numero: canchas.numero })
		.from(reservaBloques)
		.innerJoin(canchas, eq(canchas.id, reservaBloques.canchaId))
		.where(eq(reservaBloques.reservaId, r.id))
		.orderBy(canchas.numero);

	const venceEn = sumarMinutos(r.creadaEn, plazoDe(c, r.estado));
	const espera = r.estado === 'pendiente' || r.estado === 'por_verificar';
	// `creadaEn` sí sale: es la hora en que el jugador hizo el trámite, y la consulta por código la
	// muestra. Ni el nombre ni el teléfono se piden aquí, que esta ruta es pública.
	const { id: _id, ...publica } = r;
	return {
		...publica,
		estado: espera && venceEn < ahoraLima() ? ('expirada' as const) : r.estado,
		canchas: numeros.map((n) => n.numero),
		venceEn
	};
}

// --- Panel del admin. Estas funciones sí devuelven nombre y teléfono: solo se llaman con sesión. ---

const lista = (campo: string) =>
	sql<string>`(SELECT string_agg(DISTINCT ${sql.raw(campo)}::text, ',') FROM reserva_bloques b JOIN canchas k ON k.id = b.cancha_id WHERE b.reserva_id = reservas.id)`;

async function filasAdmin(db: DB, c: Complejo, condicion: ReturnType<typeof and>) {
	const ahora = ahoraLima();
	const filas = await db
		.select({
			id: reservas.id,
			codigo: reservas.codigo,
			estado: reservas.estado,
			origen: reservas.origen,
			esGrande: reservas.esGrande,
			nombre: reservas.clienteNombre,
			telefono: reservas.clienteTelefono,
			inicio: reservas.inicio,
			fin: reservas.fin,
			minutosAjuste: reservas.minutosAjuste,
			total: reservas.total,
			adelanto: reservas.adelanto,
			pagado: reservas.pagado,
			numeroBoleta: reservas.numeroBoleta,
			numeroOperacion: reservas.numeroOperacion,
			nota: reservas.nota,
			creadaEn: reservas.creadaEn,
			confirmadaEn: reservas.confirmadaEn,
			confirmadaPor: reservas.confirmadaPor,
			canchas: lista('k.numero'),
			canchaIds: lista('k.id')
		})
		.from(reservas)
		.where(and(eq(reservas.complejoId, c.id), condicion))
		.orderBy(reservas.inicio);

	const numeros = (s: string | null) => (s ?? '').split(',').filter(Boolean).map(Number).sort((a, b) => a - b);
	return filas.map((r) => {
		const venceEn = sumarMinutos(r.creadaEn, plazoDe(c, r.estado));
		const espera = r.estado === 'pendiente' || r.estado === 'por_verificar';
		return {
			...r,
			estado: espera && venceEn < ahora ? ('expirada' as const) : r.estado,
			canchas: numeros(r.canchas),
			canchaIds: numeros(r.canchaIds),
			venceEn
		};
	});
}

// La condición del cobro, escrita una sola vez: la usan el panel de la cancha y el de Reserva11, y
// si se separaran una cobraría distinto que la otra. El mes se cuenta por el día de juego.
const esCobrable = (mes: string) =>
	and(
		eq(reservas.origen, 'web'),
		inArray(reservas.estado, [...ALQUILADAS]),
		like(reservas.inicio, `${mes}-%`)
	);

// Reservas del mes que nacieron en la web y siguen en pie. Es el número del que sale lo que la
// cancha nos paga, así que el mes se cuenta por el día de juego y no por el día en que se reservó.
// Durante el mes sube y baja: una confirmada que luego se cancela deja de contar, y así debe ser.
export async function reservasDeLaWeb(db: DB, c: Complejo, mes: string): Promise<number> {
	const [fila] = await db
		// count devuelve bigint y el driver lo entregaría como texto; el cast lo deja en número.
		.select({ total: sql<number>`count(*)::int` })
		.from(reservas)
		.where(and(eq(reservas.complejoId, c.id), esCobrable(mes)));
	return fila?.total ?? 0;
}

// Lo que ve la cuenta de Reserva11: cada cancha con las reservas de la web que entran al cobro del
// mes. Un complejo recién abierto sale con cero, no desaparece.
export async function resumenSaas(db: DB, mes: string) {
	return db
		.select({
			id: complejos.id,
			slug: complejos.slug,
			prefijo: complejos.prefijo,
			nombre: complejos.nombre,
			activo: complejos.activo,
			cobrables: sql<number>`count(${reservas.id})::int`
		})
		.from(complejos)
		.leftJoin(reservas, and(eq(reservas.complejoId, complejos.id), esCobrable(mes)))
		.groupBy(complejos.id)
		.orderBy(complejos.nombre);
}

// Los correos que entran al panel de cada cancha. Nunca sale de aquí el hash de la contraseña.
export const duenosPorCancha = (db: DB) =>
	db
		.select({
			id: admins.id,
			complejoId: admins.complejoId,
			nombre: admins.nombre,
			usuario: admins.usuario,
			activo: admins.activo
		})
		.from(admins)
		.where(eq(admins.rol, 'duenio'))
		.orderBy(admins.usuario);

// Pendientes, expiradas recuperables y confirmadas que aún no terminan.
export const reservasParaAdmin = (db: DB, c: Complejo) =>
	filasAdmin(
		db,
		c,
		and(
			gte(reservas.fin, ahoraLima()),
			inArray(reservas.estado, ['pendiente', 'por_verificar', 'expirada', 'confirmada'])
		)
	);

// Lo que ocupa la cuadrícula entre dos fechas (inclusive): confirmadas, bloqueos y pendientes vigentes.
export const agenda = (db: DB, c: Complejo, desde: string, hasta: string) =>
	filasAdmin(
		db,
		c,
		and(
			gte(reservas.inicio, `${desde}T00:00`),
			lt(reservas.inicio, `${sumarDias(hasta, 1)}T00:00`),
			inArray(reservas.estado, ['confirmada', 'por_verificar', 'pendiente', 'bloqueo']),
			vigente(c)
		)
	);

// El historial del panel: todo lo que cayó entre dos fechas, sin los bloqueos, que no son de nadie
// ni se cobran. Quien llama decide por qué estado filtrar.
export const reservasEnRango = (db: DB, c: Complejo, desde: string, hasta: string) =>
	filasAdmin(
		db,
		c,
		and(
			gte(reservas.inicio, `${desde}T00:00`),
			lt(reservas.inicio, `${sumarDias(hasta, 1)}T00:00`),
			ne(reservas.estado, 'bloqueo')
		)
	);

export const reservaAdmin = async (db: DB, c: Complejo, id: number) =>
	idValido(id) ? ((await filasAdmin(db, c, eq(reservas.id, id)))[0] ?? null) : null;

export type DesdeAdmin = {
	tipo: 'manual' | 'bloqueo';
	canchaIds: number[];
	esGrande: boolean;
	inicio: string;
	fin: string;
	nombre: string;
	telefono: string;
	pagado: number; // céntimos
	// Cobrar distinto en esta reserva. Sin esto manda la tarifa de la cancha.
	total?: number; // céntimos
	nota: string;
	// Usuario de la cuenta que la anota: la manual nace confirmada por ella.
	por: string;
};

// Lo que el dueño escribe a mano para cobrar distinto. Cero vale: a veces la casa invita. Lo que
// sale de la tarifa no pasa por aquí, que ya lo validaron las franjas de la cancha.
const totalValido = (total: number) => Number.isInteger(total) && total >= 0 && total <= MAX_TOTAL;
const TOTAL_FUERA = { error: `Lo que cobras por una reserva va entre S/ 0.00 y ${soles(MAX_TOTAL)}.` };

// Reserva manual (nace confirmada, con boleta) o bloqueo de horario. El admin puede registrar horas ya iniciadas.
export async function crearDesdeAdmin(db: DB, c: Complejo, r: DesdeAdmin): Resultado<{ codigo: string }> {
	r = { ...r, nombre: sinNulos(r.nombre), nota: sinNulos(r.nota) };
	const bloques = bloquesValidos(c, r.inicio, r.fin);
	const hoy = ahoraLima().slice(0, 10);
	const fecha = r.inicio.slice(0, 10);
	if (!bloques || fecha < hoy || fecha > sumarDias(hoy, DIAS_RESERVA_ADMIN)) return HORARIO_INVALIDO;

	// Una cancha apagada no toma reservas nuevas, ni de la web ni a mano.
	const delComplejo = soloActivas(await db.select().from(canchas).where(eq(canchas.complejoId, c.id)));
	const elegidas = [...new Set(r.canchaIds)].filter((id) => delComplejo.some((x) => x.id === id));
	if (!elegidas.length) return { error: 'Elige al menos una cancha.' };
	// Un formulario abierto de antes puede traer una cancha que el dueño apagó mientras tanto.
	if (elegidas.length !== new Set(r.canchaIds).size) return { error: 'Una de esas canchas ya no está activa.' };
	const base = { bloques, inicio: r.inicio, fin: r.fin, nota: r.nota.slice(0, 120) || null };

	if (r.tipo === 'bloqueo')
		return insertar(db, c, {
			...base,
			ids: elegidas,
			estado: 'bloqueo',
			origen: 'admin',
			esGrande: false,
			nombre: null,
			telefono: null,
			total: 0,
			pagado: 0,
			por: null
		});

	if (r.nombre.length < 2 || r.nombre.length > 60) return { error: 'Escribe el nombre del cliente.' };
	if (r.telefono && !/^9\d{8}$/.test(r.telefono)) return { error: 'El celular debe tener 9 dígitos y empezar con 9.' };
	const cancha = delComplejo.find((x) => x.id === elegidas[0])!;
	if (r.esGrande && !cancha.grupoGrande) return { error: 'Esa cancha no se alquila como grande.' };
	const tarifa = await precioDe(db, c, r.inicio, r.fin, r.esGrande);
	if (tarifa === null) return HORARIO_INVALIDO;
	// La tarifa de la cancha es lo normal; el dueño puede cobrar otra cosa en esta reserva.
	const total = r.total ?? tarifa;
	if (r.total !== undefined && !totalValido(total)) return TOTAL_FUERA;
	if (!Number.isInteger(r.pagado) || r.pagado < 0 || r.pagado > total)
		return { error: 'El monto a cuenta debe estar entre 0 y el total.' };

	return insertar(db, c, {
		...base,
		ids: canchasDeReserva(delComplejo, cancha.id, r.esGrande),
		estado: 'confirmada',
		origen: 'admin',
		esGrande: r.esGrande,
		nombre: r.nombre,
		telefono: r.telefono || null,
		total,
		pagado: r.pagado,
		por: r.por
	});
}

const confirmable = (c: Complejo, id: number) =>
	and(
		eq(reservas.id, id),
		eq(reservas.complejoId, c.id),
		inArray(reservas.estado, [...ESPERAN_PAGO]),
		gte(reservas.fin, ahoraLima())
	);

// Confirma una pendiente o recupera una expirada, y le pone el número de boleta correlativo.
export async function confirmarReserva(
	db: DB,
	c: Complejo,
	id: number,
	numeroOperacion: string,
	usuario: string
): Resultado<{ ok: true }> {
	if (!idValido(id)) return { error: 'Esta reserva ya no se puede confirmar.' };
	numeroOperacion = sinNulos(numeroOperacion);
	let confirmada = false;
	try {
		await db.transaction(async (tx) => {
			await expirarVencidas(tx, c);
			// Traba la fila hasta terminar: dos confirmaciones a la vez no pueden tomar dos boletas.
			const [fila] = await tx
				.select({ id: reservas.id, numeroBoleta: reservas.numeroBoleta })
				.from(reservas)
				.where(confirmable(c, id))
				.for('update');
			if (!fila) return;
			// Reactiva los bloques de una expirada; si otro ya los tomó, el índice único revierte todo.
			// La fila quedó trabada arriba, así que apuntar por id es exacto y no depende de snapshots.
			await tx.update(reservaBloques).set({ activa: true }).where(eq(reservaBloques.reservaId, id));
			await tx
				.update(reservas)
				.set({
					estado: 'confirmada',
					pagado: sql`${reservas.adelanto}`,
					// Si ya tuvo boleta (se confirmó y el dueño deshizo), conserva la suya.
					numeroBoleta: fila.numeroBoleta ?? (await tomarBoleta(tx, c)),
					numeroOperacion: numeroOperacion || sql`${reservas.numeroOperacion}`,
					confirmadaEn: ahoraLima(),
					confirmadaPor: usuario
				})
				.where(eq(reservas.id, id));
			confirmada = true;
		});
	} catch (e) {
		if (chocaronBloques(e)) return { error: 'Ese horario ya fue tomado por otra reserva.' };
		throw e;
	}
	return confirmada ? { ok: true } : { error: 'Esta reserva ya no se puede confirmar.' };
}

// Deshace una confirmación hecha por error: la reserva vuelve a esperar la revisión del dueño sin
// soltar su horario, y la boleta se conserva para no saltear números. Solo las de la web, porque
// las que anota el dueño nacen confirmadas y en efectivo: si volvieran a `por_verificar` el plazo
// de verificación las vencería y les apagaría los bloques. Para esas está "cancelar".
// Tampoco las ya jugadas: `confirmable` exige que el partido no haya terminado, así que
// desconfirmar una vieja la dejaría atascada sin vuelta.
// shortcut: `creadaEn` se pisa para reiniciar el plazo y se pierde la fecha real de creación, que
// la boleta pública muestra como "Reservado"; separar un campo `verificadaEn` cuando haga falta
// auditar o cuando alguien note la hora cambiada.
export const desconfirmable = (r: { estado: Estado; origen: Origen; fin: string }) =>
	r.estado === 'confirmada' && r.origen === 'web' && r.fin >= ahoraLima();

export async function desconfirmarReserva(db: DB, c: Complejo, id: number): Resultado<{ ok: true }> {
	if (!idValido(id)) return { error: 'Esta reserva ya no admite esa acción.' };
	const filas = await db
		.update(reservas)
		.set({ estado: 'por_verificar', pagado: 0, confirmadaEn: null, confirmadaPor: null, creadaEn: ahoraLima() })
		.where(
			and(
				eq(reservas.id, id),
				eq(reservas.complejoId, c.id),
				eq(reservas.estado, 'confirmada'),
				eq(reservas.origen, 'web'),
				gte(reservas.fin, ahoraLima())
			)
		)
		.returning({ id: reservas.id });
	return filas.length ? { ok: true } : { error: 'Esta reserva ya no admite esa acción.' };
}

// Cierres: desde qué estados se permite cada uno y a cuál lleva. Todos liberan los bloques.
const CIERRES = {
	rechazar: { desde: ['pendiente', 'por_verificar'], a: 'rechazada' },
	cancelar: { desde: ['pendiente', 'por_verificar', 'confirmada', 'bloqueo'], a: 'cancelada' },
	no_llego: { desde: ['confirmada'], a: 'no_show' }
} as const satisfies Record<string, { desde: readonly Estado[]; a: Estado }>;
export type Cierre = keyof typeof CIERRES;

// "No llegó" solo vale pasada la tolerancia desde la hora de inicio.
export const limiteNoLlego = (c: Complejo) => sumarMinutos(ahoraLima(), -c.minutosTolerancia);

export async function cerrarReserva(db: DB, c: Complejo, id: number, cierre: Cierre): Resultado<{ ok: true }> {
	if (!idValido(id)) return { error: 'Esta reserva ya no admite esa acción.' };
	const { desde, a } = CIERRES[cierre];
	const aplica = and(
		eq(reservas.id, id),
		eq(reservas.complejoId, c.id),
		inArray(reservas.estado, [...desde]),
		cierre === 'no_llego' ? lte(reservas.inicio, limiteNoLlego(c)) : undefined
	);
	let cerrada = false;
	await db.transaction(async (tx) => {
		// El estado primero: así solo se apagan los bloques de la reserva que de verdad cambió.
		const filas = await tx.update(reservas).set({ estado: a }).where(aplica).returning({ id: reservas.id });
		await apagarBloquesDe(tx, filas);
		cerrada = filas.length > 0;
	});
	return cerrada ? { ok: true } : { error: 'Esta reserva ya no admite esa acción.' };
}

// Quita bloqueos del calendario, varios de una. Solo bloqueos: una reserva de verdad se cierra
// desde su ficha, donde el dueño ve de quién es antes de tocarla.
export async function quitarBloqueos(db: DB, c: Complejo, ids: number[]): Resultado<{ quitados: number }> {
	const limpios = [...new Set(ids)].filter(idValido);
	if (!limpios.length) return { error: 'No hay ningún bloqueo marcado.' };

	let quitados = 0;
	await db.transaction(async (tx) => {
		const filas = await tx
			.update(reservas)
			.set({ estado: 'cancelada' })
			.where(
				and(
					eq(reservas.complejoId, c.id),
					inArray(reservas.id, limpios),
					eq(reservas.estado, 'bloqueo')
				)
			)
			.returning({ id: reservas.id });
		await apagarBloquesDe(tx, filas);
		quitados = filas.length;
	});
	return quitados ? { quitados } : { error: 'Esos bloqueos ya no están.' };
}

// Cobrar distinto en una reserva que ya existe: cambia lo que paga esta, no la tarifa de la
// cancha. Lo que ya está a cuenta no se puede desaparecer bajando el total.
// shortcut: una vez jugada la hora, el monto ya no se corrige; se arregla a mano en la base. Abrirlo
// pide decidir qué pasa con la caja del día, y eso recién se ve en la pantalla de análisis.
export async function cambiarTotal(db: DB, c: Complejo, id: number, total: number): Resultado<{ ok: true }> {
	const r = await reservaAdmin(db, c, id);
	// Una vencida perdió sus bloques y una pasada ya se jugó: en las dos, mover la plata es
	// reescribir algo cerrado.
	if (!r || !['confirmada', 'pendiente', 'por_verificar'].includes(r.estado) || r.fin < ahoraLima())
		return { error: 'Esta reserva ya no admite esa acción.' };
	if (!totalValido(total)) return TOTAL_FUERA;
	if (total < r.pagado) return { error: `Ya tiene ${soles(r.pagado)} a cuenta: no puedes cobrar menos.` };

	// El adelanto va con el total: si no, al confirmar una de la web se cobraría el adelanto viejo
	// y el saldo saldría en negativo. Si algo cambió entre la lectura y el update, no se toca nada.
	const filas = await db
		.update(reservas)
		.set({ total, adelanto: adelantoDe(total, c) })
		.where(
			and(
				eq(reservas.id, id),
				eq(reservas.complejoId, c.id),
				eq(reservas.total, r.total),
				eq(reservas.pagado, r.pagado)
			)
		)
		.returning({ id: reservas.id });
	return filas.length ? { ok: true } : { error: 'Esta reserva ya no admite esa acción.' };
}

// El saldo se paga en la cancha y nadie lo registra: hasta que el dueño toque este botón, el
// análisis cree que esa plata nunca entró. Deja la reserva pagada entera sin tocar el total.
// shortcut: no hay cómo deshacerlo; si alguien se equivoca, se arregla con "cobrar distinto" o a
// mano en la base. Agregar el paso atrás cuando pase la primera vez.
export async function cobrarSaldo(db: DB, c: Complejo, id: number): Resultado<{ ok: true }> {
	if (!idValido(id)) return { error: 'Esta reserva ya no admite esa acción.' };
	const filas = await db
		.update(reservas)
		.set({ pagado: sql`${reservas.total}` })
		.where(
			and(
				eq(reservas.id, id),
				eq(reservas.complejoId, c.id),
				// Solo una confirmada tiene saldo: las demás no llegaron a cobrarse.
				eq(reservas.estado, 'confirmada'),
				lt(reservas.pagado, reservas.total)
			)
		)
		.returning({ id: reservas.id });
	return filas.length ? { ok: true } : { error: 'Esta reserva ya no tiene saldo por cobrar.' };
}

// Suma o quita tiempo al final de una confirmada: +15, +60 o −15 minutos. El fin puede quedar a y
// cuarto; la cancha se ocupa hasta el bloque de 30 siguiente, así que el índice único sigue siendo
// quien impide pisar al de después. El total cambia con el precio de esos minutos.
export async function ajustarTiempo(
	db: DB,
	c: Complejo,
	id: number,
	minutos: number
): Resultado<{ ok: true }> {
	const NO_SE = { error: 'A esta reserva no se le puede cambiar el tiempo.' };
	const r = await reservaAdmin(db, c, id);
	// Solo de hoy en adelante: se ajusta mientras se juega, no días después.
	if (
		!r ||
		r.estado !== 'confirmada' ||
		!(AJUSTES_TIEMPO as readonly number[]).includes(minutos) ||
		r.fin.slice(0, 10) < ahoraLima().slice(0, 10)
	)
		return NO_SE;
	if (r.minutosAjuste + minutos < 0)
		return { error: 'No se puede quitar tiempo por debajo de lo que reservaron.' };
	const nuevoFin = sumarMinutos(r.fin, minutos);
	const dia = r.fin.slice(0, 10);
	if (alBloque(nuevoFin) > `${dia}T${c.horaCierre}`)
		return { error: 'No se puede pasar del horario de la cancha.' };

	const delComplejo = await db.select().from(tarifas).where(eq(tarifas.complejoId, c.id));
	let tramo: number;
	try {
		tramo = minutos > 0
			? precioTramo(delComplejo, r.fin, nuevoFin, r.esGrande)
			: -precioTramo(delComplejo, nuevoFin, r.fin, r.esGrande);
	} catch {
		return { error: 'Ese horario no tiene tarifa cargada.' };
	}
	const total = r.total + tramo;
	if (total < r.pagado)
		return { error: `Ya tiene ${soles(r.pagado)} a cuenta: no le puedes quitar ese tiempo.` };

	const antes = alBloque(r.fin);
	const despues = alBloque(nuevoFin);
	let hecho = false;
	try {
		await db.transaction(async (tx) => {
			await expirarVencidas(tx, c);
			// Si la reserva cambió entre la lectura y la transacción, el update no toca nada y se corta.
			const filas = await tx
				.update(reservas)
				.set({ fin: nuevoFin, total, minutosAjuste: r.minutosAjuste + minutos })
				.where(and(eq(reservas.id, id), eq(reservas.estado, 'confirmada'), eq(reservas.fin, r.fin)))
				.returning({ id: reservas.id });
			if (!filas.length) return;
			if (despues > antes)
				await tx.insert(reservaBloques).values(filasDeBloques(id, r.canchaIds, bloquesEntre(antes, despues)));
			if (despues < antes)
				await tx
					.delete(reservaBloques)
					.where(and(eq(reservaBloques.reservaId, id), gte(reservaBloques.inicio, despues)));
			hecho = true;
		});
	} catch (e) {
		if (chocaronBloques(e)) return { error: 'El horario siguiente ya está tomado: no se puede sumar ese tiempo.' };
		throw e;
	}
	return hecho ? { ok: true } : NO_SE;
}
