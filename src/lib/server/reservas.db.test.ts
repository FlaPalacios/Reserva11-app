import { and, eq, sql } from 'drizzle-orm';
import { drizzle } from 'drizzle-orm/postgres-js';
import { migrate } from 'drizzle-orm/postgres-js/migrator';
import postgres from 'postgres';
import { afterAll, afterEach, beforeAll, beforeEach, describe, expect, it, vi } from 'vitest';
import * as schema from './db/schema.ts';
import { analisisEnRango } from './analitica.ts';
import { activarCancha, crearComplejo, futurasPorCancha, guardarAdelanto } from './canchas.ts';
import { listarClientes } from './clientes.ts';
import {
	activarCuenta,
	anotarFallo,
	buscarParaEntrar,
	crearCuenta,
	hayLugarParaEncargado,
	listarEncargados,
	restablecerClave
} from './cuenta.ts';
import { estaCerrada, MAX_INTENTOS } from '../dominio/cuenta.ts';
import { ahoraLima, sumarMinutos } from '../dominio/tiempo.ts';
import {
	ajustarTiempo,
	cambiarTotal,
	cerrarReserva,
	cobrarSaldo,
	confirmarReserva,
	crearDesdeAdmin,
	crearReserva,
	desconfirmarReserva,
	marcarPagada,
	quitarBloqueos,
	reservasDeLaWeb,
	type Complejo
} from './reservas.ts';

// La base local del proyecto, la que levanta `npm run db:start`. Sin contraseña a propósito:
// vive dentro de la carpeta del proyecto y no sale de esta máquina.
const URL_PRUEBAS = 'postgres://postgres@localhost:5433/reserva11_pruebas';

let cliente: ReturnType<typeof postgres>;
let db: ReturnType<typeof drizzle<typeof schema>>;

// Las reglas dependen de la hora: se fija uno lunes a las 10 de la mañana de Lima.
const LUNES_10AM = new Date('2026-03-16T15:00:00Z');
const HOY = '2026-03-16';
const a = (hora: string) => `${HOY}T${hora}`;

const complejo = {
	id: 1,
	slug: 'arena11',
	prefijo: 'AR',
	nombre: 'Arena 11',
	whatsapp: '51900000000',
	telefono2: null,
	direccion: 'Cusco',
	descripcion: null,
	reglas: null,
	mensajeBoleta: null,
	mapaUrl: null,
	coordenadas: null,
	servicios: null,
	fotos: null,
	fotoPerfil: null,
	fotoPortada: null,
	horaApertura: '09:00',
	horaCierre: '23:00',
	minutosRetencion: 30,
	minutosTolerancia: 15,
	porcentajeAdelanto: 50,
	adelantoFijo: null,
	activo: true,
	siguienteBoleta: 1
} satisfies Complejo;

const jugador = { nombre: 'Flavio', telefono: '987654321' };

beforeAll(async () => {
	try {
		// Varias conexiones: las pruebas de abajo lanzan dos escrituras a la vez a propósito.
		cliente = postgres(URL_PRUEBAS, { prepare: false, max: 5 });
		db = drizzle(cliente, { schema });
		await migrate(db, { migrationsFolder: 'drizzle/migraciones' });
	} catch (e) {
		throw new Error(`No hay base de pruebas. Levántala con: npm run db:start\n${e}`);
	}
});

afterAll(async () => {
	await cliente?.end();
});

beforeEach(async () => {
	vi.useFakeTimers();
	vi.setSystemTime(LUNES_10AM);
	await db.execute(
		sql.raw('TRUNCATE reserva_bloques, reservas, tarifas, canchas, complejos RESTART IDENTITY CASCADE')
	);
	await db.insert(schema.complejos).values(complejo);
	await db.insert(schema.canchas).values([
		{ id: 1, complejoId: 1, numero: 1, nombre: 'Cancha 1', tamano: 'mediana', orden: 1 },
		{ id: 2, complejoId: 1, numero: 2, nombre: 'Cancha 2', tamano: 'mediana', orden: 2 },
		{ id: 3, complejoId: 1, numero: 3, nombre: 'Cancha 3', tamano: 'mediana', grupoGrande: 'Grande', tamanoGrande: 'grande', orden: 3 },
		{ id: 4, complejoId: 1, numero: 4, nombre: 'Cancha 4', tamano: 'mediana', grupoGrande: 'Grande', tamanoGrande: 'grande', orden: 4 }
	]);
	await db.insert(schema.tarifas).values({
		complejoId: 1,
		tipoDia: 'semana',
		horaInicio: '09:00',
		horaFin: '23:00',
		precioMedia: 5000,
		precioGrande: 10000
	});
});

afterEach(() => vi.useRealTimers());

const reservar = (canchaId: number, desde: string, hasta: string, esGrande = false) =>
	crearReserva(db, complejo, { canchaId, esGrande, inicio: a(desde), fin: a(hasta), ...jugador });

// En estas pruebas cada caso crea una sola reserva, así que basta con pedir la que hay.
const laUnica = async () => {
	const [r] = await db.select({ id: schema.reservas.id }).from(schema.reservas);
	return r.id;
};

