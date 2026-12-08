<script lang="ts">
	import { enhance } from '$app/forms';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();

	const preguntar = (texto: string) => (e: Event) => confirm(texto) || e.preventDefault();
</script>

<svelte:head>
	<title>Encargados - {data.complejo.nombre}</title>
</svelte:head>

<div class="columna">
	<header>
		<h1 class="marcador text-2xl">Encargados</h1>
		<p class="entrada">
			Quien atiende la cancha entra con su propia cuenta: confirma pagos, anota reservas y cobra.
			No ve el análisis, los clientes ni tu página, y todo lo que hace queda en el registro.
		</p>
	</header>

	{#if form && 'error' in form}<p class="aviso" role="alert">{form.error}</p>{/if}
	{#if form && 'creado' in form}
		<p class="aviso" role="status">
			Listo. {form.creado} ya puede entrar con la contraseña que le pusiste, y lo primero que le va
			a pedir el panel es cambiarla.
		</p>
	{/if}
	{#if form && 'clave' in form}
		<p class="aviso" role="status">Contraseña cambiada. Pásasela y que entre a elegir la suya.</p>
	{/if}

	{#if !data.encargados.length}
		<p class="vacio">Todavía no tienes encargados. Créale una cuenta a quien atiende la cancha.</p>
	{/if}

	{#each data.encargados as e (e.id)}
		<article class="tarjeta" class:apagada={!e.activo}>
			<div class="cabeza">
				<div>
					<p class="marcador text-lg">{e.nombre ?? e.usuario}</p>
					<p class="dato">
						Entra como <strong>{e.usuario}</strong>{e.email ? ` o ${e.email}` : ''}
						{#if e.telefono}<span> · {e.telefono}</span>{/if}
					</p>
				</div>
				<span class="chip">{e.activo ? 'Activo' : 'Desactivado'}</span>
			</div>

			{#if e.debeCambiar}
				<p class="dato">Todavía no cambia la contraseña que le pusiste.</p>
			{/if}

			<div class="acciones">
				<form method="POST" action="?/activar" use:enhance>
					<input type="hidden" name="id" value={e.id} />
					<input type="hidden" name="activo" value={e.activo ? 'no' : 'si'} />
					<button
						class="boton-linea"
						onclick={e.activo
							? preguntar(`¿Desactivar a ${e.nombre ?? e.usuario}? Deja de poder entrar al panel.`)
							: undefined}
					>
						{e.activo ? 'Desactivar' : 'Activar'}
					</button>
				</form>

				<form method="POST" action="?/clave" class="clave" use:enhance>
					<input type="hidden" name="id" value={e.id} />
					<label>
						Ponerle otra contraseña
						<input
							class="claro"
							name="password"
							type="text"
							required
							minlength={data.minPassword}
							maxlength="72"
							placeholder="Al menos {data.minPassword} caracteres"
						/>
					</label>
					<button class="boton-linea">Cambiar</button>
				</form>
			</div>
		</article>
	{/each}

	{#if data.encargados.filter((e) => e.activo).length >= data.maxEncargados}
		<p class="dato">
			Ya tienes {data.maxEncargados} encargados activos, que es el máximo. Para dar de alta a otro,
			desactiva primero a uno.
		</p>
	{:else}
		<form method="POST" action="?/crear" class="tarjeta alta" use:enhance>
			<p class="marcador text-lg">Dar de alta un encargado</p>
			<p class="dato">
				Le pones una contraseña y se la pasas por WhatsApp. Al entrar, el panel le pide que elija la
				suya.
			</p>
			<div class="campos">
				<label>Nombre<input class="claro" name="nombre" required maxlength="60" placeholder="Jhon Quispe" /></label>
				<label>
					Usuario
					<!-- El prefijo de la cancha va fijo: así dos canchas no se pelean por el mismo "carlos". -->
					<span class="prefijado">
						<span>{data.prefijo}-</span>
						<input
							class="claro"
							name="usuario"
							required
							minlength={data.usuario.min}
							maxlength={data.usuario.max - data.prefijo.length - 1}
							placeholder="jhon"
						/>
					</span>
				</label>
				<label>Correo, si tiene<input class="claro" name="email" type="email" maxlength="120" placeholder="Opcional" /></label>
				<label>Celular<input class="claro" name="telefono" maxlength="15" placeholder="Opcional" /></label>
				<label>
					Contraseña temporal
					<input
						class="claro"
						name="password"
						type="text"
						required
						minlength={data.minPassword}
						maxlength="72"
						placeholder="Al menos {data.minPassword} caracteres"
					/>
				</label>
			</div>
			<button class="boton-sol">Crear la cuenta</button>
		</form>
	{/if}
</div>

<style>
	.columna {
		display: grid;
		gap: 1rem;
		max-width: 44rem;
		margin-inline: auto;
	}
	.entrada {
		margin-top: 0.4rem;
		max-width: 60ch;
		color: var(--tenue);
		font-size: 0.95rem;
	}
	.tarjeta {
		padding: 1rem;
		border: 1px solid var(--linea);
		border-radius: 0.75rem;
		background: var(--superficie);
	}
	/* La cuenta desactivada se queda a la vista, apagada: lo que hizo sigue en el registro. */
	.apagada {
		opacity: 0.6;
	}
	.cabeza {
		display: flex;
		align-items: start;
		justify-content: space-between;
		flex-wrap: wrap;
		gap: 0.7rem;
	}
	.prefijado {
		display: flex;
		align-items: center;
		gap: 0.3rem;
		font-weight: 600;
	}
	.prefijado input {
		flex: 1;
		min-width: 0;
	}
	.dato {
		margin-top: 0.2rem;
		font-size: 0.85rem;
		color: var(--tenue);
	}
	.chip {
		padding: 0.15rem 0.6rem;
		border-radius: 1rem;
		background: var(--linea);
		color: var(--tinta);
		font-size: 0.75rem;
	}
	.acciones {
		display: flex;
		align-items: end;
		flex-wrap: wrap;
		gap: 0.6rem;
		margin-top: 0.9rem;
		padding-top: 0.8rem;
		border-top: 1px solid var(--linea);
	}
	.clave {
		display: flex;
		align-items: end;
		gap: 0.5rem;
		flex: 1 1 18rem;
	}
	.acciones label,
	.campos label {
		display: grid;
		gap: 0.2rem;
		flex: 1;
		font-size: 0.8rem;
		font-weight: 600;
		color: var(--tenue);
	}
	.alta {
		display: grid;
		gap: 0.3rem;
	}
	.campos {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(12rem, 1fr));
		gap: 0.6rem;
		margin: 0.7rem 0 0.9rem;
	}
	.alta .boton-sol {
		width: auto;
		justify-self: start;
		padding: 0.6rem 1.6rem;
	}
	.aviso {
		padding: 0.7rem 0.9rem;
		border-left: 3px solid var(--color-sol);
		border-radius: 0.5rem;
		background: var(--linea);
		font-size: 0.9rem;
	}
	.vacio {
		color: var(--tenue);
	}
</style>
