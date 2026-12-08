<script lang="ts">
	import { enhance } from '$app/forms';
	import Icono from '#lib/Icono.svelte';
	import { crece } from '#lib/crece.ts';
	import {
		MAX_DESCRIPCION,
		MAX_FOTOS,
		MAX_MENSAJE_BOLETA,
		MAX_PESO_FOTO,
		MAX_REGLAS,
		SERVICIOS
	} from '#lib/dominio/perfil.ts';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	const p = $derived(data.perfil);
	let guardando = $state(false);
	const quedan = $derived(MAX_FOTOS - p.fotos.length);
</script>

<svelte:head>
	<title>Mi página - {p.nombre}</title>
</svelte:head>

<div class="columna">
<header class="titulo">
	<div>
		<h1 class="marcador text-3xl">Tu página</h1>
		<p class="mt-2 text-sm" style:color="var(--tenue)">
			Esto es lo que ve el jugador cuando abre el enlace de tu cancha, antes de elegir su horario.
		</p>
	</div>
	<a class="boton-linea ver" href="/{data.complejo.slug}" target="_blank" rel="noopener">
		<Icono cual="ojo" />Ver cómo lo ven los jugadores
	</a>
</header>

<form
	method="POST"
	enctype="multipart/form-data"
	class="formulario"
	use:enhance={() => {
		guardando = true;
		return async ({ update }) => {
			await update({ reset: false });
			guardando = false;
		};
	}}
