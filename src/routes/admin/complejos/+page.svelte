<script lang="ts">
	import BarraPanel from '#lib/BarraPanel.svelte';
	import { ROL_TEXTO } from '#lib/dominio/roles.ts';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();

	const MESES = [
		'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
		'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'
	];
	const mes = $derived(MESES[Number(data.mes.slice(5, 7)) - 1]);
	const total = $derived(data.canchas.reduce((suma, c) => suma + c.cobrables, 0));
	const duenosDe = (id: number) => data.duenos.filter((d) => d.complejoId === id);
</script>

<svelte:head>
	<title>Complejos - Reserva11</title>
	<meta name="robots" content="noindex" />
</svelte:head>

<BarraPanel
	titulo="Reserva11"
	chip="Super Admin"
	cuenta={{ nombre: data.quien, rol: ROL_TEXTO.super }}
>
	{#snippet nav()}
		<a href="/admin/complejos" aria-current="page">Complejos</a>
	{/snippet}

	{#snippet pie()}
		<form method="POST" action="?/salir"><button>Salir</button></form>
	{/snippet}

	<h1 class="marcador text-3xl">Complejos</h1>
	<p class="resumen mt-3">
		En {mes} la web trajo <strong class="marcador">{total}</strong>
		{total === 1 ? 'reserva cobrable' : 'reservas cobrables'} entre todos los complejos.
	</p>

	{#if form && 'error' in form}<p class="aviso error mt-3" role="alert">{form.error}</p>{/if}
	{#if form && 'clave' in form}
		<p class="aviso mt-3" role="status">
			Listo. {form.clave} entra con esa contraseña y el panel le pide elegir la suya.
		</p>
	{/if}
	{#if form && 'movido' in form}<p class="aviso mt-3" role="status">{form.movido}.</p>{/if}
	{#if form && 'creado' in form}
		<p class="aviso mt-3" role="status">
			Listo. {form.creado} ya puede entrar en /admin/login con la contraseña que le pusiste, y el
			panel le va a pedir que la cambie.
		</p>
	{/if}

	<div class="lista mt-4">
		{#each data.canchas as c (c.id)}
			<article class="tarjeta">
				<div class="flex items-baseline justify-between gap-3">
					<h2 class="font-bold">{c.nombre}{#if !c.activo}<small class="suspendida">Suspendida</small>{/if}</h2>
					<span class="marcador text-xl">{c.cobrables}</span>
				</div>
				<p class="text-sm" style:color="var(--tenue)">
					reserva11.com/{c.slug} · {c.cobrables === 1 ? 'una reserva' : `${c.cobrables} reservas`} de
					la web este mes
				</p>

				<h3 class="mt-3 text-sm font-semibold">Quién la administra</h3>
				{#if duenosDe(c.id).length}
					<ul class="duenos">
						{#each duenosDe(c.id) as d (d.id)}
							<li>
								<span>{d.nombre ?? d.usuario} <small>{d.usuario}{d.activo ? '' : ' · desactivado'}</small></span>
								<span class="mover">
									<form method="POST" action="?/activar">
										<input type="hidden" name="id" value={d.id} />
										<input type="hidden" name="activo" value={d.activo ? 'no' : 'si'} />
										<button class="enlace">{d.activo ? 'Desactivar' : 'Activar'}</button>
									</form>
									<form method="POST" action="?/clave" class="clave">
										<input type="hidden" name="id" value={d.id} />
										<input
											class="claro"
											name="password"
											type="text"
											required
											minlength="10"
											maxlength="72"
											aria-label="Contraseña nueva para {d.nombre ?? d.usuario}"
											placeholder="Contraseña nueva"
										/>
										<button class="enlace">Cambiársela</button>
									</form>
								</span>
							</li>
						{/each}
					</ul>
				{:else}
					<p class="text-sm" style:color="var(--tenue)">Todavía nadie. Créale una cuenta abajo.</p>
				{/if}

				<div class="mt-3 flex flex-wrap gap-2">
					<form method="POST" action="?/entrar">
						<input type="hidden" name="complejoId" value={c.id} />
						<button class="boton-sol">Entrar al panel</button>
					</form>
					<a class="boton-linea" href="/{c.slug}">Ver su web</a>
					<form method="POST" action="?/suspender">
						<input type="hidden" name="complejoId" value={c.id} />
						<input type="hidden" name="activo" value={c.activo ? 'no' : 'si'} />
						<button
							class="boton-linea"
							onclick={(e) =>
								!c.activo ||
								confirm(`¿Suspender ${c.nombre}? Su web deja de tomar reservas y su gente no entra al panel. No se borra nada.`) ||
								e.preventDefault()}
						>
							{c.activo ? 'Suspender' : 'Reactivar'}
						</button>
					</form>
				</div>
			</article>
		{/each}
	</div>

	<form method="POST" action="?/duenio" class="alta fondo-cafe mt-5">
		<p class="marcador text-xl">Dar acceso a un dueño</p>
		<p class="nota">
			Le creas la cuenta y le pasas la contraseña por WhatsApp. Entra con su usuario o su correo, a
			su cancha y a ninguna otra, y lo primero que hace el panel es pedirle una contraseña suya.
		</p>
		<label>
			Cancha
			<select name="complejoId">
				{#each data.canchas as c (c.id)}<option value={c.id}>{c.nombre}</option>{/each}
			</select>
		</label>
		<label>Nombre<input class="claro" name="nombre" required maxlength="60" placeholder="Beto Alvarez" /></label>
		<label>Usuario con el que entra<input class="claro" name="usuario" required maxlength="20" placeholder="beto" /></label>
		<label>Correo, si tiene<input class="claro" name="email" type="email" maxlength="120" placeholder="dueno@sucancha.com" /></label>
		<label>Contraseña temporal<input class="claro" name="password" type="text" required minlength="10" maxlength="72" placeholder="Al menos 10 caracteres" /></label>
		<button class="boton-sol">Crear la cuenta</button>
	</form>

	<p class="mt-5 text-sm" style:color="var(--tenue)">
		Solo se cobran las reservas que hizo el jugador desde la web y que llegaron a jugarse. Las que
		anota la cancha a mano no entran.
	</p>
</BarraPanel>

<style>
	.resumen {
		padding: 0.8rem 1rem;
		border-radius: 0.6rem;
		background: color-mix(in srgb, var(--color-sol) 16%, transparent);
		border-left: 3px solid var(--color-sol);
	}
	.aviso {
		padding: 0.7rem 1rem;
		border-radius: 0.6rem;
		border-left: 3px solid var(--color-sol);
		background: var(--linea);
		font-size: 0.9rem;
		font-weight: 600;
	}
	.aviso.error {
		border-left-color: var(--borde-celda);
	}
	.lista {
		display: grid;
		gap: 0.8rem;
	}
	.tarjeta {
		padding: 0.9rem 1rem;
		border: 1px solid var(--linea);
		border-radius: 0.7rem;
		background: var(--superficie);
	}
	.tarjeta h2 {
		font-size: 1.05rem;
	}
	.suspendida {
		margin-left: 0.5rem;
		padding: 0.1rem 0.45rem;
		border-radius: 0.3rem;
		background: var(--linea);
		font-size: 0.75rem;
		font-weight: 600;
	}
	.duenos li {
		display: flex;
		align-items: center;
		justify-content: space-between;
		flex-wrap: wrap;
		gap: 0.4rem;
	}
	.mover {
		display: flex;
		align-items: center;
		gap: 0.6rem;
	}
	.clave {
		display: flex;
		align-items: center;
		gap: 0.3rem;
	}
	.clave input {
		width: 11rem;
		padding: 0.3rem 0.5rem;
		border-radius: 0.4rem;
		font-size: 0.8rem;
	}
	.enlace {
		font-size: 0.8rem;
		text-decoration: underline;
	}
	.duenos {
		margin-top: 0.2rem;
		font-size: 0.88rem;
		overflow-wrap: anywhere;
	}
	.alta {
		display: grid;
		gap: 0.7rem;
		max-width: 26rem;
		padding: 1rem;
		border-radius: 0.8rem;
		font-size: 0.9rem;
	}
	.nota {
		font-size: 0.8rem;
		opacity: 0.8;
	}
	.claro,
	select {
		display: block;
		width: 100%;
		margin-top: 0.2rem;
	}
	.boton-linea,
	.boton-sol {
		width: auto;
	}

	@media (min-width: 56rem) {
		.lista {
			grid-template-columns: repeat(auto-fill, minmax(19rem, 1fr));
		}
	}
</style>
