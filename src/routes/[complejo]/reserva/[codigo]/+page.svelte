<script lang="ts">
	import { page } from '$app/state';
	import { soles } from '#lib/dominio/precio.ts';
	import { fechaCorta, horaDe } from '#lib/dominio/tiempo.ts';
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();
	const r = $derived(data.reserva);

	const cancha = $derived(
		r.esGrande ? `la cancha grande (${r.canchas.join(' y ')})` : `la cancha ${r.canchas[0]}`
	);
	const cuando = $derived(`${fechaCorta(r.inicio)} de ${horaDe(r.inicio)} a ${horaDe(r.fin)}`);
	const mensaje = $derived(
		`Hola, quiero reservar ${cancha} el ${cuando}. Código ${r.codigo}. Adelanto ${soles(r.adelanto)}. Adjunto mi Yape.`
	);

	const titulos: Record<string, string> = {
		pendiente: 'Horario separado',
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
				Envía tu Yape de <strong>{soles(r.adelanto)}</strong> por WhatsApp antes de las
				<strong>{horaDe(r.venceEn)}</strong>. Después de esa hora el horario se libera.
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

		{#if r.estado === 'pendiente'}
			<a
				class="boton-sol mt-6"
				href="https://wa.me/{data.complejo.whatsapp}?text={encodeURIComponent(mensaje)}"
				target="_blank"
				rel="noopener"
			>
				Enviar Yape por WhatsApp
			</a>
		{:else if r.estado !== 'confirmada'}
			<a class="boton-sol mt-6" href="/{page.params.complejo}">Ver horarios libres</a>
		{/if}

		{#if r.estado !== 'pendiente'}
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
</style>
