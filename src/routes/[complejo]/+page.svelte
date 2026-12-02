<script lang="ts">
	import { enhance } from '$app/forms';
	import { afterNavigate, invalidateAll } from '$app/navigation';
	import atardecer from '#lib/assets/cancha-atardecer.webp';
	import { DIBUJO } from '#lib/dibujos.ts';
	import { adelantoDe, precioReserva, soles } from '#lib/dominio/precio.ts';
	import { canchasDeReserva, MINUTOS_MAX, MINUTOS_MIN } from '#lib/dominio/reserva.ts';
	import { TAMANO, TAMANOS, type Tamano } from '#lib/dominio/tamano.ts';
	import { bloquesEntre, fechaCorta, horaDe, sumarMinutos, tipoDia } from '#lib/dominio/tiempo.ts';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();

	// Una opción es una cancha alquilable en ese hueco: cada mitad por su cuenta, o el grupo entero.
	type Opcion = { canchaId: number; grande: boolean; tamano: Tamano; nombre: string; precio: number };

	let cel = $state<{ dia: string; inicio: string } | null>(null);
	let opcion = $state<Opcion | null>(null);
	let minutos = $state(MINUTOS_MIN);
	let enviando = $state(false);

	afterNavigate(() => {
		cel = null;
		opcion = null;
	});

	const tomado = $derived(new Set(data.ocupacion.map((o) => `${o.canchaId}|${o.inicio}`)));
	const cierreDe = (dia: string) => `${dia}T${data.complejo.horaCierre}`;
	// Todos los días abren y cierran igual, así que las filas son las mismas para cada columna.
	const filas = $derived(
		bloquesEntre(`${data.dias[0]}T${data.complejo.horaApertura}`, cierreDe(data.dias[0])).map((b) =>
			b.slice(11)
		)
	);

	function libre(canchaId: number, inicio: string, mins: number) {
		const fin = sumarMinutos(inicio, mins);
		if (inicio < data.ahora || fin > cierreDe(inicio.slice(0, 10))) return false;
		return bloquesEntre(inicio, fin).every((b) => !tomado.has(`${canchaId}|${b}`));
	}

	// null cuando la franja no tiene tarifa cargada. Esas opciones no se ofrecen: el servidor las
	// rechazaría igual y mostrarlas en S/ 0.00 parecería que son gratis.
	function precio(canchaId: number, inicio: string, mins: number, grande: boolean): number | null {
		try {
			return precioReserva(data.tarifas, inicio, sumarMinutos(inicio, mins), grande);
		} catch {
			return null;
		}
	}

	// Qué se puede alquilar en ese bloque por una hora: las mitades sueltas y, si el grupo entero
	// está libre, también la cancha grande.
	function opcionesDe(inicio: string, mins = MINUTOS_MIN): Opcion[] {
		const sueltas = data.canchas.flatMap((c) => {
			const p = libre(c.id, inicio, mins) ? precio(c.id, inicio, mins, false) : null;
			return p === null
				? []
				: [{ canchaId: c.id, grande: false, tamano: c.tamano as Tamano, nombre: c.nombre, precio: p }];
		});

		const grupos = [...new Set(data.canchas.map((c) => c.grupoGrande).filter(Boolean))] as string[];
		const grandes = grupos.flatMap((grupo) => {
			const partes = data.canchas.filter((c) => c.grupoGrande === grupo);
			if (!partes.every((c) => libre(c.id, inicio, mins))) return [];
			const cabeza = partes[0];
			const p = precio(cabeza.id, inicio, mins, true);
			return p === null
				? []
				: [
						{
							canchaId: cabeza.id,
							grande: true,
							tamano: (cabeza.tamanoGrande ?? cabeza.tamano) as Tamano,
							nombre: grupo,
							precio: p
						}
					];
		});
		// Una fila por tamaño: al jugador le da igual qué número de cancha le toca, y entre dos del
		// mismo tamaño se queda con la más barata.
		const porTamano = new Map<Tamano, Opcion>();
		for (const o of [...sueltas, ...grandes]) {
			const previa = porTamano.get(o.tamano);
			if (!previa || o.precio < previa.precio) porTamano.set(o.tamano, o);
		}
		return TAMANOS.flatMap((t) => porTamano.get(t) ?? []);
	}

	// Cuántos días caben a la vez. Tres en un celular, cinco en una pantalla de escritorio.
	let columnas = $state(3);
	$effect(() => {
		const mediano = window.matchMedia('(min-width: 40rem)');
		const ancho = window.matchMedia('(min-width: 64rem)');
		const medir = () => (columnas = ancho.matches ? 5 : mediano.matches ? 4 : 3);
		medir();
		mediano.addEventListener('change', medir);
		ancho.addEventListener('change', medir);
		return () => {
			mediano.removeEventListener('change', medir);
			ancho.removeEventListener('change', medir);
		};
	});

	// El día elegido abre la cuadrícula, salvo al final de la ventana, donde se retrocede para no
	// dejar columnas vacías.
	const visibles = $derived.by(() => {
		const i = Math.max(0, data.dias.indexOf(data.fecha));
		const desde = Math.max(0, Math.min(i, data.dias.length - columnas));
		return data.dias.slice(desde, desde + columnas);
	});

	type Estado = 'libre' | 'ocupado' | 'pasado';
	const rejilla = $derived.by(() => {
		const m = new Map<string, { estado: Estado; resumen: string }>();
		for (const dia of visibles)
			for (const hora of filas) {
				const inicio = `${dia}T${hora}`;
				if (inicio < data.ahora) {
					m.set(inicio, { estado: 'pasado', resumen: '' });
					continue;
				}
				const nombres = [...new Set(opcionesDe(inicio).map((o) => TAMANO[o.tamano].nombre))];
				m.set(inicio, {
					estado: nombres.length ? 'libre' : 'ocupado',
					resumen: nombres.length ? `Libre: ${nombres.join(', ')}` : ''
				});
			}
		return m;
	});

	const nombreDia = (dia: string) => {
		const i = data.dias.indexOf(dia);
		return i === 0 ? 'hoy' : i === 1 ? 'mañana' : fechaCorta(dia);
	};

	// Primer hueco desde el día elegido en adelante; si ese día ya está lleno, salta al siguiente.
	const proximo = $derived.by(() => {
		for (const dia of data.dias.slice(Math.max(0, data.dias.indexOf(data.fecha))))
			for (const hora of filas) {
				const inicio = `${dia}T${hora}`;
				if (inicio >= data.ahora && opcionesDe(inicio).length) return inicio;
			}
		return null;
	});

	// Solo hoy hay horas pasadas que saltar; en otro día la cuadrícula se lee entera desde arriba.
	const ancla = $derived.by(() => {
		if (visibles[0] !== data.dias[0]) return undefined;
		const h = filas.find((x) => `${data.dias[0]}T${x}` >= data.ahora);
		return h === filas[0] ? undefined : h;
	});

	let tira: HTMLElement | undefined = $state();
	$effect(() => {
		tira?.querySelector<HTMLElement>('[aria-current]')?.scrollIntoView({ block: 'nearest', inline: 'center' });
	});

	let caja: HTMLElement | undefined = $state();
	afterNavigate(({ from, to }) => {
		if (from?.route.id === to?.route.id) return;
		caja?.querySelector<HTMLElement>('[data-ancla]')?.scrollIntoView({ block: 'start' });
	});

	let panel: HTMLElement | undefined = $state();
	$effect(() => {
		if (cel) panel?.focus();
	});

	function tocar(inicio: string) {
		cel = { dia: inicio.slice(0, 10), inicio };
		minutos = MINUTOS_MIN;
		const op = opcionesDe(inicio);
		// Con una sola opción no hay nada que elegir: se pasa derecho a los datos.
		opcion = op.length === 1 ? op[0] : null;
	}

	const fin = $derived(cel ? sumarMinutos(cel.inicio, minutos) : '');
	const idsSel = $derived(cel && opcion ? canchasDeReserva(data.canchas, opcion.canchaId, opcion.grande) : []);
	const total = $derived((cel && opcion && precio(opcion.canchaId, cel.inicio, minutos, opcion.grande)) || 0);
	const adelanto = $derived(adelantoDe(total, data.complejo.porcentajeAdelanto));
	// Se mide sobre el bloque elegido: alargar media hora solo vale si las canchas de esa opción
	// siguen libres hasta el nuevo final.
	// shortcut: la opción quedó atada a una cancha concreta, la más barata de su tamaño. Si esa se
	// ocupa más tarde y otra del mismo tamaño sigue libre, no deja alargar aunque se podría.
	// Reelegir la cancha al cambiar la duración cuando alguien se queje.
	const cabe = (mins: number) => {
		const inicio = cel?.inicio;
		return !!inicio && !!opcion && idsSel.every((id) => libre(id, inicio, mins));
	};
	const puedeMas = $derived(minutos < MINUTOS_MAX && cabe(minutos + 30));
	const sigueLibre = $derived(cabe(minutos));

	const elegida = (inicio: string) =>
		!!cel && !!opcion && cel.dia === inicio.slice(0, 10) && inicio >= cel.inicio && inicio < fin;

	const duracion = (min: number) => (min % 60 ? `${Math.floor(min / 60)} h 30 min` : `${min / 60} h`);
	const tarifasDelDia = $derived(data.tarifas.filter((t) => t.tipoDia === tipoDia(data.fecha)));
