<script lang="ts">
	import { page } from '$app/state';
	import BarraPanel from '#lib/BarraPanel.svelte';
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

<BarraPanel
	titulo={data.complejo.nombre}
	quien={data.esSuper ? 'Entraste como Reserva11' : data.admin}
>
	{#snippet nav()}
		{#each secciones as s (s.href)}
			<a href={s.href} aria-current={page.url.pathname === s.href ? 'page' : undefined}>{s.texto}</a>
		{/each}
	{/snippet}

	{#snippet pie()}
		<a href="/{data.complejo.slug}">Ver la web de la cancha</a>
		{#if data.esSuper}<a href="/admin/canchas">Todas las canchas</a>{/if}
		<form method="POST" action="/admin?/salir"><button>Salir</button></form>
	{/snippet}

	{@render children()}
</BarraPanel>
