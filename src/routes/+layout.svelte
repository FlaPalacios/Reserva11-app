<script lang="ts">
	import './layout.css';
	import { onNavigate } from '$app/navigation';
	import favicon from '#lib/assets/favicon.png';
	import type { LayoutProps } from './$types';

	let { children }: LayoutProps = $props();

	// Una franja con los colores de la marca cruza la pantalla al cambiar de página. Solo en la web
	// del jugador: el panel tiene su propia preferencia de animaciones y navega mucho más seguido.
	// La mitad de lo que dura `barrer` en el CSS de abajo, que es cuando la franja tapa la pantalla.
	const MEDIO_BARRIDO = 300;
	let barriendo = $state(false);
	onNavigate(({ from, to }) => {
		if (!to || from?.url.pathname === to.url.pathname) return;
		if (to.url.pathname.startsWith('/admin') || from?.url.pathname.startsWith('/admin')) return;
		if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) return;
		barriendo = true;
		// SvelteKit espera esta promesa antes de pintar la página nueva: la franja llega al medio de
		// la pantalla, recién ahí se cambia la página y el resto del barrido la descubre.
		return new Promise((listo) => setTimeout(listo, MEDIO_BARRIDO));
	});
</script>

<svelte:head>
	<link rel="icon" href={favicon} />
</svelte:head>

{#if barriendo}
	<div class="barrido" aria-hidden="true" onanimationend={() => (barriendo = false)}></div>
{/if}

{@render children()}

<style>
	/* Solo se mueve el `transform`, así que el barrido no obliga a redibujar la página que llega. */
	.barrido {
		position: fixed;
		top: 0;
		bottom: 0;
		left: 0;
		/* Tres pantallas de ancho: a la mitad del recorrido, que es cuando entra la página nueva,
		   el color llena la pantalla entera y el cambio no se ve asomar por los bordes. */
		width: 300%;
		z-index: 60;
		pointer-events: none;
		background: linear-gradient(
			100deg,
			transparent 2%,
			var(--color-sol) 25%,
			var(--color-noche) 50%,
			var(--color-niebla) 75%,
			transparent 98%
		);
		animation: barrer 0.6s cubic-bezier(0.5, 0, 0.5, 1);
	}
	/* De una pantalla antes del borde izquierdo a una pantalla después del derecho. */
	@keyframes barrer {
		from {
			transform: translateX(-100%);
		}
		to {
			transform: translateX(33.34%);
		}
	}
</style>