</script>

<svelte:head>
	<title>{data.complejo.nombre} - Reserva tu cancha</title>
</svelte:head>

<header class="fondo-cafe cabecera px-4 pt-6" style:--foto="url({atardecer})">
	<div class="mx-auto max-w-3xl">
		<h1 class="marcador text-4xl">{data.complejo.nombre}</h1>
		<p class="mt-2 text-sm">{data.complejo.direccion}</p>
		{#if data.complejo.descripcion}
			<p class="descripcion">{data.complejo.descripcion}</p>
		{/if}
		{#if data.complejo.servicios.length}
			<ul class="servicios">
				{#each data.complejo.servicios as s (s.clave)}
					<li>{s.nombre}</li>
				{/each}
			</ul>
		{/if}
		{#if data.complejo.fotos.length}
			<ul class="fotos" style:--cuantas={data.complejo.fotos.length}>
				{#each data.complejo.fotos as foto, i (foto)}
					<li>
						<img src={foto} alt="Foto {i + 1} de {data.complejo.nombre}" loading="lazy" />
					</li>
				{/each}
			</ul>
		{/if}
		<div class="enlaces">
			{#if data.complejo.mapaUrl}
				<a class="boton-linea" href={data.complejo.mapaUrl} target="_blank" rel="noopener">Cómo llegar</a>
			{/if}
			<a class="boton-linea" href="https://wa.me/{data.complejo.whatsapp}" target="_blank" rel="noopener">
				WhatsApp de la cancha
			</a>
		</div>
	</div>

	<nav class="tira mx-auto mt-5 max-w-3xl" aria-label="Elegir día" bind:this={tira}>
		{#each data.dias as dia (dia)}
			<a href="?fecha={dia}" aria-current={dia === data.fecha ? 'date' : undefined} data-sveltekit-noscroll>
				<span>{dia === data.dias[0] ? 'Hoy' : fechaCorta(dia).split(' ')[0]}</span>
				<strong class="marcador">{Number(dia.slice(8))}</strong>
			</a>
		{/each}
	</nav>

	<p class="franja mt-5" aria-live="polite">
		{#if proximo}
			Primer horario libre {nombreDia(proximo.slice(0, 10))},
			<strong class="marcador">{horaDe(proximo)}</strong>
		{:else}
			<span>No queda ningún horario libre en los próximos días. Escribe al WhatsApp de la cancha.</span>
		{/if}
	</p>
</header>

<main class="mx-auto max-w-3xl px-4 pt-4" class:con-panel={cel}>
	<ul class="leyenda" aria-label="Significado de los colores">
		<li><i class="celda libre"></i>Libre</li>
		<li><i class="celda ocupado"></i>Ocupado</li>
		<li><i class="celda pasado"></i>Ya pasó</li>
	</ul>

	<div class="calendario" style:--columnas={columnas} bind:this={caja}>
		<div class="techo"></div>
		{#each visibles as dia (dia)}
			<div class="techo" class:elegido={dia === data.fecha}>
				<span>{dia === data.dias[0] ? 'Hoy' : fechaCorta(dia).split(' ')[0]}</span>
				<strong>{Number(dia.slice(8))}</strong>
			</div>
		{/each}

		{#each filas as hora (hora)}
			{@const enPunto = hora.endsWith(':00')}
			<div class="hora" class:en-punto={enPunto} data-ancla={hora === ancla ? '' : undefined}>
				{enPunto ? hora : ''}
			</div>
			{#each visibles as dia (dia)}
				{@const inicio = `${dia}T${hora}`}
				{@const d = rejilla.get(inicio) ?? { estado: 'ocupado' as Estado, resumen: '' }}
				{@const estado = elegida(inicio) ? 'elegido' : d.estado}
				<button
					type="button"
					class="celda {estado}"
					class:en-punto={enPunto}
					disabled={d.estado !== 'libre'}
					aria-pressed={estado === 'elegido'}
					aria-label="{nombreDia(dia)} {hora}, {d.resumen || estado}"
					data-libre={d.resumen}
					onclick={() => tocar(inicio)}
				></button>
			{/each}
		{/each}
	</div>

	<details class="precios mt-6">
		<summary>Precios por hora, {fechaCorta(data.fecha)}</summary>
		<table class="tarifas">
			<thead>
				<tr><th scope="col">Horario</th><th scope="col">Media cancha</th><th scope="col">Cancha grande</th></tr>
			</thead>
			<tbody>
				{#each tarifasDelDia as t (t.id)}
					<tr>
						<th scope="row">{t.horaInicio} a {t.horaFin}</th>
						<td>{soles(t.precioMedia)}</td>
						<td>{soles(t.precioGrande)}</td>
					</tr>
				{/each}
			</tbody>
		</table>
	</details>

	<p class="mt-5 text-sm" style:color="var(--tenue)">
		Para cancelar o cambiar una reserva, escribe al
		<a class="underline" href="https://wa.me/{data.complejo.whatsapp}" target="_blank" rel="noopener">
			WhatsApp de la cancha
		</a>.
	</p>
	<p class="mt-4 pb-8 text-xs" style:color="var(--tenue)">Reservas en línea con Reserva11</p>
</main>

<svelte:window onkeydown={(e) => e.key === 'Escape' && cel && (cel = null)} />

{#if cel}
	<!-- svelte-ignore a11y_no_noninteractive_element_to_interactive_role -->
	<div
		class="panel fondo-cafe"
		role="dialog"
		aria-label="Reservar {nombreDia(cel.dia)} a las {horaDe(cel.inicio)}"
		tabindex="-1"
		bind:this={panel}
	>
		<div class="mx-auto max-w-xl">
			<div class="flex items-start justify-between gap-3">
				<div>
					<p class="marcador text-2xl">{nombreDia(cel.dia)}, {horaDe(cel.inicio)}</p>
					<p class="text-sm opacity-80">{fechaCorta(cel.dia)}</p>
				</div>
				<button type="button" class="cerrar" onclick={() => (cel = null)}>Cerrar</button>
			</div>

			{#if !opcion}
				<p class="mt-3 text-sm">Elige el tamaño de cancha que quieres a esa hora.</p>
				<ul class="opciones mt-2">
					{#each opcionesDe(cel.inicio) as o (o.tamano)}
						<li>
							<button type="button" onclick={() => (opcion = o)}>
								<img
									class="dibujo"
									src={DIBUJO[o.tamano].src}
									alt=""
									width={DIBUJO[o.tamano].ancho}
									height={DIBUJO[o.tamano].alto}
								/>
								<span class="grow text-left">
									<strong>{TAMANO[o.tamano].nombre}</strong>
									<small>{TAMANO[o.tamano].ideal}</small>
									<small>{o.nombre}</small>
								</span>
								<span class="marcador text-lg whitespace-nowrap">{soles(o.precio)}</span>
							</button>
						</li>
					{/each}
				</ul>
			{:else}
				<form
					method="POST"
					use:enhance={() => {
						enviando = true;
						return async ({ result, update }) => {
							await update({ reset: false });
							enviando = false;
							// Si salió bien ya estamos en la boleta y esta página se desmontó.
							if (result.type !== 'failure') return;
							await invalidateAll();
							if (!sigueLibre) cel = null;
						};
					}}
				>
					<input type="hidden" name="canchaId" value={opcion.canchaId} />
					<input type="hidden" name="inicio" value={cel.inicio} />
					<input type="hidden" name="fin" value={fin} />
					<input type="hidden" name="esGrande" value={opcion.grande ? 'si' : 'no'} />

					<div class="escogida mt-3">
						<img
							class="dibujo"
							src={DIBUJO[opcion.tamano].src}
							alt=""
							width={DIBUJO[opcion.tamano].ancho}
							height={DIBUJO[opcion.tamano].alto}
						/>
						<div class="grow">
							<p class="font-bold">{TAMANO[opcion.tamano].nombre}, {opcion.nombre}</p>
							<p class="text-sm opacity-80">{horaDe(cel.inicio)} a {horaDe(fin)}</p>
						</div>
						<button type="button" class="cerrar" onclick={() => (opcion = null)}>Cambiar</button>
					</div>

					<div class="pasos mt-3" role="group" aria-label="Duración">
						<button type="button" disabled={minutos <= MINUTOS_MIN} onclick={() => (minutos -= 30)} aria-label="Media hora menos">&minus;</button>
						<output>{duracion(minutos)}</output>
						<button type="button" disabled={!puedeMas} onclick={() => (minutos += 30)} aria-label="Media hora más">+</button>
					</div>

					<div class="campos mt-3">
						<label>Nombre<input name="nombre" required minlength="2" maxlength="60" autocomplete="name" value={form?.nombre ?? ''} /></label>
						<label>Celular<input name="telefono" required inputmode="numeric" pattern="9[0-9]{'{8}'}" maxlength="9" autocomplete="tel-national" placeholder="9XXXXXXXX" value={form?.telefono ?? ''} /></label>
					</div>

					{#if form?.error}<p class="error" role="alert">{form.error}</p>{/if}

					<div class="mt-3 flex items-baseline justify-between text-sm">
						<span>Total {soles(total)}</span>
						<span>Adelanto por Yape <strong class="text-base">{soles(adelanto)}</strong></span>
					</div>
					<button class="boton-sol mt-2" disabled={enviando || !sigueLibre}>Separar horario</button>
					<p class="mt-2 text-xs opacity-70">
						Tienes {data.complejo.minutosRetencion} minutos para yapear el adelanto y escribir el código
						de operación. Usamos tu nombre y celular solo para gestionar esta reserva (Ley 29733).
					</p>
				</form>
			{/if}
		</div>
	</div>
{/if}

<style>
	/* La foto va debajo del degradé: se insinúa y no pelea con el texto. */
	.cabecera {
		background-image:
			linear-gradient(170deg, color-mix(in srgb, var(--color-cafe) 70%, transparent) 0 45%, var(--color-noche) 92%),
			var(--foto);
		background-size: cover;
		background-position: 50% 38%;
	}
	.descripcion {
		margin-top: 0.75rem;
		max-width: 46ch;
		font-size: 0.9rem;
		line-height: 1.5;
	}
	.servicios {
		display: flex;
		flex-wrap: wrap;
		gap: 0.4rem;
		margin-top: 0.8rem;
	}
	.servicios li {
		padding: 0.2rem 0.6rem;
		border: 1px solid color-mix(in srgb, var(--color-niebla) 35%, transparent);
		border-radius: 999px;
		font-size: 0.75rem;
	}
	.fotos {
		display: grid;
		grid-template-columns: repeat(var(--cuantas), minmax(0, 1fr));
		gap: 0.4rem;
		margin-top: 0.9rem;
		max-width: 28rem;
	}
	.fotos img {
		width: 100%;
		aspect-ratio: 4 / 3;
		object-fit: cover;
		border-radius: 0.5rem;
	}
	.enlaces {
		display: flex;
		flex-wrap: wrap;
		gap: 0.5rem;
		margin-top: 0.9rem;
	}

	/* Diez días en una tira que se arrastra de lado. */
	.tira {
		display: flex;
		gap: 0.35rem;
		overflow-x: auto;
		scroll-snap-type: x proximity;
		scrollbar-width: none;
		padding-bottom: 0.2rem;
	}
	.tira::-webkit-scrollbar {
		display: none;
	}
	.tira a {
		flex: 0 0 3.2rem;
		display: grid;
		justify-items: center;
		scroll-snap-align: center;
		padding: 0.45rem 0;
		border-radius: 0.5rem;
		border: 1px solid color-mix(in srgb, var(--color-niebla) 22%, transparent);
		font-size: 0.75rem;
	}
	.tira strong {
		font-size: 1.15rem;
	}
	.tira a[aria-current] {
		background: var(--color-niebla);
		color: var(--color-noche);
		border-color: var(--color-niebla);
	}

	/* Única franja amarilla de la página: el dato por el que entra el jugador. */
	.franja {
		margin-inline: -1rem;
		padding: 0.5rem 1rem;
		background: var(--color-sol);
		color: var(--color-noche);
		font-size: 0.9rem;
		text-align: center;
	}
	.franja strong {
		font-size: 1.5rem;
		vertical-align: -0.1rem;
	}

	.calendario {
		display: grid;
		grid-template-columns: 2.75rem repeat(var(--columnas), minmax(0, 1fr));
		gap: 4px;
		margin-top: 0.75rem;
	}
	.techo {
		position: sticky;
		top: 0;
		z-index: 2;
		display: grid;
		justify-items: center;
		padding: 0.35rem 0;
		background: var(--color-niebla);
		font-size: 0.7rem;
		line-height: 1.25;
	}
	.techo strong {
		font-size: 1.1rem;
	}
	.techo.elegido {
		border-bottom: 3px solid var(--color-sol);
	}
	.hora {
		font-size: 0.7rem;
		color: var(--tenue);
		transform: translateY(-0.4rem);
	}
	[data-ancla] {
		scroll-margin-top: 4rem;
	}
	.calendario .celda {
		position: relative;
		aspect-ratio: 1.8 / 1;
		min-height: 2.6rem;
		max-height: 4.25rem;
	}
	.en-punto {
		margin-top: 0.35rem;
	}

	/* En pantallas con mouse el bloque crece un poco y dice qué hay libre. */
	@media (hover: hover) {
		.calendario .celda.libre {
			transition: transform 120ms ease;
		}
		.calendario .celda.libre:hover {
			transform: scale(1.08);
			z-index: 3;
		}
		.calendario .celda.libre:hover::after,
		.calendario .celda.libre:focus-visible::after {
			content: attr(data-libre);
			position: absolute;
			bottom: calc(100% + 6px);
			left: 50%;
			translate: -50% 0;
			z-index: 4;
			padding: 0.3rem 0.5rem;
			border-radius: 0.4rem;
			background: var(--color-noche);
			color: var(--color-niebla);
			font-size: 0.7rem;
			font-weight: 600;
			white-space: nowrap;
			pointer-events: none;
		}
	}
	@media (prefers-reduced-motion: reduce) {
		.calendario .celda.libre {
			transition: none;
		}
		.calendario .celda.libre:hover {
			transform: none;
		}
	}

	.precios summary {
		font-weight: 700;
		font-size: 0.9rem;
		padding: 0.7rem 0;
		cursor: pointer;
	}
	.tarifas {
		width: 100%;
		font-size: 0.85rem;
	}
	.tarifas th,
	.tarifas td {
		text-align: left;
		font-weight: 400;
		padding: 0.3rem 0;
		border-top: 1px solid var(--linea);
	}
	.tarifas thead th {
		color: var(--tenue);
		border-top: 0;
	}

	/* El panel llega a 85dvh: se deja ese mismo hueco para que no tape la última fila. */
	main.con-panel {
		padding-bottom: 85dvh;
	}
	.panel {
		position: fixed;
		inset: auto 0 0 0;
		z-index: 5;
		max-height: 85dvh;
		overflow-y: auto;
		padding: 1rem 1rem calc(1rem + env(safe-area-inset-bottom));
		border-radius: 1rem 1rem 0 0;
	}
	.cerrar {
		font-size: 0.85rem;
		text-decoration: underline;
		padding: 0.25rem;
	}
	.dibujo {
		width: 3rem;
		height: auto;
		flex: none;
	}
	.opciones {
		display: grid;
		gap: 0.5rem;
	}
	.opciones button {
		display: flex;
		align-items: center;
		gap: 0.75rem;
		width: 100%;
		padding: 0.6rem 0.75rem;
		border-radius: 0.6rem;
		border: 1px solid color-mix(in srgb, var(--color-niebla) 40%, transparent);
	}
	.opciones strong,
	.opciones small {
		display: block;
	}
	.opciones small {
		font-size: 0.75rem;
		opacity: 0.8;
	}
	.escogida {
		display: flex;
		align-items: center;
		gap: 0.75rem;
	}
	.pasos {
		display: flex;
		align-items: center;
		gap: 0.6rem;
	}
	.pasos button {
		width: 2.75rem;
		height: 2.75rem;
		border-radius: 0.5rem;
		border: 1px solid color-mix(in srgb, var(--color-niebla) 40%, transparent);
		font-size: 1.3rem;
	}
	.pasos button:disabled {
		opacity: 0.35;
	}
	.pasos output {
		min-width: 5rem;
		text-align: center;
		font-weight: 700;
	}
	.campos {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 0.6rem;
	}
	.campos label {
		font-size: 0.8rem;
	}
	.campos input {
		display: block;
		width: 100%;
		margin-top: 0.2rem;
		padding: 0.65rem 0.7rem;
		border-radius: 0.5rem;
		background: var(--color-niebla);
		color: var(--color-noche);
		font-size: 1rem;
	}
	.error {
		margin-top: 0.6rem;
		padding: 0.5rem 0.7rem;
		border-left: 3px solid var(--color-sol);
		font-size: 0.9rem;
		font-weight: 600;
	}
</style>
