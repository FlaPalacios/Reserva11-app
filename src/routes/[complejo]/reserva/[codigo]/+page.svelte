<script lang="ts">
	import { enhance } from '$app/forms';
	import { page } from '$app/state';
	import { soles } from '#lib/dominio/precio.ts';
	import { fechaCorta, horaDe } from '#lib/dominio/tiempo.ts';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	const r = $derived(data.reserva);

	let operacion = $state('');
	let verificando = $state(false);

	const cancha = $derived(
		r.esGrande ? `la cancha grande (${r.canchas.join(' y ')})` : `la cancha ${r.canchas[0]}`
	);
	const cuando = $derived(`${fechaCorta(r.inicio)} de ${horaDe(r.inicio)} a ${horaDe(r.fin)}`);
	const yape = $derived(data.complejo.whatsapp.replace(/^51/, ''));
	const mensaje = $derived(
		`Hola, reservé ${cancha} el ${cuando}. Código ${r.codigo}. Adelanto ${soles(r.adelanto)}. Adjunto la captura de mi Yape.`
	);

	const titulos: Record<string, string> = {
		pendiente: 'Horario separado',
		por_verificar: 'Yape en revisión',
		confirmada: 'Reserva confirmada',
		expirada: 'La reserva venció',
		rechazada: 'Reserva rechazada',
		cancelada: 'Reserva cancelada',
		no_show: 'Reserva perdida'
	};
</script>

<svelte:head>
	<title>Reserva {r.codigo} - {data.complejo.nombre}</title>
	<meta name="robots" content="noindex" />
</svelte:head>

