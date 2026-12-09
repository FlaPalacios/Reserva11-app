<script lang="ts">
	// Campo de una foto con su vista previa: la foto entera, y encima marcada la zona que la página
	// va a mostrar. La página recorta al centro con object-fit: cover, así que aquí se marca lo mismo.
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
		// Tamaño recomendado; su proporción es la del recorte.
		ancho: number;
		alto: number;
		redondo?: boolean;
	} = $props();

	let elegida = $state<string | null>(null);
	let quitar = $state(false);
	let medida = $state<{ w: number; h: number } | null>(null);
	const src = $derived(elegida ?? (quitar ? null : actual));

	function elegir(e: Event & { currentTarget: HTMLInputElement }) {
		if (elegida) URL.revokeObjectURL(elegida);
		const archivo = e.currentTarget.files?.[0];
		elegida = archivo ? URL.createObjectURL(archivo) : null;
		medida = null;
		if (archivo) quitar = false;
	}

	// La zona que queda, en porcentaje de la foto entera.
	const zona = $derived.by(() => {
		if (!medida) return null;
		const sobraAncho = medida.w / medida.h > ancho / alto;
		return sobraAncho
			? { w: ((medida.h * ancho) / alto / medida.w) * 100, h: 100 }
			: { w: 100, h: ((medida.w * alto) / ancho / medida.h) * 100 };
	});
	const chica = $derived(!!elegida && !!medida && (medida.w < ancho || medida.h < alto));
</script>

<div class="recorte">
	<label class="titulo">
		{titulo}
		<input type="file" name={nombre} accept="image/jpeg,image/png,image/webp" onchange={elegir} />
	</label>
	<p class="nota">Recomendado: {ancho} × {alto} px. JPG, PNG o WEBP, hasta 4 MB.</p>

	{#if src}
		<!-- El marco tiene la proporción de la foto y no pasa de 16rem de alto: así la zona en
			 porcentaje cae justo sobre la imagen. -->
		<div
			class="marco"
			style:aspect-ratio={medida ? `${medida.w} / ${medida.h}` : undefined}
			style:width={medida ? `min(100%, ${(16 * medida.w) / medida.h}rem)` : undefined}
		>
			<img
				{src}
				alt="Vista previa de {titulo.toLowerCase()}"
				onload={(e) => {
					const img = e.currentTarget as HTMLImageElement;
					medida = { w: img.naturalWidth, h: img.naturalHeight };
				}}
			/>
			{#if zona}
				<span
					class="zona"
					class:redondo
					style:width="{zona.w}%"
					style:height="{zona.h}%"
					aria-hidden="true"
				></span>
			{/if}
		</div>
		<p class="nota">Lo oscuro queda fuera: la página muestra solo la zona marcada.</p>
		{#if chica}
			<p class="nota ojo">Es más chica que lo recomendado: en pantallas grandes se puede ver borrosa.</p>
		{/if}
	{:else}
		<p class="nota">Sin foto: la página muestra la de siempre.</p>
	{/if}

	{#if actual && !elegida}
		<label class="quitar">
			<input type="checkbox" name="quitar-{nombre}" value="si" bind:checked={quitar} />
			Quitar la foto y volver a la de siempre
		</label>
	{/if}
</div>

<style>
	.recorte {
		display: grid;
		gap: 0.4rem;
		align-content: start;
	}
	.titulo {
		display: grid;
		gap: 0.3rem;
		font-size: 0.85rem;
		font-weight: 700;
	}
	.titulo input {
		font-size: 0.85rem;
		font-weight: 400;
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
		display: grid;
		place-items: center;
		overflow: hidden;
		border-radius: 0.5rem;
		background: var(--linea);
	}
	.marco img {
		display: block;
		width: 100%;
		height: 100%;
		object-fit: contain;
	}
	/* La sombra enorme oscurece todo lo que queda fuera de la zona; `overflow` la corta en el marco. */
	.zona {
		position: absolute;
		box-shadow: 0 0 0 100vmax color-mix(in srgb, var(--color-noche) 60%, transparent);
		outline: 2px solid var(--color-sol);
	}
	.zona.redondo {
		border-radius: 50%;
	}
	.quitar {
		display: flex;
		align-items: center;
		gap: 0.4rem;
		font-size: 0.85rem;
	}
</style>
