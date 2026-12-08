// Fechas y horas locales de Lima como texto 'YYYY-MM-DDTHH:MM', sin objetos Date con zona.
export const BLOQUE_MIN = 30;

export function sumarMinutos(iso: string, minutos: number): string {
	const [fecha, hora] = iso.split('T');
	const [y, m, d] = fecha.split('-').map(Number);
	const [hh, mm] = hora.split(':').map(Number);
	const t = new Date(Date.UTC(y, m - 1, d, hh, mm + minutos));
	return t.toISOString().slice(0, 16);
}

export const sumarDias = (fecha: string, dias: number) => sumarMinutos(`${fecha}T00:00`, dias * 1440).slice(0, 10);

// Fecha 'YYYY-MM-DD' real (rechaza 2026-02-31).
export const esFecha = (s: string) => /^\d{4}-\d{2}-\d{2}$/.test(s) && sumarDias(s, 0) === s;

// Un año es todo lo que se mira de una sentada. Sin tope, un rango escrito a mano en la barra de
// direcciones se trae la tabla entera del complejo.
export const DIAS_MAX = 366;

// El rango de días que pide el dueño por la barra de direcciones, acotado: lo que no es fecha cae
// en el que trae puesto la pantalla, un rango al revés se endereza y uno larguísimo se corta.
export function rangoDeDias(desde: string, hasta: string, defecto: [string, string]): [string, string] {
	let a = esFecha(desde) ? desde : defecto[0];
	let b = esFecha(hasta) ? hasta : defecto[1];
	if (a > b) [a, b] = [b, a];
	const tope = sumarDias(a, DIAS_MAX);
	return [a, b > tope ? tope : b];
}

// Hora 'HH:MM' en la grilla de media hora, que es la única que la cuadrícula sabe dibujar.
export const esHora = (s: string) => /^([01]\d|2[0-3]):(00|30)$/.test(s);

// Lanza error si el rango no cae en la grilla de 30 minutos: fuera de ella el índice único no protege.
export function bloquesEntre(inicio: string, fin: string): string[] {
	const enGrilla = (s: string) => /T\d\d:(00|30)$/.test(s);
	if (!enGrilla(inicio) || !enGrilla(fin) || fin <= inicio) throw new Error(`Rango inválido ${inicio} a ${fin}`);
	const bloques: string[] = [];
	for (let t = inicio; t < fin; t = sumarMinutos(t, BLOQUE_MIN)) bloques.push(t);
	return bloques;
}

// Lleva una hora al bloque de 30 siguiente si no cae justo en uno: 20:15 pasa a 20:30, 20:30 queda.
export function alBloque(iso: string): string {
	const resto = Number(iso.slice(14, 16)) % BLOQUE_MIN;
	return resto ? sumarMinutos(iso, BLOQUE_MIN - resto) : iso;
}

// Los bloques que tiene tomados una reserva. Un ajuste de 15 minutos deja el fin fuera de la
// grilla, y la cancha queda ocupada hasta el bloque siguiente: así lo guarda `reserva_bloques`.
export const bloquesOcupados = (inicio: string, fin: string) => bloquesEntre(inicio, alBloque(fin));

// Los bloques de a dos, que es como se dibujan los calendarios: una fila por hora. Con una
// apertura a y media las filas salen a y media, que es lo que de verdad se alquila.
export function porHoras(bloques: string[]): string[][] {
	const filas: string[][] = [];
	for (let i = 0; i < bloques.length; i += 2) filas.push(bloques.slice(i, i + 2));
	return filas;
}

export function horaDe(iso: string): string {
	return iso.slice(11, 16);
}

// Día de la semana, 0 domingo y 6 sábado. En UTC a propósito: la fecha ya viene en hora de Lima y
// construirla con la zona del servidor la correría un día.
export function diaSemana(iso: string): number {
	const [y, m, d] = iso.slice(0, 10).split('-').map(Number);
	return new Date(Date.UTC(y, m - 1, d)).getUTCDay();
}

// El lunes de la semana de esa fecha: la semana de la cancha arranca el lunes y el domingo cierra.
export const lunesDe = (fecha: string) => sumarDias(fecha, -((diaSemana(fecha) + 6) % 7));

// El primero del mes, saltando tantos meses desde el mes de esa fecha.
export function mesPrimero(fecha: string, meses: number): string {
	const [y, m] = fecha.slice(0, 7).split('-').map(Number);
	const total = y * 12 + (m - 1) + meses;
	return `${Math.floor(total / 12)}-${String((total % 12) + 1).padStart(2, '0')}-01`;
}

// 'noviembre', y con el año cuando no es el de hoy, que ahí sí hace falta decirlo.
export function mesLargo(fecha: string, hoy: string): string {
	const [y, m] = fecha.slice(0, 7).split('-').map(Number);
	// En minúscula a mano: los meses van en minúscula en español, y node los devuelve con mayúscula.
	const nombre = new Intl.DateTimeFormat('es-PE', { month: 'long', timeZone: 'UTC' })
		.format(new Date(Date.UTC(y, m - 1, 1)))
		.toLowerCase();
	return y === Number(hoy.slice(0, 4)) ? nombre : `${nombre} ${y}`;
}

// shortcut: los feriados se cobran como día de semana, agregar tabla de feriados cuando el dueño confirme cuáles aplica
export function tipoDia(iso: string): 'semana' | 'finde' {
	const dia = diaSemana(iso);
	return dia === 0 || dia === 6 ? 'finde' : 'semana';
}

export function ahoraLima(): string {
	const p = new Intl.DateTimeFormat('en-CA', {
		timeZone: 'America/Lima',
		year: 'numeric',
		month: '2-digit',
		day: '2-digit',
		hour: '2-digit',
		minute: '2-digit',
		hour12: false
	}).formatToParts(new Date());
	const v = (t: string) => p.find((x) => x.type === t)!.value;
	return `${v('year')}-${v('month')}-${v('day')}T${v('hour') === '24' ? '00' : v('hour')}:${v('minute')}`;
}

export function minutosEntre(a: string, b: string): number {
	const ms = (s: string) => {
		const [f, h] = s.split('T');
		const [y, m, d] = f.split('-').map(Number);
		const [hh, mm] = h.split(':').map(Number);
		return Date.UTC(y, m - 1, d, hh, mm);
	};
	return (ms(b) - ms(a)) / 60000;
}

// 'sáb 21 nov' a partir de una fecha o fecha-hora local.
export function fechaCorta(iso: string): string {
	const [y, m, d] = iso.slice(0, 10).split('-').map(Number);
	return new Intl.DateTimeFormat('es-PE', { weekday: 'short', day: 'numeric', month: 'short', timeZone: 'UTC' })
		.format(new Date(Date.UTC(y, m - 1, d)))
		.replace(/[.,]/g, '');
}
