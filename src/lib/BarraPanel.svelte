<script lang="ts">
	// Armazón de las pantallas de administración: barra al costado en la computadora, tira
	// horizontal arriba en el celular. La usan el panel de una cancha y la lista de canchas de
	// Reserva11, que tienen el mismo marco y distinto contenido.
	import type { Snippet } from 'svelte';

	let {
		titulo,
		quien,
		nav,
		pie,
		children
	}: { titulo: string; quien: string; nav: Snippet; pie: Snippet; children: Snippet } = $props();
</script>

<div class="panel">
	<header class="fondo-cafe barra">
		<div>
			<p class="marcador text-xl">{titulo}</p>
			<p class="quien">{quien}</p>
		</div>

		<nav aria-label="Secciones">{@render nav()}</nav>

		<div class="pie">{@render pie()}</div>
	</header>

	<main>{@render children()}</main>
</div>

<style>
	.panel {
		min-height: 100dvh;
	}
	.barra {
		display: grid;
		gap: 0.9rem;
		padding: 0.9rem 1rem;
	}
	.quien {
		margin-top: 0.15rem;
		font-size: 0.78rem;
		opacity: 0.75;
		overflow-wrap: anywhere;
	}
	nav {
		display: flex;
		flex-wrap: wrap;
		gap: 0.25rem;
	}
	/* Los enlaces los pone cada pantalla, así que el estilo tiene que salir del componente. */
	nav :global(a) {
		display: flex;
		align-items: center;
		gap: 0.55rem;
		padding: 0.5rem 0.75rem;
		border-radius: 0.45rem;
		font-size: 0.9rem;
		font-weight: 600;
		transition:
			background 0.16s ease,
			color 0.16s ease;
	}
	nav :global(a:hover) {
		background: color-mix(in srgb, var(--color-niebla) 16%, transparent);
	}
	nav :global(a[aria-current]) {
		background: var(--color-niebla);
		color: var(--color-noche);
	}
	.pie {
		display: flex;
		flex-wrap: wrap;
		gap: 0.3rem 1rem;
		font-size: 0.82rem;
	}
	.pie :global(a),
	.pie :global(button) {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		text-decoration: underline;
		text-underline-offset: 3px;
		transition: opacity 0.16s ease;
	}
	.pie :global(a:hover),
	.pie :global(button:hover) {
		opacity: 0.75;
	}
	main {
		padding: 1.25rem 1rem;
	}

	/* De tablet para arriba se mira sentado en una computadora: la barra pasa al costado y el
	   centro queda entero para la cuadrícula del día. */
	@media (min-width: 56rem) {
		.panel {
			display: grid;
			grid-template-columns: 14rem minmax(0, 1fr);
		}
		.barra {
			position: sticky;
			top: 0;
			align-self: start;
			align-content: start;
			height: 100dvh;
			padding: 1.4rem 1rem;
		}
		nav {
			flex-direction: column;
			gap: 0.15rem;
		}
		.pie {
			flex-direction: column;
			margin-top: auto;
			gap: 0.5rem;
		}
		.pie :global(form button) {
			font: inherit;
		}
		main {
			padding: 1.5rem 1.75rem 3rem;
		}
	}
</style>
