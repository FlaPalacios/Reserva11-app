<script lang="ts">
	import { enhance } from '$app/forms';
	import Icono from '#lib/Icono.svelte';
	import { ROL_TEXTO } from '#lib/dominio/roles.ts';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();

	const guardado = (cual: string) => form && 'guardado' in form && form.guardado === cual;
</script>

<svelte:head>
	<title>Mi cuenta - {data.complejo.nombre}</title>
</svelte:head>

<div class="columna">
	<header>
		<h1 class="marcador text-2xl">Mi cuenta</h1>
		<p class="entrada">
			Con quién entras al panel. Lo que ve el jugador de tu cancha se edita en Mi página.
		</p>
	</header>

	{#if form && 'error' in form}<p class="aviso error" role="alert">{form.error}</p>{/if}

	<section class="caja">
		<h2 class="marcador text-xl">Tus datos</h2>

		<form method="POST" action="?/nombre" use:enhance class="campos">
			<label>
				Tu nombre
				<input
					class="claro"
					name="nombre"
					value={data.cuenta.nombre}
					required
					minlength="2"
					maxlength="60"
					placeholder="Como quieres que te llamemos"
				/>
			</label>
			<button class="boton-linea">Guardar</button>
		</form>
		{#if guardado('nombre')}<p class="aviso" role="status">Listo, se guardó tu nombre.</p>{/if}

		<dl class="datos">
			<div>
				<dt><Icono cual="perfil" />Correo con el que entras</dt>
				<dd>{data.cuenta.correo}</dd>
			</div>
			<div>
				<dt><Icono cual="resumen" />Qué puedes hacer</dt>
				<dd>{ROL_TEXTO[data.cuenta.rol] ?? data.cuenta.rol}</dd>
			</div>
		</dl>
		<p class="nota">
			El correo es tu llave para entrar, así que no se cambia desde aquí. Si lo necesitas,
			escríbele a Reserva11.
		</p>
	</section>

	<section class="caja">
		<h2 class="marcador text-xl">Contraseña</h2>
		<p class="entrada">
			Cámbiala si se la pasaste a alguien o si crees que alguien más la conoce. Al menos {data.minPassword}
			caracteres.
		</p>

		<form method="POST" action="?/clave" use:enhance={() => async ({ result, update }) => {
			await update({ reset: result.type === 'success' });
		}} class="campos">
			<label>
				La de ahora
				<input class="claro" name="actual" type="password" autocomplete="current-password" required />
			</label>
			<label>
				La nueva
				<input
					class="claro"
					name="nueva"
					type="password"
					autocomplete="new-password"
					required
					minlength={data.minPassword}
					maxlength="72"
				/>
			</label>
			<button class="boton-linea">Cambiar</button>
		</form>
		{#if guardado('clave')}<p class="aviso" role="status">Listo, esa es tu contraseña nueva.</p>{/if}
	</section>
</div>

<style>
	.columna {
		display: grid;
		gap: 1.25rem;
		max-width: 44rem;
		margin-inline: auto;
	}
	.entrada {
		margin-top: 0.4rem;
		max-width: 58ch;
		color: var(--tenue);
		font-size: 0.95rem;
	}
	.caja {
		padding: 1.1rem 1.25rem 1.25rem;
		border: 1px solid var(--linea);
		border-radius: 0.8rem;
		background: var(--color-blanco);
	}

	.campos {
		display: flex;
		align-items: end;
		flex-wrap: wrap;
		gap: 0.6rem;
		margin-top: 0.9rem;
	}
	.campos label {
		display: grid;
		flex: 1 1 14rem;
		gap: 0.2rem;
		font-size: 0.8rem;
		font-weight: 600;
		color: var(--tenue);
	}
	.claro {
		padding: 0.5rem 0.6rem;
		border: 1px solid var(--linea);
		border-radius: 0.45rem;
		background: var(--color-blanco);
		color: var(--color-noche);
		font-size: 0.95rem;
		font-weight: 400;
	}
	.claro:hover {
		border-color: var(--borde-celda);
	}
	.campos .boton-linea {
		width: auto;
		padding-inline: 1.4rem;
	}

	.datos {
		display: grid;
		gap: 0.6rem;
		margin-top: 1.25rem;
		padding-top: 1rem;
		border-top: 1px solid var(--linea);
	}
	.datos dt {
		display: flex;
		align-items: center;
		gap: 0.4rem;
		font-size: 0.8rem;
		color: var(--tenue);
	}
	.datos dd {
		font-weight: 600;
		overflow-wrap: anywhere;
	}
	.nota {
		margin-top: 0.8rem;
		font-size: 0.82rem;
		color: var(--tenue);
	}

	.aviso {
		margin-top: 0.8rem;
		padding: 0.6rem 0.8rem;
		border-left: 3px solid var(--color-sol);
		border-radius: 0.5rem;
		background: var(--linea);
		font-size: 0.9rem;
		font-weight: 600;
	}
	.aviso.error {
		margin-top: 0;
		border-left-color: var(--color-cafe);
	}
</style>
