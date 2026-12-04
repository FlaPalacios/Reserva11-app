<script lang="ts">
	import { afterNavigate } from '$app/navigation';
	import { SvelteSet } from 'svelte/reactivity';
	import { horaDe } from '#lib/dominio/tiempo.ts';

	// Cuadrícula de canchas por bloques de 30 minutos, para el panel del dueño. Un toque suelto
	// abre lo que haya en el bloque; arrastrar, Ctrl, Mayúsculas o una pulsación larga marcan
	// varios para operarlos juntos.
	type Props = {
		canchas: { id: number; nombre: string }[];
		bloques: string[];
		celda: (canchaId: number, inicio: string) => { estado: string; texto?: string; inactiva?: boolean };
		alTocar: (canchaId: number, inicio: string) => void;
		// Bloque al que se lleva la pantalla al abrir. Sin él la cuadrícula se queda donde esté.
		ancla?: string;
		// Lo marcado, en claves `canchaId|bloque`. La pantalla que usa la grilla lo lee para saber
		// sobre qué actuar; aquí vive el cómo se marca.
		seleccion?: SvelteSet<string>;
		// Pide abrir el menú de acciones, en esas coordenadas de pantalla.
		alMenu?: (donde: { x: number; y: number }) => void;
	};
	let {
		canchas,
		bloques,
		celda,
		alTocar,
		ancla,
		seleccion = $bindable(new SvelteSet<string>()),
		alMenu
	}: Props = $props();

	const clave = (id: number, b: string) => `${id}|${b}`;

	let raiz: HTMLDivElement | undefined;
	// Al llegar a la página, no al cambiar de día dentro de ella: mover la pantalla en cada día dejaría
	// el foco y los botones de día fuera de vista. Va en afterNavigate porque SvelteKit coloca el scroll
	// después de montar, y desde onMount lo pisaría.
	afterNavigate(({ from, to }) => {
		// Mismo sitio, otro día: lo marcado era del día anterior y la pantalla se queda donde está.
		if (from?.route.id === to?.route.id) return seleccion.clear();
		raiz?.querySelector<HTMLElement>('[data-ancla]')?.scrollIntoView({ block: 'start' });
	});

	// Desde dónde se mide un rango: la última celda que se tocó sin arrastrar.
	let desde = '';
	// Mientras se arrastra con el dedo o el mouse; `movio` separa el arrastre del toque suelto.
	let arrastre = false;
	let movio = false;
	let largo: ReturnType<typeof setTimeout> | undefined;

	function dejarDeArrastrar() {
		clearTimeout(largo);
		arrastre = false;
	}

	// El rectángulo entre dos celdas: todas las canchas y todas las horas que quedan en medio.
	function entre(a: string, b: string) {
		const [ca, ba] = a.split('|');
		const [cb, bb] = b.split('|');
		const col = [canchas.findIndex((c) => String(c.id) === ca), canchas.findIndex((c) => String(c.id) === cb)];
		const fil = [bloques.indexOf(ba), bloques.indexOf(bb)];
		if (col.includes(-1) || fil.includes(-1)) return [];
		const claves: string[] = [];
		for (let i = Math.min(...col); i <= Math.max(...col); i++)
			for (let j = Math.min(...fil); j <= Math.max(...fil); j++)
				claves.push(clave(canchas[i].id, bloques[j]));
		return claves;
	}

	function marcar(claves: string[], sumar: boolean) {
		if (!sumar) seleccion.clear();
		for (const k of claves) seleccion.add(k);
	}

	function abajo(e: PointerEvent, id: number, b: string) {
		const k = clave(id, b);
		if (e.button !== 0) return;
		if (e.ctrlKey || e.metaKey) {
			if (!seleccion.delete(k)) seleccion.add(k);
			desde = k;
			return;
		}
		if (e.shiftKey && desde) return marcar(entre(desde, k), false);

		arrastre = true;
		movio = false;
		desde = k;
		// Pulsación larga en el celular: empieza a marcar sin arrastrar.
		clearTimeout(largo);
		largo = setTimeout(() => {
			movio = true;
			marcar([k], seleccion.size > 0);
		}, 450);
	}

	function encima(id: number, b: string) {
		if (!arrastre) return;
		clearTimeout(largo);
		const k = clave(id, b);
		if (k === desde && !movio) return;
		movio = true;
		marcar(entre(desde, k), false);
	}

	function arriba(id: number, b: string) {
		clearTimeout(largo);
		if (!arrastre) return;
		arrastre = false;
		if (movio) return;
		// Con algo marcado, cada toque suma o quita un bloque: así se marca con el dedo después de
		// la pulsación larga. Para abrir una reserva, primero se suelta lo marcado.
		const k = clave(id, b);
		if (seleccion.size) {
			if (!seleccion.delete(k)) seleccion.add(k);
			return;
		}
		alTocar(id, b);
	}

	// Enter y Espacio sobre el botón no mandan eventos de puntero: ahí `detail` es 0 y este es el
	// único camino que le queda al teclado.
	function tecla(e: MouseEvent, id: number, b: string) {
		if (e.detail === 0) alTocar(id, b);
	}

	function menu(e: MouseEvent, id: number, b: string) {
		if (!alMenu) return;
		e.preventDefault();
		const k = clave(id, b);
		if (!seleccion.has(k)) marcar([k], false);
		alMenu({ x: e.clientX, y: e.clientY });
	}
