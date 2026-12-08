<script lang="ts">
	import { page } from '$app/state';
	import BarraPanel from '#lib/BarraPanel.svelte';
	import Estado from '#lib/Estado.svelte';
	import { ROL_TEXTO } from '#lib/dominio/roles.ts';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();

	const MESES = [
		'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
		'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'
	];
	const mes = $derived(MESES[Number(data.mes.slice(5, 7)) - 1]);
	const total = $derived(data.total);
	const FILTROS = [
		{ clave: 'todas', texto: 'Todas' },
		{ clave: 'activas', texto: 'Activas' },
		{ clave: 'suspendidas', texto: 'Suspendidas' }
	];
	const duenosDe = (id: number) => data.duenos.filter((d) => d.complejoId === id);
	const datos = $derived(form && 'datos' in form ? form.datos : null);
	const entrada = $derived(`${page.url.origin}/admin/login`);
	let copiado = $state(false);
	async function copiar(texto: string) {
		await navigator.clipboard.writeText(texto);
		copiado = true;
	}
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
		<a href="/admin/usuarios">Usuarios</a>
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
	{#if form && 'nueva' in form && form.nueva}
		<div class="aviso mt-3" role="status">
			<p>Listo. Pásale al dueño este enlace, su usuario y la contraseña que le pusiste:</p>
			<p class="copiar">
				<code>{entrada}</code>
				<button class="enlace" type="button" onclick={() => copiar(entrada)}>{copiado ? 'Copiado' : 'Copiar'}</button>
			</p>
			<p>Usuario: <strong>{form.nueva.usuario}</strong>. Su página quedará en /{form.nueva.slug}.</p>
		</div>
	{/if}

	<nav class="filtros mt-4" aria-label="Filtrar canchas por estado">
		{#each FILTROS as f (f.clave)}
			<a href="?ver={f.clave}" aria-current={data.ver === f.clave ? 'page' : undefined}>{f.texto}</a>
		{/each}
	</nav>

	{#if !data.canchas.length}<p class="mt-3 text-sm" style:color="var(--tenue)">Ninguna cancha con ese filtro.</p>{/if}

	<div class="lista mt-4">
		{#each data.canchas as c (c.id)}
			<article class="tarjeta">
				<div class="flex items-start justify-between gap-3">
					<h2 class="font-bold">{c.nombre} <small class="prefijo">{c.prefijo}</small></h2>
					<Estado activo={c.activo} texto={['Activa', 'Suspendida']} />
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
								<span>{d.nombre ?? d.usuario} <small>{d.usuario}</small> <Estado activo={d.activo} /></span>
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
					<p class="text-sm" style:color="var(--tenue)">Nadie tiene cuenta en esta cancha.</p>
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

	<form method="POST" action="?/cancha" class="alta fondo-cafe mt-5">
		<p class="marcador text-xl">Nueva cancha</p>
		<p class="nota">
			Se crea la cancha vacía y la cuenta de su dueño. Al entrar por primera vez, el dueño cambia la
			contraseña y completa sus teléfonos, sus canchas y sus tarifas. Hasta entonces su página no toma
			reservas.
		</p>
		<label>Nombre de la cancha<input class="claro" name="nombre" required maxlength="60" placeholder="Puede cambiarlo el dueño" value={datos?.nombre ?? ''} /></label>
		<label>
			Enlace de su página
			<input class="claro" name="slug" required minlength="3" maxlength="30" placeholder="arena11" value={datos?.slug ?? ''} />
		</label>
		<label>
			Prefijo
			<input class="claro" name="prefijo" required minlength="2" maxlength="3" pattern="[A-Za-z]+" placeholder="AR" value={datos?.prefijo ?? ''} />
			<small>2 o 3 letras. Va en sus códigos de reserva y en los usuarios de sus encargados. No se cambia después.</small>
		</label>
		<label>Usuario del dueño<input class="claro" name="usuario" required maxlength="20" placeholder="beto" value={datos?.usuario ?? ''} /></label>
		<label>Contraseña temporal<input class="claro" name="password" type="text" required minlength="10" maxlength="72" placeholder="Al menos 10 caracteres" /></label>
		<button class="boton-sol">Crear la cancha</button>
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
	.prefijo {
		color: var(--tenue);
		font-size: 0.75rem;
	}
	.filtros {
		display: flex;
		flex-wrap: wrap;
		gap: 0.4rem;
	}
	.filtros a {
		padding: 0.4rem 0.8rem;
		border: 1px solid var(--linea);
		border-radius: 2rem;
		font-size: 0.88rem;
		font-weight: 600;
	}
	.filtros a[aria-current] {
		background: var(--tinta);
		border-color: var(--tinta);
		color: var(--papel);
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
	.alta small {
		display: block;
		margin-top: 0.2rem;
		font-size: 0.75rem;
		opacity: 0.8;
	}
	.copiar {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: 0.6rem;
		margin-block: 0.3rem;
		overflow-wrap: anywhere;
	}
	.nota {
		font-size: 0.8rem;
		opacity: 0.8;
	}
	.claro {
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
