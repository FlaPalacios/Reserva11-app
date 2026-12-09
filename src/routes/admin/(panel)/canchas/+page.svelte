<script lang="ts">
	import { enhance } from '$app/forms';
	import Estado from '#lib/Estado.svelte';
	import Icono from '#lib/Icono.svelte';
	import { DIBUJO } from '#lib/dibujos.ts';
	import { soles } from '#lib/dominio/precio.ts';
	import { TAMANO, TAMANOS } from '#lib/dominio/tamano.ts';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();

	// Arranca en lo que la cancha tiene guardado, y vuelve a eso después de guardar.
	let modo = $state<'porcentaje' | 'fijo'>('porcentaje');
	$effect.pre(() => {
		modo = data.adelanto.adelantoFijo === null ? 'porcentaje' : 'fijo';
	});

	const DIAS = { semana: 'Lunes a viernes', finde: 'Sábado y domingo' } as const;
	type TipoDia = keyof typeof DIAS;

	// Apagar una cancha con partidos por jugar no los cancela, pero el dueño tiene que saberlo.
	function avisoApagar(e: MouseEvent, c: (typeof data.canchas)[number]) {
		if (!c.activa || !c.futuras) return;
		const n = c.futuras === 1 ? '1 reserva por jugar' : `${c.futuras} reservas por jugar`;
		if (!confirm(`${c.nombre} tiene ${n}. Se mantienen, pero la cancha deja de ofrecerse. ¿Desactivarla?`))
			e.preventDefault();
	}

	const deDia = (tipo: TipoDia) => data.tarifas.filter((t) => t.tipoDia === tipo);
	const enSoles = (centimos: number) => (centimos / 100).toFixed(2);
	const enTexto = (horas: { inicio: string; fin: string }[]) =>
		horas.map((h) => `${h.inicio} a ${h.fin}`).join(', de ');
</script>

<svelte:head>
	<title>Canchas - {data.complejo.nombre}</title>
</svelte:head>