describe('doble reserva', () => {
	it('el segundo que pide el mismo bloque se queda sin él', async () => {
		expect(await reservar(1, '14:00', '15:00')).toHaveProperty('codigo');
		expect(await reservar(1, '14:00', '15:00')).toEqual({ error: expect.stringContaining('ya está tomado') });
	});

	it('basta con que se pisen media hora', async () => {
		await reservar(1, '14:00', '15:30');
		expect(await reservar(1, '15:00', '16:00')).toEqual({ error: expect.stringContaining('ya está tomado') });
	});

	it('la misma hora en otra cancha sí entra', async () => {
		await reservar(1, '14:00', '15:00');
		expect(await reservar(2, '14:00', '15:00')).toHaveProperty('codigo');
	});

	it('la cancha grande toma sus dos mitades, así que ninguna queda libre', async () => {
		expect(await reservar(3, '14:00', '15:00', true)).toHaveProperty('codigo');
		expect(await reservar(4, '14:00', '15:00')).toEqual({ error: expect.stringContaining('ya está tomado') });
	});

	it('una mitad ocupada impide alquilar la grande', async () => {
		await reservar(3, '14:00', '15:00');
		expect(await reservar(4, '14:00', '15:00', true)).toEqual({ error: expect.stringContaining('ya está tomado') });
	});

	it('nada queda a medias: si falla, no deja bloques sueltos', async () => {
		await reservar(3, '14:00', '15:00');
		await reservar(4, '14:00', '15:00', true);
		const bloques = await db.select().from(schema.reservaBloques);
		expect(bloques).toHaveLength(2); // solo los de la primera reserva
	});
});

describe('dos a la vez', () => {
	it('solo uno se queda con el horario', async () => {
		const [a, b] = await Promise.all([reservar(1, '14:00', '15:00'), reservar(1, '14:00', '15:00')]);
		const buenos = [a, b].filter((r) => 'codigo' in r);
		expect(buenos).toHaveLength(1);
		const activos = await db.select().from(schema.reservaBloques).where(eq(schema.reservaBloques.activa, true));
		expect(activos).toHaveLength(2);
	});

	it('confirmar dos veces a la vez gasta un solo número de boleta', async () => {
		await reservar(1, '14:00', '15:00');
		const id = await laUnica();
		const r = await Promise.all([
			confirmarReserva(db, complejo, id, '1', 'beto'),
			confirmarReserva(db, complejo, id, '2', 'beto')
		]);
		expect(r.filter((x) => 'ok' in x)).toHaveLength(1);
		const [c] = await db.select({ n: schema.complejos.siguienteBoleta }).from(schema.complejos);
		expect(c.n).toBe(2);
	});

	it('confirmar mientras vence a otro no deja la reserva sin sus bloques', async () => {
		await reservar(1, '14:00', '15:00');
		const id = await laUnica();
		// Ya pasó la retención: cualquier escritura intentará expirarla por el camino.
		vi.setSystemTime(new Date(LUNES_10AM.getTime() + 31 * 60_000));
		await Promise.all([confirmarReserva(db, complejo, id, '1', 'beto'), confirmarReserva(db, complejo, id, '2', 'beto')]);
		const [r] = await db.select().from(schema.reservas);
		const activos = await db.select().from(schema.reservaBloques).where(eq(schema.reservaBloques.activa, true));
		expect(r.estado).toBe('confirmada');
		expect(activos).toHaveLength(2);
	});
});

describe('el jugador declara su Yape', () => {
	const codigoDe = async () => {
		const [r] = await db.select({ codigo: schema.reservas.codigo }).from(schema.reservas);
		return r.codigo;
	};

	it('el código nuevo lleva el prefijo de la cancha', async () => {
		await reservar(1, '14:00', '15:00');
		expect(await codigoDe()).toMatch(/^AR-[A-Z2-9]{6}$/);
	});

	it('exige ocho dígitos', async () => {
		await reservar(1, '14:00', '15:00');
		const codigo = await codigoDe();
		for (const malo of ['', '1234567', '123456789', '1234abcd'])
			expect(await marcarPagada(db, complejo, codigo, malo)).toEqual({ error: expect.stringContaining('8 dígitos') });
	});

	it('deja la reserva esperando revisión con su código', async () => {
		await reservar(1, '14:00', '15:00');
		expect(await marcarPagada(db, complejo, await codigoDe(), '12345678')).toEqual({ ok: true });
		const [r] = await db.select().from(schema.reservas);
		expect(r.estado).toBe('por_verificar');
		expect(r.numeroOperacion).toBe('12345678');
	});

	it('el horario ya no se libera solo', async () => {
		await reservar(1, '14:00', '15:00');
		await marcarPagada(db, complejo, await codigoDe(), '12345678');
		vi.setSystemTime(new Date(LUNES_10AM.getTime() + 120 * 60_000));
		expect(await reservar(1, '14:00', '15:00')).toEqual({ error: expect.stringContaining('ya está tomado') });
	});

	it('pasado el plazo ya no se puede declarar', async () => {
		await reservar(1, '14:00', '15:00');
		const codigo = await codigoDe();
		vi.setSystemTime(new Date(LUNES_10AM.getTime() + 31 * 60_000));
		expect(await marcarPagada(db, complejo, codigo, '12345678')).toEqual({ error: expect.any(String) });
		const [r] = await db.select().from(schema.reservas);
		expect(r.estado).toBe('expirada');
	});

	it('puede corregir un código mal tecleado', async () => {
		await reservar(1, '14:00', '15:00');
		const codigo = await codigoDe();
		await marcarPagada(db, complejo, codigo, '12345678');
		expect(await marcarPagada(db, complejo, codigo, '87654321')).toEqual({ ok: true });
		const [r] = await db.select().from(schema.reservas);
		expect(r.numeroOperacion).toBe('87654321');
	});

	it('el mismo código no sirve para dos reservas', async () => {
		await reservar(1, '14:00', '15:00');
		await reservar(2, '14:00', '15:00');
		const codigos = (
			await db.select({ codigo: schema.reservas.codigo }).from(schema.reservas).orderBy(schema.reservas.id)
		).map((r) => r.codigo);
		expect(await marcarPagada(db, complejo, codigos[0], '12345678')).toEqual({ ok: true });
		expect(await marcarPagada(db, complejo, codigos[1], '12345678')).toEqual({
			error: expect.stringContaining('ya se usó')
		});
	});

	it('pasado el plazo largo el horario vuelve a estar libre', async () => {
		const MANANA = '2026-03-17';
		const manana = (hora: string) => `${MANANA}T${hora}`;
		await crearReserva(db, complejo, {
			canchaId: 1,
			esGrande: false,
			inicio: manana('14:00'),
			fin: manana('15:00'),
			...jugador
		});
		await marcarPagada(db, complejo, await codigoDe(), '12345678');
		vi.setSystemTime(new Date(LUNES_10AM.getTime() + 13 * 60 * 60_000));
		const otra = await crearReserva(db, complejo, {
			canchaId: 1,
			esGrande: false,
			inicio: manana('14:00'),
			fin: manana('15:00'),
			...jugador
		});
		expect(otra).toHaveProperty('codigo');
	});

	it('confirmar sin escribir el código no borra el que puso el jugador', async () => {
		await reservar(1, '14:00', '15:00');
		await marcarPagada(db, complejo, await codigoDe(), '12345678');
		await confirmarReserva(db, complejo, await laUnica(), '', 'beto');
		const [r] = await db.select().from(schema.reservas);
		expect(r.numeroOperacion).toBe('12345678');
	});

	it('la cancha la confirma desde ahí y toma boleta', async () => {
		await reservar(1, '14:00', '15:00');
		await marcarPagada(db, complejo, await codigoDe(), '12345678');
		expect(await confirmarReserva(db, complejo, await laUnica(), '12345678', 'beto')).toEqual({ ok: true });
		const [r] = await db.select().from(schema.reservas);
		expect(r.estado).toBe('confirmada');
		expect(r.numeroBoleta).toBe(1);
		expect(r.confirmadaPor).toBe('beto');
		expect(r.confirmadaEn).toEqual(expect.any(String));
	});

	it('cancelarla libera el horario', async () => {
		await reservar(1, '14:00', '15:00');
		await marcarPagada(db, complejo, await codigoDe(), '12345678');
		expect(await cerrarReserva(db, complejo, await laUnica(), 'cancelar')).toEqual({ ok: true });
		expect(await reservar(1, '14:00', '15:00')).toHaveProperty('codigo');
	});
});

