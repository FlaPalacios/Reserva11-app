<script lang="ts">
	// From Uiverse.io by himanshu9682 - https://uiverse.io/himanshu9682/wise-pug-46
	// MIT License, Copyright (c) doniaskima (doniaskima), himanshu9682 (Himanshu Verma)
	// Adaptado a la paleta de Reserva11: el relleno entra en diagonal y la palabra se da vuelta
	// sobre sí misma. La letra se pinta por diferencia con lo que tiene detrás, así el mismo texto
	// se lee sobre el botón y sobre el relleno sin cambiar de color a mano.
	import type { Snippet } from 'svelte';

	let {
		href,
		tono = 'sol',
		nueva = false,
		children
	}: {
		href: string;
		tono?: 'sol' | 'blanco' | 'noche';
		nueva?: boolean;
		children: Snippet;
	} = $props();
</script>

<a
	class="golpe {tono}"
	{href}
	target={nueva ? '_blank' : undefined}
	rel={nueva ? 'noopener' : undefined}
>
	<span class="caja"><span class="texto">{@render children()}</span></span>
</a>

<style>
	.golpe {
		position: relative;
		display: inline-block;
		padding: 0.95rem 2rem;
		border: 1px solid var(--borde);
		border-radius: 90px;
		background: var(--fondo);
		font-weight: 900;
		font-size: 0.95rem;
		line-height: 1.5;
		text-transform: uppercase;
		text-align: center;
		cursor: pointer;
		/* Recorta el relleno a la forma redondeada. El original traía una máscara de WebKit; esto
		   hace lo mismo y lo entienden todos los navegadores. */
		overflow: hidden;
	}
	.sol {
		--fondo: var(--color-sol);
		--relleno: var(--color-noche);
		--letra: var(--color-sol);
		--borde: var(--color-noche);
	}
	.blanco {
		--fondo: var(--color-blanco);
		--relleno: var(--color-noche);
		--letra: var(--color-blanco);
		--borde: var(--color-blanco);
	}
	.noche {
		--fondo: var(--color-noche);
		--relleno: var(--color-blanco);
		--letra: var(--color-blanco);
		--borde: var(--color-noche);
	}
	/* El relleno vive detrás de la letra y entra desde la esquina de abajo a la izquierda. */
	.golpe::before {
		content: '';
		position: absolute;
		inset: 0;
		--avance: 100%;
		background: var(--relleno);
		clip-path: polygon(100% 0, var(--avance) var(--avance), 0 100%, 100% 100%);
		transition: clip-path 0.2s ease;
	}
	.golpe:focus-visible::before {
		--avance: 0%;
	}
	/* Solo donde hay mouse: en una pantalla táctil el hover se queda pegado después del toque. */
	@media (hover: hover) {
		.golpe:hover::before {
			--avance: 0%;
		}
	}
	.caja {
		display: block;
		position: relative;
		overflow: hidden;
	}
	.texto {
		display: block;
		position: relative;
		color: var(--letra);
		mix-blend-mode: difference;
	}
	.golpe:focus-visible .texto {
		animation: dar-vuelta 0.3s ease forwards;
	}
	@media (hover: hover) {
		.golpe:hover .texto {
			animation: dar-vuelta 0.3s ease forwards;
		}
	}
	@keyframes dar-vuelta {
		0% {
			transform: translateY(0);
		}
		50% {
			transform: translateY(80%);
		}
		51% {
			transform: translateY(-80%);
		}
		100% {
			transform: translateY(0);
		}
	}
	@media (prefers-reduced-motion: reduce) {
		.golpe::before {
			transition: none;
		}
		.golpe:hover .texto,
		.golpe:focus-visible .texto {
			animation: none !important;
		}
	}
</style>
