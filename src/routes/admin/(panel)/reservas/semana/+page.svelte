<script lang="ts">
	import { soles } from '#lib/dominio/precio.ts';
	import { ESTADO_TEXTO } from '#lib/dominio/reserva.ts';
	import { fechaCorta, horaDe, sumarDias } from '#lib/dominio/tiempo.ts';
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();

	const delDia = (dia: string) => data.agenda.filter((r) => r.inicio.startsWith(dia));
	// Lo confirmado no lleva nota: es lo normal de la semana.
	const etiqueta = (estado: string) => (estado === 'confirmada' ? '' : (ESTADO_TEXTO[estado] ?? ''));
</script>

<svelte:head>
	<title>Semana - {data.complejo.nombre}</title>
</svelte:head>

<div class="flex items-center justify-between gap-2">
	<a class="boton-linea" href="?desde={sumarDias(data.dias[0], -7)}" aria-label="Semana anterior">&lsaquo;</a>
	<h1 class="marcador text-2xl">{fechaCorta(data.dias[0])} al {fechaCorta(data.dias[6])}</h1>
	<a class="boton-linea" href="?desde={sumarDias(data.dias[0], 7)}" aria-label="Semana siguiente">&rsaquo;</a>
</div>

{#each data.dias as dia (dia)}
	{@const filas = delDia(dia)}
	<section class="mt-5">
		<h2 class="flex items-baseline justify-between border-b pb-1" style:border-color="var(--linea)">
			<a class="font-bold" href="/admin/reservas/dia?fecha={dia}">{fechaCorta(dia)}</a>
			<span class="text-sm" style:color="var(--tenue)">
				{filas.length ? `${filas.length} en agenda` : 'Sin reservas'}
			</span>
		</h2>
		<ul>
			{#each filas as r (r.id)}
				<li>
					<a class="fila" href="/admin/reserva/{r.id}">
						<span class="hora">{horaDe(r.inicio)} a {horaDe(r.fin)}</span>
						<span class="grow">
							{r.nombre ?? r.nota ?? 'Bloqueo'}
							<small>{r.esGrande ? 'Grande' : `Cancha ${r.canchas.join(', ')}`}{etiqueta(r.estado) ? `, ${etiqueta(r.estado).toLowerCase()}` : ''}</small>
						</span>
						{#if r.estado === 'confirmada'}<span class="text-sm">Saldo {soles(r.total - r.pagado)}</span>{/if}
					</a>
				</li>
			{/each}
		</ul>
	</section>
{/each}

<style>
	.fila {
		display: flex;
		align-items: baseline;
		gap: 0.75rem;
		padding: 0.6rem 0;
		border-bottom: 1px solid var(--linea);
	}
	.hora {
		flex: none;
		width: 6.5rem;
		font-weight: 600;
	}
	small {
		display: block;
		font-size: 0.8rem;
		color: var(--tenue);
	}
</style>
