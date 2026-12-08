// Código legible para el jugador, sin caracteres ambiguos (0/O, 1/I).
const ALFABETO = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

// Prefijo de la cancha: 2 o 3 letras mayúsculas, único en Reserva11. Lo usan los códigos de reserva
// y los usuarios de los encargados. Mismo patrón que el CHECK de la columna complejos.prefijo.
export const esPrefijo = (texto: string) => /^[A-Z]{2,3}$/.test(texto);

export function nuevoCodigo(prefijo: string): string {
	const bytes = crypto.getRandomValues(new Uint8Array(6));
	let s = '';
	for (const b of bytes) s += ALFABETO[b % ALFABETO.length];
	return `${prefijo}-${s}`;
}

// Los códigos que pudo haber querido escribir el jugador: en minúsculas, con espacios, con guiones
// de más o sin el prefijo. Las reservas de antes del prefijo siguen con "R11-", así que el cuerpo
// solo se prueba con los dos.
export function codigosPosibles(texto: string, prefijo: string): string[] {
	const limpio = texto.toUpperCase().replace(/[^A-Z0-9]/g, '');
	if (limpio.startsWith('R11')) return limpio.length > 3 ? [`R11-${limpio.slice(3)}`] : [];
	// El cuerpo nunca trae 0, 1, I ni O, pero sí puede empezar con las letras del prefijo: solo se
	// lo quita cuando sobra largo para ser un cuerpo solo.
	if (limpio.length > 6 && limpio.startsWith(prefijo)) return [`${prefijo}-${limpio.slice(prefijo.length)}`];
	return limpio ? [`${prefijo}-${limpio}`, `R11-${limpio}`] : [];
}
