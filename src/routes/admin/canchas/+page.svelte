<script lang="ts">
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();

	const MESES = [
		'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
		'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'
	];
	const mes = $derived(MESES[Number(data.mes.slice(5, 7)) - 1]);
	const total = $derived(data.canchas.reduce((suma, c) => suma + c.cobrables, 0));
</script>

<svelte:head>
	<title>Canchas - Reserva11</title>
	<meta name="robots" content="noindex" />
</svelte:head>

<header class="fondo-cafe px-4 pt-4 pb-3">
	<div class="mx-auto flex max-w-xl items-center justify-between gap-3">
		<p class="marcador text-2xl">Reserva11</p>
		<form method="POST" action="?/salir"><button class="text-sm underline">Salir</button></form>
	</div>
</header>

<main class="mx-auto max-w-xl px-4 py-5">
	<h1 class="marcador text-3xl">Canchas</h1>
	<p class="resumen mt-3">
		En {mes} la web trajo <strong class="marcador">{total}</strong>
		{total === 1 ? 'reserva cobrable' : 'reservas cobrables'} entre todas las canchas.
	</p>

	{#each data.canchas as c (c.id)}
		<article class="tarjeta">
			<div class="flex items-baseline justify-between gap-3">
				<h2 class="font-bold">{c.nombre}</h2>
				<span class="marcador text-xl">{c.cobrables}</span>
			</div>
			<p class="text-sm" style:color="var(--tenue)">
				reserva11.com/{c.slug} · {c.cobrables === 1 ? 'una reserva' : `${c.cobrables} reservas`} de
				la web este mes
			</p>
			<div class="mt-3 flex flex-wrap gap-2">
				<form method="POST" action="?/entrar">
					<input type="hidden" name="complejoId" value={c.id} />
					<button class="boton-sol">Entrar al panel</button>
				</form>
				<a class="boton-linea" href="/{c.slug}">Ver su web</a>
			</div>
		</article>
	{/each}

	<p class="mt-5 text-sm" style:color="var(--tenue)">
		Solo se cobran las reservas que hizo el jugador desde la web y que llegaron a jugarse. Las que
		anota la cancha a mano no entran.
	</p>
</main>

<style>
	.resumen {
		padding: 0.8rem 1rem;
		border-radius: 0.6rem;
		background: color-mix(in srgb, var(--color-sol) 16%, transparent);
		border-left: 3px solid var(--color-sol);
	}
	.tarjeta {
		margin-top: 0.8rem;
		padding: 0.9rem 1rem;
		border: 1px solid var(--linea);
		border-radius: 0.7rem;
		background: var(--color-blanco);
	}
	.tarjeta h2 {
		font-size: 1.05rem;
	}
	.boton-linea,
	.boton-sol {
		width: auto;
	}
</style>
