<script lang="ts">
	// shortcut: la cabecera y el pie están copiados en las tres páginas de Reserva11 (inicio,
	// planes y como-reservar). Al aparecer una cuarta, sacar el pie con las tres redes a su propio
	// componente.
	import BotonGolpe from '#lib/BotonGolpe.svelte';
	import Icono from '#lib/Icono.svelte';
	import logo from '#lib/assets/logo.webp';
	import tokoCelular from '#lib/assets/toko-celular.webp';
	import { CORREO, PROBAR, QUIERO, TELEFONO, TIKTOK, WHATSAPP } from '#lib/marca.ts';
	import { INCLUIDO, PLANES, PRUEBA_DIAS } from '#lib/planes.ts';
	import { revelar } from '#lib/revelar.ts';

	const DUDAS = [
		{
			p: `¿Qué pasa cuando terminan los ${PRUEBA_DIAS} días?`,
			r: 'Nada se apaga solo. Conversamos, me dices si te sirvió y eliges plan. Si no te sirvió, lo bajamos y no pagas nada.'
		},
		{
			p: '¿Me cobran por cada cancha?',
			r: 'No. El plan es por local: cargas las canchas que tengas, con sus tamaños y sus precios por franja.'
		},
		{
			p: '¿Reserva11 se queda con el adelanto?',
			r: 'En ningún momento. El Yape llega a tu cuenta de siempre y la plata nunca pasa por aquí.'
		},
		{
			p: '¿Puedo cambiar de plan después?',
			r: 'Sí, de un mes al otro. Si un mes tuviste pocas reservas, la comisión te sale más barata que el monto fijo.'
		}
	];
</script>

<svelte:head>
	<title>Planes de Reserva11 - Prueba gratis {PRUEBA_DIAS} días</title>
	<meta
		name="description"
		content="Monto fijo al mes o comisión solo por las reservas de la web que se jugaron. {PRUEBA_DIAS} días de prueba gratis, sin tarjeta."
	/>
</svelte:head>

<header class="cabecera">
	<div class="ancho barra">
		<a class="marca" href="/" aria-label="Reserva11, volver al inicio">
			<img src={logo} alt="Reserva11" width="480" height="138" />
		</a>
		<nav>
			<a href="/#como-funciona">Cómo funciona</a>
			<a href="/admin">Entrar</a>
		</nav>
	</div>
</header>

