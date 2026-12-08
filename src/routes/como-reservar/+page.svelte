<script lang="ts">
	import Icono from '#lib/Icono.svelte';
	import logo from '#lib/assets/logo.webp';
	import FlujoReserva from '#lib/landing/FlujoReserva.svelte';
	import { CORREO, TELEFONO, TIKTOK, WHATSAPP } from '#lib/marca.ts';
	import { revelar } from '#lib/revelar.ts';

	// Las dudas que llegan al WhatsApp de la cancha, contestadas de una vez.
	const DUDAS = [
		{
			p: '¿Tengo que bajar una aplicación?',
			r: 'No. La página de la cancha se abre en el navegador de tu celular, igual que cualquier otra página.'
		},
		{
			p: '¿Me tengo que crear una cuenta?',
			r: 'Tampoco. Pones tu nombre y tu celular cuando separas el horario, y nada más.'
		},
		{
			p: '¿Por qué me piden un adelanto?',
			r: 'Para que el horario quede apartado y nadie más lo tome. El resto lo pagas en la cancha cuando llegas a jugar.'
		},
		{
			p: '¿A quién le yapeo?',
			r: 'A la cancha, al número que sale en su página. Reserva11 no recibe tu plata en ningún momento.'
		},
		{
			p: 'Yapeé pero no me confirman todavía',
			r: 'Tu horario queda guardado mientras la cancha revisa el pago en su aplicación de Yape. Cuando confirma, tu página de reserva pasa a ser tu boleta.'
		},
		{
			p: 'Ya no puedo ir, ¿cómo cancelo?',
			r: 'Escríbele por WhatsApp a la cancha. El adelanto y las devoluciones los maneja cada cancha con sus propias reglas.'
		}
	];
</script>

<svelte:head>
	<title>Cómo reservar tu cancha - Reserva11</title>
	<meta
		name="description"
		content="Cómo separar tu horario de cancha de fútbol desde el celular: eliges la hora, dejas tu nombre, yapeas el adelanto y te llega tu boleta."
	/>
</svelte:head>

<header class="cabecera">
	<div class="ancho barra">
		<a class="marca" href="/" aria-label="Reserva11, volver al inicio">
			<img src={logo} alt="Reserva11" width="480" height="138" />
		</a>
		<a class="boton-linea" href="/arena11">Ver una cancha de ejemplo</a>
	</div>
</header>

