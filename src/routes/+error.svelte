<script lang="ts">
	import { page } from '$app/state';
	import balon from '#lib/assets/balon-cesped.webp';

	// Un 404 trae un mensaje nuestro, escrito para quien lo lee. El 403 no: SvelteKit tiene los
	// suyos propios y en inglés, así que esa pantalla lleva siempre el mismo texto.
	const titulo = $derived(
		page.status === 404
			? // El mensaje del servidor viene con punto final; un titular no lo lleva.
				(page.error?.message ?? 'No encontramos esta página').replace(/\.$/, '')
			: page.status === 403
				? 'Esta parte no es para tu cuenta'
				: 'Algo falló de nuestro lado'
	);
	const ayuda = $derived(
		page.status === 404
			? 'Revisa el enlace. Si te lo pasaron por WhatsApp, pide que te lo manden de nuevo.'
			: page.status === 403
				? 'Si crees que deberías entrar aquí, escribe a Reserva11.'
				: 'Vuelve a intentarlo en un momento.'
	);
</script>

<svelte:head>
	<title>{titulo}</title>
</svelte:head>

<main class="fondo-cafe grid min-h-dvh place-items-center px-4 py-10">
	<div class="w-full max-w-sm text-center">
		<img class="balon" src={balon} alt="" width="280" height="266" />
		<h1 class="marcador mt-2 text-3xl">{titulo}</h1>
		<p class="mt-2 text-sm opacity-80">{ayuda}</p>
		<!-- shortcut: un solo complejo en el piloto; al sumar el segundo, volver al que trajo al jugador -->
		<a class="boton-sol mt-6" href="/totogol">Ver horarios libres</a>
	</div>
</main>

<style>
	.balon {
		width: 100%;
		max-width: 17rem;
		height: auto;
		margin-inline: auto;
		/* El césped termina en un corte recto: se desvanece para que no parezca recortado. */
		mask-image: linear-gradient(to bottom, #000 68%, transparent);
	}
</style>