<main>
	<section class="franja-oscura">
		<div class="ancho bloque golpe">
			<div>
				<h1 class="marcador">Pruébalo {PRUEBA_DIAS} días. Después decides.</h1>
				<p class="bajada">
					Te armo tu página con tus canchas, tus horarios y tus precios, y la usas {PRUEBA_DIAS} días
					completos. Sin tarjeta, sin contrato y sin pagar nada por adelantado.
				</p>
				<p class="boton">
					<BotonGolpe href={PROBAR} nueva>Probar gratis</BotonGolpe>
				</p>
				<p class="letra-chica">Te contesto por WhatsApp y la cuenta queda lista el mismo día.</p>
			</div>
			<img src={tokoCelular} alt="" width="760" height="983" fetchpriority="high" />
		</div>
	</section>

	<section class="ancho bloque">
		<h2 class="marcador" use:revelar>Cuando te quedes, eliges uno</h2>
		<p class="entrada" use:revelar={60}>
			Los dos dan lo mismo: cambia solo cómo se paga. Puedes pasarte de uno al otro de un mes al
			siguiente.
		</p>
		<div class="planes">
			{#each PLANES as plan, i (plan.nombre)}
				<article class="plan" class:destacado={plan.destacado} use:revelar={i * 110}>
					{#if plan.sello}<p class="marca-plan">{plan.sello}</p>{/if}
					<h3>{plan.nombre}</h3>
					<p class="precio marcador">{plan.precio} <span>{plan.cada}</span></p>
					<p class="que">{plan.que}</p>
					<p class="nota">{plan.nota}</p>
				</article>
			{/each}
		</div>
		<p class="letra-chica oscura">
			Se paga a fin de mes y aparte. La comisión cuenta solo las reservas que entraron por la web y
			llegaron a jugarse: las que anotas tú a mano nunca se cobran.
		</p>
	</section>

	<section class="franja-clara">
		<div class="ancho bloque">
			<h2 class="marcador" use:revelar>Lo que entra en los dos</h2>
			<ul class="incluido">
				{#each INCLUIDO as cosa, i (cosa)}
					<li use:revelar={i * 60}><Icono cual="ojo" />{cosa}</li>
				{/each}
			</ul>
		</div>
	</section>

	<section class="ancho bloque">
		<h2 class="marcador">Antes de probar</h2>
		<div class="dudas">
			{#each DUDAS as d (d.p)}
				<details>
					<summary>{d.p}</summary>
					<p>{d.r}</p>
				</details>
			{/each}
		</div>
	</section>

	<section class="cierre">
		<div class="ancho bloque" use:revelar>
			<h2 class="marcador">Empieza esta semana</h2>
			<p class="bajada">
				Me escribes, me cuentas cómo alquilas hoy y te dejo la página andando con tus horarios.
			</p>
			<p class="boton">
				<BotonGolpe href={PROBAR} tono="noche" nueva>Probar gratis {PRUEBA_DIAS} días</BotonGolpe>
			</p>
		</div>
	</section>
</main>

<footer class="fondo-cafe">
	<div class="ancho pie">
		<p class="pie-texto">
			Reserva11 le arma su página de reservas a las canchas de fútbol de Cusco.
			<a href={QUIERO} target="_blank" rel="noopener">Escríbeme</a> y la vemos.
		</p>
		<ul class="redes">
			<li>
				<a href="https://wa.me/{WHATSAPP}" target="_blank" rel="noopener">
					<Icono cual="whatsapp" /><span>{TELEFONO}</span>
				</a>
			</li>
			<li><a href="mailto:{CORREO}"><Icono cual="correo" /><span>{CORREO}</span></a></li>
			<li>
				<a href="https://www.tiktok.com/{TIKTOK}" target="_blank" rel="noopener">
					<Icono cual="tiktok" /><span>{TIKTOK}</span>
				</a>
			</li>
		</ul>
	</div>
</footer>

<style>
	.ancho {
		width: 100%;
		max-width: 64rem;
		margin-inline: auto;
		padding-inline: 1rem;
	}
	.bloque {
		padding-block: 3.5rem;
	}
	@media (min-width: 48rem) {
		.bloque {
			padding-block: 5.5rem;
		}
	}
	h2.marcador {
		font-size: clamp(1.7rem, 5.6vw, 2.4rem);
	}
	h3 {
		font-size: 1.1rem;
		font-weight: 700;
	}

	.cabecera {
		position: sticky;
		top: 0;
		z-index: 3;
		background: var(--color-noche);
		color: var(--color-niebla);
	}
	.cabecera :focus-visible,
	.franja-oscura :focus-visible,
	footer :focus-visible {
		outline-color: var(--color-sol);
	}
	.barra {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: 1rem;
		padding-block: 0.6rem;
	}
	.marca {
		display: block;
		line-height: 0;
	}
	.barra img {
		width: 7.5rem;
		height: auto;
	}
	.cabecera nav {
		display: flex;
		gap: 1rem;
		font-size: 0.9rem;
		font-weight: 600;
	}
	.cabecera nav a:hover {
		color: var(--color-sol);
	}

	.franja-oscura {
		background: linear-gradient(170deg, var(--color-cafe), var(--color-noche));
		color: var(--color-niebla);
	}
	.golpe {
		display: grid;
		gap: 2rem;
		align-items: center;
	}
	@media (min-width: 46rem) {
		.golpe {
			grid-template-columns: 1.1fr 0.9fr;
			gap: 3rem;
		}
	}
	.golpe img {
		width: 100%;
		max-width: 17rem;
		height: auto;
		justify-self: center;
	}
	h1 {
		font-size: clamp(2rem, 7.4vw, 3.2rem);
		max-width: 16ch;
	}
	.bajada {
		margin-top: 1rem;
		max-width: 48ch;
		font-size: 1.05rem;
		line-height: 1.55;
	}
	.boton {
		margin-top: 1.5rem;
	}
	/* 0.85 es lo mínimo que pasa 4.5 de contraste sobre este degradé. Medido. */
	.letra-chica {
		margin-top: 0.9rem;
		font-size: 0.88rem;
		opacity: 0.85;
	}
	.letra-chica.oscura {
		max-width: 60ch;
		opacity: 1;
		color: var(--tenue);
	}

	.entrada {
		margin-top: 0.75rem;
		max-width: 52ch;
		font-size: 1.05rem;
		color: var(--tenue);
	}
	.planes {
		margin-top: 2rem;
		display: grid;
		gap: 1.25rem;
	}
	@media (min-width: 42rem) {
		.planes {
			grid-template-columns: 1fr 1fr;
			max-width: 46rem;
		}
	}
	.plan {
		position: relative;
		padding: 1.5rem 1.4rem;
		border: 1px solid var(--linea);
		border-radius: 0.9rem;
		background: var(--color-blanco);
		transition:
			transform 0.2s ease,
			border-color 0.2s ease;
	}
	.plan:hover {
		transform: translateY(-3px);
		border-color: var(--color-sol);
	}
	.plan.destacado {
		border-color: var(--color-noche);
	}
	.marca-plan {
		position: absolute;
		top: -0.7rem;
		left: 1.2rem;
		padding: 0.15rem 0.6rem;
		border-radius: 1rem;
		background: var(--color-sol);
		font-size: 0.72rem;
		font-weight: 700;
	}
	.precio {
		margin: 0.5rem 0 0.85rem;
		font-size: 2.4rem;
	}
	.precio span {
		font-family: var(--font-sans);
		font-size: 0.95rem;
		font-weight: 600;
		color: var(--tenue);
	}
	.que {
		color: var(--tenue);
	}
	.plan .nota {
		margin-top: 0.7rem;
		font-size: 0.85rem;
		color: var(--tenue);
	}

	.franja-clara {
		background: var(--color-blanco);
	}
	.incluido {
		margin-top: 1.5rem;
		display: grid;
		gap: 0.9rem;
	}
	@media (min-width: 42rem) {
		.incluido {
			grid-template-columns: 1fr 1fr;
			gap: 1rem 2.5rem;
		}
	}
	.incluido li {
		display: flex;
		align-items: start;
		gap: 0.7rem;
		max-width: 40ch;
	}
	.incluido :global(svg) {
		flex: none;
		margin-top: 0.2rem;
		color: var(--color-cafe);
	}

	.dudas {
		margin-top: 1.25rem;
		border-top: 1px solid var(--linea);
	}
	.dudas details {
		border-bottom: 1px solid var(--linea);
	}
	.dudas summary {
		padding: 0.95rem 0.6rem;
		font-size: 1.02rem;
		font-weight: 700;
		cursor: pointer;
		border-radius: 0.4rem;
	}
	.dudas summary:hover,
	.dudas summary:focus-visible {
		background: var(--linea);
	}
	.dudas p {
		padding: 0 0.6rem 1rem;
		max-width: 60ch;
		color: var(--tenue);
	}

	.cierre {
		background: var(--color-sol);
		color: var(--color-noche);
	}
	.cierre .bajada {
		opacity: 0.85;
	}
	.cierre :focus-visible {
		outline-color: var(--color-noche);
		outline-offset: 3px;
	}

	footer {
		background: var(--color-noche);
		color: var(--color-niebla);
		font-size: 0.85rem;
	}
	.pie {
		display: grid;
		gap: 1.25rem;
		padding-block: 2.25rem;
	}
	@media (min-width: 46rem) {
		.pie {
			grid-template-columns: 1.4fr 1fr;
			align-items: start;
			gap: 2.5rem;
		}
	}
	.pie-texto {
		max-width: 40ch;
		opacity: 0.8;
	}
	.pie-texto a {
		font-weight: 700;
		text-decoration: underline;
	}
	.redes {
		display: grid;
		gap: 0.55rem;
	}
	.redes a {
		display: flex;
		align-items: center;
		gap: 0.6rem;
		font-weight: 600;
	}
	.redes :global(.logo) {
		width: 1.3rem;
		height: 1.3rem;
		background: var(--color-sol);
	}
</style>
