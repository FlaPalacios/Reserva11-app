<script lang="ts">
	import { enhance } from '$app/forms';
	import atardecer from '#lib/assets/cancha-atardecer.webp';
	import cancha5v5 from '#lib/assets/canchas/5v5.webp';
	import cancha7v7 from '#lib/assets/canchas/7v7.webp';
	import cancha11v11 from '#lib/assets/canchas/11v11.webp';
	import Grilla from '#lib/Grilla.svelte';
	import { afterNavigate, invalidateAll } from '$app/navigation';
	import { adelantoDe, precioReserva, soles } from '#lib/dominio/precio.ts';
	import { canchasDeReserva, MINUTOS_MAX, MINUTOS_MIN } from '#lib/dominio/reserva.ts';
	import { bloquesEntre, fechaCorta, horaDe, sumarMinutos, tipoDia } from '#lib/dominio/tiempo.ts';
	import type { Formato } from '#lib/server/db/schema.ts';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();

	type Seleccion = { canchaId: number; inicio: string; minutos: number; grande: boolean };
	let sel = $state<Seleccion | null>(null);
	let aviso = $state('');
	let enviando = $state(false);
	afterNavigate(() => {
		sel = null;
		aviso = '';
	});

	const cierre = $derived(`${data.fecha}T${data.complejo.horaCierre}`);
	const bloques = $derived(bloquesEntre(`${data.fecha}T${data.complejo.horaApertura}`, cierre));
	const ocupacion = $derived(new Map(data.ocupacion.map((o) => [`${o.canchaId}|${o.inicio}`, o.estado])));
	const tarifasDelDia = $derived(data.tarifas.filter((t) => t.tipoDia === tipoDia(data.fecha)));

	function estadoDe(canchaId: number, inicio: string) {
		const e = ocupacion.get(`${canchaId}|${inicio}`);
		if (e) return e === 'pendiente' ? 'pendiente' : 'ocupado';
		return inicio < data.ahora ? 'pasado' : 'libre';
	}

	const idsDe = (canchaId: number, grande: boolean) => canchasDeReserva(data.canchas, canchaId, grande);

	function cabe(s: Seleccion) {
		const fin = sumarMinutos(s.inicio, s.minutos);
		return (
			fin <= cierre &&
			idsDe(s.canchaId, s.grande).every((id) =>
				bloquesEntre(s.inicio, fin).every((b) => estadoDe(id, b) === 'libre')
			)
		);
	}

	function tocar(canchaId: number, inicio: string) {
		const nueva = { canchaId, inicio, minutos: MINUTOS_MIN, grande: false };
		if (cabe(nueva)) {
			sel = nueva;
			aviso = '';
		} else {
			sel = null;
			aviso = `A las ${horaDe(inicio)} no queda una hora completa libre en esa cancha.`;
		}
	}

	const fin = $derived(sel ? sumarMinutos(sel.inicio, sel.minutos) : '');
	const idsSel = $derived(sel ? idsDe(sel.canchaId, sel.grande) : []);
	const canchaSel = $derived(data.canchas.find((c) => c.id === sel?.canchaId));
	const total = $derived(sel ? precioReserva(data.tarifas, sel.inicio, fin, sel.grande) : 0);
	const adelanto = $derived(adelantoDe(total, data.complejo.porcentajeAdelanto));
	const puedeMas = $derived(!!sel && sel.minutos < MINUTOS_MAX && cabe({ ...sel, minutos: sel.minutos + 30 }));
	const puedeGrande = $derived(!!sel && !!canchaSel?.grupoGrande && cabe({ ...sel, grande: true }));

	const elegido = (canchaId: number, inicio: string) =>
		!!sel && idsSel.includes(canchaId) && inicio >= sel.inicio && inicio < fin;

	// Lo primero que quiere saber un jugador: a qué hora puede entrar. Se calcula sobre la misma
	// ocupación que pinta la cuadrícula, así nunca anuncia un horario que la cuadrícula da por ocupado.
	// shortcut: data.ahora se fija al cargar, con la pestaña abierta una hora el aviso envejece;
	// llamar a invalidateAll cada minuto si se nota el desfase.
	const esHoy = $derived(data.fecha === data.ahora.slice(0, 10));
	const diaDicho = $derived(esHoy ? 'hoy' : `el ${fechaCorta(data.fecha)}`);
	const proximo = $derived.by(() => {
		for (const b of bloques) {
			if (b < data.ahora) continue;
			const libres = data.canchas.filter((c) =>
				cabe({ canchaId: c.id, inicio: b, minutos: MINUTOS_MIN, grande: false })
			);
			if (libres.length) return { bloque: b, canchas: libres.length };
		}
		return null;
	});
	// Solo hoy hay horas pasadas que saltar. En otro día la cuadrícula se ve entera desde arriba,
	// y saltar al primer hueco libre solo escondería la cabecera y los botones de día.
	const ancla = $derived.by(() => {
		if (!esHoy) return undefined;
		const b = proximo?.bloque ?? bloques.find((x) => x >= data.ahora);
		return b === bloques[0] ? undefined : b;
	});

	const DIBUJO: Record<Formato, { src: string; ancho: number; alto: number }> = {
		'5v5': { src: cancha5v5, ancho: 240, alto: 331 },
		'7v7': { src: cancha7v7, ancho: 300, alto: 349 },
		'11v11': { src: cancha11v11, ancho: 420, alto: 342 }
	};
	const formatoSel = $derived(
		sel?.grande ? (canchaSel?.formatoGrande ?? null) : (canchaSel?.formato ?? null)
	);

	const duracion = (min: number) => (min % 60 ? `${Math.floor(min / 60)} h 30 min` : `${min / 60} h`);
	const nombreSel = $derived(
		sel?.grande
			? `${canchaSel?.grupoGrande} (${data.canchas.filter((c) => idsSel.includes(c.id)).map((c) => c.numero).join(' y ')})`
			: canchaSel?.nombre
	);

