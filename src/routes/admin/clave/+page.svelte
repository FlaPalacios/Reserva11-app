<script lang="ts">
	import logo from '#lib/assets/logo.webp';
	import Pasos from '#lib/Pasos.svelte';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
</script>

<svelte:head>
	<title>Elige tu contraseña - Reserva11</title>
	<meta name="robots" content="noindex" />
</svelte:head>

<main class="fondo-cafe grid min-h-dvh place-items-center px-4 text-center">
	<form method="POST" action="?/cambiar" class="w-full max-w-sm">
		<img src={logo} alt="Reserva11" class="logo mx-auto" width="240" height="80" />
		{#if data.asistente}<div class="mt-5"><Pasos actual={1} /></div>{/if}
		<h1 class="marcador mt-5 text-4xl">Hola, {data.nombre}</h1>
		<p class="mt-2 text-sm opacity-80">
			Entraste con la contraseña que te pasaron. Elige una tuya para seguir: la que te dieron la
			conoce alguien más.
		</p>

		<label class="mt-6 block text-sm">
			La contraseña que te dieron
			<input name="actual" type="password" required autocomplete="current-password" />
		</label>
		<label class="mt-3 block text-sm">
			Tu contraseña nueva
			<input
				name="nueva"
				type="password"
				required
				minlength={data.minPassword}
				maxlength="72"
				autocomplete="new-password"
			/>
		</label>
		<p class="mt-2 text-xs opacity-70">Al menos {data.minPassword} caracteres.</p>

		{#if form && 'error' in form}
			<p class="mt-3 text-sm font-semibold" role="alert">{form.error}</p>
		{/if}

		<button class="boton-sol mt-5">Guardar y entrar</button>
	</form>

	<form method="POST" action="?/salir" class="mt-4">
		<button class="text-sm underline opacity-80">Salir y entrar con otra cuenta</button>
	</form>
</main>

<style>
	.logo {
		width: 15rem;
		height: auto;
	}
	input {
		display: block;
		width: 100%;
		margin-top: 0.25rem;
		padding: 0.7rem 0.75rem;
		border-radius: 0.5rem;
		background: var(--color-niebla);
		color: var(--color-noche);
		font-size: 1rem;
	}
</style>
