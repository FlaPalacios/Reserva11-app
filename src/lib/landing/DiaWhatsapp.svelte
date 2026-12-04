<script lang="ts">
	// El celular del dueño un día cualquiera: los mensajes caen uno tras otro, nadie los contesta y
	// la escena vuelve a empezar. Arranca recién cuando se ve, para que no termine antes de que
	// alguien baje hasta aquí.
	import { onDestroy, onMount } from 'svelte';
	import Celular from './Celular.svelte';
	import { alVerse } from '#lib/revelar.ts';

	// Los chats se esconden solo si hay navegador que los vaya a animar: sin JavaScript la
	// escena se ve completa y quieta, no vacía.
	let conJs = $state(false);
	let visibles = $state(0);
	let giroX = $state(0);
	let giroY = $state(0);
	let reloj: ReturnType<typeof setTimeout> | undefined;

	onMount(() => (conJs = true));
	onDestroy(() => clearTimeout(reloj));

	const quieto = () => window.matchMedia('(prefers-reduced-motion: reduce)').matches;

	const CHATS = [
		{
			de: 'David Cruz',
			iniciales: 'DC',
			texto: 'Hermano, ¿hay cancha mañana a las 8?',
			hora: '11:40 p.m.',
			sinLeer: 1
		},
		{
			de: 'Jorgito',
			iniciales: 'JO',
			texto: '3 llamadas perdidas',
			hora: '7:15 a.m.',
			sinLeer: 3,
			llamada: true
		},
		{
			de: 'Tío Balta',
			iniciales: 'TB',
			texto: '¿Me guardas la cancha 2 el domingo temprano?',
			hora: '8:02 a.m.',
			sinLeer: 5
		},
		{
			de: 'Los Pumas FC',
			iniciales: 'LP',
			texto: 'Confirmado, sábado 6 p.m. en la cancha 2',
			hora: 'sáb',
			sinLeer: 2
		},
		{
			de: 'Barrio Wanchaq',
			iniciales: 'BW',
			texto: 'Las 6 del sábado eran nuestras, ¿no?',
			hora: 'sáb',
			sinLeer: 4
		}
	];

	// Uno cada 0.9 s; con los cinco adentro el celular se queda 7 s así y la noche vuelve a empezar.
	// shortcut: el ciclo sigue corriendo cuando la escena queda fuera de pantalla; pausarlo con otro
	// observador si llega a pesar en celulares viejos.
	function seguir(espera: number) {
		reloj = setTimeout(() => {
			// Con la pestaña escondida la vuelta no se gasta: la escena espera a que vuelvan.
			if (document.hidden) return seguir(espera);
			visibles = visibles >= CHATS.length ? 0 : visibles + 1;
			seguir(visibles >= CHATS.length ? 7000 : 900);
		}, espera);
	}

	function arrancar() {
		if (reloj) return;
		if (quieto()) {
			visibles = CHATS.length;
			return;
		}
		seguir(400);
	}

	// El celular se inclina hacia donde está el mouse. Con dedo no: el toque ya mueve la página.
	function inclinar(e: PointerEvent) {
		if (e.pointerType !== 'mouse' || quieto()) return;
		const caja = e.currentTarget as HTMLElement;
		const { top, left, width, height } = caja.getBoundingClientRect();
		giroX = ((e.clientY - top) / height - 0.5) * -7;
		giroY = ((e.clientX - left) / width - 0.5) * 7;
	}

	function enderezar() {
		giroX = 0;
		giroY = 0;
	}
</script>

<!-- La escena entera es decoración: el marco del celular ya va con aria-hidden, y la inclinación
	 no agrega nada que un teclado tenga que alcanzar. -->
<div
	class="escenario"
	role="presentation"
	onpointermove={inclinar}
	onpointerleave={enderezar}
	use:alVerse={arrancar}
