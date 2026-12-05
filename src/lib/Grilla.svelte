<script lang="ts">
	import { afterNavigate } from '$app/navigation';
	import { SvelteSet } from 'svelte/reactivity';
	import { ESTADO_TEXTO } from '#lib/dominio/reserva.ts';
	import { BLOQUE_MIN, horaDe, porHoras, sumarMinutos } from '#lib/dominio/tiempo.ts';

	// Cuadrícula de canchas por horas, para el panel del dueño. Un toque suelto abre lo que haya en
	// la hora; arrastrar, Ctrl, Mayúsculas o una pulsación larga marcan varias para operarlas juntas.
	type Props = {
		canchas: { id: number; nombre: string }[];
		// Las medias horas del día: la reserva vive en bloques de 30 minutos aunque la fila sea de una
		// hora. Cada fila junta dos y las pinta en diagonal cuando no coinciden.
		bloques: string[];
		celda: (canchaId: number, inicio: string) => { estado: string; texto?: string; inactiva?: boolean };
		alTocar: (canchaId: number, inicio: string) => void;
		// Bloque al que se lleva la pantalla al abrir. Sin él la cuadrícula se queda donde esté.
		ancla?: string;
		// Lo marcado, en claves `canchaId|bloque`, siempre de media hora: la pantalla que usa la
		// grilla lee eso para saber sobre qué actuar; aquí vive el cómo se marca.
		seleccion?: SvelteSet<string>;
	};
	let { canchas, bloques, celda, alTocar, ancla, seleccion = $bindable(new SvelteSet<string>()) }: Props =
		$props();

	const clave = (id: number, b: string) => `${id}|${b}`;
	const filas = $derived(porHoras(bloques));

	// Lo que dice media hora al pasarle el mouse por encima, y lo mismo que lee un lector de pantalla.
	const nombra = (m: { b: string; estado: string; texto?: string }) =>
		`${horaDe(m.b)} a ${horaDe(sumarMinutos(m.b, BLOQUE_MIN))}, ${m.texto || ESTADO_TEXTO[m.estado] || m.estado}`;

	// Una hora entera, o la diagonal con sus dos medias horas. Decide también qué recibe el toque:
	// si media hora está ocupada, se abre eso y no el hueco libre de al lado.
	function dibujo(c: { id: number; nombre: string }, fila: string[]) {
		const medias = fila.map((b) => ({ b, ...celda(c.id, b) }));
		const conTexto = medias.find((m) => m.texto);
		const tomada = medias.find((m) => m.estado !== 'libre' && m.estado !== 'elegido');
		// Dos reservas seguidas comparten estado pero no son la misma: la segunda trae su propio
		// nombre, y entonces la hora se parte para poder abrir cada una.
		const unida = medias.every((m) => m.estado === medias[0].estado) && !medias[1]?.texto;
		return {
			medias,
			unida,
			marcada: fila.every((b) => seleccion.has(clave(c.id, b))),
			clase: unida ? medias[0].estado : `partida texto-${conTexto?.estado ?? 'libre'}`,
			elegida: medias.some((m) => m.estado === 'elegido'),
			texto: conTexto?.texto ?? '',
			rotuloArriba: conTexto === medias[0],
			inactiva: medias.every((m) => m.inactiva),
			destino: (tomada ?? medias[0]).b,
			etiqueta: `${c.nombre}, ${horaDe(fila[0])} a ${horaDe(sumarMinutos(fila[0], fila.length * BLOQUE_MIN))}, ${(unida
				? [medias[0]]
				: medias
			)
				.map((m) => m.texto || ESTADO_TEXTO[m.estado] || m.estado)
				.join(' y ')}`
		};
	}

	let raiz: HTMLDivElement | undefined;
	// Al llegar a la página, no al cambiar de día dentro de ella: mover la pantalla en cada día dejaría
	// el foco y los botones de día fuera de vista. Va en afterNavigate porque SvelteKit coloca el scroll
	// después de montar, y desde onMount lo pisaría.
	afterNavigate(({ from, to }) => {
		// Mismo sitio, otro día: lo marcado era del día anterior y la pantalla se queda donde está.
		// El punto de partida del rango también, que apunta a una fila que quizá ya no existe.
		desde = { col: -1, fil: -1 };
		if (from?.route.id === to?.route.id) return seleccion.clear();
		raiz?.querySelector<HTMLElement>('[data-ancla]')?.scrollIntoView({ block: 'start' });
	});

	// Desde dónde se mide un rango: la última celda que se tocó sin arrastrar.
	let desde = { col: -1, fil: -1 };
	// Mientras se arrastra con el dedo o el mouse; `movio` separa el arrastre del toque suelto.
	let arrastre = false;
	let movio = false;
	let largo: ReturnType<typeof setTimeout> | undefined;

	function dejarDeArrastrar() {
		clearTimeout(largo);
		arrastre = false;
	}

	// Marcar es siempre por hora entera: las dos medias horas de la fila entran y salen juntas.
	const clavesDe = (col: number, fil: number) => filas[fil].map((b) => clave(canchas[col].id, b));

	// El rectángulo entre dos celdas: todas las canchas y todas las horas que quedan en medio.
	function entre(a: typeof desde, b: typeof desde) {
		const claves: string[] = [];
		for (let i = Math.min(a.col, b.col); i <= Math.max(a.col, b.col); i++)
			for (let j = Math.min(a.fil, b.fil); j <= Math.max(a.fil, b.fil); j++)
				claves.push(...clavesDe(i, j));
		return claves;
	}

	function marcar(claves: string[], sumar: boolean) {
		if (!sumar) seleccion.clear();
		for (const k of claves) seleccion.add(k);
	}

	function alternar(col: number, fil: number) {
		const claves = clavesDe(col, fil);
		if (claves.every((k) => seleccion.has(k))) for (const k of claves) seleccion.delete(k);
		else for (const k of claves) seleccion.add(k);
	}

	function abajo(e: PointerEvent, col: number, fil: number) {
		if (e.button !== 0) return;
		if (e.ctrlKey || e.metaKey) {
			alternar(col, fil);
			desde = { col, fil };
			return;
		}
		if (e.shiftKey && desde.col < canchas.length && desde.fil < filas.length && desde.col >= 0)
			return marcar(entre(desde, { col, fil }), false);

		arrastre = true;
		movio = false;
		desde = { col, fil };
		// Pulsación larga en el celular: empieza a marcar sin arrastrar.
		clearTimeout(largo);
		largo = setTimeout(() => {
			movio = true;
			marcar(clavesDe(col, fil), seleccion.size > 0);
		}, 450);
	}

	function encima(col: number, fil: number) {
		if (!arrastre) return;
		clearTimeout(largo);
		if (col === desde.col && fil === desde.fil && !movio) return;
		movio = true;
		marcar(entre(desde, { col, fil }), false);
	}

	// En una hora partida, la media hora que recibe el toque es la que queda bajo el dedo: la
	// diagonal va de la esquina de abajo a la izquierda a la de arriba a la derecha, así que la
	// segunda mitad es todo lo que cae por fuera de esa raya.
	function mitadTocada(e: PointerEvent, fila: string[]) {
		const r = (e.currentTarget as HTMLElement).getBoundingClientRect();
		const segunda =
			(e.clientX - r.left) * r.height + (e.clientY - r.top) * r.width > r.width * r.height;
		return fila[segunda && fila.length > 1 ? 1 : 0];
	}

	function arriba(e: PointerEvent, col: number, fil: number, d: { unida: boolean; destino: string }) {
		clearTimeout(largo);
		if (!arrastre) return;
		arrastre = false;
		if (movio) return;
		// Con algo marcado, cada toque suma o quita una hora: así se marca con el dedo después de
		// la pulsación larga. Para abrir una reserva, primero se suelta lo marcado.
		if (seleccion.size) return alternar(col, fil);
		alTocar(canchas[col].id, d.unida ? d.destino : mitadTocada(e, filas[fil]));
	}

	// Enter y Espacio sobre el botón no mandan eventos de puntero: ahí `detail` es 0 y este es el
	// único camino que le queda al teclado.
	function tecla(e: MouseEvent, col: number, destino: string) {
		if (e.detail === 0) alTocar(canchas[col].id, destino);
	}

	function menu(e: MouseEvent, col: number, fil: number) {
		e.preventDefault();
		if (!clavesDe(col, fil).every((k) => seleccion.has(k))) marcar(clavesDe(col, fil), false);
	}

	// Un clic en cualquier otra parte suelta lo marcado. El formulario de al lado y la tira de
	// acciones trabajan sobre la marca, así que se avisan con `data-marcado`.
	function afuera(e: PointerEvent) {
		if (!seleccion.size) return;
		if (!(e.target as Element | null)?.closest('[data-grilla], [data-marcado]')) seleccion.clear();
	}
