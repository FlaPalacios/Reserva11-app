<script lang="ts">
	import { enhance } from '$app/forms';
	import { MAX_DESCRIPCION, MAX_FOTOS, SERVICIOS } from '#lib/dominio/perfil.ts';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	const p = $derived(data.perfil);
	let guardando = $state(false);
</script>

<svelte:head>
	<title>Perfil - {p.nombre}</title>
</svelte:head>

<h1 class="marcador text-3xl">Tu perfil</h1>
<p class="mt-2 text-sm" style:color="var(--tenue)">
	Esto es lo que ve el jugador cuando abre el enlace de tu cancha, antes de elegir su horario.
</p>

<form
	method="POST"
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
		<textarea name="descripcion" rows="4" maxlength={MAX_DESCRIPCION}>{p.descripcion}</textarea>
		<small>Cuenta cómo es el local en dos o tres líneas. Máximo {MAX_DESCRIPCION} caracteres.</small>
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

	<label>
		Fotos del local
		<textarea name="fotos" rows="3" placeholder="https://...">{p.fotos}</textarea>
		<small>
			Hasta {MAX_FOTOS} enlaces de foto, uno por línea. Por ahora se pegan a mano desde Cloudinary;
			subirlas desde aquí queda para cuando tengamos la cuenta.
		</small>
	</label>

	{#if form && 'error' in form}<p class="aviso error" role="alert">{form.error}</p>{/if}
	{#if form && 'ok' in form}<p class="aviso bien" role="status">Guardado. Así lo ve el jugador ahora.</p>{/if}

	<button class="boton-sol" disabled={guardando}>{guardando ? 'Guardando...' : 'Guardar cambios'}</button>
</form>

<style>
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
		background: var(--color-blanco);
		font-size: 1rem;
		font-weight: 400;
	}
	textarea {
		resize: vertical;
		line-height: 1.45;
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
		border-left: 3px solid var(--color-cafe);
		background: var(--color-blanco);
	}
	.aviso.bien {
		border-left: 3px solid var(--color-sol);
		background: var(--color-blanco);
	}
</style>
