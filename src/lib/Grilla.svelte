<script lang="ts">
	import { horaDe } from '#lib/dominio/tiempo.ts';

	// Cuadrícula de canchas por bloques de 30 minutos. La comparten el jugador y el admin.
	type Props = {
		canchas: { id: number; nombre: string }[];
		bloques: string[];
		celda: (canchaId: number, inicio: string) => { estado: string; texto?: string; inactiva?: boolean };
		alTocar: (canchaId: number, inicio: string) => void;
	};
	let { canchas, bloques, celda, alTocar }: Props = $props();
</script>

<div class="grilla" style:--columnas={canchas.length}>
	<div class="cabecera"></div>
	{#each canchas as c (c.id)}
		<div class="cabecera">{c.nombre}</div>
	{/each}

	{#each bloques as b (b)}
		{@const enPunto = b.endsWith(':00')}
		<div class="hora" class:en-punto={enPunto}>{enPunto ? horaDe(b) : ''}</div>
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
	.celda {
		height: 2.1rem;
		padding: 0 0.3rem;
		overflow: hidden;
		font-size: 0.7rem;
		font-weight: 600;
		line-height: 2rem;
		text-align: left;
		white-space: nowrap;
		text-overflow: ellipsis;
	}
	.en-punto {
		margin-top: 0.3rem;
	}
</style>
