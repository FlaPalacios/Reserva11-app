<script lang="ts">
	import { enhance } from '$app/forms';
	import { page } from '$app/state';
	import { soles } from '#lib/dominio/precio.ts';
	import { ESPERAN_PAGO, seConfirma } from '#lib/dominio/reserva.ts';
	import { fechaCorta, horaDe } from '#lib/dominio/tiempo.ts';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();

	const PESTANAS = [
		{ clave: 'todas', texto: 'Todas' },
		{ clave: 'por_revisar', texto: 'Por revisar' },
		{ clave: 'pendientes', texto: 'Pendientes' },
		{ clave: 'pagadas', texto: 'Pagadas' }
	] as const;

	const ETIQUETA: Record<string, string> = {
		pendiente: 'Falta que pague',
		por_verificar: 'Yape por revisar',
		expirada: 'Se le venció el plazo',
		confirmada: 'Pagada',
		rechazada: 'Rechazada',
		cancelada: 'Cancelada',
		no_show: 'No llegó'
	};

	type Reserva = (typeof data.reservas)[number];
	const esperando = (r: Reserva) => (ESPERAN_PAGO as readonly string[]).includes(r.estado);
	// Lo que ya se jugó se lee, no se cobra: confirmarlo lo rechaza el servidor.
	const porCobrar = (r: Reserva) => seConfirma(r, data.ahora);
	const cancha = (r: Reserva) =>
		r.esGrande ? `Grande (${r.canchas.join(' y ')})` : `Cancha ${r.canchas.join(', ')}`;
	const whatsapp = (r: Reserva, texto: string) =>
		`https://wa.me/51${r.telefono}?text=${encodeURIComponent(texto)}`;
	const boleta = (r: Reserva) =>
		`Hola ${r.nombre}, tu reserva en ${data.complejo.nombre} está confirmada. Tu boleta: ${page.url.origin}/${data.complejo.slug}/reserva/${r.codigo}`;

	// Cambiar de filtro no cambia el rango de fechas que el dueño eligió.
	function conFiltro(clave: string) {
		const q = new URLSearchParams({ desde: data.desde, hasta: data.hasta });
		if (clave !== 'todas') q.set('estado', clave);
		return `?${q}`;
	}

	// Confirmar o rechazar vuelve a la misma lista: sin esto la acción se lleva el filtro y el
	// rango de fechas que el dueño tenía puestos.
	const accion = (nombre: string) => `${conFiltro(data.filtro)}&/${nombre}`;
</script>

<svelte:head>
	<title>Historial - {data.complejo.nombre}</title>
</svelte:head>

