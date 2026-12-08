<script lang="ts">
	import Estado from '#lib/Estado.svelte';
	import Icono from '#lib/Icono.svelte';
	import { soles } from '#lib/dominio/precio.ts';
	import { fechaCorta, horaDe } from '#lib/dominio/tiempo.ts';
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();

	const totalHuecos = (dia: (typeof data.dias)[number]) =>
		dia.canchas.reduce((n, c) => n + c.huecos.length, 0);
</script>

<svelte:head>
	<title>Resumen - {data.complejo.nombre}</title>
</svelte:head>

<div class="columna">
	<header>
		<h1 class="marcador text-3xl">Hoy es {fechaCorta(data.ahora)}</h1>
		<p class="cifras">
			<span><strong class="marcador">{data.cuantosPorAtender}</strong> por atender</span>
			<span><strong class="marcador">{data.confirmadasHoy}</strong> confirmadas hoy</span>
			{#if data.delaWeb !== null}
				<span><strong class="marcador">{data.delaWeb}</strong> de la web este mes</span>
			{/if}
		</p>
	</header>

	<section class="caja">
		<div class="techo">
			<h2 class="marcador text-xl">Lo que tienes que atender</h2>
			{#if data.cuantosPorAtender}
				<a class="todas" href="/admin/reservas/historial">Ver las {data.cuantosPorAtender}</a>
			{/if}
		</div>

		{#if !data.porAtender.length}
			<p class="vacio">Nada pendiente. Cuando entre una reserva por la web, aparece aquí.</p>
		{:else}
			<ul class="pendientes">
				{#each data.porAtender as r (r.id)}
					<li>
						<a href="/admin/reserva/{r.id}">
							<span class="quien">
								<strong>{r.nombre}</strong>
								<small>{fechaCorta(r.inicio)}, {horaDe(r.inicio)} a {horaDe(r.fin)}</small>
								<!-- TODO: evaluar cambiarlo por la hora en que escribió el número de Yape. -->
								<small>Separó el {fechaCorta(r.creadaEn)}, {horaDe(r.creadaEn)}</small>
							</span>
							<span class="plata">
								<strong class="marcador">{soles(r.adelanto)}</strong>
								<Estado estado={r.estado} />
							</span>
						</a>
					</li>
				{/each}
			</ul>
		{/if}
	</section>

	<section class="caja">
		<div class="techo">
			<h2 class="marcador text-xl">Qué te queda libre</h2>
			<a class="todas" href="/admin/reservas/dia">Ver el día completo</a>
		</div>

		<div class="dias">
			{#each data.dias as d (d.fecha)}
				<article class="dia">
					<h3>
						{d.titulo}
						<small>{fechaCorta(d.fecha)}</small>
					</h3>
					{#if !totalHuecos(d)}
						<p class="vacio">
							{d.titulo === 'Hoy' ? 'Ya no queda nada libre hoy.' : 'Todo tomado.'}
						</p>
					{:else}
						<ul class="canchas">
							{#each d.canchas as c (c.nombre)}
								<li>
									<span class="nombre"><Icono cual="cancha" />{c.nombre}</span>
									{#if c.huecos.length}
										<span class="horas">
											{#each c.huecos as h (h.inicio)}
												<a class="hueco" href="/admin/reservas/dia?fecha={d.fecha}">
													{horaDe(h.inicio)} a {horaDe(h.fin)}
												</a>
											{/each}
										</span>
									{:else}
										<span class="lleno">Sin huecos</span>
									{/if}
								</li>
							{/each}
						</ul>
					{/if}
				</article>
			{/each}
		</div>
	</section>
</div>

<style>
	/* Pensado para computadora: una columna con ancho de lectura, no toda la pantalla. */
	.columna {
		display: grid;
		gap: 1.5rem;
		max-width: 54rem;
		margin-inline: auto;
	}
	.cifras {
		display: flex;
		flex-wrap: wrap;
		gap: 0.4rem 1.75rem;
		margin-top: 0.6rem;
		color: var(--tenue);
		font-size: 0.95rem;
	}
	.cifras strong {
		font-size: 1.35rem;
		color: var(--tinta);
		margin-right: 0.3rem;
	}

	.caja {
		padding: 1.1rem 1.25rem 1.25rem;
		border: 1px solid var(--linea);
		border-radius: 0.8rem;
		background: var(--superficie);
	}
	.techo {
		display: flex;
		align-items: baseline;
		justify-content: space-between;
		gap: 1rem;
		flex-wrap: wrap;
	}
	.todas {
		font-size: 0.85rem;
		font-weight: 600;
		text-decoration: underline;
		text-underline-offset: 3px;
	}
	.todas:hover {
		color: var(--tenue);
	}
	.vacio {
		margin-top: 0.7rem;
		color: var(--tenue);
		font-size: 0.95rem;
	}

	.pendientes {
		margin-top: 0.8rem;
		display: grid;
		gap: 0.4rem;
	}
	.pendientes a {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: 1rem;
		padding: 0.65rem 0.8rem;
		border-radius: 0.55rem;
		border-left: 3px solid var(--color-sol);
		background: var(--linea);
		transition: transform 0.16s ease;
	}
	.pendientes a:hover,
	.pendientes a:focus-visible {
		transform: translateX(3px);
	}
	.quien,
	.plata {
		display: grid;
		gap: 0.1rem;
	}
	.plata {
		justify-items: end;
		text-align: right;
	}
	.pendientes small {
		font-size: 0.78rem;
		color: var(--tenue);
	}
	.plata strong {
		font-size: 1.15rem;
	}

	.dias {
		margin-top: 0.9rem;
		display: grid;
		gap: 1.1rem;
	}
	@media (min-width: 52rem) {
		.dias {
			grid-template-columns: 1fr 1fr;
			gap: 1.5rem;
		}
	}
	.dia h3 {
		display: flex;
		align-items: baseline;
		gap: 0.5rem;
		padding-bottom: 0.4rem;
		border-bottom: 1px solid var(--linea);
		font-weight: 700;
	}
	.dia h3 small {
		font-weight: 400;
		font-size: 0.82rem;
		color: var(--tenue);
	}
	.canchas {
		display: grid;
		gap: 0.6rem;
		margin-top: 0.7rem;
	}
	.canchas li {
		display: grid;
		gap: 0.3rem;
	}
	.nombre {
		display: flex;
		align-items: center;
		gap: 0.4rem;
		font-size: 0.85rem;
		font-weight: 600;
		color: var(--tenue);
	}
	.horas {
		display: flex;
		flex-wrap: wrap;
		gap: 0.35rem;
	}
	.hueco {
		padding: 0.3rem 0.55rem;
		border-radius: 0.4rem;
		border: 1px solid var(--borde-celda);
		background: var(--bloque-fondo);
		font-size: 0.8rem;
		font-weight: 600;
		transition:
			background 0.16s ease,
			border-color 0.16s ease;
	}
	.hueco:hover,
	.hueco:focus-visible {
		background: var(--color-sol);
		color: var(--color-noche);
		border-color: var(--color-noche);
	}
	.lleno {
		font-size: 0.8rem;
		color: var(--tenue);
	}
</style>
