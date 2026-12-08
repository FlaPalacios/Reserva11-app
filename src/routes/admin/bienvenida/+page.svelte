<script lang="ts">
	import logo from '#lib/assets/logo.webp';
	import Pasos from '#lib/Pasos.svelte';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();

	let cuantas = $state(1);
	const siguiente = $derived(data.paso === 4 ? '/admin' : `/admin/bienvenida?paso=${data.paso + 1}`);
	const anterior = $derived(`/admin/bienvenida?paso=${data.paso - 1}`);
</script>

<svelte:head>
	<title>Arma tu cancha - Reserva11</title>
	<meta name="robots" content="noindex" />
</svelte:head>

<main class="fondo-cafe grid min-h-dvh place-items-center px-4 py-8">
	<div class="w-full max-w-sm">
		<img src={logo} alt="Reserva11" class="logo mx-auto" width="240" height="80" />
		<div class="mt-5"><Pasos actual={data.paso} /></div>

		{#if data.paso === 2}
			<form method="POST" action="?/datos" class="mt-5">
				<h1 class="marcador text-3xl">Tu cancha</h1>
				<p class="mt-2 text-sm opacity-80">Así la ven los jugadores y así te escriben.</p>
				<label class="mt-5 block text-sm">
					Nombre de tu cancha
					<input name="nombre" required maxlength="60" value={data.nombre} />
				</label>
				<label class="mt-3 block text-sm">
					WhatsApp
					<input name="whatsapp" required inputmode="tel" maxlength="20" placeholder="9XXXXXXXX" value={data.whatsapp} />
					<small>Al que te escriben los jugadores y al que te yapean el adelanto.</small>
				</label>
				<label class="mt-3 block text-sm">
					Segundo WhatsApp, si tienes
					<input name="telefono2" inputmode="tel" maxlength="20" placeholder="Opcional" value={data.telefono2} />
				</label>
				{@render error()}
				<button class="boton-sol mt-5">Guardar y seguir</button>
				{@render salto(false)}
			</form>
		{:else if data.paso === 3}
			<h1 class="marcador mt-5 text-3xl">Tus canchas</h1>
			{#if data.canchas.length}
				<p class="mt-2 text-sm opacity-80">Ya tienes estas. Sus nombres y tamaños se cambian en Canchas.</p>
				<ul class="lista mt-4">
					{#each data.canchas as c (c.id)}
						<li>{c.nombre} <span>{data.tamanos.find((t) => t.clave === c.tamano)?.nombre}</span></li>
					{/each}
				</ul>
				<a class="boton-sol mt-5" href={siguiente}>Seguir</a>
				{@render salto(true, false)}
			{:else}
				<form method="POST" action="?/canchas">
					<p class="mt-2 text-sm opacity-80">Cuántas tienes y de qué tamaño es cada una.</p>
					<label class="mt-5 block text-sm">
						Cuántas canchas
						<select bind:value={cuantas}>
							{#each { length: data.maxCanchas }, i (i)}<option value={i + 1}>{i + 1}</option>{/each}
						</select>
					</label>
					{#each { length: cuantas }, i (i)}
						<label class="mt-3 block text-sm">
							Cancha {i + 1}
							<select name="tamano" value="mediana">
								{#each data.tamanos as t (t.clave)}<option value={t.clave}>{t.nombre}</option>{/each}
							</select>
						</label>
					{/each}
					{@render error()}
					<button class="boton-sol mt-5">Guardar y seguir</button>
					{@render salto(true)}
				</form>
			{/if}
		{:else}
			<h1 class="marcador mt-5 text-3xl">Tus tarifas</h1>
			{#if data.hayTarifas}
				<p class="mt-2 text-sm opacity-80">Ya tienes tarifas. Las cambias por horario en Canchas.</p>
				<a class="boton-sol mt-5" href="/admin">Entrar al panel</a>
				{@render salto(true, false)}
			{:else}
				<form method="POST" action="?/tarifas">
					<p class="mt-2 text-sm opacity-80">
						Un precio por hora para todo tu horario ({data.horario}), todos los días. Después lo
						separas por horas o fin de semana en Canchas.
					</p>
					<label class="mt-5 block text-sm">
						Una cancha, por hora (S/)
						<input name="media" required type="number" min="1" max="1000" step="0.5" inputmode="decimal" placeholder="50" />
					</label>
					<label class="mt-3 block text-sm">
						Cancha grande, por hora (S/)
						<input name="grande" type="number" min="1" max="1000" step="0.5" inputmode="decimal" placeholder="Opcional" />
						<small>Cuando se alquilan varias canchas juntas. Si lo dejas vacío, cuesta lo mismo.</small>
					</label>
					{@render error()}
					<button class="boton-sol mt-5">Guardar y entrar</button>
					{@render salto(true)}
				</form>
			{/if}
		{/if}
	</div>
</main>

{#snippet error()}
	{#if form && 'error' in form}<p class="mt-3 text-sm font-semibold" role="alert">{form.error}</p>{/if}
{/snippet}

<!-- El paso 2 no tiene Atrás: el paso 1, la contraseña, ya quedó hecho y no se repite. -->
{#snippet salto(atras: boolean, omitir = true)}
	<p class="salto mt-4 text-sm">
		{#if atras}<a href={anterior}>Atrás</a>{/if}
		{#if omitir}<a href={siguiente}>Omitir por ahora</a>{/if}
	</p>
{/snippet}

<style>
	.logo {
		width: 12rem;
		height: auto;
	}
	input,
	select {
		display: block;
		width: 100%;
		margin-top: 0.25rem;
		padding: 0.7rem 0.75rem;
		border-radius: 0.5rem;
		background: var(--color-niebla);
		color: var(--color-noche);
		font-size: 1rem;
	}
	small {
		display: block;
		margin-top: 0.25rem;
		font-size: 0.75rem;
		opacity: 0.75;
	}
	.boton-sol {
		display: block;
		width: 100%;
		text-align: center;
	}
	.lista li {
		display: flex;
		justify-content: space-between;
		padding: 0.5rem 0;
		border-bottom: 1px solid color-mix(in srgb, var(--color-niebla) 20%, transparent);
	}
	.lista span {
		opacity: 0.75;
	}
	.salto {
		display: flex;
		justify-content: space-between;
	}
	.salto a {
		text-decoration: underline;
		opacity: 0.85;
	}
	.salto a:only-child {
		margin-left: auto;
	}
</style>