describe('retención de las pendientes', () => {
	it('pasada la media hora el bloque vuelve a estar libre', async () => {
		await reservar(1, '14:00', '15:00');
		vi.setSystemTime(new Date(LUNES_10AM.getTime() + 31 * 60_000));
		expect(await reservar(1, '14:00', '15:00')).toHaveProperty('codigo');
	});

	it('antes de la media hora el bloque sigue tomado', async () => {
		await reservar(1, '14:00', '15:00');
		vi.setSystemTime(new Date(LUNES_10AM.getTime() + 20 * 60_000));
		expect(await reservar(1, '14:00', '15:00')).toEqual({ error: expect.stringContaining('ya está tomado') });
	});
});

describe('deshacer una confirmación', () => {
	const estadoDe = async (id: number) => {
		const [r] = await db
			.select({ estado: schema.reservas.estado, pagado: schema.reservas.pagado, boleta: schema.reservas.numeroBoleta })
			.from(schema.reservas)
			.where(eq(schema.reservas.id, id));
		return r;
	};

	it('vuelve a esperar revisión sin soltar el horario', async () => {
		await reservar(1, '14:00', '15:00');
		const id = await laUnica();
		await confirmarReserva(db, complejo, id, '12345678', 'beto');
		expect(await desconfirmarReserva(db, complejo, id)).toEqual({ ok: true });

		expect((await estadoDe(id)).estado).toBe('por_verificar');
		expect((await estadoDe(id)).pagado).toBe(0);
		// El bloque sigue siendo suyo: nadie más puede tomar esa cancha a esa hora.
		expect(await reservar(1, '14:00', '15:00')).toEqual({ error: expect.any(String) });
	});

	it('al volver a confirmarla conserva su boleta', async () => {
		await reservar(1, '14:00', '15:00');
		const id = await laUnica();
		await confirmarReserva(db, complejo, id, '12345678', 'beto');
		const boleta = (await estadoDe(id)).boleta;
		await desconfirmarReserva(db, complejo, id);
		expect(await confirmarReserva(db, complejo, id, '', 'beto')).toEqual({ ok: true });

		expect((await estadoDe(id)).boleta).toBe(boleta);
		const [c] = await db.select({ n: schema.complejos.siguienteBoleta }).from(schema.complejos);
		expect(c.n).toBe(2);
	});

	it('solo se deshace una confirmada', async () => {
		await reservar(1, '14:00', '15:00');
		const id = await laUnica();
		expect(await desconfirmarReserva(db, complejo, id)).toEqual({ error: expect.any(String) });
		expect(await desconfirmarReserva(db, complejo, 99999)).toEqual({ error: expect.any(String) });
	});

	// Las de la cancha nacen confirmadas y cobradas en efectivo: pasarlas a "por verificar" las
	// dejaría vencer y les soltaría el horario. Para esas está cancelar.
	it('no se deshace una que anotó la cancha a mano', async () => {
		await crearDesdeAdmin(db, complejo, {
			por: 'beto',
			tipo: 'manual',
			canchaIds: [1],
			esGrande: false,
			inicio: a('14:00'),
			fin: a('15:00'),
			nombre: 'Equipo del barrio',
			telefono: '',
			pagado: 2000,
			nota: ''
		});
		const id = await laUnica();
		expect(await desconfirmarReserva(db, complejo, id)).toEqual({ error: expect.any(String) });
		expect((await estadoDe(id)).estado).toBe('confirmada');
		expect((await estadoDe(id)).pagado).toBe(2000);
	});

	// Confirmar exige que el partido no haya terminado, así que deshacer una vieja la dejaría
	// atascada sin vuelta y con la boleta perdida.
	it('no se deshace una que ya se jugó', async () => {
		await reservar(1, '14:00', '15:00');
		const id = await laUnica();
		await confirmarReserva(db, complejo, id, '12345678', 'beto');
		vi.setSystemTime(new Date('2026-03-16T21:00:00Z')); // 16:00 en Lima, ya terminó

		expect(await desconfirmarReserva(db, complejo, id)).toEqual({ error: expect.any(String) });
		expect((await estadoDe(id)).estado).toBe('confirmada');
	});
});

