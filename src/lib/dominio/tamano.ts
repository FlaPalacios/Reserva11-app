// Tamaño de una cancha. Se nombra por tamaño y no por formato porque es lo que el jugador
// reconoce: en Cusco casi nadie pide "una de 7v7", pide "la grande".
export const TAMANOS = ['pequena', 'mediana', 'grande'] as const;
export type Tamano = (typeof TAMANOS)[number];

export const TAMANO: Record<Tamano, { nombre: string; ideal: string; medidas: string }> = {
	pequena: { nombre: 'Pequeña', ideal: '5v5', medidas: '25 a 40 m por 15 a 20 m' },
	mediana: { nombre: 'Mediana', ideal: '6v6 a 8v8', medidas: '45 a 65 m por 25 a 45 m' },
	grande: { nombre: 'Grande', ideal: '9v9 a 11v11', medidas: '70 a 105 m por 45 a 68 m' }
};
