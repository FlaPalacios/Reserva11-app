<script lang="ts">
	// Lo que pasa cuando alguien reserva, de los dos lados a la vez: a la izquierda el celular del
	// jugador, a la derecha el panel del dueño. Se repite en bucle y arranca cuando se ve.
	import { onDestroy } from 'svelte';
	import Celular from './Celular.svelte';
	import { alVerse } from '#lib/revelar.ts';

	const PASOS = [
		{ titulo: 'Abre tu enlace', texto: 'Ve tus horarios reales, no una lista vieja.' },
		{ titulo: 'Toca el que quiere', texto: 'Se abre el detalle con la cancha, la hora y el precio.' },
		{ titulo: 'Deja su nombre', texto: 'Nombre y celular. No crea cuenta ni baja nada.' },
		{ titulo: 'Yapea el adelanto', texto: 'A tu Yape de siempre. El horario queda apartado.' },
		{ titulo: 'Te llega a ti', texto: 'La solicitud aparece en tu panel con el código de operación.' },
		{ titulo: 'Confirmas', texto: 'Un toque y sale la boleta numerada para los dos.' }
	];

	let paso = $state(0);
	let reloj: ReturnType<typeof setInterval> | undefined;

	function arrancar() {
		if (reloj) return;
		// A quien pidió menos movimiento se le muestra el final, no el principio congelado.
		if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) {
			paso = PASOS.length;
			return;
		}
		// El último paso se queda un momento más: es el que cierra la historia.
		// shortcut: solo se detiene con la pestaña escondida, no al salir de pantalla; pausarlo
		// con otro observador si llega a pesar en celulares viejos.
		reloj = setInterval(() => {
			if (!document.hidden) paso = paso >= PASOS.length ? 0 : paso + 1;
		}, 2300);
	}
	onDestroy(() => clearInterval(reloj));

	const visto = (n: number) => paso >= n;
	const BLOQUES = ['19:00', '19:30', '20:00', '20:30', '21:00', '21:30'];
	const ELEGIDO = 2;
</script>