describe('boletas', () => {
	it('el correlativo avanza de uno en uno y no se repite', async () => {
		await reservar(1, '14:00', '15:00');
		await reservar(2, '14:00', '15:00');
		const ids = (await db.select({ id: schema.reservas.id }).from(schema.reservas).orderBy(schema.reservas.id)).map((r) => r.id);
		expect(await confirmarReserva(db, complejo, ids[0], '111', 'beto')).toEqual({ ok: true });
		expect(await confirmarReserva(db, complejo, ids[1], '222', 'beto')).toEqual({ ok: true });
		const boletas = await db.select({ n: schema.reservas.numeroBoleta }).from(schema.reservas).orderBy(schema.reservas.id);
		expect(boletas.map((b) => b.n)).toEqual([1, 2]);
	});

	it('confirmar dos veces la misma no gasta otro número', async () => {
		await reservar(1, '14:00', '15:00');
		const id = await laUnica();
		await confirmarReserva(db, complejo, id, '', 'beto');
		expect(await confirmarReserva(db, complejo, id, '', 'beto')).toEqual({ error: expect.any(String) });
		const [c] = await db.select({ n: schema.complejos.siguienteBoleta }).from(schema.complejos);
		expect(c.n).toBe(2);
	});

	it('un bloqueo no consume boleta', async () => {
		await crearDesdeAdmin(db, complejo, {
			por: 'beto',
			tipo: 'bloqueo',
			canchaIds: [1],
			esGrande: false,
			inicio: a('14:00'),
			fin: a('15:00'),
			nombre: '',
			telefono: '',
			pagado: 0,
			nota: 'Mantenimiento'
		});
		const [c] = await db.select({ n: schema.complejos.siguienteBoleta }).from(schema.complejos);
		expect(c.n).toBe(1);
	});
});

describe('cancelar', () => {
	it('libera el horario para otro', async () => {
		await reservar(1, '14:00', '15:00');
		const id = await laUnica();
		expect(await cerrarReserva(db, complejo, id, 'cancelar')).toEqual({ ok: true });
		expect(await reservar(1, '14:00', '15:00')).toHaveProperty('codigo');
	});

	it('cancelar dos veces no hace nada la segunda', async () => {
		await reservar(1, '14:00', '15:00');
		const id = await laUnica();
		await cerrarReserva(db, complejo, id, 'cancelar');
		expect(await cerrarReserva(db, complejo, id, 'cancelar')).toEqual({ error: expect.any(String) });
	});
});

describe('lo que se le cobra a la cancha', () => {
	const mes = HOY.slice(0, 7);

	it('no cuenta mientras está pendiente de pago', async () => {
		await reservar(1, '14:00', '15:00');
		expect(await reservasDeLaWeb(db, complejo, mes)).toBe(0);
	});

	it('cuenta al confirmarse', async () => {
		await reservar(1, '14:00', '15:00');
		await confirmarReserva(db, complejo, await laUnica(), '', 'beto');
		expect(await reservasDeLaWeb(db, complejo, mes)).toBe(1);
	});

	it('deja de contar si se cancela', async () => {
		await reservar(1, '14:00', '15:00');
		const id = await laUnica();
		await confirmarReserva(db, complejo, id, '', 'beto');
		await cerrarReserva(db, complejo, id, 'cancelar');
		expect(await reservasDeLaWeb(db, complejo, mes)).toBe(0);
	});

	it('la que anotó la cancha por teléfono no se cobra', async () => {
		await crearDesdeAdmin(db, complejo, {
			por: 'beto',
			tipo: 'manual',
			canchaIds: [1],
			esGrande: false,
			inicio: a('14:00'),
			fin: a('15:00'),
			nombre: 'Carlos',
			telefono: '',
			pagado: 0,
			nota: ''
		});
		expect(await reservasDeLaWeb(db, complejo, mes)).toBe(0);
	});

	it('las de otro mes no entran', async () => {
		await reservar(1, '14:00', '15:00');
		await confirmarReserva(db, complejo, await laUnica(), '', 'beto');
		expect(await reservasDeLaWeb(db, complejo, '2026-02')).toBe(0);
	});
});

