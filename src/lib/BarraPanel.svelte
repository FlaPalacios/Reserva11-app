<script lang="ts">
	// Armazón de las pantallas de administración: barra al costado en la computadora, y en el
	// celular una tira con el nombre de la cancha y un menú que se despliega. La usan el panel de
	// una cancha y la lista de complejos de Reserva11, que tienen el mismo marco y distinto
	// contenido.
	import { afterNavigate } from '$app/navigation';
	import type { Snippet } from 'svelte';
	import Icono from '#lib/Icono.svelte';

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
		// Con `href`, el bloque de la cuenta lleva a su perfil. El panel super no tiene uno.
		cuenta: { nombre: string; rol: string; href?: string };
		nav: Snippet;
		pie: Snippet;
		children: Snippet;
	} = $props();

	// En el celular el menú tapa la pantalla: al entrar a una sección se cierra solo. En la
	// computadora el `open` no cambia nada porque ahí el menú no es una caja.
	let menu = $state<HTMLDetailsElement>();
	afterNavigate(() => {
		if (menu) menu.open = false;
	});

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

		<!-- En la computadora el `details` es `display: contents`, así que no se cierra nunca y las
			 secciones quedan a la vista; en el celular se abre y se cierra. -->
		<details class="menu" bind:this={menu}>
			<summary><Icono cual="menu" />Secciones</summary>

			<nav aria-label="Secciones">{@render nav()}</nav>

			<svelte:element this={cuenta.href ? 'a' : 'div'} class="cuenta" href={cuenta.href}>
				<span class="avatar marcador" aria-hidden="true">{dosLetras(cuenta.nombre)}</span>
				<span class="quien">
					<strong>{cuenta.nombre}</strong>
					<small>{cuenta.rol}</small>
				</span>
			</svelte:element>

			<div class="pie">{@render pie()}</div>
		</details>
	</header>

	<main>{@render children()}</main>
</div>

<style>
	.panel {
		min-height: 100dvh;
		background: var(--papel);
		color: var(--tinta);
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
	a.cuenta {
		margin-inline: -0.5rem;
		padding: 0.9rem 0.5rem 0.5rem;
		border-radius: 0 0 0.5rem 0.5rem;
		transition: background 0.16s ease;
	}
	a.cuenta:hover,
	a.cuenta:focus-visible {
		background: color-mix(in srgb, var(--color-niebla) 12%, transparent);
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
	.menu > * + * {
		margin-top: 0.9rem;
	}
	.menu summary {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		padding: 0.5rem 0.75rem;
		border: 1px solid color-mix(in srgb, var(--color-niebla) 28%, transparent);
		border-radius: 0.5rem;
		font-size: 0.9rem;
		font-weight: 600;
		cursor: pointer;
	}
	.menu[open] summary {
		background: color-mix(in srgb, var(--color-niebla) 12%, transparent);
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
	/* El contenido no se pega al menú: se queda en una columna centrada con aire a los costados. */
	main {
		width: 100%;
		max-width: 72rem;
		margin-inline: auto;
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
		/* Sin caja propia, el menú deja de abrirse y cerrarse: sus hijos son la barra. Chrome
		   esconde lo que hay dentro de un `details` cerrado aunque el `details` sea `contents`,
		   así que hay que destapar también `::details-content`. Donde ese pseudo-elemento no
		   exista mandan las dos líneas de arriba, que es como se comportaban los navegadores
		   antes de que lo agregaran. */
		.menu {
			display: contents;
		}
		.menu::details-content {
			display: contents;
			content-visibility: visible;
		}
		.menu summary {
			display: none;
		}
		.menu > * + * {
			margin-top: 0;
		}
		nav {
			margin-top: 0.9rem;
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
