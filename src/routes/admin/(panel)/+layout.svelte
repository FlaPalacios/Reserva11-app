<script lang="ts">
	import { page } from '$app/state';
	import BarraPanel from '#lib/BarraPanel.svelte';
	import Icono from '#lib/Icono.svelte';
	import Toast from '#lib/Toast.svelte';
	import { esDelDuenio, ROL_TEXTO } from '#lib/dominio/roles.ts';
	import type { LayoutProps } from './$types';

	let { data, children }: LayoutProps = $props();

	// `base` es la parte de la ruta que marca la sección: Reservas sigue encendida en sus tres
	// pestañas y en la ficha de una reserva, que es /admin/reserva en singular. Resumen va exacto
	// porque /admin es el comienzo de todas las demás.
	const secciones = [
		{ href: '/admin', texto: 'Resumen', icono: 'resumen', exacto: true },
		{ href: '/admin/reservas/dia', texto: 'Reservas', icono: 'dia', base: '/admin/reserva' },
		{ href: '/admin/clientes', texto: 'Clientes', icono: 'clientes' },
		{ href: '/admin/analisis', texto: 'Análisis', icono: 'analisis' },
		{ href: '/admin/canchas', texto: 'Canchas', icono: 'cancha' },
		{ href: '/admin/mi-pagina', texto: 'Mi página', icono: 'pagina' },
		{ href: '/admin/encargados', texto: 'Encargados', icono: 'clientes' },
		{ href: '/admin/registro', texto: 'Registro', icono: 'resumen' },
		{ href: '/admin/perfil', texto: 'Perfil', icono: 'perfil' },
		{ href: '/admin/configuracion', texto: 'Configuración', icono: 'ajustes' }
	] as const;

	const lista = (cosas: string[]) =>
		cosas.length > 1 ? `${cosas.slice(0, -1).join(', ')} y ${cosas.at(-1)}` : cosas[0];

	const activa = (s: (typeof secciones)[number]) =>
		'exacto' in s
			? page.url.pathname === s.href
			: page.url.pathname.startsWith('base' in s ? s.base : s.href);
</script>

<svelte:head>
	<meta name="robots" content="noindex" />
</svelte:head>

<BarraPanel
	titulo={data.complejo.nombre}
	chip={data.esSuper ? 'Super Admin' : undefined}
	cuenta={{ nombre: data.admin.nombre, rol: ROL_TEXTO[data.admin.rol] ?? data.admin.rol, href: '/admin/perfil' }}
>
	{#snippet nav()}
		{#each secciones.filter((s) => data.puedeAdministrar || !esDelDuenio(s.href)) as s (s.href)}
			<a href={s.href} aria-current={activa(s) ? 'page' : undefined}>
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

	{#if data.falta.length}
		<p class="falta" role="status">
			Tu página todavía no toma reservas: falta{data.falta.length > 1 ? 'n' : ''} {lista(data.falta)}.
			<a href="/admin/bienvenida">Completar ahora</a>
		</p>
	{/if}
	{@render children()}
</BarraPanel>

<Toast />

<style>
	.falta {
		margin-bottom: 1rem;
		padding: 0.7rem 1rem;
		border-radius: 0.6rem;
		background: var(--color-sol);
		color: var(--color-noche);
		font-size: 0.9rem;
		font-weight: 600;
	}
	.falta a {
		margin-left: 0.3rem;
		text-decoration: underline;
	}
</style>