describe('cobrar distinto', () => {
	// La tarifa de prueba son S/ 50 la hora, así que una hora sale 5000 céntimos.
	const anotar = (extra: Partial<Parameters<typeof crearDesdeAdmin>[2]> = {}) =>
		crearDesdeAdmin(db, complejo, {
			por: 'beto',
			tipo: 'manual',
			canchaIds: [1],
			esGrande: false,
			inicio: a('14:00'),
			fin: a('15:00'),
			nombre: 'Equipo del barrio',
			telefono: '',
			pagado: 0,
			nota: '',
			...extra
		});

	it('sin monto propio cobra la tarifa de la cancha', async () => {
		await anotar();
		const [r] = await db.select({ total: schema.reservas.total }).from(schema.reservas);
		expect(r.total).toBe(5000);
	});

	it('con monto propio cobra ese y no el de la tarifa', async () => {
		await anotar({ total: 3000, pagado: 1500 });
		const [r] = await db.select({ total: schema.reservas.total }).from(schema.reservas);
		expect(r.total).toBe(3000);
	});

	it('el adelanto no puede pasarse del monto propio', async () => {
		expect(await anotar({ total: 3000, pagado: 4000 })).toEqual({ error: expect.any(String) });
	});

	it('no acepta un monto imposible', async () => {
		expect(await anotar({ total: -100 })).toEqual({ error: expect.any(String) });
		expect(await anotar({ total: 400_001 })).toEqual({ error: expect.any(String) });
	});

	// El tope es por reserva entera, no por hora: cuatro horas caras no pueden quedar fuera.
	it('una reserva larga a tarifa alta sigue entrando', async () => {
		await db.update(schema.tarifas).set({ precioMedia: 30000 });
		expect(await anotar({ fin: a('18:00') })).toEqual({ codigo: expect.any(String) });
	});

	it('cambia lo que cobra una reserva que ya existe', async () => {
		await anotar({ pagado: 2000 });
		const id = await laUnica();
		expect(await cambiarTotal(db, complejo, id, 6000)).toEqual({ ok: true });
		const [r] = await db.select({ total: schema.reservas.total }).from(schema.reservas);
		expect(r.total).toBe(6000);
	});

	// El adelanto está guardado: si no acompaña al total, confirmar una de la web cobra el adelanto
	// viejo y la boleta muestra un saldo negativo.
	it('el adelanto acompaña al monto nuevo', async () => {
		await reservar(1, '14:00', '15:00');
		const id = await laUnica();
		expect(await cambiarTotal(db, complejo, id, 3000)).toEqual({ ok: true });
		const [r] = await db
			.select({ total: schema.reservas.total, adelanto: schema.reservas.adelanto })
			.from(schema.reservas);
		expect(r).toEqual({ total: 3000, adelanto: 1500 });
	});

	it('una hora que ya se jugó no cambia de monto', async () => {
		await anotar({ inicio: a('09:00'), fin: a('09:30') });
		expect(await cambiarTotal(db, complejo, await laUnica(), 3000)).toEqual({
			error: expect.any(String)
		});
	});

	it('no deja cobrar menos de lo que ya está a cuenta', async () => {
		await anotar({ pagado: 2000 });
		const id = await laUnica();
		expect(await cambiarTotal(db, complejo, id, 1000)).toEqual({ error: expect.any(String) });
	});

	it('una cancelada ya no cambia de monto', async () => {
		await anotar();
		const id = await laUnica();
		await cerrarReserva(db, complejo, id, 'cancelar');
		expect(await cambiarTotal(db, complejo, id, 6000)).toEqual({ error: expect.any(String) });
	});
});

describe('quitar bloqueos', () => {
	const bloquear = (canchaIds: number[]) =>
		crearDesdeAdmin(db, complejo, {
			por: 'beto',
			tipo: 'bloqueo',
			canchaIds,
			esGrande: false,
			inicio: a('14:00'),
			fin: a('15:00'),
			nombre: '',
			telefono: '',
			pagado: 0,
			nota: 'Mantenimiento'
		});

	it('libera el horario que tenía tomado', async () => {
		await bloquear([1, 2]);
		const id = await laUnica();
		expect(await quitarBloqueos(db, complejo, [id])).toEqual({ quitados: 1 });
		const activos = await db
			.select()
			.from(schema.reservaBloques)
			.where(eq(schema.reservaBloques.activa, true));
		expect(activos).toHaveLength(0);
		// Y el horario vuelve a alquilarse.
		expect(await reservar(1, '14:00', '15:00')).toEqual({ codigo: expect.any(String) });
	});

	// Una reserva de verdad se cierra desde su ficha, donde el dueño ve de quién es.
	it('no toca una reserva que no es bloqueo', async () => {
		await reservar(1, '14:00', '15:00');
		const id = await laUnica();
		expect(await quitarBloqueos(db, complejo, [id])).toEqual({ error: expect.any(String) });
		expect((await estadoAhora(id)).estado).toBe('pendiente');
	});

	it('ignora ids que no son de este complejo', async () => {
		await bloquear([1]);
		expect(await quitarBloqueos(db, { ...complejo, id: 2 }, [await laUnica()])).toEqual({
			error: expect.any(String)
		});
	});
});

// Igual que el `estadoDe` de más arriba, pero disponible para estos dos bloques.
const estadoAhora = async (id: number) => {
	const [r] = await db
		.select({ estado: schema.reservas.estado })
		.from(schema.reservas)
		.where(eq(schema.reservas.id, id));
	return r;
};

