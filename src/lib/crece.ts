// Una caja de texto que se ajusta a lo que se escribe. El alto mínimo y el máximo los pone el CSS
// de cada formulario; pasado el máximo la caja se queda quieta y aparece su propia barra.
// shortcut: se hace a mano porque `field-sizing: content` todavía no está en Safari ni en Firefox.
// Cuando llegue a los tres, esto se borra y queda una línea de CSS.
export function crece(caja: HTMLTextAreaElement) {
	const medir = () => {
		caja.style.height = 'auto';
		caja.style.height = `${caja.scrollHeight + caja.offsetHeight - caja.clientHeight}px`;
	};
	medir();
	// La tipografía llega después que el HTML: sin esto la caja queda medida con la prestada.
	document.fonts?.ready.then(medir);
	caja.addEventListener('input', medir);

	// Al girar el celular cambia el ancho y el texto se reparte en otras líneas. Medir solo cambia
	// el alto, así que mirar el ancho evita que el observador se llame a sí mismo.
	let ancho = caja.clientWidth;
	const ojo = new ResizeObserver(() => {
		if (caja.clientWidth === ancho) return;
		ancho = caja.clientWidth;
		medir();
	});
	ojo.observe(caja);

	return {
		destroy: () => {
			caja.removeEventListener('input', medir);
			ojo.disconnect();
		}
	};
}
