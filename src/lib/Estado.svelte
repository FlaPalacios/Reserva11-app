<script lang="ts">
	import { ESTADO_PANEL, etiquetaPago, type Estado } from '#lib/dominio/reserva.ts';

	// Con `estado` pinta una reserva; con `pago` además dice "Pagado" si ya no debe saldo. Con
	// `activo` pinta una cancha o una cuenta del panel super: verde si está activa, rojo si está
	// apagada, y `texto` dice cómo se llama cada lado.
	let {
		estado,
		pago,
		activo,
		texto = ['Activa', 'Desactivada']
	}: {
		estado?: Estado;
		pago?: { pagado: number; total: number };
		activo?: boolean;
		texto?: [string, string];
	} = $props();
	const e = $derived(
		estado
			? pago
				? etiquetaPago({ estado, ...pago })
				: ESTADO_PANEL[estado]
			: { texto: activo ? texto[0] : texto[1], tono: activo ? 'verde' : 'rojo' }
	);
</script>

<span class="estado {e.tono}">{e.texto}</span>

<style>
	/* El fondo es el color aguado y la letra el mismo color oscurecido con la tinta de la pantalla:
	   así el par se da vuelta solo en el tema oscuro y pasa el contraste en los dos. */
	.estado {
		flex: none;
		padding: 0.2rem 0.6rem;
		border-radius: 1rem;
		background: color-mix(in srgb, var(--tono) 15%, var(--superficie));
		color: color-mix(in srgb, var(--tono) 55%, var(--tinta));
		font-size: 0.75rem;
		font-weight: 700;
		white-space: nowrap;
	}
	.verde {
		--tono: var(--estado-verde);
	}
	.naranja {
		--tono: var(--estado-naranja);
	}
	.rojo {
		--tono: var(--estado-rojo);
	}
	/* Lo que ya no espera nada de nadie no necesita color. */
	.gris {
		background: var(--linea);
		color: var(--tenue);
	}
</style>
