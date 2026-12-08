<script lang="ts">
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
</script>

<svelte:head>
	<title>Consultar una reserva - {data.complejo.nombre}</title>
	<meta name="robots" content="noindex" />
</svelte:head>

<main class="fondo-cafe min-h-dvh px-4 py-8">
	<div class="mx-auto max-w-md">
		<p class="text-sm opacity-80">{data.complejo.nombre}</p>
		<h1 class="marcador mt-1 text-4xl">Consultar una reserva</h1>
		<p class="mt-3">
			Escribe el código que te dimos al separar tu horario y te mostramos en qué va: si el pago
			está en revisión, si la cancha ya te confirmó o si el horario venció.
		</p>

		<form method="POST" class="mt-5">
			<label class="campo">
				Código de la reserva
				<input
					name="codigo"
					required
					maxlength="20"
					autocapitalize="characters"
					autocomplete="off"
					spellcheck="false"
					placeholder="{data.complejo.prefijo}-ABC234"
					value={form?.codigo ?? ''}
				/>
			</label>
			{#if form?.error}<p class="error mt-2" role="alert">{form.error}</p>{/if}
			<button class="boton-sol mt-3">Ver mi reserva</button>
		</form>

		<p class="pie">
			¿Perdiste el código? Escribe al
			<a href="https://wa.me/{data.complejo.whatsapp}" target="_blank" rel="noopener">
				WhatsApp de la cancha
			</a>
			con tu nombre y la hora que reservaste.
		</p>

		<a class="volver" href="/{data.complejo.slug}">Volver a los horarios de {data.complejo.nombre}</a>
	</div>
</main>

<style>
	.campo {
		display: grid;
		gap: 0.4rem;
		font-size: 0.9rem;
		font-weight: 700;
	}
	.campo input {
		padding: 0.8rem 0.9rem;
		border: 1px solid color-mix(in srgb, var(--color-niebla) 45%, transparent);
		border-radius: 0.6rem;
		background: color-mix(in srgb, var(--color-noche) 45%, transparent);
		color: var(--color-niebla);
		/* El código se lee en voz alta letra por letra: ancho fijo y bien separado. */
		font-size: 1.4rem;
		font-weight: 700;
		letter-spacing: 0.12em;
		text-transform: uppercase;
	}
	.campo input::placeholder {
		color: color-mix(in srgb, var(--color-niebla) 45%, transparent);
		font-weight: 400;
		letter-spacing: 0.08em;
	}
	.error {
		padding: 0.6rem 0.75rem;
		border-radius: 0.5rem;
		background: var(--color-rojo);
		color: var(--color-blanco);
		font-size: 0.9rem;
	}
	.pie {
		margin-top: 1.6rem;
		font-size: 0.85rem;
		opacity: 0.85;
	}
	.pie a {
		text-decoration: underline;
		text-underline-offset: 3px;
	}
	.volver {
		display: inline-block;
		margin-top: 1.6rem;
		font-size: 0.85rem;
		text-decoration: underline;
		text-underline-offset: 3px;
	}
</style>