<div class="columna">
	<header>
		<h1 class="marcador text-3xl">Tus canchas</h1>
		<p class="entrada">
			Lo que cargas aquí es lo que el jugador ve en tu página: cuántas canchas alquilas, de qué
			tamaño es cada una y cuánto cuesta la hora.
		</p>
	</header>

	{#if form && 'error' in form}<p class="aviso error" role="alert">{form.error}</p>{/if}
	{#if form && ('ok' in form || 'adelanto' in form)}<p class="aviso" role="status">Listo, se guardó.</p>{/if}

	<section class="caja">
		<h2 class="marcador text-xl">Canchas que alquilas ({data.canchas.length})</h2>

		<ul class="lista">
			{#each data.canchas as c (c.id)}
				<li class="cancha">
					<img src={DIBUJO[c.tamano].src} alt="" width="80" height="110" loading="lazy" />
					<form method="POST" action="?/editar" use:enhance class="campos">
						<input type="hidden" name="id" value={c.id} />
						<label>
							Nombre
							<input class="claro" name="nombre" value={c.nombre} required minlength="2" maxlength="40" />
						</label>
						<label>
							Tamaño
							<select class="claro" name="tamano" value={c.tamano}>
								{#each TAMANOS as t (t)}<option value={t}>{TAMANO[t].nombre} ({TAMANO[t].ideal})</option>{/each}
							</select>
						</label>
						<button class="guardar">Guardar</button>
					</form>
					<form method="POST" action="?/activar" use:enhance>
						<input type="hidden" name="id" value={c.id} />
						<input type="hidden" name="activa" value={c.activa ? 'no' : 'si'} />
						<button
							class="interruptor"
							role="switch"
							aria-checked={c.activa}
							aria-label="{c.nombre} {c.activa ? 'activa' : 'inactiva'}"
							title={c.activa ? 'Desactivar' : 'Volver a activar'}
							onclick={(e) => avisoApagar(e, c)}
						>
							<Estado activo={c.activa} texto={['Activa', 'Inactiva']} />
						</button>
					</form>
					<form method="POST" action="?/quitar" use:enhance>
						<input type="hidden" name="id" value={c.id} />
						<button
							class="quitar"
							onclick={(e) => confirm(`¿Quitar ${c.nombre}? Solo se puede si nunca tuvo reservas.`) || e.preventDefault()}
						>
							Quitar
						</button>
					</form>
				</li>
			{/each}
		</ul>

		<form method="POST" action="?/crear" use:enhance class="alta">
			<p class="titulo-chico">Agregar otra cancha</p>
			<div class="fila">
				<label>
					Nombre
					<input class="claro" name="nombre" required minlength="2" maxlength="40" placeholder="Cancha 3" />
				</label>
				<label>
					Tamaño
					<select class="claro" name="tamano">
						{#each TAMANOS as t (t)}<option value={t}>{TAMANO[t].nombre} ({TAMANO[t].ideal})</option>{/each}
					</select>
				</label>
				<button class="boton-sol">Agregar</button>
			</div>
		</form>
	</section>

	<section class="caja">
		<h2 class="marcador text-xl">Precio por hora</h2>
		<p class="entrada">
			El precio va por franja de horas, no por cancha: una cancha suelta cobra el precio de media y
			dos juntas cobran el de grande. Tu horario de atención es de {data.horario.horaApertura} a {data
				.horario.horaCierre}.
		</p>

		{#each Object.entries(DIAS) as [tipo, titulo] (tipo)}
			{@const faltan = data.sinPrecio[tipo as TipoDia]}
			<div class="dia">
				<h3>{titulo}</h3>

				{#if faltan.length}
					<p class="aviso error">
						Sin precio de {enTexto(faltan)}. Nadie puede reservar esas horas hasta que les pongas una
						franja.
					</p>
				{/if}

				<ul class="franjas">
					{#each deDia(tipo as TipoDia) as t (t.id)}
						<li>
							<form method="POST" action="?/franja" use:enhance class="franja">
								<input type="hidden" name="id" value={t.id} />
								<input type="hidden" name="tipoDia" value={tipo} />
								<label>Desde<input class="claro" name="horaInicio" type="time" step="1800" value={t.horaInicio} required /></label>
								<label>Hasta<input class="claro" name="horaFin" type="time" step="1800" value={t.horaFin} required /></label>
								<label>Media<input class="claro" name="precioMedia" type="number" min="1" max="1000" step="0.5" value={enSoles(t.precioMedia)} required /></label>
								<label>Grande<input class="claro" name="precioGrande" type="number" min="1" max="1000" step="0.5" value={enSoles(t.precioGrande)} required /></label>
								<button class="guardar">Guardar</button>
							</form>
							<form method="POST" action="?/quitarFranja" use:enhance>
								<input type="hidden" name="id" value={t.id} />
								<button class="quitar" onclick={(e) => confirm('¿Quitar esta franja de precio?') || e.preventDefault()}>
									Quitar
								</button>
							</form>
						</li>
					{/each}
				</ul>

				<form method="POST" action="?/franja" use:enhance class="franja nueva">
					<input type="hidden" name="tipoDia" value={tipo} />
					<label>Desde<input class="claro" name="horaInicio" type="time" step="1800" value={data.horario.horaApertura} required /></label>
					<label>Hasta<input class="claro" name="horaFin" type="time" step="1800" value={data.horario.horaCierre} required /></label>
					<label>Media<input class="claro" name="precioMedia" type="number" min="1" max="1000" step="0.5" placeholder="50" required /></label>
					<label>Grande<input class="claro" name="precioGrande" type="number" min="1" max="1000" step="0.5" placeholder="90" required /></label>
					<button class="boton-linea">Agregar franja</button>
				</form>
			</div>
		{/each}

		<p class="pie-nota">
			<Icono cual="cancha" />
			Hoy una hora de cancha media sale
			{#if data.tarifas.length}
				desde {soles(Math.min(...data.tarifas.map((t) => t.precioMedia)))}.
			{:else}
				sin precio cargado.
			{/if}
		</p>
	</section>

	<section class="caja">
		<h2 class="marcador text-xl">Adelanto por Yape</h2>
		<p class="entrada">
			Lo que el jugador yapea para separar su horario. Vale para todas tus canchas y para las
			reservas que entren desde ahora; las que ya existen se quedan con el adelanto que tenían.
		</p>

		<form method="POST" action="?/adelanto" use:enhance class="adelanto">
			<fieldset>
				<legend class="sr-only">Cómo se calcula el adelanto</legend>
				<label class="opcion">
					<input type="radio" name="modo" value="porcentaje" bind:group={modo} />
					Un porcentaje del total
				</label>
				<label class="opcion">
					<input type="radio" name="modo" value="fijo" bind:group={modo} />
					Un monto fijo
				</label>
			</fieldset>

			{#if modo === 'porcentaje'}
				<label>
					Porcentaje
					<select class="claro" name="porcentaje" value={data.adelanto.porcentajeAdelanto}>
						{#each data.adelanto.opciones as p (p)}
							<option value={p}>{p}%{p === 50 ? ' (como viene)' : ''}</option>
						{/each}
					</select>
				</label>
			{:else}
				<label>
					Monto en soles
					<input
						class="claro"
						name="fijo"
						type="number"
						min="1"
						max="500"
						step="0.5"
						value={data.adelanto.adelantoFijo === null ? '' : enSoles(data.adelanto.adelantoFijo)}
						placeholder="20"
						required
					/>
				</label>
			{/if}
			<button class="guardar">Guardar</button>
		</form>
		<p class="pie-nota">
			{#if data.adelanto.adelantoFijo === null}
				Hoy pides el {data.adelanto.porcentajeAdelanto}% del total.
			{:else}
				Hoy pides {soles(data.adelanto.adelantoFijo)} por reserva, o el total si la reserva cuesta
				menos.
			{/if}
		</p>
	</section>
</div>

<style>
	.columna {
		display: grid;
		gap: 1.5rem;
		max-width: 54rem;
		margin-inline: auto;
	}
	.entrada {
		margin-top: 0.5rem;
		max-width: 62ch;
		color: var(--tenue);
		font-size: 0.95rem;
	}
	.caja {
		padding: 1.1rem 1.25rem 1.25rem;
		border: 1px solid var(--linea);
		border-radius: 0.8rem;
		background: var(--superficie);
	}
	.aviso {
		padding: 0.7rem 0.9rem;
		border-radius: 0.6rem;
		border-left: 3px solid var(--color-sol);
		background: var(--linea);
		font-size: 0.9rem;
		font-weight: 600;
	}
	.aviso.error {
		border-left-color: var(--tenue);
	}

	.lista {
		display: grid;
		gap: 0.6rem;
		margin-top: 0.9rem;
	}
	.cancha {
		display: flex;
		align-items: end;
		flex-wrap: wrap;
		gap: 0.75rem;
		padding: 0.75rem;
		border: 1px solid var(--linea);
		border-radius: 0.6rem;
		transition: border-color 0.16s ease;
	}
	.cancha:hover {
		border-color: var(--borde-celda);
	}
	.cancha img {
		width: 3rem;
		height: auto;
	}
	.campos,
	.fila,
	.franja {
		display: flex;
		align-items: end;
		flex-wrap: wrap;
		gap: 0.6rem;
	}
	.campos {
		flex: 1 1 20rem;
	}
	label {
		display: grid;
		gap: 0.2rem;
		font-size: 0.8rem;
		font-weight: 600;
		color: var(--tenue);
	}
	input[type='number'],
	input[type='time'] {
		width: 6.5rem;
	}

	.guardar,
	.quitar {
		padding: 0.5rem 0.8rem;
		border-radius: 0.45rem;
		font-size: 0.85rem;
		font-weight: 600;
		transition:
			background 0.16s ease,
			color 0.16s ease;
	}
	.guardar {
		border: 1px solid var(--borde-celda);
	}
	.guardar:hover,
	.guardar:focus-visible {
		background: var(--tinta);
		color: var(--papel);
	}
	.quitar {
		color: var(--tenue);
		text-decoration: underline;
		text-underline-offset: 3px;
	}
	.quitar:hover {
		color: var(--tinta);
	}
	/* El interruptor es la propia etiqueta de estado: verde activa, roja inactiva. */
	.interruptor {
		padding: 0.2rem;
		border-radius: 1rem;
		line-height: 1;
	}
	.interruptor:hover {
		filter: brightness(0.95);
	}

	.alta {
		margin-top: 1rem;
		padding-top: 1rem;
		border-top: 1px solid var(--linea);
	}
	.titulo-chico {
		width: 100%;
		margin-bottom: 0.5rem;
		font-weight: 700;
	}

	.dia {
		margin-top: 1.25rem;
	}
	.dia h3 {
		padding-bottom: 0.4rem;
		border-bottom: 1px solid var(--linea);
		font-weight: 700;
	}
	.dia .aviso {
		margin-top: 0.7rem;
	}
	.franjas {
		display: grid;
		gap: 0.5rem;
		margin-top: 0.7rem;
	}
	.franjas li {
		display: flex;
		align-items: end;
		flex-wrap: wrap;
		gap: 0.75rem;
	}
	.nueva {
		margin-top: 0.8rem;
		padding-top: 0.8rem;
		border-top: 1px dashed var(--linea);
	}
	.boton-linea,
	.boton-sol {
		width: auto;
	}

	.adelanto {
		display: flex;
		align-items: end;
		flex-wrap: wrap;
		gap: 0.9rem;
		margin-top: 0.9rem;
	}
	fieldset {
		display: grid;
		gap: 0.35rem;
	}
	.opcion {
		display: flex;
		align-items: center;
		gap: 0.45rem;
		font-size: 0.9rem;
		color: var(--tinta);
	}
	.opcion input {
		accent-color: var(--tinta);
	}

	.pie-nota {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		margin-top: 1.25rem;
		font-size: 0.9rem;
		color: var(--tenue);
	}
</style>
