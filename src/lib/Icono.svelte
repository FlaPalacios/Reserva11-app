<script lang="ts">
	import correo from '#lib/assets/icono-correo.webp';
	import tiktok from '#lib/assets/icono-tiktok.webp';
	import whatsapp from '#lib/assets/icono-whatsapp.webp';

	// Las marcas vienen de sus logos, recortados y sin color: el relleno lo pone el CSS, así el
	// mismo archivo sirve en amarillo sobre el pie y en oscuro sobre un botón.
	const LOGO: Record<string, string> = { whatsapp, correo, tiktok };

	let { cual }: { cual: 'whatsapp' | 'correo' | 'tiktok' | 'mapa' | 'fotos' } = $props();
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
		{#if cual === 'mapa'}
			<path d="M12 20.8s6.4-5.3 6.4-9.8a6.4 6.4 0 1 0-12.8 0c0 4.5 6.4 9.8 6.4 9.8z" />
			<circle cx="12" cy="10.8" r="2.4" />
		{:else}
			<rect x="3" y="5.2" width="18" height="13.6" rx="2.2" />
			<path d="M3.6 16.4l4.8-4.3 3.3 2.9 3-2.6 5.3 4.5" />
			<circle cx="8.6" cy="9.4" r="1.3" />
		{/if}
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
