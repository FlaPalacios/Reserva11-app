<script lang="ts">
	import { soles } from '#lib/dominio/precio.ts';
	import { fechaCorta } from '#lib/dominio/tiempo.ts';
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();
	const r = $derived(data.resumen);

	const DIAS = ['domingo', 'lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado'];

	// Las barras se miden contra la hora más pedida, así la más alta siempre llena la fila.
	const tope = (lista: { cuantas: number }[]) => Math.max(1, ...lista.map((x) => x.cuantas));
</script>

<svelte:head>
	<title>Análisis - {data.complejo.nombre}</title>
</svelte:head>

<div class="columna">
	<header>
		<h1 class="marcador text-2xl">Análisis</h1>
		<p class="entrada">
			Cómo le fue a la cancha entre dos fechas, contado por el día que se jugó. Lo cancelado, lo
			rechazado y lo que nadie llegó a pagar no cuenta como alquiler.
		</p>
	</header>

	<form class="rango" data-sveltekit-keepfocus>
		<label>Desde<input type="date" name="desde" value={data.desde} /></label>
		<label>Hasta<input type="date" name="hasta" value={data.hasta} /></label>
		<button class="boton-linea">Ver</button>
	</form>

	<p class="entrada">Del {fechaCorta(data.desde)} al {fechaCorta(data.hasta)}.</p>

	<ul class="numeros">
		<li class="ancho">
			<span class="rotulo">Canchas alquiladas</span>
			<strong class="marcador">{r.alquiladas}</strong>
			<small>{r.porLaWeb} por la web y {r.aMano} anotadas por ti</small>
		</li>
		<li>
			<span class="rotulo">Cobrado</span>
			<strong class="marcador">{soles(r.cobrado)}</strong>
			<small>De {soles(r.facturado)} que dejaron esas canchas</small>
		</li>
		<li class:atender={r.porCobrar > 0}>
			<span class="rotulo">Falta cobrar</span>
			<strong class="marcador">{soles(r.porCobrar)}</strong>
			<small>Saldo de canchas ya jugadas que nadie marcó como cobrado</small>
		</li>
		<li>
			<span class="rotulo">Adelantos por Yape</span>
			<strong class="marcador">{soles(r.adelantos)}</strong>
			<small>Lo que ya entró a tu celular por las reservas de la web</small>
		</li>
		<li>
			<span class="rotulo">No llegaron</span>
			<strong class="marcador">{r.faltas}</strong>
			<small>Reservas pagadas que nadie vino a jugar</small>
		</li>
		<li>
			<span class="rotulo">Se cayeron</span>
			<strong class="marcador">{r.caidas}</strong>
			<small>Horarios que pasaron sin confirmarse, rechazados o cancelados</small>
		</li>
	</ul>

	{#if r.alquiladas}
		<section class="tarjeta">
			<h2 class="marcador text-lg">A qué hora te alquilan</h2>
			<ul class="barras">
				{#each r.horas as h (h.valor)}
					<li>
						<span class="clave">{h.valor}</span>
						<span class="barra" style:--parte="{(h.cuantas / tope(r.horas)) * 100}%"></span>
						<span class="cuantas">{h.cuantas}</span>
					</li>
				{/each}
			</ul>
			<p class="nota">De la hora más pedida a la que menos. Es la hora en que empieza el partido.</p>
		</section>

		<section class="tarjeta">
			<h2 class="marcador text-lg">Qué días te alquilan</h2>
			<ul class="barras">
				{#each r.dias as d (d.valor)}
					<li>
						<span class="clave">{DIAS[Number(d.valor)]}</span>
						<span class="barra" style:--parte="{(d.cuantas / tope(r.dias)) * 100}%"></span>
						<span class="cuantas">{d.cuantas}</span>
					</li>
				{/each}
			</ul>
		</section>
	{:else}
		<p class="vacio">Entre esas fechas no se alquiló ninguna cancha.</p>
	{/if}
</div>

<style>
	.columna {
		display: grid;
		gap: 1rem;
		max-width: 44rem;
		margin-inline: auto;
	}
	.entrada {
		margin-top: 0.4rem;
		max-width: 56ch;
		color: var(--tenue);
		font-size: 0.95rem;
	}

	.rango {
		display: flex;
		align-items: end;
		flex-wrap: wrap;
		gap: 0.6rem;
	}
	.rango label {
		display: grid;
		gap: 0.2rem;
		font-size: 0.8rem;
		font-weight: 600;
		color: var(--tenue);
	}
	.rango input {
		padding: 0.45rem 0.55rem;
		border: 1px solid var(--linea);
		border-radius: 0.45rem;
		background: var(--superficie);
		font-size: 0.95rem;
	}
	.rango .boton-linea {
		width: auto;
		padding-inline: 1.2rem;
	}

	.numeros {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(13rem, 1fr));
		gap: 0.7rem;
	}
	.numeros li {
		display: grid;
		gap: 0.1rem;
		padding: 0.9rem 1rem;
		border: 1px solid var(--linea);
		border-radius: 0.75rem;
		background: var(--superficie);
	}
	/* El número grande de arriba manda: es el que resume el rango entero. */
	.ancho {
		grid-column: 1 / -1;
	}
	.ancho strong {
		font-size: 2.6rem;
	}
	.rotulo {
		font-size: 0.8rem;
		font-weight: 700;
		color: var(--tenue);
	}
	.numeros strong {
		font-size: 1.8rem;
		line-height: 1.1;
	}
	.numeros small {
		font-size: 0.78rem;
		color: var(--tenue);
	}
	/* Plata que todavía no entró: el único recuadro que pide hacer algo. */
	.atender {
		border-color: var(--color-sol);
		box-shadow: inset 4px 0 var(--color-sol);
	}

	.tarjeta {
		padding: 1rem;
		border: 1px solid var(--linea);
		border-radius: 0.75rem;
		background: var(--superficie);
	}
	.barras {
		display: grid;
		gap: 0.35rem;
		margin-top: 0.8rem;
	}
	.barras li {
		display: grid;
		grid-template-columns: 5.5rem 1fr 2rem;
		align-items: center;
		gap: 0.6rem;
		font-size: 0.85rem;
	}
	.barra {
		height: 0.85rem;
		border-radius: 0.2rem;
		background: linear-gradient(90deg, var(--color-sol) var(--parte), var(--linea) var(--parte));
	}
	.cuantas {
		font-weight: 700;
		text-align: right;
	}
	.nota {
		margin-top: 0.7rem;
		font-size: 0.8rem;
		color: var(--tenue);
	}
	.vacio {
		color: var(--tenue);
	}
</style>