<div class="flujo" use:alVerse={arrancar}>
	<ol class="hitos">
		{#each PASOS as p, i (p.titulo)}
			<li class:activo={paso === i} class:hecho={paso > i}>
				<span class="punto marcador">{i + 1}</span>
				<span>
					<strong>{p.titulo}</strong>
					<small>{p.texto}</small>
				</span>
			</li>
		{/each}
	</ol>

	<div class="escena" aria-hidden="true">
		<div class="lado">
			<p class="quien">Lo que ve tu jugador</p>
			<Celular hora="8:12">
				<div class="app">
					<header class="techo">
						<span class="marca">Arena 11</span>
						<span class="dia">sáb 5 dic</span>
					</header>

					<div class="rejilla">
						<!-- Dibujo, no controles: dentro de aria-hidden un botón de verdad se seguiría
						     pudiendo enfocar con el tabulador. -->
						{#each BLOQUES as b, i (b)}
							<span class="hueco" class:elegido={visto(1) && i === ELEGIDO} class:ocupado={i === 1 || i === 4}>
								{b}
							</span>
						{/each}
					</div>

					<!-- La hoja se va cuando el jugador sale a Yapear: así ninguna pantalla se monta
					     encima de otra. -->
					{#if visto(1) && !visto(3)}
						<div class="hoja">
							<span class="agarre"></span>
							<p class="hoja-titulo">Cancha 2, 20:00 a 21:00</p>
							<p class="hoja-precio marcador">S/ 60.00</p>
							<p class="campo" class:lleno={visto(2)}>{visto(2) ? 'Carlos Quispe' : 'Tu nombre'}</p>
							<p class="campo" class:lleno={visto(2)}>{visto(2) ? '984 221 770' : 'Tu celular'}</p>
							<p class="boton" class:pulsado={visto(3)}>Separar por S/ 30.00</p>
						</div>
					{/if}

					{#if visto(3) && !visto(5)}
						<div class="yape">
							<p class="yape-de">Yape a Arena 11</p>
							<p class="yape-monto marcador">S/ 30.00</p>
							<p class="yape-op">Operación 04821993</p>
						</div>
					{/if}

					{#if visto(5)}
						<div class="constancia">
							<p class="ok">Reserva confirmada</p>
							<p class="codigo marcador">Boleta 000887</p>
							<p class="detalle">Sábado 5, 20:00. Saldo S/ 30.00 en cancha.</p>
						</div>
					{/if}
				</div>
			</Celular>
		</div>

		<div class="lado">
			<p class="quien">Lo que te llega a ti</p>
			<div class="laptop">
				<div class="ventana">
					<div class="barra-ventana">
						<span class="bolita"></span><span class="bolita"></span><span class="bolita"></span>
						<span class="ruta">reserva11.com/admin</span>
					</div>
					<div class="panel">
						<div class="panel-techo">
							<span>Reservas por revisar</span>
							<span class="globo" class:lleno={visto(4) && !visto(5)}>{visto(4) && !visto(5) ? '1' : '0'}</span>
						</div>

						{#if visto(4)}
							<article class="solicitud" class:confirmada={visto(5)}>
								<div class="fila">
									<strong>Carlos Quispe</strong>
									<span class="monto marcador">S/ 30.00</span>
								</div>
								<p class="sub">Cancha 2, sáb 5 dic, 20:00 a 21:00</p>
								{#if visto(5)}
									<p class="sello">Confirmada, boleta 000887</p>
								{:else}
									<p class="sub">Operación 04821993</p>
									<p class="accion">Confirmar pago</p>
								{/if}
							</article>
						{:else}
							<p class="quieto">Nada por revisar. Las reservas nuevas caen aquí.</p>
						{/if}
					</div>
				</div>
				<div class="base"></div>
			</div>
		</div>
	</div>
</div>

<style>
	.flujo {
		margin-top: 2rem;
		display: grid;
		gap: 2.5rem;
	}
	@media (min-width: 56rem) {
		.flujo {
			grid-template-columns: 17rem minmax(0, 1fr);
			gap: 3rem;
			align-items: center;
		}
	}

	/* Los seis hitos, que se van encendiendo al ritmo de la escena */
	.hitos {
		display: grid;
		gap: 0.15rem;
	}
	.hitos li {
		display: grid;
		grid-template-columns: auto 1fr;
		align-items: start;
		gap: 0.7rem;
		padding: 0.5rem 0.6rem;
		border-radius: 0.55rem;
		/* Color y no opacidad: estos seis pasos son el texto que se lee, y al 45% no llegaban
		   al contraste mínimo sobre el fondo claro. */
		color: var(--tenue);
		transition:
			color 0.35s ease,
			background 0.35s ease;
	}
	.hitos li.activo {
		color: var(--color-noche);
		background: var(--linea);
	}
	.punto {
		display: grid;
		place-items: center;
		width: 1.6rem;
		height: 1.6rem;
		border-radius: 50%;
		border: 1px solid currentColor;
		font-size: 0.85rem;
		transition:
			background 0.35s ease,
			color 0.35s ease,
			border-color 0.35s ease;
	}
	.activo .punto,
	.hecho .punto {
		background: var(--color-sol);
		border-color: var(--color-sol);
		color: var(--color-noche);
	}
	.hitos strong {
		display: block;
		font-size: 0.95rem;
	}
	.hitos small {
		display: block;
		margin-top: 0.1rem;
		font-size: 0.8rem;
	}

	/* La escena: celular y panel, uno al lado del otro */
	.escena {
		display: grid;
		gap: 2rem;
		justify-items: center;
	}
	@media (min-width: 40rem) {
		.escena {
			grid-template-columns: auto minmax(0, 1fr);
			align-items: center;
			gap: 1.5rem;
		}
	}
	.lado {
		display: grid;
		gap: 0.6rem;
		justify-items: center;
		width: 100%;
	}
	.quien {
		font-size: 0.75rem;
		font-weight: 700;
		letter-spacing: 0.05em;
		text-transform: uppercase;
		opacity: 0.7;
	}

	/* Pantalla del jugador */
	.app {
		position: relative;
		background: var(--color-blanco);
		overflow: hidden;
	}
	.techo {
		display: flex;
		align-items: baseline;
		justify-content: space-between;
		padding: 0.5rem 0.7rem;
		background: linear-gradient(160deg, var(--color-cafe), var(--color-noche));
		color: var(--color-niebla);
	}
	.marca {
		font-size: 0.72rem;
		font-weight: 700;
	}
	.dia {
		font-size: 0.6rem;
		opacity: 0.8;
	}
	.rejilla {
		display: grid;
		grid-template-columns: repeat(2, 1fr);
		gap: 0.3rem;
		padding: 0.55rem;
	}
	.hueco {
		display: block;
		text-align: center;
		padding: 0.5rem 0.2rem;
		border-radius: 0.4rem;
		border: 1px solid var(--borde-celda);
		background: var(--bloque-libre);
		font-size: 0.62rem;
		font-weight: 600;
		transition:
			background 0.3s ease,
			border-color 0.3s ease,
			transform 0.3s ease;
	}
	.hueco.ocupado {
		background: var(--color-rojo);
		border-color: var(--color-rojo);
		color: var(--color-blanco);
	}
	.hueco.elegido {
		background: var(--color-sol);
		border-color: var(--color-noche);
		transform: scale(1.04);
	}

	/* La hoja que sube desde abajo, igual que en la página de verdad */
	.hoja {
		position: absolute;
		inset: auto 0 0;
		display: grid;
		gap: 0.35rem;
		padding: 0.5rem 0.7rem 0.8rem;
		border-radius: 0.9rem 0.9rem 0 0;
		background: var(--color-blanco);
		box-shadow: 0 -8px 20px color-mix(in srgb, var(--color-noche) 22%, transparent);
		animation: subir 0.45s cubic-bezier(0.2, 0.75, 0.3, 1) both;
	}
	@keyframes subir {
		from {
			transform: translateY(100%);
		}
		to {
			transform: none;
		}
	}
	.agarre {
		justify-self: center;
		width: 2rem;
		height: 0.2rem;
		border-radius: 1rem;
		background: var(--linea);
	}
	.hoja-titulo {
		font-size: 0.66rem;
		font-weight: 700;
	}
	.hoja-precio {
		font-size: 1.1rem;
	}
	.campo {
		padding: 0.35rem 0.5rem;
		border-radius: 0.35rem;
		background: var(--color-niebla);
		color: var(--tenue);
		font-size: 0.6rem;
	}
	.campo.lleno {
		color: var(--color-noche);
		font-weight: 600;
	}
	.boton {
		margin-top: 0.1rem;
		padding: 0.45rem;
		border-radius: 0.4rem;
		background: var(--color-sol);
		text-align: center;
		font-size: 0.62rem;
		font-weight: 700;
		transition: transform 0.2s ease;
	}
	.boton.pulsado {
		transform: scale(0.96);
	}

	/* Las dos pantallas que tapan todo: el Yape y la constancia */
	.yape,
	.constancia {
		position: absolute;
		inset: 0;
		display: grid;
		align-content: center;
		justify-items: center;
		gap: 0.3rem;
		padding: 1rem;
		text-align: center;
		animation: entrar 0.4s ease-out both;
	}
	@keyframes entrar {
		from {
			opacity: 0;
			transform: translateY(0.8rem);
		}
		to {
			opacity: 1;
			transform: none;
		}
	}
	.yape {
		background: linear-gradient(160deg, var(--color-cafe), var(--color-noche));
		color: var(--color-niebla);
	}
	.yape-de {
		font-size: 0.6rem;
		opacity: 0.8;
	}
	.yape-monto {
		font-size: 1.6rem;
		color: var(--color-sol);
	}
	.yape-op {
		font-size: 0.58rem;
		opacity: 0.8;
	}
	.constancia {
		background: var(--color-blanco);
	}
	.ok {
		padding: 0.2rem 0.6rem;
		border-radius: 1rem;
		background: var(--color-sol);
		font-size: 0.58rem;
		font-weight: 700;
	}
	.codigo {
		font-size: 1.1rem;
	}
	.detalle {
		font-size: 0.58rem;
		color: var(--tenue);
	}

	/* Pantalla del dueño */
	.laptop {
		width: 100%;
		max-width: 24rem;
	}
	.ventana {
		border-radius: 0.6rem 0.6rem 0 0;
		overflow: hidden;
		border: 1px solid var(--linea);
		border-bottom: 0;
		background: var(--color-blanco);
		color: var(--color-noche);
	}
	.barra-ventana {
		display: flex;
		align-items: center;
		gap: 0.3rem;
		padding: 0.4rem 0.6rem;
		background: var(--linea);
	}
	.bolita {
		width: 0.42rem;
		height: 0.42rem;
		border-radius: 50%;
		background: var(--tenue);
		opacity: 0.6;
	}
	.ruta {
		margin-left: 0.4rem;
		font-size: 0.58rem;
		color: var(--tenue);
	}
	.panel {
		display: grid;
		gap: 0.6rem;
		padding: 0.8rem;
		min-height: 9.5rem;
		align-content: start;
	}
	.panel-techo {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		font-size: 0.72rem;
		font-weight: 700;
	}
	.globo {
		display: grid;
		place-items: center;
		min-width: 1.15rem;
		height: 1.15rem;
		border-radius: 1rem;
		background: var(--linea);
		color: var(--tenue);
		font-size: 0.6rem;
		font-weight: 700;
		transition:
			background 0.3s ease,
			color 0.3s ease,
			transform 0.3s ease;
	}
	.globo.lleno {
		background: var(--color-sol);
		color: var(--color-noche);
		transform: scale(1.15);
	}
	.quieto {
		font-size: 0.68rem;
		color: var(--tenue);
	}
	.solicitud {
		display: grid;
		gap: 0.2rem;
		padding: 0.6rem 0.7rem;
		border-radius: 0.5rem;
		border: 1px solid var(--linea);
		border-left: 3px solid var(--color-sol);
		animation: entrar 0.45s cubic-bezier(0.2, 0.7, 0.3, 1) both;
	}
	.solicitud.confirmada {
		border-left-color: var(--color-cafe);
	}
	.fila {
		display: flex;
		align-items: baseline;
		justify-content: space-between;
		gap: 0.6rem;
		font-size: 0.78rem;
	}
	.monto {
		font-size: 0.95rem;
	}
	.sub {
		font-size: 0.62rem;
		color: var(--tenue);
	}
	.accion {
		margin-top: 0.3rem;
		padding: 0.35rem;
		border-radius: 0.35rem;
		background: var(--color-sol);
		text-align: center;
		font-size: 0.62rem;
		font-weight: 700;
	}
	.sello {
		margin-top: 0.3rem;
		font-size: 0.65rem;
		font-weight: 700;
	}
	.base {
		height: 0.5rem;
		border-radius: 0 0 0.5rem 0.5rem;
		background: linear-gradient(180deg, var(--linea), var(--tenue));
	}

	@media (prefers-reduced-motion: reduce) {
		.hoja,
		.yape,
		.constancia,
		.solicitud {
			animation: none;
		}
	}
</style>
