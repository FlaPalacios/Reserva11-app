<script lang="ts">
	import BotonGolpe from '#lib/BotonGolpe.svelte';
	import Icono from '#lib/Icono.svelte';
	import DiaWhatsapp from '#lib/landing/DiaWhatsapp.svelte';
	import FlujoReserva from '#lib/landing/FlujoReserva.svelte';
	import { alVerse, progreso, revelar } from '#lib/revelar.ts';
	import logo from '#lib/assets/logo.webp';
	import atardecer from '#lib/assets/cancha-atardecer.webp';
	import canchaNoche from '#lib/assets/cancha-noche.webp';
	import jugador from '#lib/assets/jugador.webp';
	import toko from '#lib/assets/toko-contacto.webp';
	import tokoCelular from '#lib/assets/toko-celular.webp';
	import pantallas from '#lib/assets/pantallas.webp';
	import { DIBUJO } from '#lib/dibujos.ts';
	import { TAMANO, TAMANOS } from '#lib/dominio/tamano.ts';
	import { CORREO, PROBAR, QUIERO, TELEFONO, TIKTOK } from '#lib/marca.ts';
	import { PLANES, PRUEBA_DIAS } from '#lib/planes.ts';

	// El intercambio de mensajes arranca cuando entra en pantalla, no al cargar la página:
	// si no, para cuando alguien baja hasta aquí ya terminó y nunca lo ve.
	let chatVisible = $state(false);

	// Los cuatro tamaños salen del mismo sitio que la aplicación, para que digan lo mismo.
	const tamanos = TAMANOS.map((t) => ({ ...TAMANO[t], ...DIBUJO[t] }));

	const dia = [
		{ hora: '11:40 p.m.', que: '"Hermano, ¿hay cancha mañana a las 8?"' },
		{ hora: '7:15 a.m.', que: 'Tres llamadas perdidas mientras barrías la cancha' },
		{ hora: 'Sábado, 6 p.m.', que: 'Dos equipos aparecen para el mismo horario' }
	];

	const pasos = [
		{
			titulo: 'Cargamos tu cancha',
			texto: 'Tus canchas, tus horarios y tus precios por franja, tal como los cobras hoy.'
		},
		{
			titulo: 'Pasas tu enlace',
			texto: 'En tu estado de WhatsApp, en la respuesta automática y pegado en tu local.'
		},
		{
			titulo: 'Confirmas los pagos',
			texto: 'Te llega el Yape, tocas confirmar y la boleta sale numerada sola.'
		}
	];

	const incluye = [
		{
			titulo: 'Horarios de verdad',
			texto: 'Lo que la web muestra libre está libre. Dos personas no pueden tomar el mismo horario.'
		},
		{
			titulo: 'Adelanto por Yape',
			texto: 'El horario se separa mientras llega el pago. Si no llega, se libera solo.'
		},
		{
			titulo: 'Boleta numerada',
			texto: 'Correlativa como la de papel, pero en un enlace que mandas por WhatsApp.'
		},
		{
			titulo: 'Panel para el que atiende',
			texto: 'Anota la reserva que entró por teléfono, bloquea por mantenimiento, alarga un partido.'
		},
		{
			titulo: 'Tu página con tu nombre',
			texto: 'Tu nombre, tu dirección y tu WhatsApp. No compartes vitrina con la cancha de al lado.'
		},
		{
			titulo: 'Sin instalar nada',
			texto: 'Ni tú ni tus jugadores bajan una aplicación. Todo se abre en el navegador.'
		}
	];

	const preguntas = [
		{
			p: '¿Y si ya uso WhatsApp?',
			r: 'Lo sigues usando igual. Te dejamos configurada la respuesta automática de WhatsApp Business para que mande tu enlace, incluso de madrugada.'
		},
		{
			p: '¿Quién cobra el adelanto?',
			r: 'Tú. El Yape llega a tu cuenta de siempre. Reserva11 no toca tu plata en ningún momento.'
		},
		{
			p: '¿Puedo cambiar mis precios?',
			r: 'Sí, desde tu panel y cuando quieras: los precios de cada franja y el adelanto que pides por Yape. El horario de atención nos lo pides por WhatsApp y lo cambiamos el mismo día.'
		},
		{
			p: '¿Qué pasa si alguien no llega?',
			r: 'Lo marcas en el panel, la cancha vuelve a quedar libre y el adelanto se queda contigo.'
		},
		{
			p: '¿Cómo me cobran a mí?',
			r: 'A fin de mes, y aparte. Eliges monto fijo o comisión, y la comisión solo cuenta las reservas de la web que llegaron a jugarse.'
		}
	];
