<script lang="ts">
	import correo from '#lib/assets/icono-correo.webp';
	import tiktok from '#lib/assets/icono-tiktok.webp';
	import whatsapp from '#lib/assets/icono-whatsapp.webp';

	// Las marcas vienen de sus logos, recortados y sin color: el relleno lo pone el CSS, así el
	// mismo archivo sirve en amarillo sobre el pie y en oscuro sobre un botón.
	const LOGO: Record<string, string> = { whatsapp, correo, tiktok };

	// Los demás son trazos dibujados aquí, todos sobre la misma caja de 24 y con el grosor del
	// mismo valor, para que convivan en una misma barra sin saltos.
	const TRAZOS = {
		mapa: ['M12 20.8s6.4-5.3 6.4-9.8a6.4 6.4 0 1 0-12.8 0c0 4.5 6.4 9.8 6.4 9.8z', 'M14.4 10.8a2.4 2.4 0 1 1-4.8 0 2.4 2.4 0 0 1 4.8 0z'],
		fotos: ['M3 7.4a2.2 2.2 0 0 1 2.2-2.2h13.6A2.2 2.2 0 0 1 21 7.4v9.2a2.2 2.2 0 0 1-2.2 2.2H5.2A2.2 2.2 0 0 1 3 16.6z', 'M3.6 16.4l4.8-4.3 3.3 2.9 3-2.6 5.3 4.5', 'M9.9 9.4a1.3 1.3 0 1 1-2.6 0 1.3 1.3 0 0 1 2.6 0z'],
		resumen: ['M4 4.8h6.2v5.4H4zM13.8 4.8H20v8.4h-6.2zM4 13.8h6.2v5.4H4zM13.8 16.8H20v2.4h-6.2z'],
		dia: ['M3.8 6.8a1.8 1.8 0 0 1 1.8-1.8h12.8a1.8 1.8 0 0 1 1.8 1.8v11.4a1.8 1.8 0 0 1-1.8 1.8H5.6a1.8 1.8 0 0 1-1.8-1.8z', 'M3.8 9.8h16.4M8 3.4v3.2M16 3.4v3.2', 'M8.4 13.4h3.2v3.2H8.4z'],
		semana: ['M3.8 6.8a1.8 1.8 0 0 1 1.8-1.8h12.8a1.8 1.8 0 0 1 1.8 1.8v11.4a1.8 1.8 0 0 1-1.8 1.8H5.6a1.8 1.8 0 0 1-1.8-1.8z', 'M3.8 9.8h16.4M8 3.4v3.2M16 3.4v3.2', 'M7 13h2M11 13h2M15 13h2M7 16.4h2M11 16.4h2'],
		cancha: ['M3.4 6.6a1.6 1.6 0 0 1 1.6-1.6h14a1.6 1.6 0 0 1 1.6 1.6v10.8a1.6 1.6 0 0 1-1.6 1.6H5a1.6 1.6 0 0 1-1.6-1.6z', 'M12 5v14', 'M14.4 12a2.4 2.4 0 1 1-4.8 0 2.4 2.4 0 0 1 4.8 0z', 'M3.4 9.6h2.8v4.8H3.4M20.6 9.6h-2.8v4.8h2.8'],
		perfil: ['M15.8 8.6a3.8 3.8 0 1 1-7.6 0 3.8 3.8 0 0 1 7.6 0z', 'M4.8 20c.9-3.4 3.8-5.6 7.2-5.6s6.3 2.2 7.2 5.6'],
		ojo: ['M2.6 12S6.2 5.8 12 5.8 21.4 12 21.4 12 17.8 18.2 12 18.2 2.6 12 2.6 12z', 'M14.6 12a2.6 2.6 0 1 1-5.2 0 2.6 2.6 0 0 1 5.2 0z'],
		menu: ['M4 7.2h16M4 12h16M4 16.8h16'],
		pagina: ['M4.4 5.6a1.6 1.6 0 0 1 1.6-1.6h12a1.6 1.6 0 0 1 1.6 1.6v12.8a1.6 1.6 0 0 1-1.6 1.6H6a1.6 1.6 0 0 1-1.6-1.6z', 'M4.4 8.4h15.2', 'M7.6 11.6h8.8M7.6 14.8h5.6'],
		ajustes: ['M4 7.4h2M10 7.4h10M4 12h8M16 12h4M4 16.6h2M10 16.6h10', 'M10 7.4a2 2 0 1 1-4 0 2 2 0 0 1 4 0z', 'M16 12a2 2 0 1 1-4 0 2 2 0 0 1 4 0z', 'M10 16.6a2 2 0 1 1-4 0 2 2 0 0 1 4 0z'],
		sol: [
			'M16.4 12a4.4 4.4 0 1 1-8.8 0 4.4 4.4 0 0 1 8.8 0z',
			'M12 2.6v2.1M12 19.3v2.1M2.6 12h2.1M19.3 12h2.1M5.4 5.4 6.9 6.9M17.1 17.1l1.5 1.5M18.6 5.4 17.1 6.9M6.9 17.1l-1.5 1.5'
		],
		luna: ['M20.2 14.6A8.4 8.4 0 0 1 9.4 3.8a8.4 8.4 0 1 0 10.8 10.8z'],
		salir: ['M14 4.6H6.6A1.6 1.6 0 0 0 5 6.2v11.6a1.6 1.6 0 0 0 1.6 1.6H14', 'M17 8.4 20.6 12 17 15.6M20.2 12H9.6'],
		clientes: [
			'M13.8 8.4a3.1 3.1 0 1 1-6.2 0 3.1 3.1 0 0 1 6.2 0z',
			'M3.6 19.4c.8-3 3.4-4.9 7.1-4.9s6.3 1.9 7.1 4.9',
			'M16.2 9.2a2.5 2.5 0 0 0 0-5',
			'M18.2 14.2c1.4.6 2.3 1.7 2.7 3.2'
		],
		aviso: ['M12 4.4 21 19.6H3z', 'M12 10v3.8M12 16.8h.01'],
		analisis: ['M4.2 19.4h15.6', 'M7.6 19.4v-6.2', 'M12 19.4V6.4', 'M16.4 19.4v-4']
	} as const;

	type Dibujo = keyof typeof TRAZOS;

	let { cual }: { cual: 'whatsapp' | 'correo' | 'tiktok' | Dibujo } = $props();
</script>

{#if LOGO[cual]}
	<span class="logo" style:--dibujo="url({LOGO[cual]})" aria-hidden="true"></span>
{:else}
	<svg
		viewBox="0 0 24 24"
		width="18"
		height="18"
		fill="none"
		stroke="currentColor"
		stroke-width="1.7"
		stroke-linecap="round"
		stroke-linejoin="round"
		aria-hidden="true"
	>
		{#each TRAZOS[cual as Dibujo] as d (d)}<path {d} />{/each}
	</svg>
{/if}

<style>
	.logo {
		display: inline-block;
		width: 1.15rem;
		height: 1.15rem;
		flex: none;
		background: currentColor;
		mask: var(--dibujo) center / contain no-repeat;
	}
</style>