>
	<div
		class="inclina"
		style:transform={giroX || giroY
			? `perspective(900px) rotateX(${giroX}deg) rotateY(${giroY}deg)`
			: undefined}
	>
		<Celular hora="11:41">
			<div class="app" class:conJs>
				<header class="techo">
					<p class="titulo">Mensajes</p>
					<svg viewBox="0 0 24 24" width="15" height="15" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round">
						<circle cx="10.5" cy="10.5" r="6.2" />
						<path d="M15.2 15.2 20 20" />
					</svg>
				</header>

				<ul class="chats">
					{#each CHATS as c, i (c.de)}
						<li class:puesto={i < visibles}>
							<span class="foto" aria-hidden="true">{c.iniciales}</span>
							<span class="texto">
								<span class="de">{c.de}</span>
								<span class="ultimo" class:llamada={c.llamada}>
									{#if c.llamada}
										<svg viewBox="0 0 24 24" width="11" height="11" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round">
											<path d="M6.5 4.2 9 7.4l-1.9 2a12 12 0 0 0 5.5 5.5l2-1.9 3.2 2.5-1.4 2.4a2 2 0 0 1-2.2.9C9.6 17.4 5 12.8 3.4 7.3a2 2 0 0 1 .9-2.2z" />
											<path d="m15.5 4.5 4.5 4.5M20 4.5 15.5 9" />
										</svg>
									{/if}
									<span class="recorte">{c.texto}</span>
								</span>
							</span>
							<span class="costado">
								<span class="hora">{c.hora}</span>
								<span class="sinLeer">{c.sinLeer}</span>
							</span>
						</li>
					{/each}
				</ul>

				<p class="nadie" class:puesto={visibles >= CHATS.length}>Sin responder</p>
			</div>
		</Celular>
	</div>
</div>

<style>
	.escenario {
		display: flex;
		justify-content: center;
		/* Margen para que la inclinación no roce el texto de al lado. */
		padding: 0.75rem;
	}
	.inclina {
		transition: transform 0.25s ease-out;
	}
	.app {
		display: grid;
		grid-template-rows: auto 1fr auto;
		min-height: 0;
		background: var(--color-blanco);
	}
	.techo {
		display: flex;
		align-items: center;
		justify-content: space-between;
		padding: 0.55rem 0.8rem;
		background: linear-gradient(160deg, var(--color-cafe), var(--color-noche));
		color: var(--color-niebla);
	}
	.titulo {
		font-size: 0.78rem;
		font-weight: 700;
	}

	.chats {
		align-content: start;
		display: grid;
		padding: 0.2rem 0 0;
		overflow: hidden;
	}
	.chats li {
		display: grid;
		grid-template-columns: auto 1fr auto;
		align-items: center;
		gap: 0.5rem;
		padding: 0.5rem 0.7rem;
		border-bottom: 1px solid var(--linea);
	}
	.conJs .chats li {
		opacity: 0;
	}
	/* Al quitar y volver a poner la clase, la animación vuelve a correr: eso es el ciclo. */
	.conJs .chats li.puesto {
		opacity: 1;
		animation: llegar 0.5s cubic-bezier(0.2, 0.7, 0.3, 1) backwards;
	}
	@keyframes llegar {
		from {
			opacity: 0;
			transform: translateY(-0.7rem);
		}
		to {
			opacity: 1;
			transform: none;
		}
	}

	.foto {
		display: grid;
		place-items: center;
		width: 1.9rem;
		height: 1.9rem;
		border-radius: 50%;
		background: var(--linea);
		color: var(--tenue);
		font-size: 0.6rem;
		font-weight: 700;
	}
	.texto {
		display: grid;
		gap: 0.1rem;
		min-width: 0;
	}
	.de {
		font-size: 0.68rem;
		font-weight: 700;
	}
	.ultimo {
		display: flex;
		align-items: center;
		gap: 0.25rem;
		min-width: 0;
		font-size: 0.62rem;
		color: var(--tenue);
	}
	.recorte {
		white-space: nowrap;
		overflow: hidden;
		text-overflow: ellipsis;
	}
	/* La llamada perdida se marca con el ícono y el peso: el rojo está reservado para los bloques
	   ocupados del calendario del jugador. */
	.ultimo.llamada {
		color: var(--color-noche);
		font-weight: 700;
	}
	.costado {
		display: grid;
		justify-items: end;
		gap: 0.2rem;
	}
	.hora {
		font-size: 0.55rem;
		color: var(--tenue);
	}
	.sinLeer {
		display: grid;
		place-items: center;
		min-width: 1.05rem;
		height: 1.05rem;
		padding-inline: 0.25rem;
		border-radius: 1rem;
		background: var(--color-sol);
		color: var(--color-noche);
		font-size: 0.55rem;
		font-weight: 700;
	}

	/* El remate de la escena: el teléfono se queda así toda la noche. */
	.nadie {
		padding: 0.5rem;
		text-align: center;
		font-size: 0.6rem;
		font-weight: 700;
		letter-spacing: 0.04em;
		text-transform: uppercase;
		color: var(--tenue);
		background: var(--color-niebla);
	}
	.conJs .nadie {
		opacity: 0;
	}
	.conJs .nadie.puesto {
		opacity: 1;
		animation: asomar 0.6s ease-out backwards;
	}
	@keyframes asomar {
		from {
			opacity: 0;
		}
		to {
			opacity: 1;
		}
	}

	@media (prefers-reduced-motion: reduce) {
		.inclina {
			transition: none;
		}
		.conJs .chats li,
		.conJs .nadie {
			opacity: 1;
			animation: none;
		}
	}
</style>