</script>

<svelte:head>
	<title>Reserva11 - Tu cancha contesta sola</title>
	<meta
		name="description"
		content="La página de reservas de tu cancha de fútbol. Tus jugadores ven los horarios libres y separan el suyo, sin instalar nada."
	/>
</svelte:head>

<header class="cabecera">
	<div class="ancho barra">
		<a class="marca" href="/" aria-label="Reserva11, volver al inicio">
			<img src={logo} alt="Reserva11" width="480" height="138" />
		</a>
		<nav>
			<a href="/planes">Planes</a>
			<a href="/admin">Entrar</a>
			<a class="boton-sol compacto" href={QUIERO} target="_blank" rel="noopener">Escríbeme</a>
		</nav>
	</div>
	<div class="avance" use:progreso aria-hidden="true"></div>
</header>

<main>
	<section class="golpe" style:--foto="url({atardecer})">
		<div class="ancho golpe-grid">
			<div class="golpe-texto">
				<h1 class="marcador asoma">Deja de contestar WhatsApps. Tu cancha se reserva sola.</h1>
				<p class="bajada asoma" style:--turno="0.12s">
					Tus jugadores abren tu enlace, ven qué horarios te quedan libres y separan el suyo con un
					adelanto por Yape. Tú solo confirmas.
				</p>
				<div class="golpe-botones asoma" style:--turno="0.24s">
					<BotonGolpe href={PROBAR} nueva>Probar gratis {PRUEBA_DIAS} días</BotonGolpe>
					<BotonGolpe href="#como-funciona" tono="blanco">Ver cómo funciona</BotonGolpe>
				</div>
			</div>

			<!-- Toko enseñando los horarios libres: es lo primero que ve el dueño y es exactamente lo
				 que va a ver su jugador en el celular. -->
			<img
				class="toko-golpe asoma"
				style:--turno="0.1s"
				src={tokoCelular}
				alt=""
				width="760"
				height="983"
				fetchpriority="high"
			/>
		</div>

		<a class="sigue" href="#un-dia" aria-label="Seguir leyendo"></a>
	</section>

	<section id="un-dia" class="ancho bloque">
		<div class="dia-grid">
			<div class="dia-celular" use:revelar>
				<DiaWhatsapp />
			</div>
			<div use:revelar={120}>
				<h2 class="marcador">Un día cualquiera</h2>
				<ul class="dia">
					{#each dia as d (d.hora)}
						<li>
							<span class="hora">{d.hora}</span>
							<span>{d.que}</span>
						</li>
					{/each}
				</ul>
				<p class="remate">
					Las tres se arreglan con un enlace que tus jugadores puedan abrir a cualquier hora.
				</p>
			</div>
		</div>
	</section>

	<section id="como-funciona" class="franja-oscura con-noche" style:--foto="url({canchaNoche})">
		<div class="ancho bloque">
			<h2 class="marcador" use:revelar>Cómo funciona</h2>
			<ol class="pasos">
				{#each pasos as paso, i (paso.titulo)}
					<li use:revelar={i * 90}>
						<span class="numero marcador">{i + 1}</span>
						<div>
							<h3>{paso.titulo}</h3>
							<p>{paso.texto}</p>
						</div>
					</li>
				{/each}
			</ol>

			<div class="escena">
				<img class="jugador" src={jugador} alt="" width="620" height="930" loading="lazy" />
				<div>
					<!-- El segundo momento con movimiento: el mensaje que antes nadie contestaba. -->
					<div class="chat" class:visible={chatVisible} use:alVerse={() => (chatVisible = true)} aria-hidden="true">
						<p class="burbuja entra">¿Hay cancha mañana a las 8?</p>
						<p class="burbuja sale">
							Mira los horarios libres y separa el tuyo:<br /><span class="enlace"
								>reserva11.com/arena11</span
							>
						</p>
					</div>
					<p class="chat-pie">Tu respuesta automática de WhatsApp Business, a las 11:40 de la noche.</p>
				</div>
			</div>
		</div>
	</section>

	<section id="como-reserva" class="ancho bloque">
		<h2 class="marcador" use:revelar>Así reserva tu jugador</h2>
		<p class="entrada" use:revelar={80}>
			De los dos lados a la vez: lo que toca él en su celular y lo que te aparece a ti en el panel.
		</p>
		<FlujoReserva />
	</section>

	<section id="que-incluye" class="ancho bloque">
		<h2 class="marcador" use:revelar>Qué incluye</h2>
		<div class="incluye">
			{#each incluye as item, i (item.titulo)}
				<article use:revelar={i * 70}>
					<h3>{item.titulo}</h3>
					<p>{item.texto}</p>
				</article>
			{/each}
		</div>
	</section>

	<section id="tamanos" class="ancho bloque mitades">
		<div use:revelar>
			<h2 class="marcador">Sea cual sea tu cancha</h2>
			<p class="entrada">Cargas cada una con su tamaño y el jugador elige sabiendo cuál pisa.</p>
			<ul class="tamanos">
				{#each tamanos as t (t.nombre)}
					<li>
						<img src={t.src} alt="" width={t.ancho} height={t.alto} loading="lazy" />
						<span><strong>{t.nombre}</strong><small>{t.ideal}, {t.medidas}</small></span>
					</li>
				{/each}
			</ul>
		</div>
		<div use:revelar={120}>
			<h2 class="marcador">En la compu y en el celular</h2>
			<p class="entrada">
				Es una página web, no una aplicación. Tus jugadores abren el enlace y reservan desde donde
				estén, sin descargar ni crear cuenta. Tú entras al panel desde el mismo celular con el que
				contestas los mensajes.
			</p>
			<img class="pantallas" src={pantallas} alt="" width="900" height="600" loading="lazy" />
		</div>
	</section>

	<section id="precios" class="franja-oscura">
		<div class="ancho bloque">
			<h2 class="marcador" use:revelar>Planes</h2>
			<p class="entrada clara" use:revelar={60}>
				Empiezas con {PRUEBA_DIAS} días gratis, sin tarjeta. Si te sirve, eliges con cuál te quedas.
			</p>
			<div class="planes">
				{#each PLANES as plan, i (plan.nombre)}
					<article class="plan" class:destacado={plan.destacado} use:revelar={i * 110}>
						<h3>{plan.nombre}</h3>
						<p class="precio marcador">{plan.precio} <span>{plan.cada}</span></p>
						<p>{plan.que}</p>
						<p class="nota">{plan.nota}</p>
					</article>
				{/each}
			</div>
			<a class="ver-planes" href="/planes">Ver los planes al detalle</a>
		</div>
	</section>

	<section id="preguntas" class="ancho bloque">
		<h2 class="marcador">Preguntas</h2>
		<div class="preguntas">
			{#each preguntas as q (q.p)}
				<details>
					<summary>{q.p}</summary>
					<p>{q.r}</p>
				</details>
			{/each}
		</div>
	</section>

	<section id="contacto" class="cierre">
		<div class="ancho bloque cierre-grid" use:revelar>
			<div>
				<h2 class="marcador">Hablemos de tu cancha</h2>
				<p class="bajada">
					Escríbeme, me cuentas cómo alquilas hoy y te armo tu página con tus horarios y tus
					precios. Si no te sirve, no pagas nada.
				</p>
				<p class="cierre-boton">
					<BotonGolpe href={QUIERO} tono="noche" nueva>Escribir por WhatsApp</BotonGolpe>
				</p>
			</div>
			<img class="toko" src={toko} alt="" width="640" height="800" loading="lazy" />
		</div>
	</section>
</main>

<footer>
	<div class="ancho pie">
		<div>
			<img class="pie-logo" src={logo} alt="Reserva11" width="480" height="138" />
			<p class="pie-texto">
				La página de reservas de tu cancha. Hecha en Cusco, para canchas de Cusco.
			</p>
			<ul class="contacto">
				<li>
					<a href={QUIERO} target="_blank" rel="noopener">
						<Icono cual="whatsapp" /><span>{TELEFONO}</span>
					</a>
				</li>
				<li>
					<a href="mailto:{CORREO}">
						<Icono cual="correo" /><span>{CORREO}</span>
					</a>
				</li>
				<li>
					<a href="https://www.tiktok.com/{TIKTOK}" target="_blank" rel="noopener">
						<Icono cual="tiktok" /><span>{TIKTOK}</span>
					</a>
				</li>
			</ul>
		</div>

		<nav aria-label="Secciones de la página">
			<h2>Secciones</h2>
			<ul>
				<li><a href="#un-dia">Un día cualquiera</a></li>
				<li><a href="#como-funciona">Cómo funciona</a></li>
				<li><a href="#que-incluye">Qué incluye</a></li>
				<li><a href="#tamanos">Tamaños de cancha</a></li>
				<li><a href="/planes">Planes</a></li>
				<li><a href="/arena11">Cancha de ejemplo</a></li>
				<li><a href="/como-reservar">Cómo reserva un jugador</a></li>
				<li><a href="/admin">Entrar al panel</a></li>
			</ul>
		</nav>

		<nav aria-label="Preguntas frecuentes">
			<h2>Preguntas frecuentes</h2>
			<ul>
				{#each preguntas as q (q.p)}
					<li><a href="#preguntas">{q.p}</a></li>
				{/each}
			</ul>
		</nav>
	</div>

	<div class="ancho pie-raya">
		<p>Reserva11, Cusco. Reservas de canchas de fútbol.</p>
	</div>
</footer>

<style>
	/* Estas secciones traen su propio fondo oscuro, así que el contorno negro del foco no se ve. */
	.cabecera :focus-visible,
	.golpe :focus-visible,
	.franja-oscura :focus-visible,
	footer :focus-visible {
		outline-color: var(--color-sol);
	}
	.cierre :focus-visible {
		outline-color: var(--color-noche);
		outline-offset: 3px;
	}

	.ancho {
		width: 100%;
		max-width: 64rem;
		margin-inline: auto;
		padding-inline: 1rem;
	}
	.bloque {
		padding-block: 4.5rem;
	}
	/* En pantalla grande las secciones necesitan más aire para no leerse como una sola. */
	@media (min-width: 48rem) {
		.bloque {
			padding-block: 7rem;
		}
	}
	h2.marcador {
		font-size: clamp(1.9rem, 6.4vw, 2.75rem);
	}
	h3 {
		font-size: 1.08rem;
		font-weight: 700;
	}

	/* Cabecera */
	.cabecera {
		position: sticky;
		top: 0;
		z-index: 3;
		background: var(--color-noche);
		color: var(--color-niebla);
	}
	.barra {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: 1rem;
		padding-block: 0.6rem;
	}
	/* Cuánto de la página queda arriba. La acción `progreso` escribe --avance en cada scroll. */
	.avance {
		height: 3px;
		background: var(--color-sol);
		transform: scaleX(var(--avance, 0));
		transform-origin: left;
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
	/* En el celular el logo achica y el espacio entre botones se mide para que los tres entren en
	   375 px; con pantalla ancha se separan más. */
	.cabecera nav {
		display: flex;
		align-items: center;
		gap: 1.1rem;
	}
	@media (min-width: 40rem) {
		.cabecera nav {
			gap: 2rem;
		}
	}
	.cabecera nav a:not(.boton-sol) {
		padding-block: 0.5rem;
		font-size: 0.9rem;
		font-weight: 600;
	}
	.boton-sol.compacto {
		display: inline-block;
		width: auto;
		padding: 0.55rem 1rem;
		font-size: 0.9rem;
		white-space: nowrap;
	}

	/* Primer golpe */
	/* La primera pantalla entera, menos la cabecera, que se queda pegada arriba. Los 3.85rem son
	   lo que mide esa barra con su línea de avance, medido en el navegador: si cambia el alto del
	   logo, cambia aquí. */
	.golpe {
		position: relative;
		min-height: calc(100dvh - 3.85rem);
		display: grid;
		align-content: center;
		background-image:
			linear-gradient(170deg, color-mix(in srgb, var(--color-cafe) 72%, transparent) 0 45%, var(--color-noche) 94%),
			var(--foto);
		background-size: cover;
		background-position: 50% 42%;
		color: var(--color-niebla);
	}
	.golpe-grid {
		display: grid;
		gap: 1.25rem;
		padding-block: 1.5rem 3.5rem;
		justify-items: center;
		text-align: center;
	}
	h1 {
		font-size: clamp(1.95rem, 7.6vw, 3.6rem);
		max-width: 15ch;
	}
	.bajada {
		margin-top: 0.9rem;
		max-width: 46ch;
		font-size: 1.02rem;
		line-height: 1.5;
	}
	.golpe-botones {
		display: flex;
		flex-wrap: wrap;
		justify-content: center;
		gap: 0.7rem;
		margin-top: 1.4rem;
	}
	/* Se encoge con la pantalla para que el golpe entero quepa sin desplazar. */
	.toko-golpe {
		width: auto;
		height: auto;
		max-width: min(100%, 18rem);
		max-height: 34dvh;
	}
	/* La flecha dice que abajo sigue la página. Baja y sube sola, lo justo para notarla. */
	.sigue {
		position: absolute;
		bottom: 1.1rem;
		left: 50%;
		translate: -50% 0;
		width: 2.6rem;
		height: 2.6rem;
		display: grid;
		place-items: center;
		border-radius: 50%;
		border: 1px solid color-mix(in srgb, var(--color-niebla) 35%, transparent);
		animation: respirar 2.4s ease-in-out infinite;
	}
	.sigue::after {
		content: '';
		width: 0.7rem;
		height: 0.7rem;
		margin-top: -0.25rem;
		border-right: 2px solid var(--color-sol);
		border-bottom: 2px solid var(--color-sol);
		rotate: 45deg;
	}
	.sigue:hover {
		background: color-mix(in srgb, var(--color-niebla) 12%, transparent);
	}
	@keyframes respirar {
		0%,
		100% {
			transform: translateY(0);
		}
		50% {
			transform: translateY(0.4rem);
		}
	}

	/* Pantalla baja (un celular chico, o el navegador con la barra de pestañas abierta): el golpe
	   se encoge para que Toko y la flecha entren igual sin desplazar. */
	@media (max-height: 44rem) {
		h1 {
			font-size: 1.8rem;
		}
		.bajada {
			margin-top: 0.7rem;
			font-size: 0.95rem;
		}
		.golpe-grid {
			gap: 0.9rem;
			padding-block: 1rem 3rem;
		}
		.golpe-botones {
			margin-top: 1rem;
		}
		.toko-golpe {
			max-height: 27dvh;
		}
	}

	/* Entrada del primer golpe, al cargar la página */
	.asoma {
		animation: revelar 0.7s cubic-bezier(0.2, 0.65, 0.3, 1) var(--turno, 0s) backwards;
	}

	/* Un día cualquiera: el celular al costado de la lista */
	.dia-grid {
		display: grid;
		gap: 2.5rem;
		align-items: center;
	}
	@media (min-width: 48rem) {
		.dia-grid {
			grid-template-columns: 17rem minmax(0, 1fr);
			gap: 3.5rem;
		}
	}
	.dia-celular {
		justify-self: center;
	}
	.dia {
		margin-top: 1.5rem;
		border-top: 1px solid var(--linea);
	}
	.dia li {
		display: grid;
		grid-template-columns: 7.5rem 1fr;
		gap: 1rem;
		padding: 0.9rem 0;
		border-bottom: 1px solid var(--linea);
	}
	.dia .hora {
		font-weight: 700;
		color: var(--tenue);
		font-size: 0.9rem;
	}
	.remate {
		margin-top: 1.5rem;
		font-size: 1.1rem;
		font-weight: 600;
		max-width: 40ch;
	}

	/* Cómo funciona */
	.franja-oscura {
		background: linear-gradient(170deg, var(--color-cafe), var(--color-noche));
		color: var(--color-niebla);
	}
	.pasos {
		margin-top: 1.75rem;
		display: grid;
		gap: 1.5rem;
	}
	.pasos li {
		display: grid;
		grid-template-columns: 2.5rem 1fr;
		gap: 1rem;
		align-items: start;
	}
	.numero {
		font-size: 1.75rem;
		color: var(--color-sol);
		line-height: 1;
	}
	.pasos p {
		margin-top: 0.25rem;
		font-size: 1.05rem;
		opacity: 0.85;
	}

	/* La foto de la cancha de noche va debajo del degradé, solo para dar profundidad. */
	.con-noche {
		background-image:
			linear-gradient(170deg, color-mix(in srgb, var(--color-cafe) 88%, transparent), var(--color-noche) 85%),
			var(--foto);
		background-size: cover;
		background-position: 50% 100%;
	}

	/* El jugador mirando sus horarios, al lado del mensaje que se contesta solo */
	.escena {
		margin-top: 2.5rem;
		display: grid;
		gap: 1.25rem;
		justify-items: start;
		align-items: center;
	}
	@media (min-width: 42rem) {
		.escena {
			grid-template-columns: 15rem 1fr;
			gap: 2.25rem;
		}
	}
	.jugador {
		width: 100%;
		max-width: 15rem;
		height: auto;
	}
	.pantallas {
		width: 100%;
		max-width: 26rem;
		height: auto;
		margin-top: 1.5rem;
	}

	/* El mensaje que se contesta solo */
	.chat {
		margin-top: 0;
		max-width: 26rem;
		display: grid;
		gap: 0.6rem;
	}
	.burbuja {
		padding: 0.7rem 0.9rem;
		border-radius: 1rem;
		font-size: 0.95rem;
		opacity: 0;
	}
	.entra {
		justify-self: start;
		border-bottom-left-radius: 0.25rem;
		background: color-mix(in srgb, var(--color-niebla) 16%, transparent);
	}
	.sale {
		justify-self: end;
		border-bottom-right-radius: 0.25rem;
		background: var(--color-sol);
		color: var(--color-noche);
	}
	.chat.visible .burbuja {
		animation: asomar-burbuja 0.45s ease-out both;
	}
	.chat.visible .sale {
		animation-delay: 1.3s;
	}
	.enlace {
		font-weight: 700;
		text-decoration: underline;
	}
	.chat-pie {
		margin-top: 0.6rem;
		font-size: 0.8rem;
		opacity: 0.8;
	}
	@keyframes asomar-burbuja {
		from {
			opacity: 0;
			transform: translateY(0.5rem);
		}
		to {
			opacity: 1;
			transform: none;
		}
	}

	/* Qué incluye */
	.incluye {
		margin-top: 1.75rem;
		display: grid;
		gap: 1rem;
	}
	.incluye article {
		padding: 1.1rem 1.2rem;
		border-radius: 0.8rem;
		border: 1px solid transparent;
		border-left: 3px solid var(--linea);
		background: var(--color-blanco);
		transition:
			border-left-color 0.2s ease,
			transform 0.2s ease,
			box-shadow 0.2s ease;
	}
	.incluye article:hover {
		border-left-color: var(--color-sol);
		transform: translateY(-3px);
		box-shadow: 0 8px 22px color-mix(in srgb, var(--color-cafe) 12%, transparent);
	}
	.incluye p {
		margin-top: 0.3rem;
		font-size: 1.02rem;
		color: var(--tenue);
	}

	/* Tamaños */
	.entrada {
		margin-top: 0.75rem;
		max-width: 48ch;
		font-size: 1.08rem;
		color: var(--tenue);
	}
	/* En el celular, el dibujo al costado del nombre: tres canchas apiladas a tamaño grande
	   obligaban a hacer scroll por una sección que solo dice tres cosas. */
	/* Dos temas cortos que no merecen una sección entera cada uno. */
	.mitades {
		display: grid;
		gap: 2.5rem;
	}
	@media (min-width: 48rem) {
		.mitades {
			grid-template-columns: 1fr 1fr;
			gap: 3rem;
		}
	}
	.tamanos {
		margin-top: 1.25rem;
		display: grid;
		gap: 1.15rem;
	}
	.tamanos li {
		display: flex;
		align-items: center;
		gap: 1.1rem;
	}
	.tamanos img {
		width: 4.25rem;
		height: auto;
		flex: none;
		transition: transform 0.25s ease;
	}
	.tamanos li:hover img {
		transform: scale(1.08) rotate(-2deg);
	}
	.tamanos strong {
		display: block;
		font-size: 1.1rem;
	}
	.tamanos small {
		color: var(--tenue);
		font-size: 0.95rem;
	}

	/* Planes */
	.entrada.clara {
		color: color-mix(in srgb, var(--color-niebla) 85%, transparent);
	}
	.ver-planes {
		display: inline-block;
		margin-top: 1.5rem;
		font-weight: 700;
		text-decoration: underline;
		text-underline-offset: 4px;
		text-decoration-color: var(--color-sol);
	}
	.ver-planes:hover {
		color: var(--color-sol);
	}
	.planes {
		margin-top: 1.75rem;
		display: grid;
		gap: 1rem;
	}
	.plan {
		padding: 1.25rem;
		border-radius: 0.9rem;
		border: 1px solid color-mix(in srgb, var(--color-niebla) 22%, transparent);
		transition:
			transform 0.2s ease,
			border-color 0.2s ease;
	}
	.plan:hover {
		transform: translateY(-3px);
		border-color: var(--color-sol);
	}
	.plan.destacado {
		border-color: var(--color-sol);
	}
	.precio {
		margin: 0.4rem 0 0.75rem;
		font-size: 2.25rem;
		color: var(--color-sol);
	}
	.precio span {
		font-family: var(--font-sans);
		font-size: 0.95rem;
		font-weight: 600;
		color: var(--color-niebla);
	}
	.plan .nota {
		margin-top: 0.6rem;
		font-size: 0.85rem;
		opacity: 0.7;
	}

	/* Preguntas */
	.preguntas {
		margin-top: 1.25rem;
		border-top: 1px solid var(--linea);
	}
	.preguntas details {
		border-bottom: 1px solid var(--linea);
	}
	.preguntas summary {
		padding: 0.95rem 0.6rem;
		font-size: 1.05rem;
		font-weight: 700;
		cursor: pointer;
		border-radius: 0.4rem;
		transition: background 0.18s ease;
	}
	.preguntas summary:hover,
	.preguntas summary:focus-visible {
		background: var(--linea);
	}
	.preguntas p {
		padding-bottom: 1rem;
		max-width: 60ch;
		font-size: 1.02rem;
		color: var(--tenue);
	}

	/* Cierre */
	.cierre {
		overflow: hidden;
		background: var(--color-sol);
		color: var(--color-noche);
	}
	.cierre .bajada {
		opacity: 0.85;
	}
	.cierre-grid {
		display: grid;
		gap: 1.5rem;
		align-items: center;
	}
	@media (min-width: 48rem) {
		.cierre-grid {
			grid-template-columns: minmax(0, 1fr) 19rem;
			gap: 2.5rem;
		}
	}
	/* Toko entra desde abajo del bloque amarillo, como si se asomara al borde de la cancha. La
	   sombra detrás lo despega del fondo: su camiseta es del mismo amarillo. */
	.toko {
		width: 100%;
		max-width: 17rem;
		height: auto;
		justify-self: center;
		margin-bottom: -4.5rem;
		background: radial-gradient(
			closest-side,
			color-mix(in srgb, var(--color-cafe) 16%, transparent),
			transparent 85%
		);
	}
	.cierre-boton {
		margin-top: 1.5rem;
	}

	footer {
		background: var(--color-noche);
		color: var(--color-niebla);
		font-size: 0.85rem;
	}
	.pie {
		display: grid;
		gap: 2rem;
		padding-block: 2.5rem;
	}
	.pie-logo {
		width: 7.5rem;
		height: auto;
	}
	.pie-texto {
		margin-top: 0.7rem;
		max-width: 32ch;
		opacity: 0.75;
	}
	.contacto {
		display: grid;
		gap: 0.55rem;
		margin-top: 1.1rem;
	}
	.contacto a {
		display: flex;
		align-items: center;
		gap: 0.6rem;
		font-weight: 600;
	}
	.contacto :global(.logo) {
		width: 1.3rem;
		height: 1.3rem;
		background: var(--color-sol);
	}
	.pie h2 {
		font-size: 0.8rem;
		letter-spacing: 0.04em;
		font-weight: 700;
		opacity: 0.65;
	}
	.pie nav ul {
		display: grid;
		gap: 0.5rem;
		margin-top: 0.8rem;
	}
	.pie nav a:hover {
		text-decoration: underline;
	}
	.pie-raya {
		display: flex;
		flex-wrap: wrap;
		justify-content: space-between;
		gap: 0.4rem;
		padding-block: 1rem;
		border-top: 1px solid color-mix(in srgb, var(--color-niebla) 20%, transparent);
		font-size: 0.8rem;
		opacity: 0.7;
	}

	@media (min-width: 48rem) {
		.golpe-grid {
			grid-template-columns: 1.05fr 0.95fr;
			align-items: center;
			justify-items: start;
			text-align: left;
			gap: 2.5rem;
			padding-block: 2.5rem 4rem;
		}
		.golpe-botones {
			justify-content: start;
		}
		.bajada {
			font-size: 1.15rem;
		}
		.toko-golpe {
			max-width: 100%;
			max-height: 70dvh;
			justify-self: center;
		}
		.incluye {
			grid-template-columns: repeat(3, 1fr);
		}
		.planes {
			grid-template-columns: repeat(2, 1fr);
			max-width: 44rem;
		}
		.pasos {
			grid-template-columns: repeat(3, 1fr);
			gap: 2rem;
		}
		.barra img {
			width: 8.5rem;
		}
		.pie {
			grid-template-columns: 1.4fr 1fr 1.2fr;
			gap: 3rem;
		}
	}

	@media (prefers-reduced-motion: reduce) {
		.sigue,
		.asoma,
		.chat.visible .burbuja {
			animation: none;
		}
		.burbuja {
			opacity: 1;
		}
	}
</style>
