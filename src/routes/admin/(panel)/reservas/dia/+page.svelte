<script lang="ts">
	import { enhance } from '$app/forms';
	import { goto } from '$app/navigation';
	import Grilla from '#lib/Grilla.svelte';
	import { adelantoDe, precioReserva, soles } from '#lib/dominio/precio.ts';
	import { bloquesEntre, fechaCorta, horaDe, sumarDias, sumarMinutos } from '#lib/dominio/tiempo.ts';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();

	const cierre = $derived(`${data.fecha}T${data.horario.horaCierre}`);
	const bloques = $derived(bloquesEntre(`${data.fecha}T${data.horario.horaApertura}`, cierre));
	// Arranca en la hora en la que está el dueño, que es la que va a anotar casi siempre.
	const primero = $derived(bloques.find((b) => b >= data.ahora) ?? bloques[0]);

	let tipo = $state<'manual' | 'bloqueo'>('manual');
	let canchaId = $state(0);
	let grande = $state(false);
	let nombre = $state('');
	let telefono = $state('');

	// Manda el día que se está mirando: lo tocado vale mientras exista en él. Guardarlo suelto
	// dejaba la hora del día anterior contra el cierre del nuevo, y ese rango al revés rompía la
	// pantalla al retroceder de fecha.
	let tocado = $state('');
	let hasta = $state('');
	const inicio = $derived(bloques.includes(tocado) ? tocado : primero);
	// Una hora es lo que se alquila casi siempre; si el cierre está más cerca, hasta el cierre.
	const finTras = (b: string) => (sumarMinutos(b, 60) <= cierre ? sumarMinutos(b, 60) : cierre);
	const finales = $derived([...bloquesEntre(inicio, cierre).slice(1), cierre]);
	// La hora de fin acompaña a la de inicio: al mover el inicio hacia adelante, el fin que había
	// queda antes y deja de ser una opción.
	const fin = $derived(finales.includes(hasta) ? hasta : finTras(inicio));

	// Al cambiar de día una cancha puede no estar en la lista.
	$effect(() => {
		if (!data.canchas.some((c) => c.id === canchaId)) canchaId = data.canchas[0]?.id ?? 0;
	});

	function elegirInicio(b: string) {
		tocado = b;
		hasta = finTras(b);
	}

	function reiniciar() {
		tocado = '';
		hasta = '';
		grande = false;
		nombre = '';
		telefono = '';
	}

	type Fila = (typeof data.agenda)[number];
	const ocupacion = $derived.by(() => {
		const m = new Map<string, Fila>();
		for (const r of data.agenda)
			for (const id of r.canchaIds) for (const b of bloquesEntre(r.inicio, r.fin)) m.set(`${id}|${b}`, r);
		return m;
	});

	function celda(id: number, b: string) {
		const r = ocupacion.get(`${id}|${b}`);
		if (!r) return { estado: id === canchaId && inicio <= b && b < fin ? 'elegido' : 'libre' };
		return {
			estado: r.estado,
			texto: b === r.inicio ? (r.nombre ?? r.nota ?? 'Bloqueo') : ''
		};
	}

	function tocar(id: number, b: string) {
		const r = ocupacion.get(`${id}|${b}`);
		if (r) return goto(`/admin/reserva/${r.id}`);
		canchaId = id;
		elegirInicio(b);
		grande = false;
	}

	// Abre el día donde va la hora actual, salvo que no haya horas pasadas que saltar.
	const ancla = $derived(primero === bloques[0] ? undefined : primero);

	const cancha = $derived(data.canchas.find((c) => c.id === canchaId));
	const total = $derived.by(() => {
		if (tipo !== 'manual') return 0;
		try {
			return precioReserva(data.tarifas, inicio, fin, grande);
		} catch {
			return 0;
		}
	});
	const sugerido = $derived(adelantoDe(total, data.horario.porcentajeAdelanto) / 100);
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