<main>
	<section class="ancho bloque golpe">
		<h1 class="marcador" use:revelar>Reservar toma menos que mandar un mensaje</h1>
		<p class="bajada" use:revelar={90}>
			No se baja nada ni se crea una cuenta. Abres el enlace de la cancha, eliges tu hora, dejas tu
			nombre y yapeas el adelanto. El resto lo pagas cuando llegas a jugar.
		</p>
	</section>

	<section class="ancho bloque">
		<h2 class="marcador" use:revelar>Paso a paso</h2>
		<p class="entrada" use:revelar={80}>
			Esto es lo que vas a ver en tu celular, y lo que ve la cancha del otro lado.
		</p>
		<FlujoReserva />
	</section>

	<section class="franja-oscura">
		<div class="ancho bloque">
			<h2 class="marcador" use:revelar>Lo que te queda después</h2>
			<ul class="despues">
				<li use:revelar>
					<strong>Tu enlace de reserva</strong>
					<span>
						Te queda abierto en el celular con tu código. Ahí ves la cancha, la hora, cuánto
						adelantaste y cuánto te falta pagar.
					</span>
				</li>
				<li use:revelar={80}>
					<strong>Tu boleta</strong>
					<span>
						Cuando la cancha confirma tu pago, ese mismo enlace se vuelve tu boleta numerada. La
						puedes guardar como imagen y mandarla al grupo.
					</span>
				</li>
				<li use:revelar={160}>
					<strong>El WhatsApp de la cancha</strong>
					<span>
						Para cualquier cambio escribes directo al dueño. Reserva11 no se mete entre tú y la
						cancha.
					</span>
				</li>
			</ul>
		</div>
	</section>

	<section class="ancho bloque">
		<h2 class="marcador" use:revelar>Dudas que siempre llegan</h2>
		<div class="dudas">
			{#each DUDAS as d (d.p)}
				<details>
					<summary>{d.p}</summary>
					<p>{d.r}</p>
				</details>
			{/each}
		</div>
	</section>
</main>

<footer class="fondo-cafe">
	<div class="ancho pie">
		<p class="pie-texto">
			Reserva11 le arma su página de reservas a las canchas de fútbol de Cusco. Si tienes una
			cancha, escríbeme.
		</p>
		<ul class="redes">
			<li>
				<a href="https://wa.me/{WHATSAPP}" target="_blank" rel="noopener">
					<Icono cual="whatsapp" /><span>{TELEFONO}</span>
				</a>
			</li>
			<li>
				<a href="mailto:{CORREO}"><Icono cual="correo" /><span>{CORREO}</span></a>
			</li>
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
		padding-block: 4rem;
	}
	@media (min-width: 48rem) {
		.bloque {
			padding-block: 6rem;
		}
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
		transition: transform 0.2s ease;
	}
	.marca:hover {
		transform: scale(1.04);
	}
	.barra img {
		width: 7.5rem;
		height: auto;
	}
	@media (min-width: 30rem) {
		.barra img {
			width: 9.5rem;
		}
	}

	.golpe {
		padding-block: 3rem 2rem;
	}
	h1 {
		font-size: clamp(2rem, 7vw, 3.2rem);
		max-width: 18ch;
	}
	.bajada {
		margin-top: 1rem;
		max-width: 52ch;
		font-size: 1.05rem;
		line-height: 1.55;
		color: var(--tenue);
	}
	h2.marcador {
		font-size: clamp(1.6rem, 5vw, 2.25rem);
	}
	.entrada {
		margin-top: 0.7rem;
		max-width: 52ch;
		color: var(--tenue);
	}

	.franja-oscura {
		background: linear-gradient(170deg, var(--color-cafe), var(--color-noche));
		color: var(--color-niebla);
	}
	.despues {
		display: grid;
		gap: 1rem;
		margin-top: 1.75rem;
	}
	@media (min-width: 46rem) {
		.despues {
			grid-template-columns: repeat(3, 1fr);
			gap: 1.5rem;
		}
	}
	.despues li {
		padding: 1.1rem 1.2rem;
		border-radius: 0.8rem;
		border: 1px solid color-mix(in srgb, var(--color-niebla) 22%, transparent);
		transition:
			border-color 0.2s ease,
			transform 0.2s ease;
	}
	.despues li:hover {
		border-color: var(--color-sol);
		transform: translateY(-3px);
	}
	.despues strong {
		display: block;
		margin-bottom: 0.3rem;
	}
	.despues span {
		font-size: 0.92rem;
		opacity: 0.85;
	}

	.dudas {
		margin-top: 1.25rem;
		border-top: 1px solid var(--linea);
	}
	.dudas details {
		border-bottom: 1px solid var(--linea);
	}
	.dudas summary {
		padding: 0.9rem 0.6rem;
		border-radius: 0.4rem;
		font-weight: 700;
		cursor: pointer;
		transition: background 0.18s ease;
	}
	.dudas summary:hover,
	.dudas summary:focus-visible {
		background: var(--linea);
	}
	.dudas p {
		padding: 0 0.6rem 1rem;
		max-width: 62ch;
		color: var(--tenue);
	}

	footer {
		padding-block: 2.25rem;
	}
	.pie {
		display: grid;
		gap: 1.25rem;
	}
	@media (min-width: 46rem) {
		.pie {
			grid-template-columns: 1.5fr 1fr;
			align-items: start;
		}
	}
	.pie-texto {
		max-width: 44ch;
		font-size: 0.9rem;
		opacity: 0.85;
	}
	.redes {
		display: grid;
		gap: 0.5rem;
		font-size: 0.9rem;
	}
	.redes a {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		transition: opacity 0.16s ease;
	}
	.redes a:hover {
		opacity: 0.75;
	}
</style>
