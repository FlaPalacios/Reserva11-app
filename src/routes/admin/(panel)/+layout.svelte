<script lang="ts">
	import { page } from '$app/state';
	import type { LayoutProps } from './$types';

	let { data, children }: LayoutProps = $props();

	const secciones = [
		{ href: '/admin', texto: 'Pagos' },
		{ href: '/admin/dia', texto: 'Día' },
		{ href: '/admin/semana', texto: 'Semana' },
		{ href: '/admin/perfil', texto: 'Perfil' }
	];
</script>

<svelte:head>
	<meta name="robots" content="noindex" />
</svelte:head>

<header class="fondo-cafe px-4 pt-4">
	<div class="mx-auto max-w-xl">
		<div class="flex items-center justify-between gap-3">
			<p class="marcador text-2xl">{data.complejo.nombre}</p>
			<div class="flex items-baseline gap-3 text-sm">
				{#if data.esSuper}<a class="underline" href="/admin/canchas">Todas las canchas</a>{/if}
				<form method="POST" action="/admin?/salir"><button class="underline">Salir</button></form>
			</div>
		</div>
		<nav class="mt-3 flex gap-1" aria-label="Secciones del panel">
			{#each secciones as s (s.href)}
				<a href={s.href} aria-current={page.url.pathname === s.href ? 'page' : undefined}>{s.texto}</a>
			{/each}
			<a href="/{data.complejo.slug}" class="ml-auto">Ver web</a>
		</nav>
	</div>
</header>

<main class="mx-auto max-w-xl px-4 py-5">
	{@render children()}
</main>

<style>
	nav a {
		padding: 0.55rem 0.8rem;
		border-radius: 0.5rem 0.5rem 0 0;
		font-size: 0.9rem;
		font-weight: 600;
	}
	nav a[aria-current] {
		background: var(--color-niebla);
		color: var(--color-noche);
	}
</style>
