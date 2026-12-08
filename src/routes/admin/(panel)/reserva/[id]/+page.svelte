<script lang="ts">
	import { enhance } from '$app/forms';
	import { page } from '$app/state';
	import { soles } from '#lib/dominio/precio.ts';
	import { fechaCorta, horaDe } from '#lib/dominio/tiempo.ts';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	const r = $derived(data.reserva);
	const esBloqueo = $derived(r.estado === 'bloqueo');

	const estados: Record<string, string> = {
		pendiente: 'Por confirmar',
		por_verificar: 'Yape por revisar',
		confirmada: 'Confirmada',
		expirada: 'Vencida',
		rechazada: 'Rechazada',
		cancelada: 'Cancelada',
		no_show: 'No llegó',
		bloqueo: 'Bloqueo'
	};
	const cancha = $derived(r.esGrande ? `Grande (${r.canchas.join(' y ')})` : `Cancha ${r.canchas.join(', ')}`);
	const mensajeBoleta = $derived(
		`Hola ${r.nombre}, tu reserva en ${data.complejo.nombre} está confirmada. Tu boleta: ${page.url.origin}/${data.complejo.slug}/reserva/${r.codigo}`
	);
	const preguntar = (texto: string) => (e: Event) => confirm(texto) || e.preventDefault();
	// Cobrar distinto solo mientras la reserva sigue viva y su hora no pasó: es la misma regla que
	// aplica `cambiarTotal` en el servidor.
	const puedeCobrar = $derived(
		['confirmada', 'pendiente', 'por_verificar'].includes(r.estado) && r.fin >= data.ahora
	);
</script>

<svelte:head>
	<title>{r.nombre ?? 'Bloqueo'} - {data.complejo.nombre}</title>
</svelte:head>

<a class="text-sm underline" href="/admin/reservas/dia?fecha={r.inicio.slice(0, 10)}">Volver al día</a>

<p class="mt-3 text-sm font-semibold">{estados[r.estado]}</p>
<h1 class="marcador text-4xl">{r.nombre ?? r.nota ?? 'Bloqueo'}</h1>
<p class="mt-1">{cancha}, {fechaCorta(r.inicio)}, {horaDe(r.inicio)} a {horaDe(r.fin)}</p>

