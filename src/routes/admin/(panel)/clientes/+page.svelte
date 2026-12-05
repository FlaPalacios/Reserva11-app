<script lang="ts">
	import Icono from '#lib/Icono.svelte';
	import { soles } from '#lib/dominio/precio.ts';
	import { telefonoBonito } from '#lib/dominio/telefono.ts';
	import { fechaCorta } from '#lib/dominio/tiempo.ts';
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();

	const saludo = (nombre: string | null) =>
		`Hola${nombre ? ` ${nombre}` : ''}, te escribo de ${data.complejo.nombre}.`;
</script>

<svelte:head>
	<title>Clientes - {data.complejo.nombre}</title>
</svelte:head>

<div class="columna">
	<header>
		<h1 class="marcador text-2xl">Clientes</h1>
		<p class="entrada">
			Quiénes alquilan tu cancha, juntados por su celular. El nombre que ves es el último que
			dejaron al reservar.
		</p>
	</header>

	<form class="buscador" data-sveltekit-keepfocus>
		<label>
			Buscar por nombre o celular
			<input class="claro" name="busca" value={data.busca} placeholder="Rosa o 960651744" />
		</label>
		<button class="boton-linea">Buscar</button>
		{#if data.busca}<a class="limpiar" href="/admin/clientes">Ver todos</a>{/if}
	</form>

	{#if !data.clientes.length}
		<p class="vacio">
			{data.busca
				? 'Ningún cliente con ese nombre ni ese celular.'
				: 'Todavía nadie reservó con su celular en esta cancha.'}
		</p>
	{/if}

	{#each data.clientes as c (c.telefono)}
		<article class="tarjeta">
			<div class="cabeza">
				<div>
					<p class="nombre marcador text-lg">{c.nombre ?? 'Sin nombre'}</p>
					<p class="celular">{telefonoBonito(c.telefono)}</p>
				</div>
				<a
					class="boton-linea"
					href="https://wa.me/51{c.telefono}?text={encodeURIComponent(saludo(c.nombre))}"
					target="_blank"
					rel="noopener"
				>
					<Icono cual="whatsapp" />Escribir
				</a>
			</div>

			<dl class="datos">
				<div>
					<!-- Alquiladas y no jugadas: la que tiene para el martes ya está pagada y cuenta. -->
					<dt>Canchas alquiladas</dt>
					<dd>{c.alquiladas}</dd>
				</div>
				<div>
					<dt>Última fecha</dt>
					<dd>{c.ultima ? fechaCorta(c.ultima) : 'Ninguna'}</dd>
				</div>
				<div>
					<dt>Pagó en total</dt>
					<dd>{soles(c.pagado)}</dd>
				</div>
				<div>
					<dt>No llegó</dt>
					<dd>{c.faltas}</dd>
				</div>
			</dl>

			{#if c.porJugar}
				<p class="nota">
					Tiene {c.porJugar === 1 ? 'una cancha reservada' : `${c.porJugar} canchas reservadas`} para los
					próximos días.
				</p>
			{/if}
			{#if c.caidas}
				<p class="nota">
					{c.caidas === 1
						? 'Una reserva suya no llegó a jugarse'
						: `${c.caidas} reservas suyas no llegaron a jugarse`}: la canceló, no pagó a tiempo o no
					le aprobaste el Yape.
				</p>
			{/if}
		</article>
	{/each}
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

	.buscador {
		display: flex;
		align-items: end;
		flex-wrap: wrap;
		gap: 0.6rem;
	}
	.buscador label {
		display: grid;
		gap: 0.2rem;
		flex: 1 1 16rem;
		font-size: 0.8rem;
		font-weight: 600;
		color: var(--tenue);
	}
	.buscador .boton-linea {
		width: auto;
		padding-inline: 1.2rem;
	}
	.limpiar {
		padding-bottom: 0.6rem;
		font-size: 0.85rem;
		text-decoration: underline;
	}

	.tarjeta {
		padding: 1rem;
		border: 1px solid var(--linea);
		border-radius: 0.75rem;
		background: var(--superficie);
	}
	.cabeza {
		display: flex;
		align-items: start;
		justify-content: space-between;
		flex-wrap: wrap;
		gap: 0.7rem;
	}
	.cabeza .boton-linea {
		display: inline-flex;
		align-items: center;
		gap: 0.4rem;
	}
	.celular {
		font-size: 0.9rem;
		color: var(--tenue);
		font-variant-numeric: tabular-nums;
	}
	.datos {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(7rem, 1fr));
		gap: 0.6rem;
		margin-top: 0.9rem;
		padding-top: 0.8rem;
		border-top: 1px solid var(--linea);
	}
	.datos dt {
		font-size: 0.75rem;
		color: var(--tenue);
	}
	.datos dd {
		font-size: 1.1rem;
		font-weight: 700;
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
