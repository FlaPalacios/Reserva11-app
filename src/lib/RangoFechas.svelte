<script lang="ts">
	import type { Snippet } from 'svelte';
	import { lunesDe, mesLargo, mesPrimero, sumarDias } from '#lib/dominio/tiempo.ts';

	// El rango de fechas del Análisis y del Historial. Los atajos solo llenan las dos casillas: el
	// dueño mira lo que quedó puesto y recién con "Ver" se trae las reservas.
	let {
		desde,
		hasta,
		hoy,
		children
	}: { desde: string; hasta: string; hoy: string; children?: Snippet } = $props();

	// El mes del carrusel: el de la fecha de inicio, hasta que el dueño se mueva con las flechas.
	let movido: string | null = $state(null);
	const mes = $derived(movido ?? mesPrimero(desde, 0));
	const lunes = $derived(lunesDe(hoy));

	function poner(boton: HTMLButtonElement, a: string, b: string) {
		// El carrusel se para en el mes de lo que acaba de quedar puesto: dejarlo donde estaba
		// mostraría un mes que no tiene nada que ver con las fechas de las casillas.
		movido = mesPrimero(a, 0);
		const campos = boton.form!.elements as unknown as Record<string, HTMLInputElement>;
		campos.desde.value = a;
		campos.hasta.value = b;
	}

	// El mes entero, del primero al último día. Las flechas lo mueven y de paso lo dejan puesto.
	function elMes(boton: HTMLButtonElement, salto: number) {
		const primero = mesPrimero(mes, salto);
		poner(boton, primero, sumarDias(mesPrimero(primero, 1), -1));
	}
</script>

<form class="rango" data-sveltekit-keepfocus>
	{@render children?.()}
	<label>Desde<input type="date" name="desde" value={desde} /></label>
	<label>Hasta<input type="date" name="hasta" value={hasta} /></label>
	<button class="boton-sol ver">Ver</button>

	<div class="atajos">
		<button type="button" class="boton-linea" onclick={(e) => poner(e.currentTarget, hoy, hoy)}>Hoy</button>
		<button type="button" class="boton-linea" onclick={(e) => poner(e.currentTarget, lunes, hoy)}>
			Esta semana
		</button>
		<button
			type="button"
			class="boton-linea"
			onclick={(e) => poner(e.currentTarget, sumarDias(lunes, -7), sumarDias(lunes, -1))}
		>
			Semana pasada
		</button>
		<div class="mes">
			<button
				type="button"
				class="boton-linea"
				aria-label="Mes anterior"
				onclick={(e) => elMes(e.currentTarget, -1)}>&lsaquo;</button
			>
			<button type="button" class="boton-linea nombre" onclick={(e) => elMes(e.currentTarget, 0)}>
				{mesLargo(mes, hoy)}
			</button>
			<button
				type="button"
				class="boton-linea"
				aria-label="Mes siguiente"
				onclick={(e) => elMes(e.currentTarget, 1)}>&rsaquo;</button
			>
		</div>
	</div>
</form>

<style>
	.rango {
		display: flex;
		align-items: end;
		flex-wrap: wrap;
		gap: 0.6rem;
	}
	.rango label {
		display: grid;
		gap: 0.2rem;
		font-size: 0.8rem;
		font-weight: 600;
		color: var(--tenue);
	}
	.rango input {
		padding: 0.45rem 0.55rem;
		border: 1px solid var(--linea);
		border-radius: 0.45rem;
		background: var(--superficie);
		color: inherit;
		font-size: 0.95rem;
	}
	.ver {
		width: auto;
		padding: 0.5rem 1.4rem;
	}
	/* Los atajos pasan a la línea de abajo en cuanto no entran al lado de las fechas. */
	.atajos {
		display: flex;
		flex-wrap: wrap;
		gap: 0.4rem;
		flex-basis: 100%;
	}
	.atajos .boton-linea {
		padding: 0.4rem 0.7rem;
		font-size: 0.85rem;
	}
	.mes {
		display: flex;
		gap: 0.25rem;
		margin-left: auto;
	}
	.nombre {
		min-width: 7.5rem;
		white-space: nowrap;
	}
</style>