describe('clientes y análisis', () => {
	// Estas filas van directo a la base: lo que se prueba es cómo se agrupan y se suman, no cómo
	// nacieron. Así entra también una reserva vieja, que ninguna acción del panel deja crear.
	let cuantas = 0;
	const fila = (p: Partial<typeof schema.reservas.$inferInsert>) =>
		({
			complejoId: 1,
			codigo: `R11-PRUEB${++cuantas}`,
			estado: 'confirmada',
			origen: 'web',
			inicio: a('14:00'),
			fin: a('15:00'),
			total: 5000,
			adelanto: 2500,
			pagado: 2500,
			clienteNombre: 'Flavio',
			clienteTelefono: '987654321',
			creadaEn: a('09:00'),
			...p
		}) satisfies typeof schema.reservas.$inferInsert;

	const sembrar = () =>
		db.insert(schema.reservas).values([
			// Jugada esta mañana y con la mitad sin pagar: ese saldo ya debía estar en la caja.
			fila({ inicio: a('07:00'), fin: a('08:00') }),
			fila({ origen: 'admin', inicio: a('16:00'), fin: a('17:00'), total: 4000, adelanto: 0, pagado: 4000, clienteNombre: 'Rosa', clienteTelefono: '984000007' }),
			// Pasada y sin pagar: se cayó. Es la más nueva del mismo celular, y con el nombre largo.
			fila({ estado: 'cancelada', inicio: a('08:00'), fin: a('09:00'), pagado: 0, clienteNombre: 'Flavio Palacios' }),
			// De esta tarde y todavía sin confirmar: no se alquiló, pero aún puede.
			fila({ estado: 'pendiente', inicio: a('20:00'), fin: a('21:00'), pagado: 0, clienteNombre: 'Jorgito', clienteTelefono: '984000006' })
		]);

	it('junta las reservas de un mismo celular y se queda con el último nombre', async () => {
		await sembrar();
		const clientes = await listarClientes(db, complejo, '');
		const flavio = clientes.find((c) => c.telefono === '987654321')!;
		expect(flavio.nombre).toBe('Flavio Palacios');
		expect(flavio.reservas).toBe(2);
		expect(flavio.alquiladas).toBe(1);
		expect(flavio.caidas).toBe(1);
		expect(flavio.porJugar).toBe(0);
		expect(flavio.pagado).toBe(2500);
		expect(flavio.ultima).toBe(a('07:00'));
	});

	it('al buscar por nombre trae todas las reservas del celular, no solo las de ese nombre', async () => {
		await sembrar();
		// "Flavio Palacios" es el nombre de una sola de sus dos reservas; la otra dice "Flavio".
		// Aun así tienen que salir las dos, con la caída incluida.
		const [flavio] = await listarClientes(db, complejo, 'palacios');
		expect(flavio.telefono).toBe('987654321');
		expect(flavio.reservas).toBe(2);
		expect(flavio.caidas).toBe(1);
	});

	it('separa lo que todavía puede jugarse de lo que se cayó', async () => {
		await sembrar();
		const clientes = await listarClientes(db, complejo, '');
		const jorgito = clientes.find((c) => c.telefono === '984000006')!;
		expect(jorgito.porJugar).toBe(1);
		expect(jorgito.caidas).toBe(0);
		expect(jorgito.alquiladas).toBe(0);
		expect(jorgito.ultima).toBe(null);
	});

	it('busca por celular aunque lo escriban con espacios, y por nombre', async () => {
		await sembrar();
		expect((await listarClientes(db, complejo, '984 000 007')).map((c) => c.nombre)).toEqual(['Rosa']);
		expect((await listarClientes(db, complejo, 'rosa')).map((c) => c.nombre)).toEqual(['Rosa']);
		expect(await listarClientes(db, complejo, '999999999')).toEqual([]);
	});

	it('el análisis cuenta como alquiler solo lo que se pagó, y suma la plata', async () => {
		await sembrar();
		const r = await analisisEnRango(db, complejo, HOY, HOY);
		expect(r.alquiladas).toBe(2);
		expect(r.porLaWeb).toBe(1);
		expect(r.aMano).toBe(1);
		expect(r.caidas).toBe(1);
		expect(r.facturado).toBe(9000);
		expect(r.cobrado).toBe(6500);
		expect(r.porCobrar).toBe(2500);
		expect(r.adelantos).toBe(2500);
	});

	// La confirmada de la web, que es la única con saldo por cobrar: `laUnica` no sirve aquí porque
	// estas pruebas siembran cuatro reservas.
	const conSaldo = async () => {
		const [r] = await db
			.select({ id: schema.reservas.id })
			.from(schema.reservas)
			.where(and(eq(schema.reservas.estado, 'confirmada'), eq(schema.reservas.origen, 'web')));
		return r.id;
	};

	it('cobrar el saldo deja la reserva pagada entera y no se repite', async () => {
		await sembrar();
		const id = await conSaldo();
		expect(await cobrarSaldo(db, complejo, id)).toEqual({ ok: true });
		const [r] = await db.select().from(schema.reservas).where(eq(schema.reservas.id, id));
		expect(r.pagado).toBe(r.total);
		expect(await cobrarSaldo(db, complejo, id)).toEqual({ error: expect.stringContaining('saldo') });
	});

	it('no cobra el saldo de una reserva que no está confirmada', async () => {
		await sembrar();
		const [pendiente] = await db
			.select({ id: schema.reservas.id })
			.from(schema.reservas)
			.where(eq(schema.reservas.estado, 'pendiente'));
		expect(await cobrarSaldo(db, complejo, pendiente.id)).toEqual({ error: expect.any(String) });
	});

	it('no cobra el saldo de una reserva de otra cancha', async () => {
		await sembrar();
		const id = await conSaldo();
		expect(await cobrarSaldo(db, { ...complejo, id: 2 }, id)).toEqual({ error: expect.any(String) });
		const [r] = await db.select().from(schema.reservas).where(eq(schema.reservas.id, id));
		expect(r.pagado).toBe(2500);
	});
});

// Las cuentas del panel: quién puede tocar a quién. El TRUNCATE de arriba se lleva `admins` por el
// CASCADE de `complejos`, así que cada caso empieza sin nadie.
describe('adelanto de la cancha', () => {
	it('con monto fijo la reserva nueva pide ese monto', async () => {
		expect(await guardarAdelanto(db, complejo, 'fijo', 0, 2000)).toEqual({ ok: true });
		const [c] = await db.select().from(schema.complejos);
		await crearReserva(db, c, { canchaId: 1, esGrande: false, inicio: a('14:00'), fin: a('15:00'), ...jugador });
		const [r] = await db.select({ adelanto: schema.reservas.adelanto }).from(schema.reservas);
		expect(r.adelanto).toBe(2000);
	});

	it('el porcentaje solo va de 10 a 50 de 5 en 5 y borra el monto fijo', async () => {
		expect(await guardarAdelanto(db, complejo, 'porcentaje', 12, 0)).toHaveProperty('error');
		expect(await guardarAdelanto(db, complejo, 'porcentaje', 55, 0)).toHaveProperty('error');
		await guardarAdelanto(db, complejo, 'fijo', 0, 2000);
		expect(await guardarAdelanto(db, complejo, 'porcentaje', 30, 0)).toEqual({ ok: true });
		const [c] = await db.select().from(schema.complejos);
		expect(c).toMatchObject({ porcentajeAdelanto: 30, adelantoFijo: null });
	});
});

