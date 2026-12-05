<script lang="ts">
	import { enhance } from '$app/forms';
	import Icono from '#lib/Icono.svelte';
	import type { Ajuste, Preferencias } from '#lib/dominio/preferencias.ts';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();

	// Lo que se tocó en la pantalla y todavía no se guarda; la muestra de al lado lo va siguiendo.
	let tocado = $state<Partial<Preferencias>>({});
	const elegido = $derived({ ...data.prefs, ...tocado });

	const AJUSTES: { clave: Ajuste; titulo: string; ayuda: string; opciones: [string, string][] }[] = [
		{
			clave: 'texto',
			titulo: 'Tamaño del texto',
			ayuda: 'Cambia toda la letra del panel. La web que ven los jugadores no se toca.',
			opciones: [
				['normal', 'Normal'],
				['grande', 'Grande'],
				['enorme', 'Más grande']
			]
		},
		{
			clave: 'bloques',
			titulo: 'Alto de los bloques',
			ayuda: 'Cuánto mide una hora en el calendario del día.',
			opciones: [
				['compacto', 'Compacto'],
				['mediano', 'Mediano'],
				['grande', 'Grande']
			]
		},
		{
			clave: 'tema',
			titulo: 'Tema',
			ayuda: 'De noche en la cancha, el oscuro cansa menos la vista.',
			opciones: [
				['claro', 'Claro'],
				['oscuro', 'Oscuro']
			]
		},
		{
			clave: 'contraste',
			titulo: 'Contraste',
			ayuda: 'Marca más los bordes y oscurece los textos chicos.',
			opciones: [
				['normal', 'Normal'],
				['alto', 'Alto']
			]
		},
		{
			clave: 'animaciones',
			titulo: 'Animaciones',
			ayuda: 'Quita los movimientos del panel si marean o si el equipo va lento.',
			opciones: [
				['si', 'Normales'],
				['no', 'Reducidas']
			]
		}
	];
</script>

<svelte:head>
	<title>Configuración - {data.complejo.nombre}</title>
</svelte:head>

<h1 class="marcador text-3xl">Configuración</h1>
<p class="bajada mt-2">
	Así ves el panel en este aparato. Es solo tuyo: ni los jugadores ni los demás de tu cancha lo
	notan.
</p>

<!-- Sin `reset: false` el formulario vuelve a cero y los radios quedan sin marca: el siguiente
	 guardado mandaría vacío y borraría la configuración. -->
