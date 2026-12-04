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

// Línea de avance del encabezado: qué parte de la página quedó arriba. Se vuelve a medir en cada
// scroll en vez de sumar, así baja sola cuando el visitante sube.
export function progreso(nodo: HTMLElement) {
	// El alto se guarda aparte: leerlo en cada scroll obliga al navegador a recalcular la página.
	let total = 0;
	const pintar = () => {
		nodo.style.setProperty('--avance', String(total > 0 ? Math.min(1, scrollY / total) : 0));
	};
	const medir = () => {
		total = document.documentElement.scrollHeight - innerHeight;
		pintar();
	};
	medir();
	addEventListener('scroll', pintar, { passive: true });
	addEventListener('resize', medir);
	return {
		destroy: () => {
			removeEventListener('scroll', pintar);
			removeEventListener('resize', medir);
		}
	};
}
