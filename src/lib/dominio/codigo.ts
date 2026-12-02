// Código legible para el jugador, sin caracteres ambiguos (0/O, 1/I).
const ALFABETO = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

export function nuevoCodigo(): string {
	const bytes = crypto.getRandomValues(new Uint8Array(6));
	let s = '';
	for (const b of bytes) s += ALFABETO[b % ALFABETO.length];
	return `R11-${s}`;
}
