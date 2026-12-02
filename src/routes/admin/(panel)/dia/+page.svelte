<script lang="ts">
	import { enhance } from '$app/forms';
	import { afterNavigate, goto } from '$app/navigation';
	import Grilla from '#lib/Grilla.svelte';
	import { adelantoDe, precioReserva, soles } from '#lib/dominio/precio.ts';
	import { bloquesEntre, fechaCorta, horaDe, sumarDias, sumarMinutos } from '#lib/dominio/tiempo.ts';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();

	let sel = $state<{ canchaId: number; inicio: string } | null>(null);
	let tipo = $state<'manual' | 'bloqueo'>('manual');
	let fin = $state('');
	let grande = $state(false);
	afterNavigate(() => (sel = null));

	const cierre = $derived(`${data.fecha}T${data.horario.horaCierre}`);
	const bloques = $derived(bloquesEntre(`${data.fecha}T${data.horario.horaApertura}`, cierre));

	type Fila = (typeof data.agenda)[number];
	const ocupacion = $derived.by(() => {
		const m = new Map<string, Fila>();
		for (const r of data.agenda)
			for (const id of r.canchaIds) for (const b of bloquesEntre(r.inicio, r.fin)) m.set(`${id}|${b}`, r);
		return m;
	});

	function celda(canchaId: number, b: string) {
		const r = ocupacion.get(`${canchaId}|${b}`);
		if (!r) return { estado: sel?.canchaId === canchaId && sel.inicio <= b && b < fin ? 'elegido' : 'libre' };
		return {
			estado: r.estado === 'confirmada' ? 'confirmada' : r.estado,
			texto: b === r.inicio ? (r.nombre ?? r.nota ?? 'Bloqueo') : ''
		};
	}

	function tocar(canchaId: number, b: string) {
		const r = ocupacion.get(`${canchaId}|${b}`);
		if (r) return goto(`/admin/reserva/${r.id}`);
		sel = { canchaId, inicio: b };
		fin = sumarMinutos(b, 60) <= cierre ? sumarMinutos(b, 60) : cierre;
		grande = false;
	}

	// Abre el día donde va la hora actual, salvo que no haya horas pasadas que saltar.
	const ancla = $derived.by(() => {
		const b = bloques.find((x) => x >= data.ahora);
		return b === bloques[0] ? undefined : b;
	});

	const finales = $derived(sel ? [...bloquesEntre(sel.inicio, cierre).slice(1), cierre] : []);
	const canchaSel = $derived(data.canchas.find((c) => c.id === sel?.canchaId));
	const total = $derived.by(() => {
		if (!sel || tipo !== 'manual') return 0;
		try {
			return precioReserva(data.tarifas, sel.inicio, fin, grande);
		} catch {
			return 0;
		}
	});
</script>

<svelte:head>
	<title>Día - {data.complejo.nombre}</title>
</svelte:head>

<div class="flex items-center justify-between gap-2">
	<a class="boton-linea" href="?fecha={sumarDias(data.fecha, -1)}" aria-label="Día anterior">&lsaquo;</a>
	<form class="grow text-center">
		<h1 class="marcador text-2xl">{fechaCorta(data.fecha)}</h1>
		<input type="date" name="fecha" value={data.fecha} class="fecha" aria-label="Ir a otra fecha" onchange={(e) => e.currentTarget.form?.requestSubmit()} />
	</form>
	<a class="boton-linea" href="?fecha={sumarDias(data.fecha, 1)}" aria-label="Día siguiente">&rsaquo;</a>
</div>

<ul class="leyenda mt-4" aria-label="Significado de los colores">
	<li><i class="celda libre"></i>Libre</li>
	<li><i class="celda confirmada"></i>Confirmada</li>
	<li><i class="celda pendiente"></i>Por confirmar</li>
	<li><i class="celda por_verificar"></i>Yape por revisar</li>
	<li><i class="celda bloqueo"></i>Bloqueo</li>
</ul>
<p class="mt-2 text-sm" style:color="var(--tenue)">
	Toca un bloque libre para reservar o bloquear. Toca una reserva para ver sus opciones.
