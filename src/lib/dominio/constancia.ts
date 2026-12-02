// La constancia que el jugador muestra en su grupo de WhatsApp. Se arma como SVG y el navegador la
// pasa a PNG, que es lo único que WhatsApp enseña con vista previa. Sin librerías ni servidor.

import { soles } from './precio.ts';

export const ANCHO = 1080;
export const ALTO = 1080;

export type DatosConstancia = {
	complejo: string;
	codigo: string;
	cancha: string;
	dia: string;
	hora: string;
	// En céntimos, como en toda la base. El saldo y el formato salen de aquí dentro.
	total: number;
	aCuenta: number;
	estado: string;
};

// La imagen no pasa por CSS, así que los tokens de la paleta se repiten aquí como valores.
const NOCHE = '#171717';
const CAFE = '#292424';
const SOL = '#ffe01b';
const BLANCO = '#ffffff';
const NIEBLA = '#f0f0f0';

const esc = (t: string) =>
	t.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');

const FILA = 86;
const PRIMERA = 560;

const fila = (i: number, etiqueta: string, valor: string) => {
	const y = PRIMERA + i * FILA;
	return `<text x="90" y="${y}" fill="${NIEBLA}" fill-opacity="0.65" font-size="34">${esc(etiqueta)}</text>
	<text x="990" y="${y}" fill="${BLANCO}" font-size="38" font-weight="700" text-anchor="end">${esc(valor)}</text>
	<line x1="90" y1="${y + 28}" x2="990" y2="${y + 28}" stroke="${NIEBLA}" stroke-opacity="0.18" stroke-width="2" />`;
};

export function svgConstancia(d: DatosConstancia): string {
	const filas = [
		['Cancha', d.cancha],
		['Día', d.dia],
		['Hora', d.hora],
		['Total', soles(d.total)],
		['Adelanto', soles(d.aCuenta)],
		['Saldo al llegar', soles(d.total - d.aCuenta)]
	] as const;

	return `<svg xmlns="http://www.w3.org/2000/svg" width="${ANCHO}" height="${ALTO}" viewBox="0 0 ${ANCHO} ${ALTO}" font-family="sans-serif">
	<defs>
		<linearGradient id="fondo" x1="0" y1="0" x2="1" y2="1">
			<stop offset="0" stop-color="${CAFE}" />
			<stop offset="1" stop-color="${NOCHE}" />
		</linearGradient>
	</defs>
	<rect width="${ANCHO}" height="${ALTO}" fill="url(#fondo)" />
	<text x="90" y="140" fill="${SOL}" font-size="40" font-weight="700" letter-spacing="2">RESERVA11</text>
	<text x="90" y="230" fill="${BLANCO}" font-size="54" font-weight="700">${esc(d.complejo)}</text>
	<text x="90" y="300" fill="${NIEBLA}" fill-opacity="0.65" font-size="34">${esc(d.estado)}</text>
	<rect x="90" y="350" width="900" height="150" rx="24" fill="${SOL}" />
	<text x="540" y="425" fill="${NOCHE}" font-size="32" font-weight="700" text-anchor="middle">CÓDIGO DE RESERVA</text>
	<text x="540" y="478" fill="${NOCHE}" font-size="54" font-weight="700" text-anchor="middle" letter-spacing="4">${esc(d.codigo)}</text>
	${filas.map(([e, v], i) => fila(i, e, v)).join('\n\t')}
	<text x="90" y="1058" fill="${NIEBLA}" fill-opacity="0.65" font-size="30">Reserva hecha en reserva11.com</text>
</svg>`;
}
