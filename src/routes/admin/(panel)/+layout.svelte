<script lang="ts">
	import { page } from '$app/state';
	import BarraPanel from '#lib/BarraPanel.svelte';
	import Icono from '#lib/Icono.svelte';
	import type { LayoutProps } from './$types';

	let { data, children }: LayoutProps = $props();

	const secciones = [
		{ href: '/admin', texto: 'Resumen', icono: 'resumen' },
		{ href: '/admin/pagos', texto: 'Pagos', icono: 'pagos' },
		{ href: '/admin/dia', texto: 'Día', icono: 'dia' },
		{ href: '/admin/semana', texto: 'Semana', icono: 'semana' },
		{ href: '/admin/canchas', texto: 'Canchas', icono: 'cancha' },
		{ href: '/admin/perfil', texto: 'Perfil', icono: 'perfil' }
	] as const;
</script>

<svelte:head>
	<meta name="robots" content="noindex" />
</svelte:head>

<BarraPanel
	titulo={data.complejo.nombre}
	chip={data.esSuper ? 'Super Admin' : undefined}
	cuenta={{ nombre: data.admin, rol: data.esSuper ? 'Cuenta de Reserva11' : 'Dueño de la cancha' }}
>
	{#snippet nav()}
		{#each secciones as s (s.href)}
			<a href={s.href} aria-current={page.url.pathname === s.href ? 'page' : undefined}>
				<Icono cual={s.icono} />{s.texto}
			</a>
		{/each}
	{/snippet}

	{#snippet pie()}
		<a href="/{data.complejo.slug}"><Icono cual="ojo" />Ver la web de la cancha</a>
		{#if data.esSuper}<a href="/admin/complejos"><Icono cual="resumen" />Todos los complejos</a>{/if}
		<form method="POST" action="/admin?/salir">
			<button><Icono cual="salir" />Salir</button>
		</form>
	{/snippet}

	{@render children()}
</BarraPanel>
