<script lang="ts">
	import { afterNavigate } from '$app/navigation';
	import { horaDe } from '#lib/dominio/tiempo.ts';

	// Cuadrícula de canchas por bloques de 30 minutos, para el panel del dueño.
	type Props = {
		canchas: { id: number; nombre: string }[];
		bloques: string[];
		celda: (canchaId: number, inicio: string) => { estado: string; texto?: string; inactiva?: boolean };
		alTocar: (canchaId: number, inicio: string) => void;
		// Bloque al que se lleva la pantalla al abrir. Sin él la cuadrícula se queda donde esté.
		ancla?: string;
	};
	let { canchas, bloques, celda, alTocar, ancla }: Props = $props();

	let raiz: HTMLDivElement | undefined;
	// Al llegar a la página, no al cambiar de día dentro de ella: mover la pantalla en cada día dejaría
	// el foco y los botones de día fuera de vista. Va en afterNavigate porque SvelteKit coloca el scroll
	// después de montar, y desde onMount lo pisaría.
	afterNavigate(({ from, to }) => {
		if (from?.route.id === to?.route.id) return;
		raiz?.querySelector<HTMLElement>('[data-ancla]')?.scrollIntoView({ block: 'start' });
	});
</script>

<div class="grilla" style:--columnas={canchas.length} bind:this={raiz}>
	<div class="cabecera"></div>
	{#each canchas as c (c.id)}
		<div class="cabecera">{c.nombre}</div>
	{/each}

	{#each bloques as b (b)}
		{@const enPunto = b.endsWith(':00')}
		<div class="hora" class:en-punto={enPunto} data-ancla={b === ancla ? '' : undefined}>
			{enPunto ? horaDe(b) : ''}
		</div>
		{#each canchas as c (c.id)}
			{@const d = celda(c.id, b)}
			<button
				type="button"
				class="celda {d.estado}"
				class:en-punto={enPunto}
				disabled={d.inactiva}
				aria-pressed={d.estado === 'elegido'}
				aria-label="{c.nombre}, {horaDe(b)}, {d.texto || d.estado}"
				onclick={() => alTocar(c.id, b)}
			>{d.texto ?? ''}</button>
		{/each}
	{/each}
</div>

<style>
	.grilla {
		display: grid;
		grid-template-columns: 2.75rem repeat(var(--columnas), minmax(0, 1fr));
		gap: 3px;
	}
	.cabecera {
		position: sticky;
		top: 0;
		z-index: 1;
		padding: 0.5rem 0;
		background: var(--color-niebla);
		font-size: 0.8rem;
		font-weight: 700;
		text-align: center;
	}
	.hora {
		font-size: 0.75rem;
		color: var(--tenue);
		transform: translateY(-0.45rem);
	}
	/* Deja ver la fila de nombres de cancha al saltar al ancla. */
	[data-ancla] {
		scroll-margin-top: 3.5rem;
	}
	.celda {
		/* 2.6rem más el espacio entre filas llega a los 44px que necesita el dedo. */
		height: 2.6rem;
		padding: 0 0.4rem;
		overflow: hidden;
		border-radius: 0.45rem;
		font-size: 0.7rem;
		font-weight: 600;
		line-height: 2.4rem;
		text-align: left;
		white-space: nowrap;
		text-overflow: ellipsis;
	}
	.celda.libre:hover {
		background: var(--bloque-hover);
	}
	.en-punto {
		margin-top: 0.3rem;
	}

	/* En la computadora hay sitio de sobra. Las columnas no pasan de 7rem y las filas suben: un
	   bloque estirado a lo ancho de la pantalla se lee peor que uno casi cuadrado. */
	@media (min-width: 56rem) {
		.grilla {
			grid-template-columns: 3.25rem repeat(var(--columnas), minmax(0, 7rem));
			gap: 4px;
		}
		.cabecera {
			padding: 0.6rem 0;
			font-size: 0.9rem;
		}
		.hora {
			font-size: 0.82rem;
		}
		.celda {
			height: 3.9rem;
			padding: 0 0.55rem;
			font-size: 0.82rem;
			line-height: 3.7rem;
		}
	}
</style>