<div class="columna">
	<header>
		<h1 class="marcador text-2xl">Historial de reservas</h1>
		<p class="entrada">
			Lo que entró por la web y lo que anotaste a mano, con cuánto adelantaron y cuánto falta
			cobrar.
		</p>
	</header>

	<nav class="filtros" aria-label="Filtrar por estado del pago">
		{#each PESTANAS as p (p.clave)}
			<a href={conFiltro(p.clave)} aria-current={data.filtro === p.clave ? 'page' : undefined}>
				{p.texto}
				<span class="cuantas">{data.conteos[p.clave]}</span>
			</a>
		{/each}
	</nav>

	<form class="rango" data-sveltekit-keepfocus>
		{#if data.filtro !== 'todas'}<input type="hidden" name="estado" value={data.filtro} />{/if}
		<label>Desde<input type="date" name="desde" value={data.desde} /></label>
		<label>Hasta<input type="date" name="hasta" value={data.hasta} /></label>
		<button class="boton-linea">Ver</button>
	</form>

	{#if form && 'error' in form}<p class="aviso" role="alert">{form.error}</p>{/if}

	{#if !data.reservas.length}
		<p class="vacio">No hay reservas con ese filtro entre esas fechas.</p>
	{/if}

	{#each data.reservas as r (r.id)}
		<article class="tarjeta" class:atender={porCobrar(r)}>
			<div class="cabeza">
				<div>
					<p class="cuando">{fechaCorta(r.inicio)}, {horaDe(r.inicio)} a {horaDe(r.fin)}</p>
					<p class="quien">
						<a href="/admin/reserva/{r.id}">{r.nombre ?? 'Sin nombre'}</a>
						<small>{cancha(r)} · {r.origen === 'web' ? 'por la web' : 'anotada a mano'}</small>
					</p>
				</div>
				<span class="chip">{ETIQUETA[r.estado] ?? r.estado}</span>
			</div>

			<dl class="plata">
				<div><dt>Total</dt><dd>{soles(r.total)}</dd></div>
				<div>
					<dt>{esperando(r) ? 'Adelanto que espera' : 'A cuenta'}</dt>
					<dd>{soles(esperando(r) ? r.adelanto : r.pagado)}</dd>
				</div>
				<!-- El saldo recién existe cuando entró el adelanto: en las que esperan, al lado del
					 adelanto, "saldo" se leía como el total. -->
				{#if r.estado === 'confirmada'}
					<div><dt>Saldo por cobrar</dt><dd>{soles(r.total - r.pagado)}</dd></div>
				{/if}
				<div>
					<dt>Operación</dt>
					<dd>{r.numeroOperacion ?? 'sin número'}</dd>
				</div>
			</dl>

			{#if porCobrar(r)}
				<p class="plazo">
					{#if r.estado === 'expirada'}
						Venció a las {horaDe(r.venceEn)}. Si ya pagó y el horario sigue libre, puedes
						confirmarla.
					{:else if r.estado === 'por_verificar'}
						Puso su código de Yape. Búscalo en tu aplicación. El horario se le guarda hasta las {horaDe(
							r.venceEn
						)}.
					{:else}
						El horario se libera a las {horaDe(r.venceEn)} si no la confirmas.
					{/if}
				</p>

				<form method="POST" use:enhance class="acciones">
					<input type="hidden" name="id" value={r.id} />
					<input
						name="operacion"
						inputmode="numeric"
						maxlength="30"
						placeholder="N.º de operación Yape (opcional)"
						aria-label="Número de operación Yape"
						value={r.numeroOperacion ?? ''}
					/>
					<button formaction={accion('confirmar')} class="boton-sol">
						Confirmar pago de {soles(r.adelanto)}
					</button>
					{#if r.estado !== 'expirada'}
						<button
							formaction={accion('rechazar')}
							class="rechazar"
							onclick={(e) =>
								confirm(`¿Rechazar la reserva de ${r.nombre}? El horario quedará libre.`) ||
								e.preventDefault()}
						>
							Rechazar
						</button>
					{/if}
				</form>
			{:else if r.estado === 'confirmada' && r.telefono}
				<a class="enviar" href={whatsapp(r, boleta(r))} target="_blank" rel="noopener">
					Enviar boleta por WhatsApp
				</a>
			{/if}
		</article>
	{/each}
</div>

<style>
	.columna {
		display: grid;
		gap: 1rem;
		max-width: 44rem;
		margin-inline: auto;
	}
	.entrada {
		margin-top: 0.4rem;
		max-width: 56ch;
		color: var(--tenue);
		font-size: 0.95rem;
	}

	.filtros {
		display: flex;
		flex-wrap: wrap;
		gap: 0.4rem;
	}
	.filtros a {
		display: flex;
		align-items: center;
		gap: 0.4rem;
		padding: 0.45rem 0.7rem;
		border: 1px solid var(--linea);
		border-radius: 2rem;
		font-size: 0.88rem;
		font-weight: 600;
		transition:
			background 0.16s ease,
			border-color 0.16s ease;
	}
	.filtros a:hover {
		border-color: var(--color-cafe);
	}
	.filtros a[aria-current] {
		background: var(--color-noche);
		border-color: var(--color-noche);
		color: var(--color-niebla);
	}
	.cuantas {
		padding: 0 0.35rem;
		border-radius: 1rem;
		background: var(--linea);
		color: var(--color-noche);
		font-size: 0.75rem;
	}

	.rango {
		display: flex;
		align-items: end;
		flex-wrap: wrap;
		gap: 0.6rem;
	}
	.rango label {
		display: grid;
		gap: 0.2rem;
		font-size: 0.8rem;
		font-weight: 600;
		color: var(--tenue);
	}
	.rango input {
		padding: 0.45rem 0.55rem;
		border: 1px solid var(--linea);
		border-radius: 0.45rem;
		background: var(--color-blanco);
		font-size: 0.95rem;
	}
	.rango .boton-linea {
		width: auto;
		padding-inline: 1.2rem;
	}

	.aviso {
		padding: 0.7rem 0.9rem;
		border-left: 3px solid var(--color-cafe);
		border-radius: 0.5rem;
		background: var(--linea);
		font-weight: 600;
	}
	.vacio {
		color: var(--tenue);
	}

	.tarjeta {
		padding: 1rem;
		border: 1px solid var(--linea);
		border-radius: 0.75rem;
		background: var(--color-blanco);
	}
	/* Lo que espera plata lleva el borde marcado: es lo que el dueño vino a resolver. */
	.tarjeta.atender {
		border-color: var(--color-cafe);
	}
	.cabeza {
		display: flex;
		align-items: start;
		justify-content: space-between;
		gap: 0.75rem;
	}
	.cuando {
		font-size: 0.85rem;
		color: var(--tenue);
	}
	.quien a {
		font-size: 1.05rem;
		font-weight: 700;
		text-decoration: underline;
		text-underline-offset: 3px;
		text-decoration-color: var(--linea);
		transition: text-decoration-color 0.16s ease;
	}
	.quien a:hover {
		text-decoration-color: var(--color-sol);
	}
	.quien small {
		display: block;
		font-size: 0.82rem;
		color: var(--tenue);
	}
	.chip {
		flex: none;
		padding: 0.2rem 0.6rem;
		border-radius: 1rem;
		background: var(--linea);
		font-size: 0.75rem;
		font-weight: 700;
	}
	.atender .chip {
		background: var(--color-sol);
	}

	.plata {
		display: grid;
		grid-template-columns: repeat(2, minmax(0, 1fr));
		gap: 0.4rem 1rem;
		margin-top: 0.8rem;
	}
	@media (min-width: 34rem) {
		.plata {
			grid-template-columns: repeat(4, minmax(0, 1fr));
		}
	}
	.plata dt {
		font-size: 0.75rem;
		color: var(--tenue);
	}
	.plata dd {
		font-weight: 700;
		overflow-wrap: anywhere;
	}

	.plazo {
		margin-top: 0.75rem;
		font-size: 0.85rem;
		font-weight: 600;
	}
	.acciones {
		display: grid;
		gap: 0.5rem;
		margin-top: 0.75rem;
	}
	.acciones input {
		padding: 0.65rem 0.7rem;
		border: 1px solid var(--linea);
		border-radius: 0.5rem;
		font-size: 1rem;
	}
	.rechazar {
		padding: 0.6rem;
		font-size: 0.9rem;
		text-decoration: underline;
		transition: color 0.16s ease;
	}
	.rechazar:hover {
		color: var(--tenue);
	}
	.enviar {
		display: inline-block;
		margin-top: 0.75rem;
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
</style>
