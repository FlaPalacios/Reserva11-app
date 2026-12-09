<script lang="ts">
	import RangoFechas from '#lib/RangoFechas.svelte';
	import { ROL_TEXTO } from '#lib/dominio/roles.ts';
	import { fechaCorta, horaDe } from '#lib/dominio/tiempo.ts';
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();

	// Así se nombra una cuenta en el registro: el nombre que tiene hoy y el usuario, que no cambia.
	const cuenta = (u: { nombre: string | null; usuario: string }) =>
		u.nombre ? `${u.nombre} (@${u.usuario})` : `@${u.usuario}`;

	// Un título por día, para no repetir la fecha en cada línea.
	const dia = (iso: string) => iso.slice(0, 10);
</script>

<svelte:head>
	<title>Registro - {data.complejo.nombre}</title>
</svelte:head>

<div class="columna">
	<header>
		<h1 class="marcador text-2xl">Registro de actividad</h1>
		<p class="entrada">
			Quién tocó qué en tu cancha: adelantos confirmados o rechazados, saldos cobrados, reservas
			anotadas a mano, bloqueos y cuentas de encargados. Esta pantalla es solo tuya.
		</p>
	</header>

	<RangoFechas desde={data.desde} hasta={data.hasta} hoy={data.hoy}>
		<label class="quien">
			Usuario
			<select name="usuario" value={data.usuario}>
				<option value="">Todos</option>
				{#each data.usuarios as u (u.usuario)}<option value={u.usuario}>{cuenta(u)}</option>{/each}
			</select>
		</label>
	</RangoFechas>

	{#if !data.registros.length}
		<p class="vacio">
			{data.usuario ? `@${data.usuario} no movió nada entre esas fechas.` : 'Entre esas fechas no se movió nada.'}
		</p>
	{/if}

	<ol class="lineas">
		{#each data.registros as r, i (r.id)}
			{#if i === 0 || dia(r.creadoEn) !== dia(data.registros[i - 1].creadoEn)}
				<li class="dia marcador">{fechaCorta(r.creadoEn)}</li>
			{/if}
			<li class="linea">
				<span class="hora">{horaDe(r.creadoEn)}</span>
				<span class="que">
					<strong>{cuenta(r)}</strong>
					<small>{ROL_TEXTO[r.rol] ?? r.rol}</small>
					<span class="detalle">{r.detalle}</span>
				</span>
				{#if r.reservaId}
					<a class="ficha" href="/admin/reserva/{r.reservaId}">Ver la reserva</a>
				{/if}
			</li>
		{/each}
	</ol>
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
	/* Como las fechas de al lado, que llevan su estilo dentro del rango. */
	.quien {
		display: grid;
		gap: 0.2rem;
		font-size: 0.8rem;
		font-weight: 600;
		color: var(--tenue);
	}
	.lineas {
		display: grid;
		gap: 0.1rem;
	}
	.dia {
		margin-top: 0.9rem;
		padding-bottom: 0.3rem;
		border-bottom: 1px solid var(--linea);
		font-size: 1.05rem;
	}
	.linea {
		display: grid;
		grid-template-columns: 3.2rem 1fr auto;
		align-items: baseline;
		gap: 0.7rem;
		padding: 0.55rem 0;
		border-bottom: 1px solid var(--linea);
	}
	.hora {
		font-size: 0.85rem;
		color: var(--tenue);
		font-variant-numeric: tabular-nums;
	}
	.que {
		display: grid;
		gap: 0.1rem;
		font-size: 0.9rem;
	}
	.que small {
		font-size: 0.75rem;
		color: var(--tenue);
	}
	.detalle {
		margin-top: 0.15rem;
	}
	.ficha {
		font-size: 0.8rem;
		text-decoration: underline;
		white-space: nowrap;
	}
	.vacio {
		color: var(--tenue);
	}
</style>
