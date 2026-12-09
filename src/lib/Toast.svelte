<script lang="ts">
	import { toast } from '#lib/toast.svelte.ts';

	const DURACION = 3000;

	// Cada aviso nuevo reinicia la cuenta: dos seguidos no se cortan entre sí.
	$effect(() => {
		if (!toast.vez) return;
		const t = setTimeout(() => (toast.texto = ''), DURACION);
		return () => clearTimeout(t);
	});
</script>

<!-- La región existe siempre para que el lector de pantalla anuncie el texto cuando aparece. -->
<div class="toast" role="status" aria-live="polite">
	{#if toast.texto}
		{#key toast.vez}<p>{toast.texto}</p>{/key}
	{/if}
</div>

<style>
	.toast {
		position: fixed;
		inset: auto 0 calc(1.2rem + env(safe-area-inset-bottom)) 0;
		z-index: 20;
		display: grid;
		place-items: center;
		pointer-events: none;
	}
	p {
		padding: 0.7rem 1.1rem;
		border-radius: 0.6rem;
		background: var(--color-noche);
		color: var(--color-niebla);
		box-shadow: 0 8px 24px color-mix(in srgb, var(--color-noche) 30%, transparent);
		font-size: 0.92rem;
		font-weight: 700;
	}
	p::before {
		content: '';
		display: inline-block;
		width: 0.55rem;
		height: 0.55rem;
		margin-right: 0.55rem;
		border-radius: 50%;
		background: var(--color-sol);
	}
</style>