</script>

<!-- `pointercancel` llega cuando el navegador se queda con el gesto para desplazar la pantalla:
	 sin esto, el dedo que baja por la cuadrícula marca una celda a los 450 ms. -->
<svelte:window
	onpointerup={dejarDeArrastrar}
	onpointercancel={dejarDeArrastrar}
	onkeydown={(e) => e.key === 'Escape' && seleccion.clear()}
/>

<div
	class="grilla"
	class:marcando={seleccion.size > 0}
	style:--columnas={canchas.length}
	bind:this={raiz}
>
	<div class="cabecera"></div>
	{#each canchas as c (c.id)}
		<div class="cabecera">{c.nombre}</div>
	{/each}

	{#each bloques as b (b)}
		{@const enPunto = b.endsWith(':00')}
		<div class="hora" class:en-punto={enPunto} data-ancla={b === ancla ? '' : undefined}>
			{enPunto ? horaDe(b) : ''}
		</div>
		{#each canchas as c (c.id)}
			{@const d = celda(c.id, b)}
			<button
				type="button"
				class="celda {d.estado}"
				class:en-punto={enPunto}
				class:marcada={seleccion.has(clave(c.id, b))}
				disabled={d.inactiva}
				aria-pressed={seleccion.has(clave(c.id, b)) || d.estado === 'elegido'}
				aria-label="{c.nombre}, {horaDe(b)}, {d.texto || d.estado}"
				onpointerdown={(e) => abajo(e, c.id, b)}
				onpointerenter={() => encima(c.id, b)}
				onpointerup={() => arriba(c.id, b)}
				onclick={(e) => tecla(e, c.id, b)}
				oncontextmenu={(e) => menu(e, c.id, b)}
			>{d.texto ?? ''}</button>
		{/each}
	{/each}
</div>

<style>
	.grilla {
		display: grid;
		grid-template-columns: 2.75rem repeat(var(--columnas), minmax(0, 1fr));
		gap: 3px;
		/* El dedo necesita 44px, así que en el celular el bloque no baja de 2.6rem por más
		   compacto que lo pida la preferencia. */
		--alto: max(var(--alto-celda), 2.6rem);
	}
	.cabecera {
		position: sticky;
		top: 0;
		z-index: 1;
		padding: 0.5rem 0;
		background: var(--color-niebla);
		font-size: 0.8rem;
		font-weight: 700;
		text-align: center;
	}
	.hora {
		font-size: 0.75rem;
		color: var(--tenue);
		transform: translateY(-0.45rem);
	}
	/* Deja ver la fila de nombres de cancha al saltar al ancla. */
	[data-ancla] {
		scroll-margin-top: 3.5rem;
	}
	.celda {
		height: var(--alto);
		padding: 0 0.4rem;
		overflow: hidden;
		border-radius: 0.45rem;
		font-size: 0.7rem;
		font-weight: 600;
		line-height: calc(var(--alto) - 0.2rem);
		text-align: left;
		white-space: nowrap;
		text-overflow: ellipsis;
		/* Arrastrar marca bloques: no debe pintar texto de azul ni sacar la lupa del celular. */
		user-select: none;
		-webkit-touch-callout: none;
		touch-action: pan-y;
	}
	.celda.libre:hover {
		background: var(--bloque-hover);
	}
	.marcada {
		outline: 2px solid var(--color-noche);
		outline-offset: -2px;
	}
	.en-punto {
		margin-top: 0.3rem;
	}

	/* En la computadora hay sitio de sobra: las columnas no pasan de 7rem, que es lo que mide un
	   nombre corto, y el alto lo manda la preferencia. */
	@media (min-width: 56rem) {
		.grilla {
			grid-template-columns: 3.25rem repeat(var(--columnas), minmax(0, 6rem));
			gap: 4px;
			--alto: var(--alto-celda);
		}
		.cabecera {
			padding: 0.6rem 0;
			font-size: 0.9rem;
		}
		.hora {
			font-size: 0.82rem;
		}
		.celda {
			padding: 0 0.55rem;
			font-size: 0.8rem;
		}
	}
</style>
