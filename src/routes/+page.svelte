<script lang="ts">
	import Icono from '#lib/Icono.svelte';
	import DiaWhatsapp from '#lib/landing/DiaWhatsapp.svelte';
	import FlujoReserva from '#lib/landing/FlujoReserva.svelte';
	import { alVerse, progreso, revelar } from '#lib/revelar.ts';
	import logo from '#lib/assets/logo.webp';
	import atardecer from '#lib/assets/cancha-atardecer.webp';
	import canchaNoche from '#lib/assets/cancha-noche.webp';
	import jugador from '#lib/assets/jugador.webp';
	import toko from '#lib/assets/toko-contacto.webp';
	import pantallas from '#lib/assets/pantallas.webp';
	import { DIBUJO } from '#lib/dibujos.ts';
	import { TAMANO, TAMANOS } from '#lib/dominio/tamano.ts';

	// El intercambio de mensajes arranca cuando entra en pantalla, no al cargar la página:
	// si no, para cuando alguien baja hasta aquí ya terminó y nunca lo ve.
	let chatVisible = $state(false);

	const WHATSAPP = '51960651744';
	const escribir = (texto: string) => `https://wa.me/${WHATSAPP}?text=${encodeURIComponent(texto)}`;
	const QUIERO = escribir('Hola, tengo una cancha y quiero mi página en Reserva11.');

	// La cuadrícula del primer golpe. Cada celda lleva su retraso; el CSS hace el resto.
	const VIVAS = [
		{ fila: 2, col: 1, retraso: 0.6 },
		{ fila: 3, col: 3, retraso: 1.4 },
		{ fila: 4, col: 2, retraso: 3.6 }
	];
	const PENDIENTE = { fila: 3, col: 4, retraso: 2.2 };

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
			r: 'Nos escribes y los cambiamos el mismo día, igual que los horarios y el adelanto que pides. El panel para cambiarlos tú mismo está en camino.'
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
				<h1 class="marcador asoma">Tu cancha contesta sola</h1>
				<p class="bajada asoma" style:--turno="0.12s">
					Tus jugadores entran a tu enlace, ven qué horarios quedan libres, separan el suyo y te
					mandan el Yape. Tú solo confirmas desde el celular.
				</p>
				<a class="boton-sol asoma" style:--turno="0.24s" href={QUIERO} target="_blank" rel="noopener">
					Quiero mi página
				</a>
			</div>

			<!-- La cuadrícula es la pantalla que compra el dueño: aquí se llena sola para que la vea. -->
			<div class="demo" aria-hidden="true">
				<div class="demo-techo">
					<span>Hoy</span>
					<span>Arena 11</span>
				</div>
				<div class="rejilla">
					{#each Array(24) as _, i (i)}
						<i class="hueco"></i>
					{/each}
					{#each VIVAS as c (c.col + '-' + c.fila)}
						<i
							class="hueco tomado"
							style:grid-area="{c.fila} / {c.col}"
							style:animation-delay="{c.retraso}s"
						></i>
					{/each}
					<i
						class="hueco porConfirmar"
						style:grid-area="{PENDIENTE.fila} / {PENDIENTE.col}"
						style:animation-delay="{PENDIENTE.retraso}s"
					></i>
				</div>
				<p class="demo-pie">Boleta 000886</p>
			</div>
		</div>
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
						<span><strong>{t.nombre}</strong><small>{t.ideal}</small></span>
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
			<h2 class="marcador" use:revelar>Cuánto cuesta</h2>
			<div class="planes">
				<article class="plan destacado" use:revelar>
					<h3>Monto fijo</h3>
					<p class="precio marcador">S/ 70 <span>al mes</span></p>
					<p>Todas las reservas que entren por la web, sin comisión por ninguna.</p>
					<p class="nota">Conviene desde unas quince reservas al mes.</p>
				</article>
				<article class="plan" use:revelar={110}>
					<h3>Comisión</h3>
					<p class="precio marcador">10% <span>por reserva</span></p>
					<p>Solo sobre las reservas de la web que llegaron a jugarse. Las que anotas tú no se cobran.</p>
					<p class="nota">Para canchas que recién empiezan.</p>
				</article>
			</div>
			<p class="letra-chica">
				El piloto es gratis. Pagas recién cuando decidas quedarte, y eliges el plan que te convenga.
			</p>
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
				<a class="boton-sol" href={QUIERO} target="_blank" rel="noopener">Escribir por WhatsApp</a>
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
						<Icono cual="whatsapp" /><span>960 651 744</span>
					</a>
				</li>
				<li>
					<a href="mailto:hola@reserva11.com">
						<Icono cual="correo" /><span>hola@reserva11.com</span>
					</a>
				</li>
				<li>
					<a href="https://www.tiktok.com/@reserva11.pe" target="_blank" rel="noopener">
						<Icono cual="tiktok" /><span>@reserva11.pe</span>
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
				<li><a href="#precios">Cuánto cuesta</a></li>
				<li><a href="/totogol">Cancha de ejemplo</a></li>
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
	.cabecera nav {
		display: flex;
		align-items: center;
		gap: 0.75rem;
	}
	.cabecera nav a:first-child {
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
	.golpe {
		background-image:
			linear-gradient(170deg, color-mix(in srgb, var(--color-cafe) 72%, transparent) 0 45%, var(--color-noche) 94%),
			var(--foto);
		background-size: cover;
		background-position: 50% 42%;
		color: var(--color-niebla);
	}
	.golpe-grid {
		display: grid;
		gap: 2.5rem;
		padding-block: 3rem 3.5rem;
	}
	h1 {
		font-size: clamp(2.5rem, 11vw, 4rem);
		max-width: 11ch;
	}
	.bajada {
		margin-top: 1rem;
		max-width: 46ch;
		font-size: 1.15rem;
		line-height: 1.55;
	}
	.golpe .boton-sol {
		margin-top: 1.5rem;
		max-width: 22rem;
	}
	/* 0.85 es lo mínimo que pasa 4.5 de contraste sobre la parte clara del cielo. Medido. */
	.letra-chica {
		margin-top: 0.75rem;
		font-size: 0.92rem;
		opacity: 0.85;
	}

	/* La cuadrícula que se llena sola */
	.demo {
		padding: 0.9rem;
		width: 100%;
		border-radius: 0.9rem;
		background: color-mix(in srgb, var(--color-noche) 72%, transparent);
		border: 1px solid color-mix(in srgb, var(--color-niebla) 18%, transparent);
		max-width: 22rem;
	}
	.demo-techo {
		display: flex;
		justify-content: space-between;
		font-size: 0.8rem;
		font-weight: 600;
		opacity: 0.85;
		margin-bottom: 0.6rem;
	}
	.rejilla {
		display: grid;
		grid-template-columns: repeat(4, 1fr);
		grid-template-rows: repeat(6, 1.45rem);
		gap: 4px;
	}
	.hueco {
		border-radius: 0.25rem;
		border: 1px solid color-mix(in srgb, var(--color-niebla) 22%, transparent);
	}
	/* Corre una sola vez y se queda llena. Un bucle infinito de siete segundos no se puede
	   detener y cansa a quien lee el resto de la página. */
	.tomado,
	.porConfirmar {
		animation: aparecer 0.5s ease-out both;
	}
	.tomado {
		background: var(--color-sol);
		border-color: var(--color-sol);
	}
	.porConfirmar {
		animation: confirmarse 3.4s ease-out both;
	}
	@keyframes aparecer {
		from {
			opacity: 0;
			transform: scale(0.8);
		}
		to {
			opacity: 1;
			transform: none;
		}
	}
	@keyframes confirmarse {
		0% {
			opacity: 0;
			transform: scale(0.8);
			background: repeating-linear-gradient(135deg, var(--color-sol) 0 2px, transparent 2px 7px);
			border-color: var(--color-sol);
		}
		14%,
		66% {
			opacity: 1;
			transform: none;
			background: repeating-linear-gradient(135deg, var(--color-sol) 0 2px, transparent 2px 7px);
			border-color: var(--color-sol);
		}
		80%,
		100% {
			opacity: 1;
			background: var(--color-sol);
			border-color: var(--color-sol);
		}
	}
	.demo-pie {
		margin-top: 0.6rem;
		font-size: 0.8rem;
		font-weight: 700;
		text-align: right;
		opacity: 0.85;
		animation: asomar 0.6s ease-out both;
		animation-delay: 5s;
	}
	@keyframes asomar {
		from {
			opacity: 0;
		}
		to {
			opacity: 0.85;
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

	/* Precios */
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
	.cierre .boton-sol {
		margin-top: 1.5rem;
		max-width: 22rem;
		background: var(--color-noche);
		color: var(--color-sol);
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
			grid-template-columns: 1.1fr 0.9fr;
			align-items: center;
			padding-block: 4.5rem 5rem;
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
		.demo {
			max-width: 26rem;
			margin-left: auto;
		}
		.pie {
			grid-template-columns: 1.4fr 1fr 1.2fr;
			gap: 3rem;
		}
	}

	@media (prefers-reduced-motion: reduce) {
		.tomado,
		.porConfirmar,
		.demo-pie,
		.asoma,
		.chat.visible .burbuja {
			animation: none;
		}
		.porConfirmar,
		.burbuja {
			opacity: 1;
		}
		.porConfirmar {
			background: var(--color-sol);
		}
	}
</style>
