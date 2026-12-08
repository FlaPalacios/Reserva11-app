<script lang="ts">
	import BarraPanel from '#lib/BarraPanel.svelte';
	import Estado from '#lib/Estado.svelte';
	import { ROL_TEXTO } from '#lib/dominio/roles.ts';
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();
</script>

<svelte:head>
	<title>Usuarios - Reserva11</title>
	<meta name="robots" content="noindex" />
</svelte:head>

<BarraPanel titulo="Reserva11" chip="Super Admin" cuenta={{ nombre: data.quien, rol: ROL_TEXTO.super }}>
	{#snippet nav()}
		<a href="/admin/complejos">Complejos</a>
		<a href="/admin/usuarios" aria-current="page">Usuarios</a>
	{/snippet}

	{#snippet pie()}
		<form method="POST" action="?/salir"><button>Salir</button></form>
	{/snippet}

	<h1 class="marcador text-3xl">Usuarios</h1>
	<p class="mt-2 text-sm" style:color="var(--tenue)">
		Quién entra al panel de cada cancha. Para cambiarle la contraseña a un dueño o desactivarlo, ve a
		Complejos; a los encargados los maneja su dueño.
	</p>

	<form class="filtro mt-4" method="GET">
		<label>
			Cancha
			<select class="claro" name="cancha" value={String(data.filtro.cancha)}>
				<option value="0">Todas</option>
				{#each data.canchas as c (c.id)}<option value={String(c.id)}>{c.nombre} ({c.prefijo})</option>{/each}
			</select>
		</label>
		<label>
			Estado
			<select class="claro" name="estado" value={data.filtro.estado}>
				<option value="todas">Todas</option>
				<option value="activas">Activas</option>
				<option value="desactivadas">Desactivadas</option>
			</select>
		</label>
		<button class="boton-linea">Filtrar</button>
	</form>

	{#if !data.grupos.length}
		<p class="mt-4 text-sm" style:color="var(--tenue)">Ninguna cuenta con ese filtro.</p>
	{/if}

	{#each data.grupos as g (g.id)}
		<section class="grupo mt-4">
			<h2 class="font-bold">{g.nombre} <small>{g.prefijo}</small></h2>
			<ul>
				{#each g.cuentas as u (u.id)}
					<li class:debajo={u.rol === 'encargado'}>
						<span>
							<strong>{u.nombre ?? u.usuario}</strong>
							<small>{u.nombre ? `${u.usuario} · ` : ''}{ROL_TEXTO[u.rol]}</small>
						</span>
						<Estado activo={u.activo} />
					</li>
				{/each}
			</ul>
		</section>
	{/each}
</BarraPanel>

<style>
	.filtro {
		display: flex;
		flex-wrap: wrap;
		align-items: end;
		gap: 0.7rem;
		font-size: 0.9rem;
	}
	.filtro select {
		display: block;
		margin-top: 0.2rem;
	}
	.grupo {
		padding: 0.9rem 1rem;
		border: 1px solid var(--linea);
		border-radius: 0.7rem;
		background: var(--superficie);
	}
	.grupo h2 small,
	li small {
		color: var(--tenue);
		font-size: 0.78rem;
	}
	ul {
		margin-top: 0.4rem;
		font-size: 0.9rem;
	}
	li {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: 0.6rem;
		padding: 0.4rem 0;
		border-top: 1px solid var(--linea);
		overflow-wrap: anywhere;
	}
	li small {
		display: block;
	}
	/* El encargado cuelga del dueño: la sangría dice de quién depende. */
	.debajo {
		padding-left: 1.2rem;
	}
</style>
