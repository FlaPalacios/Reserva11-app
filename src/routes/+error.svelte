<script lang="ts">
	import { page } from '$app/state';
	import balon from '#lib/assets/balon-cesped.webp';

	// Dónde estaba el que se topó con esto, para devolverlo ahí y no a la página de una cancha.
	// Dentro de una cancha (su reserva, su boleta) se vuelve a sus horarios; si lo que falló es la
	// cancha misma, ese enlace sería el mismo 404, así que ahí manda la portada.
	const dentroDeCancha = $derived(!!page.params.complejo && page.url.pathname.split('/').length > 2);
	const salida = $derived(
		dentroDeCancha
			? { href: `/${page.params.complejo}`, texto: 'Ver horarios libres' }
			: page.url.pathname.startsWith('/admin') && page.status !== 410
				? { href: '/admin', texto: 'Volver al panel' }
				: { href: '/', texto: 'Ir al inicio' }
	);
	const enPanel = $derived(page.url.pathname.startsWith('/admin'));

	// Cuando el mensaje es nuestro vale más que cualquier texto general: lo escribimos para este
	// caso. SvelteKit pone "Internal Error" y "Not Found" cuando nadie escribió uno.
	const propio = $derived(
		page.error?.message && !/^(internal error|not found)$/i.test(page.error.message)
			? page.error.message
			: ''
	);
	// Un titular no lleva punto final; el mensaje del servidor sí viene con uno.
	const titulo = $derived(
		page.status === 404 || page.status === 410
			? (propio || 'No encontramos esta página').replace(/\.$/, '')
			: page.status === 403
				? 'Esta parte no es para tu cuenta'
				: page.status === 400 || page.status === 409
					? (propio || 'Ese pedido no se puede atender').replace(/\.$/, '')
					: enPanel
						? 'Esta pantalla no se pudo abrir'
						: 'Algo falló de nuestro lado'
	);
	// 410 es una cancha que Reserva11 suspendió: no hay enlace que revisar.
	const ayuda = $derived(
		page.status === 410
			? enPanel
				? 'Escríbele a Reserva11 para volver a activarla. Tus reservas y tus datos siguen guardados.'
				: 'Mientras tanto, para reservar escríbele a la cancha por WhatsApp.'
			: page.status === 404
				? enPanel
					? 'Esa dirección del panel ya no existe. Entra de nuevo desde el menú.'
					: 'Revisa el enlace. Si te lo pasaron por WhatsApp, pide que te lo manden de nuevo.'
				: page.status === 403
					? 'Si crees que deberías entrar aquí, escribe a Reserva11.'
					: page.status === 400 || page.status === 409
						? 'Cambia lo que pediste y vuelve a intentarlo.'
						: enPanel
							? 'Tus reservas están a salvo. Vuelve a entrar; si sigue igual, avísale a Reserva11.'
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
		<a class="boton-sol mt-6" href={salida.href}>{salida.texto}</a>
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
