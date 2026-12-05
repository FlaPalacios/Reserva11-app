<script lang="ts">
	import './layout.css';
	import { onNavigate } from '$app/navigation';
	import favicon from '#lib/assets/favicon.png';
	import type { LayoutProps } from './$types';

	let { children }: LayoutProps = $props();

	// Una franja con los colores de la marca cruza la pantalla al cambiar de página. Solo en la web
	// del jugador: el panel tiene su propia preferencia de animaciones y navega mucho más seguido.
	let barriendo = $state(false);
	onNavigate(({ from, to }) => {
		if (!to || from?.url.pathname === to.url.pathname) return;
		if (to.url.pathname.startsWith('/admin') || from?.url.pathname.startsWith('/admin')) return;
		if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) return;
		barriendo = true;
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
		inset: 0;
		z-index: 60;
		pointer-events: none;
		background: linear-gradient(
			100deg,
			transparent 18%,
			var(--color-sol) 32%,
			var(--color-noche) 50%,
			var(--color-niebla) 68%,
			transparent 82%
		);
		animation: barrer 0.6s cubic-bezier(0.5, 0, 0.5, 1);
	}
	@keyframes barrer {
		from {
			transform: translateX(-100%);
		}
		to {
			transform: translateX(100%);
		}
	}
</style>
