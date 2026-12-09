<script lang="ts">
	import Estado from '#lib/Estado.svelte';
	import Icono from '#lib/Icono.svelte';
	import { cubicOut } from 'svelte/easing';
	import { fly } from 'svelte/transition';
	import { franjasDelComplejo, resumenDeLaHora } from '#lib/dominio/huecos.ts';
	import { soles } from '#lib/dominio/precio.ts';
	import { ESTADO_TEXTO, type Estado as EstadoReserva } from '#lib/dominio/reserva.ts';
	import { bloquesEntre, bloquesOcupados, fechaCorta, horaDe, porHoras, sumarMinutos } from '#lib/dominio/tiempo.ts';
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();

	// Calendario de los próximos días: columnas por día, una fila por hora, del complejo entero.
	const cal = $derived(data.calendario);
	const activas = $derived(new Set(cal.canchas.map((c) => c.id)));
	const franjas = $derived(franjasDelComplejo(cal.reservas, activas));
	// Todos los días abren igual: las horas son las mismas para cada columna.
	const horas = $derived(
		porHoras(bloquesEntre(`${cal.dias[0]}T${cal.apertura}`, `${cal.dias[0]}T${cal.cierre}`)).map((par) =>
			par.map((b) => b.slice(11))
		)
	);
	function franja(dia: string, par: string[]) {
		const medias = par.map((h) => ({ h, estado: franjas.get(`${dia}T${h}`) ?? 'libre' }));
		const libre = medias.every((m) => m.estado === 'libre');
		const hora = libre ? null : resumenDeLaHora(cal.reservas, activas, par.map((h) => `${dia}T${h}`));
		return { medias, unida: medias.every((m) => m.estado === medias[0].estado), libre, hora };
	}

	// La hora tocada: qué tiene cada cancha en esos 60 minutos.
	let abierta = $state<{ dia: string; par: string[] } | null>(null);
	let hoja: HTMLElement | undefined = $state();
	$effect(() => {
		if (abierta) hoja?.focus();
	});
	const quieto = () => matchMedia('(prefers-reduced-motion: reduce)').matches;
	const enLaHora = $derived.by(() => {
		if (!abierta) return [];
		const { dia, par } = abierta;
		const bloques = par.map((h) => `${dia}T${h}`);
		return cal.canchas.map((c) => ({
			...c,
			reservas: cal.reservas.filter(
				(r) => r.canchaIds.includes(c.id) && bloquesOcupados(r.inicio, r.fin).some((b) => bloques.includes(b))
			)
		}));
	});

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
			<h2 class="marcador text-xl">Los próximos {cal.dias.length} días</h2>
			<a class="todas" href="/admin/reservas/semana">Ver la semana</a>
		</div>
		<p class="vacio">Una hora se pinta si al menos una cancha tiene algo. Toca una pintada para ver cuáles.</p>

		<ul class="leyenda" aria-label="Significado de los colores">
			{#each ['libre', 'confirmada', 'pendiente', 'bloqueo'] as e (e)}
				<li><i class="celda {e}"></i>{ESTADO_TEXTO[e]}</li>
			{/each}
		</ul>

		<div class="semana" style:--dias={cal.dias.length}>
			<div class="fila techo-cal">
				<span class="hora"></span>
				{#each cal.dias as dia, i (dia)}
					<span class="dia" data-col={i}>{i === 0 ? 'Hoy' : fechaCorta(dia)}</span>
				{/each}
			</div>
			{#each horas as par (par[0])}
				<div class="fila">
					<span class="hora">{par[0]}</span>
					{#each cal.dias as dia, i (dia)}
						{@const f = franja(dia, par)}
						<button
							type="button"
							data-col={i}
							class="celda {f.unida ? f.medias[0].estado : 'partida'}"
							class:abierta={abierta?.dia === dia && abierta.par[0] === par[0]}
							disabled={f.libre}
							aria-label="{fechaCorta(dia)}, {par[0]}: {f.libre ? 'libre' : f.medias.map((m) => ESTADO_TEXTO[m.estado] ?? m.estado).join(' y ')}"
							onclick={() => (abierta = { dia, par })}
						>
							{#if !f.unida}
								{#each f.medias as m, k (m.h)}<i class="mitad {m.estado} {k ? 'abajo' : 'arriba'}"></i>{/each}
							{/if}
							<!-- Con estados mezclados: un punto por cada estado que no pinta y cuántas canchas tienen algo. -->
							{#if f.hora && f.hora.estados.length > 1}
								<span class="mezcla" aria-hidden="true">
									{#each f.hora.estados.slice(1) as e (e)}<i class="punto {e}"></i>{/each}
									{f.hora.ocupadas}/{cal.canchas.length}
								</span>
							{/if}
						</button>
					{/each}
				</div>
			{/each}
		</div>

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

{#if abierta}
	<!-- Igual que la hoja de reserva de la página pública: sube desde abajo y se cierra con
		 "Cerrar", tocando fuera o con Esc. -->
	<!-- svelte-ignore a11y_no_noninteractive_element_to_interactive_role -->
	<div
		class="hoja fondo-cafe"
		data-hoja
		role="dialog"
		aria-label="Canchas a esa hora"
		tabindex="-1"
		bind:this={hoja}
		transition:fly={{ y: '100%', opacity: 1, duration: quieto() ? 0 : 300, easing: cubicOut }}
	>
		<div class="mx-auto max-w-xl">
			<div class="techo">
				<p class="marcador text-2xl">
					{fechaCorta(abierta.dia)}, {abierta.par[0]} a {horaDe(sumarMinutos(`${abierta.dia}T${abierta.par[0]}`, 60))}
				</p>
				<button type="button" class="cerrar" onclick={() => (abierta = null)}>Cerrar</button>
			</div>
			<p class="text-sm opacity-80">
				{enLaHora.filter((c) => !c.reservas.length).length} de {enLaHora.length} canchas libres a esa hora.
			</p>
			<ul class="ocupadas">
				{#each enLaHora.filter((c) => c.reservas.length) as c (c.id)}
					<li>
						<strong>{c.nombre}</strong>
						{#each c.reservas as r (r.id)}
							<a href="/admin/reserva/{r.id}">
								{horaDe(r.inicio)} a {horaDe(r.fin)}, {r.nombre ?? r.nota ?? 'Bloqueo'}
								<Estado estado={r.estado as EstadoReserva} pago={r} />
							</a>
						{/each}
					</li>
				{/each}
			</ul>
			<a class="boton-sol" href="/admin/reservas/dia?fecha={abierta.dia}">Abrir ese día en Reservas</a>
		</div>
	</div>
{/if}

<svelte:window
	onkeydown={(e) => e.key === 'Escape' && abierta && (abierta = null)}
	onpointerdown={(e) => {
		if (abierta && !(e.target as Element | null)?.closest('[data-hoja], .semana .celda:not(:disabled)')) abierta = null;
	}}
/>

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

	/* Calendario de los próximos días. Las celdas toman los colores de estado de layout.css. */
	.leyenda {
		display: flex;
		flex-wrap: wrap;
		gap: 0.3rem 1rem;
		margin-top: 0.7rem;
		font-size: 0.8rem;
	}
	.leyenda li {
		display: flex;
		align-items: center;
		gap: 0.35rem;
	}
	.leyenda .celda {
		width: 1rem;
		height: 1rem;
	}
	.semana {
		margin-top: 0.8rem;
	}
	.semana .fila {
		display: grid;
		grid-template-columns: 2.6rem repeat(var(--dias), minmax(0, 1fr));
		gap: 4px;
		margin-top: 4px;
	}
	.techo-cal {
		position: sticky;
		top: 0;
		z-index: 1;
		background: var(--superficie);
		font-size: 0.78rem;
		font-weight: 700;
		text-align: center;
	}
	.semana .hora {
		align-self: center;
		font-size: 0.75rem;
		color: var(--tenue);
	}
	.semana .celda {
		position: relative;
		height: max(var(--alto-celda), 2.6rem);
	}
	.semana .celda:not(:disabled) {
		cursor: pointer;
	}
	.mezcla {
		position: absolute;
		top: 0.2rem;
		right: 0.25rem;
		display: flex;
		align-items: center;
		gap: 0.15rem;
		padding: 0.05rem 0.3rem;
		border-radius: 1rem;
		background: color-mix(in srgb, var(--superficie) 88%, transparent);
		color: var(--tinta);
		font-size: 0.65rem;
		font-weight: 700;
		line-height: 1.2;
	}
	.punto {
		width: 0.45rem;
		height: 0.45rem;
		border-radius: 50%;
		background: var(--celda-confirmada);
	}
	.punto.pendiente {
		background: var(--celda-pendiente);
	}
	.punto.bloqueo {
		background: var(--celda-bloqueo);
	}
	.semana .celda.abierta {
		outline: 3px solid var(--color-sol);
		outline-offset: -3px;
	}
	/* En el celular caben tres días, como en el calendario del jugador. */
	@media (max-width: 40rem) {
		.semana {
			--dias: 3 !important;
		}
		.semana [data-col='3'],
		.semana [data-col='4'] {
			display: none;
		}
	}
	.hoja {
		position: fixed;
		inset: auto 0 0 0;
		z-index: 5;
		max-height: 85dvh;
		overflow-y: auto;
		padding: 1rem 1rem calc(1rem + env(safe-area-inset-bottom));
		border-radius: 1rem 1rem 0 0;
		box-shadow: 0 -10px 30px color-mix(in srgb, var(--color-noche) 30%, transparent);
	}
	.cerrar {
		font-size: 0.85rem;
		text-decoration: underline;
		padding: 0.25rem;
	}
	.ocupadas {
		display: grid;
		gap: 0.7rem;
		margin-block: 0.9rem 1rem;
	}
	.ocupadas li {
		display: grid;
		gap: 0.25rem;
		font-size: 0.9rem;
	}
	.ocupadas a {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: 0.6rem;
		text-decoration: underline;
		text-underline-offset: 3px;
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