<main class="fondo-cafe min-h-dvh px-4 py-8">
	<div class="mx-auto max-w-md">
		<p class="text-sm opacity-80">{data.complejo.nombre}</p>
		<h1 class="marcador mt-1 text-5xl">{titulos[r.estado]}</h1>

		{#if r.estado === 'pendiente'}
			<p class="mt-3">
				Yapea <strong>{soles(r.adelanto)}</strong> al <strong>{yape}</strong> y escribe aquí abajo el
				código de operación antes de las <strong>{horaDe(r.venceEn)}</strong>. Después de esa hora el
				horario vuelve a quedar libre para todos.
			</p>
		{:else if r.estado === 'por_verificar'}
			<p class="mt-3">
				Tu horario quedó apartado. La cancha busca la operación
				<strong>{r.numeroOperacion}</strong> en su aplicación y te confirma por WhatsApp. Si no
				aparece en las próximas horas, el horario vuelve a quedar libre.
			</p>
		{:else if r.estado === 'confirmada'}
			<p class="mt-3">Te esperamos. Paga el saldo de {soles(r.total - r.adelanto)} al llegar.</p>
		{:else if r.estado === 'expirada'}
			<p class="mt-3">No recibimos el adelanto a tiempo y el horario quedó libre.</p>
		{/if}

		<dl class="boleta mt-6">
			{#if r.numeroBoleta}
				<div><dt>Boleta</dt><dd class="marcador text-2xl">{String(r.numeroBoleta).padStart(6, '0')}</dd></div>
				<div><dt>Código</dt><dd>{r.codigo}</dd></div>
			{:else}
				<div><dt>Código</dt><dd class="marcador text-2xl">{r.codigo}</dd></div>
			{/if}
			<div><dt>Cancha</dt><dd>{r.esGrande ? `Grande (${r.canchas.join(' y ')})` : r.canchas[0]}</dd></div>
			<div><dt>Día</dt><dd>{fechaCorta(r.inicio)}</dd></div>
			<div><dt>Hora</dt><dd>{horaDe(r.inicio)} a {horaDe(r.fin)}</dd></div>
			<div><dt>Total</dt><dd>{soles(r.total)}</dd></div>
			<div><dt>{r.pagado ? 'A cuenta' : 'Adelanto'}</dt><dd>{soles(r.pagado || r.adelanto)}</dd></div>
			<div><dt>Saldo al llegar</dt><dd>{soles(r.total - (r.pagado || r.adelanto))}</dd></div>
		</dl>

		{#snippet formulario(accion: string)}
			<form
				method="POST"
				class="pago"
				use:enhance={() => {
					verificando = true;
					// shortcut: la espera es solo visual, nadie consulta a Yape. Arranca junto con la
					// petición para no sumarse a ella. Se quita el día que entre una pasarela de verdad.
					const espera = new Promise((listo) => setTimeout(listo, 1600));
					return async ({ update }) => {
						await espera;
						await update();
						verificando = false;
					};
				}}
			>
				<label for="operacion">Código de operación de Yape</label>
				<input
					id="operacion"
					name="operacion"
					required
					inputmode="numeric"
					autocomplete="off"
					maxlength="8"
					pattern="[0-9]{'{8}'}"
					placeholder="8 dígitos"
					bind:value={operacion}
					oninput={(e) => (operacion = e.currentTarget.value.replace(/\D/g, ''))}
				/>
				<p class="ayuda">Lo encuentras en la constancia de tu Yape, arriba del monto.</p>
				{#if form?.error}<p class="error" role="alert">{form.error}</p>{/if}
				<button class="boton-sol mt-3" disabled={verificando || operacion.length !== 8}>
					{verificando ? 'Enviando el código...' : accion}
				</button>
			</form>
		{/snippet}

		{#if r.estado === 'pendiente'}
			<div class="mt-6">
				{@render formulario('Enviar mi código')}
				<p class="mt-3 text-sm opacity-80">
					Manda también la captura por WhatsApp: así la cancha la revisa más rápido.
				</p>
			</div>
		{:else if r.estado === 'por_verificar'}
			<details class="corregir mt-6">
				<summary>Escribí mal el código</summary>
				{@render formulario('Guardar el código corregido')}
			</details>
		{/if}

		{#if r.estado === 'pendiente' || r.estado === 'por_verificar'}
			<a
				class="boton-linea mt-3 w-full"
				href="https://wa.me/{data.complejo.whatsapp}?text={encodeURIComponent(mensaje)}"
				target="_blank"
				rel="noopener"
			>
				Enviar la captura por WhatsApp
			</a>
		{:else if r.estado !== 'confirmada'}
			<a class="boton-sol mt-6" href="/{page.params.complejo}">Ver horarios libres</a>
			<a
				class="boton-linea mt-3 w-full"
				href="https://wa.me/{data.complejo.whatsapp}?text={encodeURIComponent(`Hola, escribo por la reserva ${r.codigo}.`)}"
				target="_blank"
				rel="noopener"
			>
				Escribir al WhatsApp de la cancha
			</a>
		{/if}

		<p class="mt-5 text-sm opacity-70">
			Guarda este enlace para ver el estado de tu reserva. Para cancelar, escribe al WhatsApp.
			Tolerancia de {data.complejo.minutosTolerancia} minutos después de la hora de inicio;
			pasado ese tiempo se pierde el adelanto.
		</p>
	</div>
</main>

<style>
	.boleta {
		background: var(--color-niebla);
		color: var(--color-noche);
		border-radius: 0.75rem;
		padding: 0.4rem 1rem;
	}
	.boleta div {
		display: flex;
		justify-content: space-between;
		align-items: baseline;
		gap: 1rem;
		padding: 0.6rem 0;
	}
	.boleta div + div {
		border-top: 1px dashed color-mix(in srgb, var(--color-cafe) 35%, var(--color-niebla));
	}
	.boleta dt {
		font-size: 0.85rem;
		color: var(--tenue);
	}
	.boleta dd {
		font-weight: 600;
		text-align: right;
	}

	.corregir summary {
		font-size: 0.9rem;
		font-weight: 600;
		padding: 0.5rem 0;
		cursor: pointer;
	}
	.pago label {
		display: block;
		font-size: 0.85rem;
		font-weight: 600;
	}
	.pago input {
		display: block;
		width: 100%;
		margin-top: 0.3rem;
		padding: 0.75rem 0.8rem;
		border-radius: 0.5rem;
		background: var(--color-niebla);
		color: var(--color-noche);
		font-size: 1.35rem;
		letter-spacing: 0.25em;
	}
	.ayuda {
		margin-top: 0.4rem;
		font-size: 0.8rem;
		opacity: 0.8;
	}
	.error {
		margin-top: 0.6rem;
		padding: 0.5rem 0.7rem;
		border-left: 3px solid var(--color-sol);
		font-size: 0.9rem;
		font-weight: 600;
	}
</style>
