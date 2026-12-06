<script lang="ts">
	import logo from '#lib/assets/logo.webp';
	import type { PageProps } from './$types';

	let { form }: PageProps = $props();
</script>

<svelte:head>
	<title>Entrar - Reserva11</title>
	<meta name="robots" content="noindex" />
</svelte:head>

<main class="fondo-cafe grid min-h-dvh place-items-center px-4">
	<form method="POST" class="w-full max-w-sm">
		<img src={logo} alt="Reserva11" class="logo" width="240" height="80" />
		<h1 class="marcador mt-5 text-5xl">Panel de la cancha</h1>
		<p class="mt-2 text-sm opacity-80">Entra para confirmar pagos y ver tus reservas.</p>

		<label class="mt-6 block text-sm">
			Usuario o correo
			<input name="usuario" required maxlength="120" autocomplete="username" value={form?.usuario ?? ''} />
		</label>
		<label class="mt-3 block text-sm">
			Contraseña
			<input name="password" type="password" required autocomplete="current-password" />
		</label>

		{#if form?.error}<p class="mt-3 text-sm font-semibold" role="alert">{form.error}</p>{/if}

		<button class="boton-sol mt-5">Entrar</button>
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
