// Acción de Svelte: el elemento entra desde abajo la primera vez que llega a la pantalla.
// La clase que lo esconde se pone aquí, no en el marcado: si el navegador no corre JavaScript
// la página se ve entera igual, solo que sin el movimiento.
export function revelar(nodo: HTMLElement, retraso = 0) {
	if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) return;
	nodo.style.setProperty('--retraso', `${retraso}ms`);
	nodo.classList.add('porRevelar');
	const mirón = new IntersectionObserver(
		([e]) => {
			if (!e.isIntersecting) return;
			// Reemplazar y no sumar: si `porRevelar` se queda, su opacidad 0 vuelve a mandar en
			// cuanto la animación termina.
			nodo.classList.replace('porRevelar', 'revelado');
			mirón.disconnect();
		},
		{ threshold: 0.12, rootMargin: '0px 0px -8% 0px' }
	);
	mirón.observe(nodo);
	return { destroy: () => mirón.disconnect() };
}

// Avisa cuándo el elemento se ve, para arrancar una animación larga recién cuando alguien la mira.
export function alVerse(nodo: HTMLElement, alEntrar: () => void) {
	const mirón = new IntersectionObserver(
		([e]) => {
			if (!e.isIntersecting) return;
			alEntrar();
			mirón.disconnect();
		},
		{ threshold: 0.35 }
	);
	mirón.observe(nodo);
	return { destroy: () => mirón.disconnect() };
}