describe('cuentas del panel', () => {
	const clave = 'temporal-2026';
	const alta = (complejoId: number, usuario: string, rol: 'encargado' | 'duenio' = 'encargado') =>
		crearCuenta(db, { complejoId, rol, nombre: 'Jhon Quispe', usuario, email: '', password: clave });

	const porUsuario = async (usuario: string) => {
		const [a] = await db.select().from(schema.admins).where(eq(schema.admins.usuario, usuario));
		return a;
	};

	it('la cancha tiene lugar para dos encargados activos, y uno desactivado no ocupa', async () => {
		await alta(1, 'jhon');
		expect(await hayLugarParaEncargado(db, 1)).toBe(true);
		await alta(1, 'rosa');
		expect(await hayLugarParaEncargado(db, 1)).toBe(false);
		// Volver a activar a uno que ya está activo no choca contra el tope.
		expect(await hayLugarParaEncargado(db, 1, (await porUsuario('rosa')).id)).toBe(true);
		await activarCuenta(db, (await porUsuario('rosa')).id, 'encargado', false, 1);
		expect(await hayLugarParaEncargado(db, 1)).toBe(true);
	});

	it('la cuenta nueva nace para cambiar la contraseña y entra con su usuario', async () => {
		expect(await alta(1, 'jhon')).toEqual({ usuario: 'jhon', nombre: 'Jhon Quispe' });
		const cuenta = await porUsuario('jhon');
		expect(cuenta.debeCambiar).toBe(true);
		expect(cuenta.activo).toBe(true);
		expect(cuenta.passwordHash).not.toContain(clave);
		expect((await buscarParaEntrar(db, '  JHON '))?.id).toBe(cuenta.id);
	});

	it('no deja dos cuentas con el mismo usuario', async () => {
		await alta(1, 'jhon');
		expect(await alta(1, 'jhon')).toEqual({ error: expect.stringContaining('ya tienen cuenta') });
	});

	it('el dueño no toca al encargado de otra cancha', async () => {
		await db.insert(schema.complejos).values({ ...complejo, id: 2, slug: 'otra', prefijo: 'OT', nombre: 'Otra' });
		await alta(2, 'ajeno');
		const ajeno = await porUsuario('ajeno');

		expect(await restablecerClave(db, ajeno.id, 'encargado', 'otra-clave-2026', 1)).toEqual({
			error: expect.any(String)
		});
		expect(await activarCuenta(db, ajeno.id, 'encargado', false, 1)).toEqual({
			error: expect.any(String)
		});
		expect((await porUsuario('ajeno')).passwordHash).toBe(ajeno.passwordHash);
		expect((await porUsuario('ajeno')).activo).toBe(true);
		// Y tampoco se lo lista.
		expect(await listarEncargados(db, 1)).toEqual([]);
	});

	it('nadie desactiva a un dueño desde la pantalla de encargados', async () => {
		await alta(1, 'beto', 'duenio');
		const beto = await porUsuario('beto');
		expect(await activarCuenta(db, beto.id, 'encargado', false, 1)).toEqual({
			error: expect.any(String)
		});
		expect((await porUsuario('beto')).activo).toBe(true);
		// El super sí, que para eso es el rol de arriba, y sin atarse a una cancha.
		expect(await activarCuenta(db, beto.id, 'duenio', false)).toEqual({ quien: 'Jhon Quispe' });
		expect((await porUsuario('beto')).activo).toBe(false);
	});

	it('al tercer intento fallido la cuenta queda cerrada un rato', async () => {
		await alta(1, 'jhon');
		const ahora = ahoraLima();
		let cuenta = await porUsuario('jhon');
		for (let i = 0; i < MAX_INTENTOS - 1; i++) {
			await anotarFallo(db, cuenta.id, ahora);
			cuenta = await porUsuario('jhon');
			expect(estaCerrada(cuenta, ahora)).toBe(false);
		}
		await anotarFallo(db, cuenta.id, ahora);
		cuenta = await porUsuario('jhon');
		expect(estaCerrada(cuenta, ahora)).toBe(true);
		// Seguir fallando durante el cierre no lo levanta.
		await anotarFallo(db, cuenta.id, ahora);
		cuenta = await porUsuario('jhon');
		expect(estaCerrada(cuenta, ahora)).toBe(true);
		// Se abre sola: nadie tiene que destrabarla.
		expect(estaCerrada(cuenta, sumarMinutos(ahora, 20))).toBe(false);
	});

	it('restablecer la clave vuelve a pedir el cambio y limpia el cierre', async () => {
		await alta(1, 'jhon');
		const antes = await porUsuario('jhon');
		await anotarFallo(db, antes.id, ahoraLima());
		expect(await restablecerClave(db, antes.id, 'encargado', 'otra-clave-2026', 1)).toEqual({
			quien: 'Jhon Quispe'
		});
		const cuenta = await porUsuario('jhon');
		expect(cuenta.debeCambiar).toBe(true);
		expect(cuenta.bloqueadoHasta).toBe(null);
		expect(cuenta.passwordHash).not.toBe(antes.passwordHash);
	});
});

describe('alta de cancha desde el panel super', () => {
	const datos = { nombre: 'Huracán', slug: 'huracan', prefijo: 'hj', usuario: 'dueno.hj', password: 'temporal-2026' };
	// La cancha de prueba entra con id 1 a mano; el contador tiene que pasarla, como hace la semilla.
	beforeEach(() => db.execute(sql.raw(`SELECT setval(pg_get_serial_sequence('complejos', 'id'), 10)`)));

	it('crea la cancha vacía y su dueño, que debe cambiar la clave', async () => {
		expect(await crearComplejo(db, datos)).toEqual({ usuario: 'dueno.hj', slug: 'huracan' });
		const [c] = await db.select().from(schema.complejos).where(eq(schema.complejos.slug, 'huracan'));
		expect(c).toMatchObject({ prefijo: 'HJ', horaApertura: '09:00', horaCierre: '22:00' });
		const [d] = await db.select().from(schema.admins).where(eq(schema.admins.usuario, 'dueno.hj'));
		expect(d).toMatchObject({ complejoId: c.id, rol: 'duenio', debeCambiar: true, nombre: null });
	});

	it('no repite prefijo ni slug, y no deja una cancha huérfana si falla el dueño', async () => {
		expect(await crearComplejo(db, { ...datos, slug: 'otra-mas', prefijo: 'AR' })).toEqual({
			error: expect.stringContaining('ya los usa')
		});
		expect(await crearComplejo(db, { ...datos, usuario: 'X' })).toEqual({ error: expect.any(String) });
		expect(await db.select().from(schema.complejos).where(eq(schema.complejos.slug, 'huracan'))).toEqual([]);
		expect(await crearComplejo(db, { ...datos, slug: 'admin' })).toEqual({ error: expect.any(String) });
	});
});