{#if !esBloqueo}
	<dl class="datos mt-4">
		<div><dt>Total</dt><dd>{soles(r.total)}</dd></div>
		<div><dt>A cuenta</dt><dd>{soles(r.pagado)}</dd></div>
		<div><dt>Saldo por cobrar</dt><dd class="marcador text-2xl">{soles(r.total - r.pagado)}</dd></div>
		{#if r.numeroBoleta}<div><dt>Boleta</dt><dd>{String(r.numeroBoleta).padStart(6, '0')}</dd></div>{/if}
		<div><dt>Código</dt><dd>{r.codigo}</dd></div>
		{#if r.numeroOperacion}<div><dt>Operación Yape</dt><dd>{r.numeroOperacion}</dd></div>{/if}
		{#if r.confirmadaEn}
			<div>
				<dt>Pago confirmado</dt>
				<dd>
					{fechaCorta(r.confirmadaEn)}, {horaDe(r.confirmadaEn)}
					{#if r.confirmadaPor}
						por {data.confirmador ? `${data.confirmador} (@${r.confirmadaPor})` : `@${r.confirmadaPor}`}
					{/if}
				</dd>
			</div>
		{/if}
		{#if r.telefono}<div><dt>Celular</dt><dd>{r.telefono}</dd></div>{/if}
	</dl>
{/if}

{#if puedeCobrar}
	<form method="POST" action="?/cobrar" use:enhance class="cobro mt-4">
		<label>
			Cobrar distinto en esta reserva
			<input
				class="claro"
				name="total"
				type="number"
				min={r.pagado / 100}
				step="0.01"
				value={(r.total / 100).toFixed(2)}
			/>
		</label>
		<button class="boton-linea">Guardar el monto</button>
	</form>
	<p class="nota">La tarifa de la cancha no cambia: esto es lo que paga esta reserva.</p>
{/if}

{#if form && 'cobrado' in form}<p class="mt-4 font-semibold" role="status">Listo, ese es el monto de esta reserva.</p>{/if}
{#if form && 'saldo' in form}<p class="mt-4 font-semibold" role="status">Anotado: esta reserva quedó pagada entera.</p>{/if}
{#if form && 'error' in form}<p class="mt-4 font-semibold" role="alert">{form.error}</p>{/if}

<div class="mt-5 grid gap-3">
	{#if r.estado === 'confirmada'}
		{#if r.pagado < r.total}
			<!-- El saldo se paga en la cancha: sin este botón el análisis nunca ve esa plata. -->
			<form method="POST" action="?/saldo" use:enhance>
				<button
					class="boton-sol"
					onclick={preguntar(`¿Ya cobraste los ${soles(r.total - r.pagado)} de saldo?`)}
				>
					Cobré el saldo de {soles(r.total - r.pagado)}
				</button>
			</form>
		{/if}
		<form method="POST" action="?/ajustar" use:enhance class="flex flex-wrap items-center gap-2">
			<span class="grow font-semibold">Ajustar el tiempo</span>
			<button class="boton-linea suma" name="minutos" value="15">+15 min</button>
			<button class="boton-linea suma" name="minutos" value="60">+1 hora</button>
			<!-- Sin ajuste encima no hay qué quitar: lo reservado no se toca. -->
			<button class="boton-linea resta" name="minutos" value="-15" disabled={r.minutosAjuste < 15}>−15 min</button>
		</form>
		{#if r.telefono}
			<a class="boton-linea" href="https://wa.me/51{r.telefono}?text={encodeURIComponent(mensajeBoleta)}" target="_blank" rel="noopener">
				Enviar boleta por WhatsApp
			</a>
		{/if}
		{#if data.puedeNoLlego}
			<form method="POST" action="?/no_llego">
				<button class="boton-linea w-full" onclick={preguntar('¿Marcar que no llegó? La cancha queda libre y el adelanto no se devuelve.')}>
					No llegó
				</button>
			</form>
		{/if}
	{:else if r.estado === 'pendiente' || r.estado === 'por_verificar' || r.estado === 'expirada'}
		<!-- Con las fechas de esta reserva: el historial abre en los últimos 30 días y una vieja no saldría. -->
		{@const dia = r.inicio.slice(0, 10)}
		<a class="boton-sol" href="/admin/reservas/historial?desde={dia}&hasta={dia}">
			Revisar el pago en Reservas
		</a>
	{/if}

	{#if data.puedeDesconfirmar}
		<form method="POST" action="?/desconfirmar" use:enhance>
			<button class="w-full p-2 text-sm underline" onclick={preguntar('¿Quitarla de confirmadas? El horario sigue siendo suyo y vuelve al historial para que la revises.')}>
				Me equivoqué, quitarla de confirmadas
			</button>
		</form>
	{/if}

	{#if r.estado === 'confirmada' || esBloqueo}
		<form method="POST" action="?/cancelar">
			<button class="w-full p-2 text-sm underline" onclick={preguntar(esBloqueo ? '¿Quitar este bloqueo?' : '¿Cancelar esta reserva? El horario queda libre.')}>
				{esBloqueo ? 'Quitar bloqueo' : 'Cancelar reserva'}
			</button>
		</form>
	{/if}
</div>

<style>
	/* Verde suma y rojo resta: excepción pedida a la regla de colores, con los mismos tonos aguados
	   de la etiqueta de estado para que pasen el contraste en los dos temas. */
	.suma,
	.resta {
		background: color-mix(in srgb, var(--tono) 15%, var(--superficie));
		border-color: color-mix(in srgb, var(--tono) 45%, transparent);
		color: color-mix(in srgb, var(--tono) 55%, var(--tinta));
	}
	.suma {
		--tono: var(--estado-verde);
	}
	.resta {
		--tono: var(--estado-rojo);
	}
	.resta:disabled {
		opacity: 0.45;
		cursor: not-allowed;
	}
	.datos div {
		display: flex;
		justify-content: space-between;
		align-items: baseline;
		gap: 1rem;
		padding: 0.55rem 0;
		border-top: 1px solid var(--linea);
	}
	.datos dt {
		font-size: 0.85rem;
		color: var(--tenue);
	}
	.datos dd {
		font-weight: 600;
	}

	.cobro {
		display: flex;
		align-items: end;
		flex-wrap: wrap;
		gap: 0.6rem;
	}
	.cobro label {
		display: grid;
		flex: 1 1 12rem;
		gap: 0.2rem;
		font-size: 0.8rem;
		font-weight: 600;
		color: var(--tenue);
	}
	.cobro .boton-linea {
		width: auto;
		padding-inline: 1.2rem;
	}
	.nota {
		margin-top: 0.4rem;
		font-size: 0.8rem;
		color: var(--tenue);
	}
</style>
