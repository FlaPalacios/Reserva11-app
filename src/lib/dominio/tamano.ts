// Tamaño de una cancha. Se nombra por tamaño y no por formato porque es lo que el jugador
// reconoce: en Cusco casi nadie pide "una de 7v7", pide "la grande".
export const TAMANOS = ['pequena', 'mediana', 'media_grande', 'grande'] as const;
export type Tamano = (typeof TAMANOS)[number];

export const TAMANO: Record<Tamano, { nombre: string; ideal: string }> = {
	pequena: { nombre: 'Pequeña', ideal: 'Ideal para 4 o 5 por lado' },
	mediana: { nombre: 'Mediana', ideal: 'Ideal para 5 o 6 por lado' },
	media_grande: { nombre: 'Media grande', ideal: 'Ideal para 7 por lado' },
	grande: { nombre: 'Grande', ideal: 'Ideal para 9 u 11 por lado' }
};