</script>

<svelte:head>
	<title>{data.complejo.nombre} - Reserva tu cancha</title>
</svelte:head>

<header class="fondo-cafe cabecera px-4 pt-6" style:--foto="url({atardecer})">
	<div class="mx-auto max-w-xl">
		<h1 class="marcador text-4xl">{data.complejo.nombre}</h1>
		<p class="mt-2 text-sm">{data.complejo.direccion}</p>
	</div>

	<nav class="dias mx-auto mt-5 max-w-xl" aria-label="Elegir día">
		{#each data.dias as dia, i (dia)}
			<a href="?fecha={dia}" aria-current={dia === data.fecha ? 'date' : undefined} data-sveltekit-noscroll>
				<span>{i === 0 ? 'Hoy' : fechaCorta(dia).split(' ')[0]}</span>
				<strong class="marcador">{Number(dia.slice(8))}</strong>
			</a>
		{/each}
	</nav>

	<p class="franja mt-5" aria-live="polite">
		{#if proximo}
			Primer horario libre<span class="solo-lectores"> {diaDicho}</span>
			<strong class="marcador">{horaDe(proximo.bloque)}</strong>
			<span>en {proximo.canchas === 1 ? 'una cancha' : `${proximo.canchas} canchas`}</span>
		{:else}
			<span>Ya no queda una hora completa libre {diaDicho}. Mira otro día.</span>
		{/if}
	</p>
</header>

<main class="mx-auto max-w-xl px-4 pt-4" class:con-panel={sel}>
	<ul class="leyenda" aria-label="Significado de los colores">
		<li><i class="celda libre"></i>Libre</li>
		<li><i class="celda ocupado"></i>Ocupado</li>
		<li><i class="celda pendiente"></i>Por confirmar</li>
		<li><i class="celda elegido"></i>Tu horario</li>
		{#if esHoy}<li><i class="celda pasado"></i>Ya pasó</li>{/if}
	</ul>

	<p class="aviso" role="status">{aviso}</p>

	<Grilla
		canchas={data.canchas}
		{bloques}
		celda={(canchaId, b) => {
			const estado = elegido(canchaId, b) ? 'elegido' : estadoDe(canchaId, b);
			return { estado, inactiva: estado !== 'libre' && estado !== 'elegido' };
		}}
		alTocar={tocar}
		{ancla}
	/>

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

{#if sel}
	<form
		method="POST"
		class="panel fondo-cafe"
		use:enhance={() => {
			enviando = true;
			return async ({ result, update }) => {
				await update({ reset: false });
				enviando = false;
				// Si salió bien ya estamos en la boleta: esta página se desmontó y su data ya no existe.
				if (result.type !== 'failure') return;
				// Tras un rechazo la cuadrícula puede estar desactualizada: se recarga y se suelta lo que ya no cabe.
				await invalidateAll();
				if (sel && !cabe(sel)) sel = null;
			};
		}}
	>
		<input type="hidden" name="canchaId" value={sel.canchaId} />
		<input type="hidden" name="inicio" value={sel.inicio} />
		<input type="hidden" name="fin" value={fin} />

		<div class="mx-auto max-w-xl">
			<div class="flex items-start justify-between gap-3">
				<div class="flex items-start gap-3">
					{#if formatoSel}
						<img
							class="dibujo"
							src={DIBUJO[formatoSel].src}
							alt=""
							width={DIBUJO[formatoSel].ancho}
							height={DIBUJO[formatoSel].alto}
						/>
					{/if}
					<div>
						<p class="marcador text-2xl">{nombreSel}</p>
						{#if formatoSel}<p class="text-sm opacity-80">Para {formatoSel.replace('v', ' contra ')}</p>{/if}
						<p class="text-sm opacity-80">{fechaCorta(sel.inicio)}, {horaDe(sel.inicio)} a {horaDe(fin)}</p>
					</div>
				</div>
				<button type="button" class="cerrar" onclick={() => (sel = null)}>Quitar</button>
			</div>

			<div class="mt-3 flex items-center justify-between gap-3">
				<div class="pasos" role="group" aria-label="Duración">
					<button type="button" disabled={sel.minutos <= MINUTOS_MIN} onclick={() => sel && (sel.minutos -= 30)} aria-label="Media hora menos">&minus;</button>
					<output>{duracion(sel.minutos)}</output>
					<button type="button" disabled={!puedeMas} onclick={() => sel && (sel.minutos += 30)} aria-label="Media hora más">+</button>
				</div>
				{#if canchaSel?.grupoGrande}
					<label class="grande" class:apagado={!puedeGrande && !sel.grande}>
						<input type="checkbox" name="esGrande" bind:checked={sel.grande} disabled={!puedeGrande && !sel.grande} />
						Cancha grande
					</label>
				{/if}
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
			<button class="boton-sol mt-2" disabled={enviando}>Separar horario</button>
			<p class="mt-2 text-xs opacity-70">
				Usamos tu nombre y celular solo para gestionar esta reserva (Ley 29733).
			</p>
		</div>
	</form>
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
	.dibujo {
		width: 4.5rem;
		height: auto;
		flex: none;
	}

	.dias {
		display: grid;
		grid-template-columns: repeat(7, 1fr);
		gap: 0.35rem;
	}
	.dias a {
		display: grid;
		justify-items: center;
		padding: 0.45rem 0;
		border-radius: 0.5rem;
		border: 1px solid color-mix(in srgb, var(--color-niebla) 22%, transparent);
		font-size: 0.75rem;
	}
	.dias strong {
		font-size: 1.15rem;
	}
	.dias a[aria-current] {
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

	.aviso {
		min-height: 1.25rem;
		margin-top: 0.5rem;
		font-size: 0.85rem;
		font-weight: 600;
	}

	main.con-panel {
		padding-bottom: 24rem;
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
	.cerrar {
		font-size: 0.85rem;
		text-decoration: underline;
		padding: 0.25rem;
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
	.pasos button:disabled,
	.grande.apagado {
		opacity: 0.35;
	}
	.pasos output {
		min-width: 5rem;
		text-align: center;
		font-weight: 700;
	}
	.grande {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		font-size: 0.9rem;
	}
	.grande input {
		width: 1.25rem;
		height: 1.25rem;
		accent-color: var(--color-sol);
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