<form method="POST" class="hoja mt-5" use:enhance={() => ({ update }) => update({ reset: false })}>
	<div class="ajustes">
		{#each AJUSTES as a (a.clave)}
			<fieldset>
				<legend class="marcador">{a.titulo}</legend>
				<p class="ayuda">{a.ayuda}</p>
				<div class="opciones" class:interruptor={a.clave === 'tema'}>
					{#each a.opciones as [valor, texto] (valor)}
						<label class:puesta={elegido[a.clave] === valor}>
							<input
								type="radio"
								name={a.clave}
								value={valor}
								checked={elegido[a.clave] === valor}
								onchange={() => {
									tocado[a.clave] = valor as never;
									// El panel entero cambia al toque; el servidor ya lo manda así
									// desde la próxima carga cuando esto se guarda. Donde el navegador
									// sabe hacerlo, el cambio de claro a oscuro va con un fundido corto.
									const aplicar = () => (document.documentElement.dataset[a.clave] = valor);
									if (
										document.startViewTransition &&
										document.documentElement.dataset.animaciones !== 'no' &&
										!matchMedia('(prefers-reduced-motion: reduce)').matches
									)
										document.startViewTransition(aplicar);
									else aplicar();
								}}
							/>
							{#if a.clave === 'tema'}<Icono cual={valor === 'claro' ? 'sol' : 'luna'} />{/if}
							{texto}
						</label>
					{/each}
				</div>
			</fieldset>
		{/each}
	</div>

	<aside class="vista">
		<p class="rotulo">Así queda</p>
		<div class="muestra">
			<div class="fila cabecera"><span>Cancha 1</span><span>Cancha 2</span><span>Cancha 3</span></div>
			<div class="fila">
				<i class="celda libre"></i>
				<i class="celda confirmada"></i>
				<i class="celda libre"></i>
			</div>
			<div class="fila franja">
				<i class="celda libre"></i>
				<i class="celda bloqueo"></i>
				<i class="celda por_verificar"></i>
			</div>
			<div class="fila franja">
				<i class="celda partida">
					<i class="mitad libre arriba"></i>
					<i class="mitad confirmada abajo"></i>
				</i>
				<i class="celda libre"></i>
				<i class="celda pendiente"></i>
			</div>
		</div>
		<p class="nota">Lo que marcas se ve de una vez. Guarda para que el panel siga así.</p>
	</aside>

	<div class="pie">
		{#if form?.ok}<p class="listo" role="status">Listo. El panel ya se ve así.</p>{/if}
		<button class="boton-sol">Guardar cambios</button>
	</div>
</form>

<style>
	.bajada {
		max-width: 46ch;
		color: var(--tenue);
	}
	.hoja {
		display: grid;
		gap: 1.25rem;
		align-items: start;
	}
	.ajustes {
		display: grid;
		gap: 1.1rem;
	}
	fieldset {
		padding: 0.9rem 1rem 1rem;
		border: 1px solid var(--linea);
		border-radius: 0.8rem;
		background: var(--superficie);
	}
	legend {
		font-size: 1.05rem;
	}
	.ayuda {
		margin-bottom: 0.7rem;
		font-size: 0.85rem;
		color: var(--tenue);
	}
	.opciones {
		display: flex;
		flex-wrap: wrap;
		gap: 0.5rem;
	}
	.opciones label {
		display: inline-flex;
		align-items: center;
		gap: 0.4rem;
		padding: 0.5rem 0.9rem;
		border: 1px solid var(--linea);
		border-radius: 999px;
		font-size: 0.9rem;
		font-weight: 600;
		cursor: pointer;
	}
	.opciones label:hover {
		border-color: var(--borde-celda);
	}
	/* La elegida se pinta de amarillo; el punto del radio queda escondido pero sigue ahí para el
	   teclado y para quien use lector de pantalla. */
	.opciones .puesta {
		border-color: var(--color-noche);
		background: var(--color-sol);
		color: var(--color-noche);
	}
	/* El tema va como interruptor: las dos caras pegadas dentro de una misma pastilla. */
	.interruptor {
		width: max-content;
		padding: 3px;
		gap: 0;
		border: 1px solid var(--linea);
		border-radius: 999px;
	}
	.interruptor label {
		border-color: transparent;
	}
	.opciones input {
		position: absolute;
		width: 1px;
		height: 1px;
		opacity: 0;
	}
	.opciones label:focus-within {
		outline: 3px solid var(--tinta);
		outline-offset: 2px;
	}

	.vista {
		padding: 0.9rem 1rem 1rem;
		border: 1px solid var(--linea);
		border-radius: 0.8rem;
		background: var(--superficie);
	}
	.rotulo {
		margin-bottom: 0.6rem;
		font-size: 0.8rem;
		font-weight: 700;
	}
	.muestra {
		padding: 0.6rem;
		border-radius: 0.7rem;
		background: var(--papel);
		color: var(--tinta);
	}
	.muestra .fila {
		display: flex;
		gap: 4px;
		margin-top: 4px;
		padding-inline: 0.2rem;
	}
	.cabecera {
		margin: 0;
		font-size: 0.7rem;
		font-weight: 700;
		text-align: center;
	}
	.cabecera span {
		flex: 1 1 0;
	}
	.muestra .celda {
		display: grid;
		flex: 1 1 0;
		align-items: center;
		min-width: 0;
		height: var(--alto-celda);
		padding: 0 0.4rem;
		overflow: hidden;
		font-size: 0.7rem;
		font-weight: 600;
		font-style: normal;
		white-space: nowrap;
	}
	.nota {
		margin-top: 0.7rem;
		font-size: 0.78rem;
		color: var(--tenue);
	}

	.pie {
		display: flex;
		align-items: center;
		gap: 1rem;
	}
	.listo {
		font-size: 0.9rem;
		font-weight: 600;
	}

	@media (min-width: 56rem) {
		.hoja {
			grid-template-columns: minmax(0, 1fr) 20rem;
		}
		.ajustes {
			grid-row: span 2;
		}
		.pie {
			justify-content: end;
		}
	}
</style>
