import cancha5v5 from './assets/canchas/5v5.webp';
import cancha7v7 from './assets/canchas/7v7.webp';
import cancha11v11 from './assets/canchas/11v11.webp';
import type { Tamano } from './dominio/tamano.ts';

// Dibujo de cancha vista desde arriba, uno por tamaño.
export const DIBUJO: Record<Tamano, { src: string; ancho: number; alto: number }> = {
	pequena: { src: cancha5v5, ancho: 240, alto: 331 },
	mediana: { src: cancha7v7, ancho: 300, alto: 349 },
	grande: { src: cancha11v11, ancho: 420, alto: 342 }
};
