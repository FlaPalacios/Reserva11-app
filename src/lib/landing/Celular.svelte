<script lang="ts">
	// Marco de celular para las escenas de la landing: cuerpo, isla, barra de estado y pantalla.
	// Lo que va adentro lo pone cada escena.
	import type { Snippet } from 'svelte';

	let { hora, children }: { hora: string; children: Snippet } = $props();
</script>

<div class="celular" aria-hidden="true">
	<div class="cuerpo">
		<div class="isla"></div>
		<div class="pantalla">
			<div class="estado">
				<span>{hora}</span>
				<span class="iconos">
					<svg viewBox="0 0 34 12" width="34" height="12" fill="currentColor">
						<rect x="0" y="7.5" width="2.6" height="4.5" rx="0.8" />
						<rect x="4" y="5.5" width="2.6" height="6.5" rx="0.8" />
						<rect x="8" y="3.2" width="2.6" height="8.8" rx="0.8" />
						<rect x="12" y="1" width="2.6" height="11" rx="0.8" />
						<path d="M18 4.4a7.4 7.4 0 0 1 8.6 0l-1.3 1.5a5.4 5.4 0 0 0-6 0zm2.1 2.6a3.7 3.7 0 0 1 4.4 0l-2.2 2.6z" />
						<rect x="28" y="2.4" width="5" height="8" rx="1.4" opacity="0.5" />
						<rect x="29" y="3.6" width="3" height="5.6" rx="0.7" />
					</svg>
				</span>
			</div>
			{@render children()}
		</div>
	</div>
</div>

<style>
	/* Ancho propio y no 100%: el celular suele ir en una celda que se encoge a su contenido, y ahí
	   un porcentaje lo dejaría del grosor de la isla. */
	.celular {
		width: 17rem;
		max-width: 100%;
	}
	.cuerpo {
		position: relative;
		padding: 0.45rem;
		border-radius: 2.3rem;
		background: linear-gradient(150deg, var(--color-cafe), var(--color-noche) 60%);
		box-shadow:
			0 0 0 1px color-mix(in srgb, var(--color-niebla) 22%, transparent),
			0 10px 20px color-mix(in srgb, var(--color-noche) 20%, transparent),
			0 28px 60px color-mix(in srgb, var(--color-noche) 42%, transparent);
	}
	.isla {
		position: absolute;
		top: 0.95rem;
		left: 50%;
		translate: -50% 0;
		z-index: 2;
		width: 4.2rem;
		height: 1.1rem;
		border-radius: 1rem;
		background: var(--color-noche);
	}
	.pantalla {
		position: relative;
		overflow: hidden;
		border-radius: 1.95rem;
		background: var(--color-niebla);
		color: var(--color-noche);
		aspect-ratio: 9 / 18;
		display: grid;
		grid-template-rows: auto 1fr;
	}
	.estado {
		display: flex;
		align-items: center;
		justify-content: space-between;
		padding: 0.75rem 1.1rem 0.3rem;
		font-size: 0.62rem;
		font-weight: 700;
	}
	.iconos {
		display: flex;
		align-items: center;
		opacity: 0.75;
	}
</style>