>
	<label>
		Nombre de la cancha
		<input name="nombre" required minlength="2" maxlength="60" value={p.nombre} />
	</label>

	<label>
		Dirección
		<input name="direccion" required minlength="5" maxlength="120" value={p.direccion} />
		<small>La que el jugador leería para llegar: calle, número y distrito.</small>
	</label>

	<label>
		WhatsApp
		<input
			name="whatsapp"
			required
			inputmode="tel"
			maxlength="20"
			placeholder="9XXXXXXXX"
			value={p.whatsapp}
		/>
		<small>Al que te escriben los jugadores y al que te yapean el adelanto.</small>
	</label>

	<label>
		Segundo WhatsApp, si tienes
		<input name="telefono2" inputmode="tel" maxlength="20" placeholder="Opcional" value={p.telefono2} />
		<small>Sale escrito en tu página. El botón de WhatsApp sigue yendo al de arriba.</small>
	</label>

	<label>
		Enlace de la ubicación
		<input
			name="mapaUrl"
			type="url"
			inputmode="url"
			maxlength="300"
			placeholder="https://maps.app.goo.gl/..."
			value={p.mapaUrl}
		/>
		<small>Abre Google Maps, busca tu cancha, toca Compartir y pega aquí el enlace.</small>
	</label>

	<label>
		Descripción
		<textarea name="descripcion" rows="2" maxlength={MAX_DESCRIPCION} use:crece>{p.descripcion}</textarea>
		<small>Cuenta cómo es el local en dos o tres líneas. Máximo {MAX_DESCRIPCION} caracteres.</small>
	</label>

	<label>
		Reglas del local
		<textarea name="reglas" rows="2" maxlength={MAX_REGLAS} use:crece>{p.reglas}</textarea>
		<small>
			Lo que el jugador tiene que saber antes de reservar: qué pasa si llueve, con qué zapatillas
			se juega, hasta cuándo puede cancelar. Una regla por línea. Máximo {MAX_REGLAS} caracteres.
		</small>
	</label>

	<label>
		Mensaje en la boleta
		<textarea name="mensajeBoleta" rows="2" maxlength={MAX_MENSAJE_BOLETA} use:crece>{p.mensajeBoleta}</textarea>
		<small>
			Una línea que sale en la boleta del jugador, debajo de su horario. Máximo
			{MAX_MENSAJE_BOLETA} caracteres.
		</small>
	</label>

	<fieldset>
		<legend>Qué tiene tu local</legend>
		<div class="servicios">
			{#each SERVICIOS as s (s.clave)}
				<label class="casilla">
					<input type="checkbox" name="servicios" value={s.clave} checked={p.servicios.includes(s.clave)} />
					{s.nombre}
				</label>
			{/each}
		</div>
	</fieldset>

	<fieldset>
		<legend>Fotos del local</legend>
		{#if p.fotos.length}
			<ul class="galeria">
				{#each p.fotos as clave (clave)}
					<li>
						<img src="/fotos/{clave}" alt="Foto del local" loading="lazy" />
						<label class="casilla">
							<input type="checkbox" name="quitar" value={clave} />
							Quitar
						</label>
					</li>
				{/each}
			</ul>
		{/if}
		<label class="subir" class:lleno={quedan <= 0}>
			<input type="file" name="foto" accept="image/jpeg,image/png,image/webp" multiple disabled={quedan <= 0} />
			<span class="caja-subir">
				<Icono cual="fotos" />
				<span>
					<strong>
						{quedan > 0 ? 'Elegir fotos del local' : `Ya tienes las ${MAX_FOTOS} fotos`}
					</strong>
					<small>
						{#if quedan > 0}
							Puedes sumar {quedan} más, de hasta {MAX_PESO_FOTO / 1024 / 1024} MB cada una.
						{:else}
							Marca "Quitar" en alguna para poder cambiarla.
						{/if}
					</small>
				</span>
			</span>
		</label>
	</fieldset>

	{#if form && 'error' in form}<p class="aviso error" role="alert">{form.error}</p>{/if}
	{#if form && 'ok' in form}
		<p class="aviso bien" role="status">
			Guardado. Así lo ve el jugador ahora.
			{#if form.sinMapa}
				No pude leer la ubicación de ese enlace, así que tu página queda sin el mapa: abre Google
				Maps, busca tu cancha, toca Compartir y pega el enlace otra vez.
			{/if}
		</p>
	{/if}

	<button class="boton-sol" disabled={guardando}>{guardando ? 'Guardando...' : 'Guardar cambios'}</button>
</form>
</div>

<style>
	.columna {
		max-width: 44rem;
		margin-inline: auto;
	}
	.titulo {
		display: flex;
		align-items: start;
		justify-content: space-between;
		gap: 1rem;
		flex-wrap: wrap;
	}
	.ver {
		display: inline-flex;
		align-items: center;
		gap: 0.5rem;
		flex: none;
	}
	.formulario {
		display: grid;
		gap: 1.1rem;
		margin-top: 1.5rem;
	}
	.formulario > label {
		display: grid;
		font-size: 0.85rem;
		font-weight: 600;
	}
	input,
	textarea {
		width: 100%;
		margin-top: 0.3rem;
		padding: 0.65rem 0.7rem;
		border: 1px solid var(--borde-celda);
		border-radius: 0.5rem;
		background: var(--superficie);
		font-size: 1rem;
		font-weight: 400;
	}
	/* Crece con lo que se escribe, de dos líneas a ocho; de ahí en adelante se queda quieta y se
	   lee con su propia barra. El tirador de la esquina sobraba: el alto ya no se elige a mano. */
	textarea {
		resize: none;
		overflow-y: auto;
		line-height: 1.45;
		min-height: calc(2 * 1.45rem + 1.3rem + 2px);
		max-height: calc(8 * 1.45rem + 1.3rem + 2px);
	}
	small {
		margin-top: 0.3rem;
		font-weight: 400;
		color: var(--tenue);
	}

	fieldset {
		border: 1px solid var(--linea);
		border-radius: 0.6rem;
		padding: 0.5rem 0.9rem 0.9rem;
	}
	legend {
		padding-inline: 0.4rem;
		font-size: 0.85rem;
		font-weight: 600;
	}
	.servicios {
		display: grid;
		gap: 0.5rem;
	}
	@media (min-width: 30rem) {
		.servicios {
			grid-template-columns: 1fr 1fr;
		}
	}
	.casilla {
		display: flex;
		align-items: center;
		gap: 0.55rem;
		font-size: 0.9rem;
	}
	.galeria {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(8rem, 1fr));
		gap: 0.7rem;
		margin-bottom: 0.9rem;
	}
	.galeria img {
		width: 100%;
		aspect-ratio: 4 / 3;
		object-fit: cover;
		border-radius: 0.5rem;
		border: 1px solid var(--borde-celda);
	}
	.galeria .casilla {
		margin-top: 0.35rem;
		font-size: 0.85rem;
	}
	/* El selector de archivos del navegador no parece un botón. Se esconde sin sacarlo del
	   tabulador y se dibuja la zona de al lado, que sí se ve tocable. */
	.subir input {
		position: absolute;
		width: 1px;
		height: 1px;
		opacity: 0;
	}
	.caja-subir {
		display: flex;
		align-items: center;
		gap: 0.75rem;
		margin-top: 0.3rem;
		padding: 0.9rem 1rem;
		border: 2px dashed var(--borde-celda);
		border-radius: 0.6rem;
		cursor: pointer;
		transition:
			border-color 0.18s ease,
			background 0.18s ease,
			transform 0.18s ease;
	}
	.subir:hover .caja-subir {
		border-color: var(--tinta);
		background: var(--linea);
		transform: translateY(-2px);
	}
	.subir input:focus-visible + .caja-subir {
		outline: 3px solid var(--tinta);
		outline-offset: 2px;
	}
	.subir.lleno .caja-subir {
		cursor: not-allowed;
		border-style: solid;
		opacity: 0.7;
	}
	.subir.lleno:hover .caja-subir {
		border-color: var(--borde-celda);
		background: none;
		transform: none;
	}
	.caja-subir strong {
		display: block;
		font-size: 0.95rem;
	}
	.galeria li {
		transition: transform 0.18s ease;
	}
	.galeria li:hover {
		transform: translateY(-2px);
	}
	.casilla input {
		width: 1.2rem;
		height: 1.2rem;
		margin: 0;
		flex: none;
		accent-color: var(--color-sol);
	}

	.aviso {
		padding: 0.6rem 0.8rem;
		border-radius: 0.5rem;
		font-size: 0.9rem;
		font-weight: 600;
	}
	.aviso.error {
		border-left: 3px solid var(--borde-celda);
		background: var(--superficie);
	}
	.aviso.bien {
		border-left: 3px solid var(--color-sol);
		background: var(--superficie);
	}
</style>