</p>

<div class="mt-3" class:con-panel={sel}>
	<Grilla canchas={data.canchas} {bloques} {celda} alTocar={tocar} {ancla} />
</div>

{#if sel}
	<form
		method="POST"
		class="panel fondo-cafe"
		use:enhance={() =>
			async ({ result, update }) => {
				await update({ reset: false });
				if (result.type === 'success') sel = null;
			}}
	>
		<input type="hidden" name="inicio" value={sel.inicio} />
		<div class="mx-auto grid max-w-xl gap-3">
			<div class="flex items-start justify-between gap-3">
				<p class="marcador text-2xl">{canchaSel?.nombre}, desde las {horaDe(sel.inicio)}</p>
				<button type="button" class="text-sm underline" onclick={() => (sel = null)}>Cerrar</button>
			</div>

			<div class="flex flex-wrap items-center gap-x-5 gap-y-2 text-sm">
				<label class="opcion"><input type="radio" name="tipo" value="manual" bind:group={tipo} />Reserva</label>
				<label class="opcion"><input type="radio" name="tipo" value="bloqueo" bind:group={tipo} />Bloqueo</label>
				<label>
					Hasta
					<select name="fin" bind:value={fin}>
						{#each finales as f (f)}<option value={f}>{horaDe(f)}</option>{/each}
					</select>
				</label>
			</div>

			{#if tipo === 'manual'}
				<input type="hidden" name="canchas" value={sel.canchaId} />
				{#if canchaSel?.grupoGrande}
					<label class="opcion text-sm"><input type="checkbox" name="esGrande" bind:checked={grande} />Cancha grande</label>
				{/if}
				<div class="grid grid-cols-2 gap-2 text-sm">
					<label>Nombre<input class="claro" name="nombre" required minlength="2" maxlength="60" /></label>
					<label>Celular (opcional)<input class="claro" name="telefono" inputmode="numeric" maxlength="9" /></label>
				</div>
				<label class="text-sm">
					A cuenta, de un total de {soles(total)}
					{#key total}
						<input class="claro" name="pagado" type="number" min="0" max={total / 100} step="0.5" value={adelantoDe(total, data.horario.porcentajeAdelanto) / 100} />
					{/key}
				</label>
			{:else}
				<fieldset class="flex flex-wrap gap-x-4 gap-y-2 text-sm">
					<legend class="mb-1">Canchas a bloquear</legend>
					{#each data.canchas as c (c.id)}
						<label class="opcion"><input type="checkbox" name="canchas" value={c.id} checked={c.id === sel.canchaId} />{c.numero}</label>
					{/each}
				</fieldset>
				<label class="text-sm">Motivo<input class="claro" name="nota" maxlength="120" placeholder="Mantenimiento, torneo, evento" /></label>
			{/if}

			{#if form && 'error' in form}<p class="text-sm font-semibold" role="alert">{form.error}</p>{/if}
			<button class="boton-sol">{tipo === 'manual' ? 'Guardar reserva' : 'Bloquear horario'}</button>
		</div>
	</form>
{/if}

<style>
	.fecha {
		font-size: 0.85rem;
		color: var(--tenue);
	}
	.con-panel {
		padding-bottom: 26rem;
	}
	.panel {
		position: fixed;
		inset: auto 0 0 0;
		z-index: 2;
		max-height: 85dvh;
		overflow-y: auto;
		padding: 1rem 1rem calc(1rem + env(safe-area-inset-bottom));
		border-radius: 1rem 1rem 0 0;
	}
	.opcion {
		display: flex;
		align-items: center;
		gap: 0.4rem;
	}
	.opcion input {
		width: 1.2rem;
		height: 1.2rem;
		accent-color: var(--color-sol);
	}
	.claro,
	select {
		display: block;
		width: 100%;
		margin-top: 0.2rem;
		padding: 0.6rem 0.7rem;
		border-radius: 0.5rem;
		background: var(--color-niebla);
		color: var(--color-noche);
		font-size: 1rem;
	}
	select {
		display: inline-block;
		width: auto;
		margin: 0 0 0 0.3rem;
	}
</style>
