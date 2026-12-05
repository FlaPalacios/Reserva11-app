// Código legible para el jugador, sin caracteres ambiguos (0/O, 1/I).
const ALFABETO = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

export function nuevoCodigo(): string {
	const bytes = crypto.getRandomValues(new Uint8Array(6));
	let s = '';
	for (const b of bytes) s += ALFABETO[b % ALFABETO.length];
	return `R11-${s}`;
}

// El código tal como lo teclea o lo pega el jugador: en minúsculas, con espacios, con guiones de
// más o sin el "R11-" del principio. Lo que se guarda siempre tiene la forma R11-XXXXXX.
export function normalizarCodigo(texto: string): string {
	const limpio = texto.toUpperCase().replace(/[^A-Z0-9]/g, '');
	const cuerpo = limpio.startsWith('R11') ? limpio.slice(3) : limpio;
	return cuerpo ? `R11-${cuerpo}` : '';
}
