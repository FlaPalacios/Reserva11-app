<script lang="ts">
	// Campo de una foto con su recorte: el marco tiene la proporción final (círculo para el perfil,
	// 3:1 para la portada) y la foto se arrastra y se acerca dentro de él. Al guardar sale del
	// navegador ya recortada y achicada con `recortar()`; la original nunca viaja.
	let {
		nombre,
		titulo,
		actual,
		ancho,
		alto,
		redondo = false
	}: {
		nombre: string;
		titulo: string;
		// URL de la foto guardada, o null si la página usa la de siempre.
		actual: string | null;
		// Tamaño en que se guarda; su proporción es la del marco.
		ancho: number;
		alto: number;
		redondo?: boolean;
	} = $props();

	const ZOOM_MAX = 4;
	const proporcion = $derived(ancho / alto);

	let elegida = $state<string | null>(null);
	let img = $state<HTMLImageElement | null>(null);
	let medida = $state<{ w: number; h: number } | null>(null);
	let quitar = $state(false);
	let anchoMarco = $state(0);
	// Lo que se ve, en píxeles de la foto original: el centro y cuánto se acercó.
	let zoom = $state(1);
	let cx = $state(0);
	let cy = $state(0);

	// Con zoom 1 entra lo más que cubre el marco sin dejar huecos; más zoom, menos foto.
	const visible = $derived.by(() => {
		if (!medida) return null;
		const w = Math.min(medida.w, medida.h * proporcion) / zoom;
		return { w, h: w / proporcion };
	});
	const escala = $derived(visible ? anchoMarco / visible.w : 1);

	// El centro no se acerca al borde más que media ventana: la foto siempre cubre el marco.
	function centrar(x: number, y: number) {
		if (!medida || !visible) return;
		cx = Math.min(Math.max(x, visible.w / 2), medida.w - visible.w / 2);
		cy = Math.min(Math.max(y, visible.h / 2), medida.h - visible.h / 2);
	}
	function acercar(z: number) {
		zoom = Math.min(Math.max(z, 1), ZOOM_MAX);
		centrar(cx, cy);
	}

	function elegir(e: Event & { currentTarget: HTMLInputElement }) {
		const archivo = e.currentTarget.files?.[0];
		e.currentTarget.value = '';
		if (!archivo) return;
		if (elegida) URL.revokeObjectURL(elegida);
		elegida = URL.createObjectURL(archivo);
		medida = null;
		quitar = false;
	}
	function descartar() {
		if (elegida) URL.revokeObjectURL(elegida);
		elegida = null;
		medida = null;
	}
	$effect(() => () => {
		if (elegida) URL.revokeObjectURL(elegida);
	});

	// Un dedo o el mouse arrastran; dos dedos pellizcan.
	const punteros = new Map<number, { x: number; y: number }>();
	let pellizco = 0;
	const distancia = () => {
		const [a, b] = [...punteros.values()];
		return Math.hypot(a.x - b.x, a.y - b.y);
	};
	function bajar(e: PointerEvent) {
		punteros.set(e.pointerId, { x: e.clientX, y: e.clientY });
		(e.currentTarget as HTMLElement).setPointerCapture(e.pointerId);
		if (punteros.size === 2) pellizco = distancia();
	}
	function mover(e: PointerEvent) {
		const antes = punteros.get(e.pointerId);
		if (!antes) return;
		punteros.set(e.pointerId, { x: e.clientX, y: e.clientY });
		if (punteros.size === 2) {
			const ahora = distancia();
			if (pellizco) acercar((zoom * ahora) / pellizco);
			pellizco = ahora;
		} else {
			centrar(cx - (e.clientX - antes.x) / escala, cy - (e.clientY - antes.y) / escala);
		}
	}
	function soltar(e: PointerEvent) {
		punteros.delete(e.pointerId);
		pellizco = 0;
	}

	// La rueda acerca sin mover la página: Svelte registra `onwheel` como pasivo y ahí no se puede
	// frenar el desplazamiento.
	let mano = $state<HTMLElement | null>(null);
	$effect(() => {
		if (!mano) return;
		const rueda = (e: WheelEvent) => {
			e.preventDefault();
			acercar(zoom * Math.exp(-e.deltaY * 0.0015));
		};
		mano.addEventListener('wheel', rueda, { passive: false });
		return () => mano?.removeEventListener('wheel', rueda);
	});

	// La foto recortada a su tamaño final, o null si no se eligió una nueva. WEBP donde el navegador
	// lo sabe escribir; si no (Safari viejo), JPG. Falla si la foto elegida no se pudo leer.
	export async function recortar(): Promise<File | null> {
		if (!elegida) return null;
		if (!img) throw new Error('sin imagen');
		// Si se guardó antes de que la foto terminara de cargar, se espera y se toma centrada.
		if (!medida) {
			await img.decode();
			medida = { w: img.naturalWidth, h: img.naturalHeight };
			centrar(medida.w / 2, medida.h / 2);
		}
		if (!visible) throw new Error('sin medida');
		const lienzo = document.createElement('canvas');
		lienzo.width = ancho;
		lienzo.height = alto;
		const g = lienzo.getContext('2d')!;
		g.imageSmoothingQuality = 'high';
		g.drawImage(img, cx - visible.w / 2, cy - visible.h / 2, visible.w, visible.h, 0, 0, ancho, alto);
		const pasar = (tipo: string) => new Promise<Blob | null>((r) => lienzo.toBlob(r, tipo, 0.85));
		let blob = await pasar('image/webp');
		if (blob?.type !== 'image/webp') blob = await pasar('image/jpeg');
		if (!blob) throw new Error('sin recorte');
		return new File([blob], `${nombre}.${blob.type === 'image/webp' ? 'webp' : 'jpg'}`, { type: blob.type });
	}

	const chica = $derived(!!medida && (medida.w < ancho || medida.h < alto));
	const conFoto = $derived(!!elegida || (!!actual && !quitar));