</script>

<!-- `pointercancel` llega cuando el navegador se queda con el gesto para desplazar la pantalla:
	 sin esto, el dedo que baja por la cuadrícula marca una celda a los 450 ms. -->
<svelte:window
	onpointerdown={afuera}
	onpointerup={dejarDeArrastrar}
	onpointercancel={dejarDeArrastrar}
	onkeydown={(e) => e.key === 'Escape' && seleccion.clear()}
/>

<div class="tabla" data-grilla bind:this={raiz}>
	<div class="techo">
		<div class="hora"></div>
		{#each canchas as c (c.id)}
			<div class="columna">{c.nombre}</div>
		{/each}
	</div>

	{#each filas as fila, j (fila[0])}
		<div class="fila" class:franja={j % 4 >= 2} data-ancla={fila.includes(ancla ?? '') ? '' : undefined}>
			<div class="hora">{horaDe(fila[0])}</div>
			{#each canchas as c, i (c.id)}
				{@const d = dibujo(c, fila)}
				<button
					type="button"
					class="celda {d.clase}"
					class:marcada={d.marcada}
					disabled={d.inactiva}
					aria-pressed={d.marcada || d.elegida}
					aria-label={d.etiqueta}
					onpointerdown={(e) => abajo(e, i, j)}
					onpointerenter={() => encima(i, j)}
					onpointerup={(e) => arriba(e, i, j, d)}
					onclick={(e) => tecla(e, i, d.destino)}
					oncontextmenu={(e) => menu(e, i, j)}
				>
					{#if d.unida}
						{d.texto}
					{:else}
						{#each d.medias as m, k (m.b)}
							<i class="mitad {m.estado} {k ? 'abajo' : 'arriba'}" title={nombra(m)}></i>
						{/each}
						{#if d.texto}
							<span class="rotulo" class:arriba={d.rotuloArriba}>{d.texto}</span>
						{/if}
					{/if}
				</button>
			{/each}
		</div>
	{/each}
</div>

<style>
	.tabla {
		/* Mide lo que miden sus canchas y nunca menos que su columna: con muchas, la pantalla de al
		   lado la desliza a lo ancho. */
		width: max-content;
		min-width: 100%;
		padding: 0 0.5rem 0.6rem;
		border: 1px solid var(--linea);
		border-radius: 0.9rem;
		background: var(--superficie);
		color: var(--tinta);
		/* `clip` y no `hidden`: recorta las esquinas sin volverse el marco del encabezado pegado. */
		overflow: clip;
	}
	.techo,
	.fila {
		display: flex;
		gap: 3px;
		/* La franja de dos horas llega hasta el borde de la tarjeta. */
		margin-inline: -0.5rem;
		padding-inline: 0.5rem;
	}
	.techo {
		position: sticky;
		top: 0;
		z-index: 2;
		padding-block: 0.5rem;
		background: var(--superficie);
		font-size: 0.78rem;
		font-weight: 700;
		text-align: center;
	}
	.fila {
		margin-top: 3px;
		align-items: center;
	}
	.hora {
		flex: 0 0 2.6rem;
		font-size: 0.72rem;
		color: var(--tenue);
	}
	.columna {
		flex: 1 1 0;
		min-width: 3.1rem;
	}
	/* Deja ver la fila de nombres de cancha al saltar al ancla. */
	[data-ancla] {
		scroll-margin-top: 3.5rem;
	}
	.celda {
		flex: 1 1 0;
		min-width: 3.1rem;
		/* El dedo necesita 44px, así que en el celular la hora no baja de 2.9rem por más compacta
		   que la pida la preferencia. */
		height: max(var(--alto-celda), 2.9rem);
		padding: 0 0.4rem;
		overflow: hidden;
		font-size: 0.7rem;
		font-weight: 600;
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
		outline: 2px solid var(--tinta);
		outline-offset: -2px;
	}

	/* En la computadora hay sitio de sobra: las columnas no pasan de 6rem, que es lo que mide un
	   nombre corto, y el alto lo manda la preferencia. */
	@media (min-width: 56rem) {
		.techo,
		.fila {
			gap: 4px;
		}
		.techo {
			font-size: 0.9rem;
		}
		.hora {
			flex-basis: 3.25rem;
			font-size: 0.82rem;
		}
		.columna,
		.celda {
			flex: 0 0 6rem;
			min-width: 0;
		}
		.celda {
			height: var(--alto-celda);
			padding: 0 0.55rem;
			font-size: 0.8rem;
		}
	}
</style>
