<script lang="ts">
	import { page } from '$app/state';
	import type { LayoutProps } from './$types';

	let { children }: LayoutProps = $props();

	// Las tres maneras de mirar lo mismo: la cuadrícula de un día, la agenda de la semana y la
	// lista con lo que falta cobrar.
	const PESTANAS = [
		{ href: '/admin/reservas/dia', texto: 'Día' },
		{ href: '/admin/reservas/semana', texto: 'Semana' },
		{ href: '/admin/reservas/historial', texto: 'Historial' }
	];
</script>

<div class="vistas">
	<nav class="pestanas" aria-label="Vistas de reservas">
		{#each PESTANAS as p (p.href)}
			<a href={p.href} aria-current={page.url.pathname === p.href ? 'page' : undefined}>{p.texto}</a>
		{/each}
	</nav>

	{@render children()}
</div>

<style>
	/* Cada vista pone su propio ancho de lectura: el día necesita todo el que haya. */
	.vistas {
		max-width: 72rem;
		margin-inline: auto;
	}
	.pestanas {
		display: flex;
		gap: 0.25rem;
		margin-bottom: 1.25rem;
		border-bottom: 1px solid var(--linea);
	}
	.pestanas a {
		padding: 0.6rem 0.9rem;
		border-bottom: 3px solid transparent;
		font-weight: 600;
		transition:
			color 0.16s ease,
			border-color 0.16s ease;
	}
	.pestanas a:hover {
		border-bottom-color: var(--linea);
	}
	.pestanas a[aria-current] {
		border-bottom-color: var(--color-sol);
	}
</style>
