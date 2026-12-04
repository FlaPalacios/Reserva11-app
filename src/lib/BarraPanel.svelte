<script lang="ts">
	// Armazón de las pantallas de administración: barra al costado en la computadora, tira
	// horizontal arriba en el celular. La usan el panel de una cancha y la lista de canchas de
	// Reserva11, que tienen el mismo marco y distinto contenido.
	import type { Snippet } from 'svelte';

	let {
		titulo,
		chip,
		cuenta,
		nav,
		pie,
		children
	}: {
		titulo: string;
		chip?: string;
		cuenta: { nombre: string; rol: string };
		nav: Snippet;
		pie: Snippet;
		children: Snippet;
	} = $props();

	// Dos letras para el redondo. Mientras la cuenta sea un correo, el nombre es lo que va antes
	// de la arroba: "flavio.palacios" da FP y "admin" da AD.
	function dosLetras(nombre: string) {
		const local = nombre.split('@')[0];
		const partes = local.split(/[.\s_-]+/).filter(Boolean);
		const letras = partes.length > 1 ? partes[0][0] + partes[1][0] : local.slice(0, 2);
		return letras.toUpperCase() || '?';
	}
</script>

<div class="panel">
	<header class="fondo-cafe barra">
		<div class="techo">
			<p class="marcador text-xl">{titulo}</p>
			{#if chip}<span class="chip">{chip}</span>{/if}
		</div>

		<nav aria-label="Secciones">{@render nav()}</nav>

		<div class="cuenta">
			<span class="avatar marcador" aria-hidden="true">{dosLetras(cuenta.nombre)}</span>
			<span class="quien">
				<strong>{cuenta.nombre}</strong>
				<small>{cuenta.rol}</small>
			</span>
		</div>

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
	.techo {
		display: flex;
		align-items: center;
		flex-wrap: wrap;
		gap: 0.5rem;
	}
	.chip {
		padding: 0.15rem 0.5rem;
		border-radius: 1rem;
		background: var(--color-sol);
		color: var(--color-noche);
		font-size: 0.68rem;
		font-weight: 700;
		letter-spacing: 0.02em;
		text-transform: uppercase;
	}

	/* Quién está adentro, pegado a sus enlaces: el correo largo se corta, no empuja la barra. */
	.cuenta {
		display: flex;
		align-items: center;
		gap: 0.6rem;
		min-width: 0;
		padding-top: 0.9rem;
		border-top: 1px solid color-mix(in srgb, var(--color-niebla) 18%, transparent);
	}
	.avatar {
		display: grid;
		flex: none;
		place-items: center;
		width: 2.3rem;
		height: 2.3rem;
		border-radius: 50%;
		background: var(--color-sol);
		color: var(--color-noche);
		font-size: 0.85rem;
	}
	.quien {
		display: grid;
		min-width: 0;
	}
	.quien strong {
		font-size: 0.85rem;
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
	}
	.quien small {
		font-size: 0.72rem;
		opacity: 0.75;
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
		/* Columna en vez de cuadrícula: así la cuenta y sus enlaces caen al pie de la barra. */
		.barra {
			position: sticky;
			top: 0;
			display: flex;
			flex-direction: column;
			align-self: start;
			height: 100dvh;
			padding: 1.4rem 1rem;
		}
		nav {
			flex-direction: column;
			gap: 0.15rem;
		}
		.cuenta {
			margin-top: auto;
		}
		.pie {
			flex-direction: column;
			margin-top: 0;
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
