<script lang="ts">
	import { enhance } from '$app/forms';
	import { goto } from '$app/navigation';
	import { SvelteSet } from 'svelte/reactivity';
	import Grilla from '#lib/Grilla.svelte';
	import { adelantoDe, precioReserva, soles } from '#lib/dominio/precio.ts';
	import { BLOQUE_MIN, bloquesEntre, fechaCorta, horaDe, sumarDias, sumarMinutos } from '#lib/dominio/tiempo.ts';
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
	let cobro = $state('');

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
		cobro = '';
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

	// Lo marcado en la cuadrícula. La grilla dice cómo se marca; aquí se decide qué se puede
	// hacer con ello.
	let seleccion = $state(new SvelteSet<string>());
	let menu = $state<{ x: number; y: number } | null>(null);
	let formulario = $state<HTMLFormElement>();

	const marcados = $derived([...seleccion]);
	const canchasMarcadas = $derived([...new Set(marcados.map((k) => Number(k.split('|')[0])))]);
	const horasMarcadas = $derived([...new Set(marcados.map((k) => k.split('|')[1]))].sort());
	// Lo marcado puede tener huecos; se opera de la primera hora a la última, y eso es lo que dice
	// el menú antes de tocar nada.
	const marca = $derived(
		horasMarcadas.length
			? { inicio: horasMarcadas[0], fin: sumarMinutos(horasMarcadas[horasMarcadas.length - 1], BLOQUE_MIN) }
			: null
	);
	const ocupados = $derived([
		...new Map(
			marcados
				.map((k) => ocupacion.get(k))
				.filter((r) => !!r)
				.map((r) => [r.id, r] as const)
		).values()
	]);
	const bloqueosMarcados = $derived(ocupados.filter((r) => r.estado === 'bloqueo'));
	const reservasMarcadas = $derived(ocupados.filter((r) => r.estado !== 'bloqueo'));
	// Cuántas canchas no tienen nada en todo ese rango: lo primero que pregunta quien llama.
	const libresAhi = $derived(
		marca
			? data.canchas.filter((c) =>
					bloquesEntre(marca.inicio, marca.fin).every((b) => !ocupacion.has(`${c.id}|${b}`))
				).length
			: 0
	);
	const nombresMarcados = $derived(
		data.canchas
			.filter((c) => canchasMarcadas.includes(c.id))
			.map((c) => c.nombre)
			.join(', ')
	);

	// Lo que se bloquea o se reserva es el rectángulo entero entre la primera y la última hora. Si
	// lo marcado tiene huecos, esas acciones harían algo distinto de lo que se ve en pantalla.
	const enteros = $derived(
		!!marca && marcados.length === canchasMarcadas.length * bloquesEntre(marca.inicio, marca.fin).length
	);

	function soltar() {
		seleccion.clear();
		menu = null;
	}

	// Soltar con Escape deja el menú sin nada que mostrar; la próxima marca no debe salir donde se
	// hizo el clic derecho anterior.
	$effect(() => {
		if (!seleccion.size) menu = null;
	});

	// Pasa lo marcado al formulario de siempre, que ya sabe de precios y adelantos.
	function anotarMarcado() {
		if (!marca) return;
		tipo = 'manual';
		canchaId = canchasMarcadas[0];
		tocado = marca.inicio;
		hasta = marca.fin;
		soltar();
		formulario?.scrollIntoView({ block: 'center', behavior: 'smooth' });
	}

	// Abre el día donde va la hora actual, salvo que no haya horas pasadas que saltar.
	const ancla = $derived(primero === bloques[0] ? undefined : primero);

	const cancha = $derived(data.canchas.find((c) => c.id === canchaId));
	const tarifa = $derived.by(() => {
		if (tipo !== 'manual') return 0;
		try {
			return precioReserva(data.tarifas, inicio, fin, grande);
		} catch {
			// Sin tarifa para esa hora: el dueño pone el monto a mano y el servidor lo valida.
			return 0;
		}
	});
	const total = $derived.by(() => {
		const puesto = Math.round(Number(cobro) * 100);
		return cobro !== '' && Number.isFinite(puesto) && puesto >= 0 ? puesto : tarifa;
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
	<section class="horarios" aria-label="Horarios del día">
		<ul class="leyenda" aria-label="Significado de los colores">
			<li><i class="celda libre"></i>Libre</li>
			<li><i class="celda confirmada"></i>Confirmada</li>
			<li><i class="celda pendiente"></i>Por confirmar</li>
			<li><i class="celda por_verificar"></i>Yape por revisar</li>
			<li><i class="celda bloqueo"></i>Bloqueo</li>
		</ul>
		<p class="mt-2 text-sm" style:color="var(--tenue)">
			Toca un bloque libre para llenar el formulario, o una reserva para ver de quién es. Arrastra,
			o mantén presionado en el celular, para marcar varios: con algo marcado cada toque suma o
			quita, y el menú dice qué puedes hacer.
		</p>
		<div class="mt-3">
			<Grilla
				canchas={data.canchas}
				{bloques}
				{celda}
				alTocar={tocar}
				{ancla}
				bind:seleccion
				alMenu={(donde) => (menu = donde)}
			/>
		</div>
	</section>

	{#if marca}
		<div
			class="acciones fondo-cafe"
			role="group"
			aria-label="Acciones de lo marcado"
			style:--x="{menu?.x ?? 0}px"
			style:--y="{menu?.y ?? 0}px"
			class:junto-al-puntero={!!menu}
		>
			<p class="marcador text-lg">{horaDe(marca.inicio)} a {horaDe(marca.fin)}</p>
			<p class="donde">{nombresMarcados}</p>
			<p class="cuantas">
				{libresAhi} de {data.canchas.length}
				{libresAhi === 1 ? 'cancha libre' : 'canchas libres'} a esa hora
			</p>

			{#if ocupados.length}
				<p class="ojo">
					Ahí ya hay {reservasMarcadas.length}
					{reservasMarcadas.length === 1 ? 'reserva' : 'reservas'} y {bloqueosMarcados.length}
					{bloqueosMarcados.length === 1 ? 'bloqueo' : 'bloqueos'}. Nada se puede poner encima.
				</p>
			{:else if !enteros}
				<p class="ojo">Marca las horas seguidas, sin huecos, para reservar o bloquear.</p>
			{/if}

			{#if canchasMarcadas.length === 1 && !ocupados.length && enteros}
				<button class="boton-sol" onclick={anotarMarcado}>Reservar a mano</button>
			{/if}

			{#if reservasMarcadas.length === 1}
				<a class="boton-linea" href="/admin/reserva/{reservasMarcadas[0].id}">
					Abrir la reserva de {reservasMarcadas[0].nombre ?? 'sin nombre'}
				</a>
			{/if}

			{#if !ocupados.length && enteros}
				<form method="POST" action="?fecha={data.fecha}&/crear" use:enhance={() => async ({ result, update }) => {
					await update({ reset: false });
					if (result.type === 'success') soltar();
				}}>
					<input type="hidden" name="tipo" value="bloqueo" />
					{#each canchasMarcadas as id (id)}<input type="hidden" name="canchas" value={id} />{/each}
					<input type="hidden" name="inicio" value={marca.inicio} />
					<input type="hidden" name="fin" value={marca.fin} />
					<input class="claro" name="nota" maxlength="120" placeholder="Motivo (opcional)" />
					<button class="boton-linea">Bloquear</button>
				</form>
			{/if}

			{#if bloqueosMarcados.length}
				<form method="POST" action="?fecha={data.fecha}&/desbloquear" use:enhance={() => async ({ result, update }) => {
					await update({ reset: false });
					if (result.type === 'success') soltar();
				}}>
					{#each bloqueosMarcados as b (b.id)}<input type="hidden" name="id" value={b.id} />{/each}
					<button class="boton-linea">
						Quitar {bloqueosMarcados.length === 1 ? 'el bloqueo' : `los ${bloqueosMarcados.length} bloqueos`}
					</button>
				</form>
			{/if}

			{#if form && 'error' in form}<p class="error" role="alert">{form.error}</p>{/if}
			<button class="soltar" onclick={soltar}>Soltar lo marcado</button>
		</div>
	{/if}

	<form
		method="POST"
		action="?fecha={data.fecha}&/crear"
		bind:this={formulario}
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
				Lo que cobras
				<input
					class="claro"
					name="total"
					type="number"
					min="0"
					step="0.01"
					placeholder={(tarifa / 100).toFixed(2)}
					bind:value={cobro}
				/>
			</label>
			<p class="nota">Vacío cobra la tarifa de la cancha: {soles(tarifa)}.</p>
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

		{#if form && 'error' in form && !marca}<p class="error" role="alert">{form.error}</p>{/if}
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
	/* Con muchas canchas la cuadrícula se desliza a lo ancho; el formulario se queda quieto. */
	.horarios {
		min-width: 0;
		overflow-x: auto;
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
	/* El menú de lo marcado: una tira al pie en el celular y una ficha junto al puntero en la
	   computadora, donde se abre con clic derecho. */
	.acciones {
		position: fixed;
		z-index: 5;
		right: 0.75rem;
		bottom: 0.75rem;
		left: 0.75rem;
		display: grid;
		gap: 0.5rem;
		padding: 0.9rem 1rem;
		border-radius: 0.8rem;
		box-shadow: 0 10px 30px color-mix(in srgb, var(--color-noche) 45%, transparent);
		font-size: 0.9rem;
	}
	.acciones .donde,
	.acciones .cuantas {
		font-size: 0.8rem;
		opacity: 0.8;
	}
	.acciones .ojo {
		padding-left: 0.6rem;
		border-left: 3px solid var(--color-sol);
		font-size: 0.82rem;
		font-weight: 600;
	}
	.acciones form {
		display: flex;
		gap: 0.4rem;
	}
	.acciones form .claro {
		flex: 1 1 7rem;
		width: auto;
		margin-top: 0;
	}
	.acciones .boton-linea,
	.acciones .boton-sol {
		flex: 0 0 auto;
		width: auto;
		padding-inline: 1rem;
		text-align: center;
	}
	.soltar {
		font-size: 0.8rem;
		text-decoration: underline;
		text-underline-offset: 3px;
		opacity: 0.8;
	}

	.error {
		border-left: 3px solid var(--color-sol);
		padding-left: 0.6rem;
		font-weight: 600;
	}

	@media (min-width: 56rem) {
		.acciones {
			right: auto;
			width: 17rem;
		}
		/* Donde se hizo clic derecho, sin salirse de la pantalla. */
		.junto-al-puntero {
			top: min(var(--y), calc(100dvh - 24rem));
			bottom: auto;
			left: min(var(--x), calc(100vw - 18rem));
		}

		.dia {
			/* La cuadrícula mide lo que miden sus canchas: con 1fr el hueco entre ella y el
			   formulario crecía con la pantalla. */
			grid-template-columns: minmax(0, max-content) 19rem;
			justify-content: center;
			align-items: start;
		}
		.formulario {
			position: sticky;
			top: 1.5rem;
		}
	}
</style>