</script>

<div class="recorte">
	<p class="titulo">{titulo}</p>
	<p class="nota">Se guarda en {ancho} × {alto} px.</p>

	<div class="marco" class:redondo class:vacio={!conFoto} style:aspect-ratio="{ancho} / {alto}" bind:clientWidth={anchoMarco}>
		{#if elegida}
			<img
				bind:this={img}
				src={elegida}
				alt="Vista previa de {titulo.toLowerCase()}"
				draggable="false"
				onload={(e) => {
					const i = e.currentTarget as HTMLImageElement;
					medida = { w: i.naturalWidth, h: i.naturalHeight };
					zoom = 1;
					centrar(medida.w / 2, medida.h / 2);
				}}
				style:width={medida ? `${medida.w * escala}px` : undefined}
				style:transform={medida
					? `translate(${anchoMarco / 2 - cx * escala}px, ${anchoMarco / proporcion / 2 - cy * escala}px)`
					: undefined}
			/>
			<div
				class="mano"
				role="application"
				aria-label="Arrastra para mover la foto"
				bind:this={mano}
				onpointerdown={bajar}
				onpointermove={mover}
				onpointerup={soltar}
				onpointercancel={soltar}
			></div>
		{:else if conFoto}
			<img class="guardada" src={actual} alt="{titulo} guardada" />
		{:else}
			<p>Sin foto: la página muestra la de siempre.</p>
		{/if}
	</div>

	{#if elegida && medida}
		<label class="zoom">
			Acercar
			<input
				type="range"
				min="1"
				max={ZOOM_MAX}
				step="0.01"
				value={zoom}
				oninput={(e) => acercar(Number(e.currentTarget.value))}
			/>
		</label>
		<p class="nota">Arrastra la foto para elegir qué se ve. Lo que queda fuera del marco no se guarda.</p>
		{#if chica}
			<p class="nota ojo">Es más chica que {ancho} × {alto} px: en pantallas grandes se puede ver borrosa.</p>
		{/if}
	{/if}

	<div class="acciones">
		<label class="boton-linea subir">
			{conFoto ? 'Cambiar foto' : 'Subir foto'}
			<!-- Sin `name`: viaja la foto recortada, que agrega el formulario de Perfil al enviar.
				 shortcut: sin JavaScript no se sube nada; si hiciera falta, darle `name` y recortar en el servidor. -->
			<input class="sr-only" type="file" accept="image/jpeg,image/png,image/webp" onchange={elegir} />
		</label>
		{#if elegida}
			<button type="button" class="enlace" onclick={descartar}>No usar esta</button>
		{:else if actual}
			<label class="quitar">
				<input type="checkbox" name="quitar-{nombre}" value="si" bind:checked={quitar} />
				Quitar la foto
			</label>
		{/if}
	</div>
</div>

<style>
	.recorte {
		display: grid;
		gap: 0.5rem;
		align-content: start;
	}
	.titulo {
		font-size: 0.9rem;
		font-weight: 700;
	}
	.nota {
		font-size: 0.8rem;
		color: var(--tenue);
	}
	.ojo {
		color: var(--tinta);
		font-weight: 600;
	}
	.marco {
		position: relative;
		overflow: hidden;
		width: 100%;
		border-radius: 0.75rem;
		background: var(--linea);
		outline: 2px solid var(--color-sol);
		outline-offset: 2px;
		touch-action: none;
		user-select: none;
	}
	.marco.redondo {
		width: min(100%, 14rem);
		border-radius: 50%;
	}
	.marco.vacio {
		display: grid;
		place-items: center;
		padding: 1rem;
		outline-color: var(--linea);
		color: var(--tenue);
		font-size: 0.8rem;
		text-align: center;
	}
	.marco img {
		position: absolute;
		top: 0;
		left: 0;
		max-width: none;
	}
	.marco .guardada {
		width: 100%;
		height: 100%;
		object-fit: cover;
	}
	.mano {
		position: absolute;
		inset: 0;
		cursor: grab;
	}
	.mano:active {
		cursor: grabbing;
	}
	.zoom {
		display: flex;
		align-items: center;
		gap: 0.6rem;
		font-size: 0.85rem;
		font-weight: 600;
	}
	.zoom input {
		flex: 1;
		accent-color: var(--color-sol);
	}
	.acciones {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: 0.75rem;
	}
	.subir {
		cursor: pointer;
	}
	.subir:focus-within {
		outline: 2px solid var(--color-sol);
		outline-offset: 2px;
	}
	.enlace {
		font-size: 0.85rem;
		text-decoration: underline;
	}
	.quitar {
		display: flex;
		align-items: center;
		gap: 0.4rem;
		font-size: 0.85rem;
	}
</style>
