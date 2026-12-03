<script lang="ts">
	import { enhance } from '$app/forms';
	import { page } from '$app/state';
	import { soles } from '#lib/dominio/precio.ts';
	import { fechaCorta, horaDe } from '#lib/dominio/tiempo.ts';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();

	const porConfirmar = $derived(data.reservas.filter((r) => r.estado !== 'confirmada'));
	const confirmadas = $derived(data.reservas.filter((r) => r.estado === 'confirmada'));

	type Reserva = (typeof data.reservas)[number];
	const cancha = (r: Reserva) => (r.esGrande ? `Grande (${r.canchas.join(' y ')})` : `Cancha ${r.canchas[0]}`);
	const boleta = (n: number | null) => String(n ?? 0).padStart(6, '0');
	const enlaceBoleta = (r: Reserva) => `${page.url.origin}/${data.complejo.slug}/reserva/${r.codigo}`;
	const whatsapp = (r: Reserva, texto: string) =>
		`https://wa.me/51${r.telefono}?text=${encodeURIComponent(texto)}`;
</script>

<svelte:head>
	<title>Pagos - {data.complejo.nombre}</title>
</svelte:head>

<div class="columna">
	{#if form && 'error' in form}<p class="error" role="alert">{form.error}</p>{/if}

	<p class="resumen">
		Este mes la web te trajo <strong class="marcador">{data.delaWeb}</strong>
		{data.delaWeb === 1 ? 'reserva' : 'reservas'}.
	</p>

	<h2 class="marcador mt-5 text-2xl">Por confirmar ({porConfirmar.length})</h2>
	{#if !porConfirmar.length}
		<p class="vacio">No hay pagos por revisar. Las reservas nuevas aparecen aquí.</p>
	{/if}

	{#each porConfirmar as r (r.id)}
		<article class="tarjeta">
			<div class="flex items-baseline justify-between gap-3">
				<h3 class="text-lg font-bold">{r.nombre}</h3>
				<span class="marcador text-2xl whitespace-nowrap">{soles(r.adelanto)}</span>
			</div>
			<p>{cancha(r)}, {fechaCorta(r.inicio)}, {horaDe(r.inicio)} a {horaDe(r.fin)}</p>
			<p class="detalle">
				Código {r.codigo}. Total {soles(r.total)}.
				<a class="underline" href={whatsapp(r, `Hola ${r.nombre}, te escribimos de ${data.complejo.nombre} por tu reserva ${r.codigo}.`)} target="_blank" rel="noopener">
					WhatsApp {r.telefono}
				</a>
			</p>
			<p class="plazo" class:vencida={r.estado === 'expirada'}>
				{#if r.estado === 'expirada'}
					Venció a las {horaDe(r.venceEn)}. Si ya pagó y el horario sigue libre, puedes confirmarla.
				{:else if r.estado === 'por_verificar'}
					Puso el código de Yape {r.numeroOperacion}. Búscalo en tu aplicación. El horario se le
					guarda hasta las {horaDe(r.venceEn)}.
				{:else}
					El horario se libera a las {horaDe(r.venceEn)} si no la confirmas.
				{/if}
			</p>

			<form method="POST" use:enhance class="acciones">
				<input type="hidden" name="id" value={r.id} />
				<input name="operacion" inputmode="numeric" maxlength="30" placeholder="N.º de operación Yape (opcional)" aria-label="Número de operación Yape" value={r.numeroOperacion ?? ''} />
				<button formaction="?/confirmar" class="boton-sol">Confirmar pago de {soles(r.adelanto)}</button>
				{#if r.estado === 'pendiente' || r.estado === 'por_verificar'}
					<button
						formaction="?/rechazar"
						class="rechazar"
						onclick={(e) => confirm(`¿Rechazar la reserva de ${r.nombre}? El horario quedará libre.`) || e.preventDefault()}
					>
						Rechazar
					</button>
				{/if}
			</form>
		</article>
	{/each}

	<h2 class="marcador mt-8 text-2xl">Confirmadas ({confirmadas.length})</h2>
	{#if !confirmadas.length}
		<p class="vacio">Todavía no hay reservas confirmadas para los próximos días.</p>
	{/if}

	<ul>
		{#each confirmadas as r (r.id)}
			<li class="fila">
				<a class="grow" href="/admin/reserva/{r.id}">
					<p class="font-bold">{fechaCorta(r.inicio)}, {horaDe(r.inicio)} a {horaDe(r.fin)}</p>
					<p>{cancha(r)}. {r.nombre}</p>
					<p class="detalle">Boleta {boleta(r.numeroBoleta)}. Saldo al llegar {soles(r.total - r.pagado)}.</p>
				</a>
				{#if r.telefono}<a
					class="enviar"
					href={whatsapp(r, `Hola ${r.nombre}, tu reserva en ${data.complejo.nombre} está confirmada. Tu boleta: ${enlaceBoleta(r)}`)}
					target="_blank"
					rel="noopener"
				>
					Enviar boleta
				</a>{/if}
			</li>
		{/each}
	</ul>
</div>

<style>
	/* En computadora una solicitud no necesita todo el ancho: se lee mejor en columna, con aire
	   al costado. */
	.columna {
		display: grid;
		max-width: 44rem;
	}
	.resumen {
		padding: 0.7rem 0.9rem;
		border-radius: 0.6rem;
		background: var(--color-noche);
		color: var(--color-niebla);
		font-size: 0.9rem;
	}
	.resumen strong {
		font-size: 1.4rem;
		vertical-align: -0.1rem;
	}
	.tarjeta {
		margin-top: 0.75rem;
		padding: 1rem;
		border: 1px solid var(--color-cafe);
		border-radius: 0.75rem;
		background: var(--color-blanco);
	}
	.detalle,
	.vacio {
		font-size: 0.85rem;
		color: var(--tenue);
	}
	.vacio {
		margin-top: 0.5rem;
	}
	.plazo {
		margin-top: 0.5rem;
		font-size: 0.85rem;
		font-weight: 600;
	}
	.plazo.vencida {
		padding-left: 0.6rem;
		border-left: 3px solid var(--color-cafe);
	}
	.acciones {
		display: grid;
		gap: 0.5rem;
		margin-top: 0.75rem;
	}
	.acciones input[name='operacion'] {
		padding: 0.65rem 0.7rem;
		border: 1px solid var(--linea);
		border-radius: 0.5rem;
		font-size: 1rem;
	}
	.rechazar {
		padding: 0.6rem;
		font-size: 0.9rem;
		text-decoration: underline;
	}
	.fila {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: 0.75rem;
		padding: 0.8rem 0;
		border-top: 1px solid var(--linea);
	}
	.fila:first-child {
		margin-top: 0.5rem;
	}
	.enviar {
		flex: none;
		padding: 0.55rem 0.8rem;
		border: 1px solid var(--color-cafe);
		border-radius: 0.5rem;
		font-size: 0.85rem;
		font-weight: 600;
		transition:
			background 0.16s ease,
			color 0.16s ease;
	}
	.enviar:hover,
	.enviar:focus-visible {
		background: var(--color-cafe);
		color: var(--color-niebla);
	}
	.fila .grow {
		border-radius: 0.5rem;
		transition: color 0.16s ease;
	}
	.fila .grow:hover {
		color: var(--tenue);
	}
	.rechazar:hover {
		color: var(--tenue);
	}
	.error {
		margin-bottom: 1rem;
		padding: 0.6rem 0.8rem;
		border-left: 3px solid var(--color-cafe);
		font-weight: 600;
	}
</style>