<div class="dia mt-4">
	<section aria-label="Horarios del día">
		<ul class="leyenda" aria-label="Significado de los colores">
			<li><i class="celda libre"></i>Libre</li>
			<li><i class="celda confirmada"></i>Confirmada</li>
			<li><i class="celda pendiente"></i>Por confirmar</li>
			<li><i class="celda por_verificar"></i>Yape por revisar</li>
			<li><i class="celda bloqueo"></i>Bloqueo</li>
		</ul>
		<p class="mt-2 text-sm" style:color="var(--tenue)">
			Toca un bloque libre para llenar el formulario. Toca una reserva para ver de quién es y sus
			opciones.
		</p>
		<div class="mt-3">
			<Grilla canchas={data.canchas} {bloques} {celda} alTocar={tocar} {ancla} />
		</div>
	</section>

	<form
		method="POST"
		class="formulario fondo-cafe"
		use:enhance={() =>
			async ({ result, update }) => {
				await update({ reset: false });
				if (result.type === 'success') reiniciar();
			}}
	>
		<p class="marcador text-xl">Anotar en la cancha</p>

		<div class="dos">
			<label class="opcion"><input type="radio" name="tipo" value="manual" bind:group={tipo} />Reserva</label>
			<label class="opcion"><input type="radio" name="tipo" value="bloqueo" bind:group={tipo} />Bloqueo</label>
		</div>

		{#if tipo === 'manual'}
			<label>
				Cancha
				<select name="canchas" bind:value={canchaId}>
					{#each data.canchas as c (c.id)}<option value={c.id}>{c.nombre}</option>{/each}
				</select>
			</label>
		{:else}
			<fieldset>
				<legend>Canchas a bloquear</legend>
				<div class="dos">
					{#each data.canchas as c (c.id)}
						<label class="opcion"><input type="checkbox" name="canchas" value={c.id} checked={c.id === canchaId} />{c.numero}</label>
					{/each}
				</div>
			</fieldset>
		{/if}

		<div class="dos">
			<label>
				Empieza
				<select name="inicio" value={inicio} onchange={(e) => elegirInicio(e.currentTarget.value)}>
					{#each bloques as b (b)}<option value={b}>{horaDe(b)}</option>{/each}
				</select>
			</label>
			<label>
				Termina
				<select name="fin" value={fin} onchange={(e) => (hasta = e.currentTarget.value)}>
					{#each finales as f (f)}<option value={f}>{horaDe(f)}</option>{/each}
				</select>
			</label>
		</div>

		{#if tipo === 'manual'}
			{#if cancha?.grupoGrande}
				<label class="opcion"><input type="checkbox" name="esGrande" bind:checked={grande} />Cancha grande</label>
			{/if}
			<label>Nombre<input class="claro" name="nombre" required minlength="2" maxlength="60" placeholder="Quién reserva" bind:value={nombre} /></label>
			<label>Celular (opcional)<input class="claro" name="telefono" inputmode="numeric" maxlength="9" placeholder="9XXXXXXXX" bind:value={telefono} /></label>
			<label>
				Adelanto, de un total de {soles(total)}
				{#key sugerido}
					<input class="claro" name="pagado" type="number" min="0" max={total / 100} step="0.01" value={sugerido} />
				{/key}
			</label>
			<p class="nota">Viene puesta la mitad del total; cámbiala si recibió otro monto.</p>
		{:else}
			<label>Motivo<input class="claro" name="nota" maxlength="120" placeholder="Mantenimiento, torneo, evento" /></label>
		{/if}

		{#if form && 'error' in form}<p class="error" role="alert">{form.error}</p>{/if}
		<button class="boton-sol">{tipo === 'manual' ? 'Guardar reserva' : 'Bloquear horario'}</button>
	</form>
</div>

<style>
	.fecha {
		font-size: 0.85rem;
		color: var(--tenue);
	}
	.dia {
		display: grid;
		gap: 1.25rem;
	}
	.formulario {
		display: grid;
		gap: 0.7rem;
		align-content: start;
		padding: 1rem;
		border-radius: 0.8rem;
		font-size: 0.9rem;
	}
	.dos {
		display: flex;
		flex-wrap: wrap;
		gap: 0.5rem 1.1rem;
	}
	.dos > label {
		flex: 1 1 7rem;
	}
	.opcion {
		display: flex;
		flex: 0 0 auto;
		align-items: center;
		gap: 0.4rem;
	}
	.opcion input {
		width: 1.1rem;
		height: 1.1rem;
		accent-color: var(--color-sol);
	}
	legend {
		margin-bottom: 0.35rem;
	}
	.claro,
	select {
		display: block;
		width: 100%;
		margin-top: 0.2rem;
		padding: 0.55rem 0.6rem;
		border-radius: 0.45rem;
		background: var(--color-niebla);
		color: var(--color-noche);
		font-size: 0.95rem;
	}
	.nota {
		font-size: 0.78rem;
		opacity: 0.75;
	}
	.error {
		border-left: 3px solid var(--color-sol);
		padding-left: 0.6rem;
		font-weight: 600;
	}

	@media (min-width: 56rem) {
		.dia {
			/* La cuadrícula mide lo que miden sus canchas: con 1fr el hueco entre ella y el
			   formulario crecía con la pantalla. */
			grid-template-columns: max-content 19rem;
			justify-content: center;
			align-items: start;
		}
		.formulario {
			position: sticky;
			top: 1.5rem;
		}
	}
</style>
