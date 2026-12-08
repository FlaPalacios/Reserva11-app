<script lang="ts">
	// Barra de avance del asistente del primer ingreso. El paso 1 es cambiar la contraseña.
	let { actual, total = 4 }: { actual: number; total?: number } = $props();
</script>

<div class="pasos">
	<p>Paso {actual} de {total}</p>
	<div class="barra" role="progressbar" aria-valuemin="1" aria-valuemax={total} aria-valuenow={actual} aria-label="Avance">
		<span style:width="{(actual / total) * 100}%"></span>
	</div>
</div>

<style>
	.pasos {
		text-align: left;
		font-size: 0.8rem;
		font-weight: 600;
	}
	.barra {
		height: 0.4rem;
		margin-top: 0.35rem;
		border-radius: 1rem;
		background: color-mix(in srgb, var(--color-niebla) 20%, transparent);
		overflow: hidden;
	}
	.barra span {
		display: block;
		height: 100%;
		border-radius: inherit;
		background: var(--color-sol);
		transition: width 0.3s ease;
	}
	@media (prefers-reduced-motion: reduce) {
		.barra span {
			transition: none;
		}
	}
</style>