describe('ajuste de tiempo', () => {
	// Manual en la cancha 1 de 14:00 a 15:00, confirmada, a S/ 50 la hora (tarifa de semana).
	const confirmada = async (pagado = 0) => {
		await crearDesdeAdmin(db, complejo, {
			por: 'beto',
			tipo: 'manual', canchaIds: [1], esGrande: false, inicio: a('14:00'), fin: a('15:00'),
			nombre: 'Equipo', telefono: '', pagado, nota: ''
		});
		return laUnica();
	};
	const leer = async (id: number) => {
		const [r] = await db.select().from(schema.reservas).where(eq(schema.reservas.id, id));
		const bloques = await db
			.select({ inicio: schema.reservaBloques.inicio })
			.from(schema.reservaBloques)
			.where(eq(schema.reservaBloques.reservaId, id))
			.orderBy(schema.reservaBloques.inicio);
		return { fin: r.fin, total: r.total, ajuste: r.minutosAjuste, bloques: bloques.map((b) => b.inicio.slice(11)) };
	};

	it('+15 corre el fin a y cuarto, cobra el cuarto y ocupa el bloque siguiente entero', async () => {
		const id = await confirmada();
		expect(await ajustarTiempo(db, complejo, id, 15)).toEqual({ ok: true });
		expect(await leer(id)).toEqual({ fin: a('15:15'), total: 6250, ajuste: 15, bloques: ['14:00', '14:30', '15:00'] });
		// El segundo cuarto cae en el mismo bloque: no ocupa nada nuevo.
		expect(await ajustarTiempo(db, complejo, id, 15)).toEqual({ ok: true });
		expect(await leer(id)).toEqual({ fin: a('15:30'), total: 7500, ajuste: 30, bloques: ['14:00', '14:30', '15:00'] });
	});

	it('+1 hora suma la tarifa de la hora', async () => {
		const id = await confirmada();
		expect(await ajustarTiempo(db, complejo, id, 60)).toEqual({ ok: true });
		expect(await leer(id)).toMatchObject({ fin: a('16:00'), total: 10000, bloques: ['14:00', '14:30', '15:00', '15:30'] });
	});

	it('−15 solo quita lo que se sumó y libera el bloque que ya no usa', async () => {
		const id = await confirmada();
		expect(await ajustarTiempo(db, complejo, id, -15)).toEqual({ error: expect.stringContaining('por debajo') });
		await ajustarTiempo(db, complejo, id, 15);
		expect(await ajustarTiempo(db, complejo, id, -15)).toEqual({ ok: true });
		expect(await leer(id)).toEqual({ fin: a('15:00'), total: 5000, ajuste: 0, bloques: ['14:00', '14:30'] });
		// El bloque liberado se puede volver a reservar.
		expect(await reservar(1, '15:00', '16:00')).toHaveProperty('codigo');
	});

	it('no suma si el bloque siguiente está ocupado', async () => {
		const id = await confirmada();
		await reservar(1, '15:00', '16:00');
		expect(await ajustarTiempo(db, complejo, id, 15)).toEqual({ error: expect.stringContaining('ya está tomado') });
		expect(await leer(id)).toMatchObject({ fin: a('15:00'), total: 5000, ajuste: 0 });
	});

	it('no quita tiempo ya pagado ni acepta otros minutos', async () => {
		const id = await confirmada();
		await ajustarTiempo(db, complejo, id, 15);
		await db.update(schema.reservas).set({ pagado: 6250 }).where(eq(schema.reservas.id, id));
		expect(await ajustarTiempo(db, complejo, id, -15)).toEqual({ error: expect.stringContaining('a cuenta') });
		expect(await ajustarTiempo(db, complejo, id, 30)).toEqual({ error: expect.any(String) });
	});
});

describe('cancha inactiva', () => {
	const manual = (canchaIds: number[], esGrande = false) =>
		crearDesdeAdmin(db, complejo, {
			por: 'beto',
			tipo: 'manual', canchaIds, esGrande, inicio: a('18:00'), fin: a('19:00'),
			nombre: 'Equipo', telefono: '', pagado: 0, nota: ''
		});

	it('avisa sus reservas por jugar, la apaga sin tocarlas y no toma nuevas', async () => {
		await manual([1]);
		expect((await futurasPorCancha(db, complejo)).get(1)).toBe(1);
		expect(await activarCancha(db, complejo, 1, false)).toEqual({ nombre: 'Cancha 1' });
		expect(await db.select().from(schema.reservas)).toHaveLength(1);
		expect(await manual([1])).toEqual({ error: expect.any(String) });
		expect(await activarCancha(db, complejo, 1, true)).toEqual({ nombre: 'Cancha 1' });
	});

	it('con una mitad apagada no se alquila la grande', async () => {
		await activarCancha(db, complejo, 4, false);
		expect(await manual([3], true)).toEqual({ error: expect.any(String) });
		expect(await manual([3])).toEqual({ codigo: expect.any(String) });
	});

	it('no deja apagar la última activa', async () => {
		for (const id of [1, 2, 3]) await activarCancha(db, complejo, id, false);
		expect(await activarCancha(db, complejo, 4, false)).toEqual({ error: expect.any(String) });
	});
});
