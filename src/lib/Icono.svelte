<script lang="ts">
	// Dibujos propios, de un solo trazo, para no cargar una librería entera por cuatro iconos.
	let { cual }: { cual: 'whatsapp' | 'correo' | 'tiktok' | 'mapa' } = $props();
</script>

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
	{#if cual === 'whatsapp'}
		<path d="M3.6 20.4l1.3-3.7A8 8 0 1 1 7.9 19.6l-4.3.8z" />
		<path d="M9.1 9.1c0 2.7 2.1 4.8 4.8 4.8" />
	{:else if cual === 'correo'}
		<rect x="2.6" y="4.9" width="18.8" height="14.2" rx="2.2" />
		<path d="M3.2 6.6l8.8 5.9 8.8-5.9" />
	{:else if cual === 'tiktok'}
		<path d="M14.2 3.3v10.5a3.6 3.6 0 1 1-3.6-3.6" />
		<path d="M14.2 6.5c1 1.5 2.5 2.4 4.3 2.5" />
	{:else}
		<path d="M12 20.8s6.4-5.3 6.4-9.8a6.4 6.4 0 1 0-12.8 0c0 4.5 6.4 9.8 6.4 9.8z" />
		<circle cx="12" cy="10.8" r="2.4" />
	{/if}
</svg>
