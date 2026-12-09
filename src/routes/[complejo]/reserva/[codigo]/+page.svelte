<script lang="ts">
	import { enhance } from '$app/forms';
	import { page } from '$app/state';
	import Icono from '#lib/Icono.svelte';
	import pistaOperacion from '#lib/assets/pista-operacion.webp';
	import { ALTO, ANCHO, svgConstancia } from '#lib/dominio/constancia.ts';
	import { aCuenta, soles } from '#lib/dominio/precio.ts';
	import { fechaCorta, horaDe } from '#lib/dominio/tiempo.ts';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	const r = $derived(data.reserva);

	let operacion = $state('');
	let verificando = $state(false);

	// El nombre no viaja con la reserva: esta página es pública. Lo dejó guardado el navegador que
	// hizo la reserva, así que solo quien reservó se presenta por su nombre.
	// shortcut: el nombre se queda guardado en el navegador sin vencimiento; en un celular prestado
	// lo verá quien reserve después con ese mismo código. Darle fecha al pasar a varias canchas.
	let jugador = $state('');
	let puedeCompartir = $state(false);
	let fallo = $state('');
	$effect(() => {
		// canShare con un archivo de verdad: Chrome de escritorio tiene la función pero no comparte
		// archivos, y el botón no puede prometer algo que acabará siendo una descarga.
		const prueba = new File([], 'constancia.png', { type: 'image/png' });
		puedeCompartir = navigator.canShare?.({ files: [prueba] }) ?? false;
		try {
			const guardado = localStorage.getItem('r11-jugador') ?? '';
			const corte = guardado.indexOf('|');
			if (corte > 0 && guardado.slice(0, corte) === r.codigo) jugador = guardado.slice(corte + 1);
		} catch {
			// Navegador sin almacenamiento: el mensaje sale sin nombre.
		}
	});

	// La constancia se dibuja en el navegador: SVG a PNG, que es lo que WhatsApp muestra con vista
	// previa. Donde se puede compartir archivos sale la hoja del sistema; si no, se descarga.
	function descargar(png: Blob, nombre: string) {
		const enlace = document.createElement('a');
		enlace.href = URL.createObjectURL(png);
		enlace.download = nombre;
		enlace.click();
		// Soltar la URL en el mismo tic corta la descarga en algunos navegadores.
		setTimeout(() => URL.revokeObjectURL(enlace.href), 10_000);
	}

	async function constancia() {
		fallo = '';
		let png: Blob | null = null;
		try {
			const svg = svgConstancia({
				complejo: data.complejo.nombre,
				codigo: r.codigo,
				cancha: r.esGrande ? `Grande (${r.canchas.join(' y ')})` : String(r.canchas[0]),
				dia: fechaCorta(r.inicio),
				hora: `${horaDe(r.inicio)} a ${horaDe(r.fin)}`,
				total: r.total,
				aCuenta: aCuenta(r),
				estado: titulos[r.estado]
			});
			const dibujo = new Image();
			await new Promise((listo, error) => {
				dibujo.onload = listo;
				dibujo.onerror = error;
				dibujo.src = `data:image/svg+xml;charset=utf-8,${encodeURIComponent(svg)}`;
			});
			const lienzo = document.createElement('canvas');
			lienzo.width = ANCHO;
			lienzo.height = ALTO;
			const pincel = lienzo.getContext('2d');
			if (!pincel) throw new Error('sin lienzo');
			pincel.drawImage(dibujo, 0, 0);
			png = await new Promise<Blob | null>((listo) => lienzo.toBlob(listo, 'image/png'));
			if (!png) throw new Error('sin imagen');
		} catch {
			fallo = 'No pudimos armar la imagen. Haz una captura de esta pantalla.';
			return;
		}

		const nombre = `reserva-${r.codigo}.png`;
		const archivo = new File([png], nombre, { type: 'image/png' });
		if (!navigator.canShare?.({ files: [archivo] })) return descargar(png, nombre);
		try {
			await navigator.share({ files: [archivo], text: mensaje });
		} catch (e) {
			// Cancelar la hoja de compartir no es un fallo. Si el navegador ya no la deja abrir
			// porque el toque quedó lejos, queda la descarga.
			if (e instanceof DOMException && e.name === 'AbortError') return;
			descargar(png, nombre);
		}
	}

	const cancha = $derived(
		r.esGrande ? `la cancha grande (${r.canchas.join(' y ')})` : `la cancha ${r.canchas[0]}`
	);
	const cuando = $derived(`${fechaCorta(r.inicio)} de ${horaDe(r.inicio)} a ${horaDe(r.fin)}`);
	const yape = $derived(data.complejo.whatsapp.replace(/^51/, ''));
	const mensaje = $derived(
		`Hola${jugador ? `, soy ${jugador}` : ''}. Reservé ${cancha} el ${cuando}. Código ${r.codigo}. Adelanto ${soles(r.adelanto)}. Adjunto la captura de mi Yape.`
	);

	const titulos: Record<string, string> = {
		pendiente: 'Falta adelanto',
		por_verificar: 'Revisando tu adelanto',
		confirmada: 'Reserva confirmada',
		expirada: 'La reserva venció',
		rechazada: 'Reserva rechazada',
		cancelada: 'Reserva cancelada',
		no_show: 'Reserva perdida'
	};
</script>

<svelte:head>
	<title>Reserva {r.codigo} - {data.complejo.nombre}</title>
	<meta name="robots" content="noindex" />
</svelte:head>

<main class="fondo-cafe min-h-dvh px-4 py-8">
	<div class="mx-auto max-w-md">
		<p class="text-sm opacity-80">{data.complejo.nombre}</p>
		<h1 class="marcador mt-1 text-5xl">{titulos[r.estado]}</h1>
		{#if r.estado === 'confirmada'}
			<p class="mt-1 font-semibold">{r.pagado >= r.total ? 'Pagado' : 'Adelanto pagado'}</p>
		{/if}

		{#if r.estado === 'pendiente'}
			<p class="mt-3">
				Yapea <strong>{soles(r.adelanto)}</strong> al <strong>{yape}</strong> y escribe aquí abajo el
				código de operación antes de las <strong>{horaDe(r.venceEn)}</strong>. Después de esa hora el
				horario vuelve a quedar libre para todos.
			</p>
		{:else if r.estado === 'por_verificar'}
			<p class="mt-3">
				Tu horario quedó apartado. La cancha busca la operación
				<strong>{r.numeroOperacion}</strong> en su aplicación y te confirma por WhatsApp. Si no
				aparece en las próximas horas, el horario vuelve a quedar libre.
			</p>
		{:else if r.estado === 'confirmada'}
			<p class="mt-3">Te esperamos. Paga el saldo de {soles(r.total - r.adelanto)} al llegar.</p>
		{:else if r.estado === 'expirada'}
			<p class="mt-3">No recibimos el adelanto a tiempo y el horario quedó libre.</p>
		{:else if r.estado === 'rechazada'}
			<p class="mt-3">
				La cancha no encontró ese pago y soltó el horario. Si yapeaste igual, escríbeles por
				WhatsApp con tu captura.
			</p>
		{:else if r.estado === 'cancelada'}
			<p class="mt-3">Esta reserva se canceló y el horario volvió a quedar libre.</p>
		{:else if r.estado === 'no_show'}
			<p class="mt-3">La hora pasó sin que nadie llegara a la cancha.</p>
		{/if}

		<dl class="boleta mt-6">
			{#if r.numeroBoleta}
				<div><dt>Boleta</dt><dd class="marcador text-2xl">{String(r.numeroBoleta).padStart(6, '0')}</dd></div>
				<div><dt>Código</dt><dd>{r.codigo}</dd></div>
			{:else}
				<div><dt>Código</dt><dd class="marcador text-2xl">{r.codigo}</dd></div>
			{/if}
			<div><dt>Cancha</dt><dd>{r.esGrande ? `Grande (${r.canchas.join(' y ')})` : r.canchas[0]}</dd></div>
			<div><dt>Día</dt><dd>{fechaCorta(r.inicio)}</dd></div>
			<div><dt>Hora</dt><dd>{horaDe(r.inicio)} a {horaDe(r.fin)}</dd></div>
			<div><dt>Reservado</dt><dd>{fechaCorta(r.creadaEn)}, {horaDe(r.creadaEn)}</dd></div>
			<div><dt>Total</dt><dd>{soles(r.total)}</dd></div>
			<div><dt>{r.pagado ? 'A cuenta' : 'Adelanto'}</dt><dd>{soles(aCuenta(r))}</dd></div>
			<div><dt>Saldo al llegar</dt><dd>{soles(r.total - aCuenta(r))}</dd></div>
		</dl>

		{#if data.complejo.mensajeBoleta}
			<p class="recado mt-3">{data.complejo.mensajeBoleta}</p>
		{/if}

		{#snippet formulario(accion: string)}
			<form
				method="POST"
				class="pago"
				use:enhance={() => {
					verificando = true;
					// shortcut: la espera es solo visual, nadie consulta a Yape. Arranca junto con la
					// petición para no sumarse a ella. Se quita el día que entre una pasarela de verdad.
					const espera = new Promise((listo) => setTimeout(listo, 1600));
					return async ({ update }) => {
						await espera;
						await update();
						verificando = false;
					};
				}}
			>
				<label for="operacion">Código de operación de Yape</label>
				<input
					id="operacion"
					name="operacion"
					required
					inputmode="numeric"
					autocomplete="off"
					maxlength="8"
					pattern="[0-9]{'{8}'}"
					placeholder="8 dígitos"
					bind:value={operacion}
					oninput={(e) => (operacion = e.currentTarget.value.replace(/\D/g, ''))}
				/>
				<p class="ayuda">Es el <strong>número de operación</strong> de tu constancia de Yape, la última línea. No es el código de seguridad de tres dígitos.</p>
				<img
					class="pista"
					src={pistaOperacion}
					alt="Ejemplo de constancia de Yape: el número de operación es la línea de abajo, la que señala la lupa."
					width="520"
					height="340"
					loading="lazy"
				/>
				{#if form?.error}<p class="error" role="alert">{form.error}</p>{/if}
				<button class="boton-sol mt-3" disabled={verificando || operacion.length !== 8}>
					{verificando ? 'Enviando el código...' : accion}
				</button>
			</form>
		{/snippet}

		{#if r.estado === 'pendiente'}
			<div class="mt-6">
				{@render formulario('Enviar mi código')}
				<p class="mt-3 text-sm opacity-80">
					Manda también la captura por WhatsApp: así la cancha la revisa más rápido.
				</p>
			</div>
		{:else if r.estado === 'por_verificar'}
			<details class="corregir mt-6">
				<summary><Icono cual="aviso" />Escribí mal el código</summary>
				{@render formulario('Guardar el código corregido')}
			</details>
		{/if}

		{#if r.estado === 'pendiente' || r.estado === 'por_verificar'}
			<a
				class="boton-linea mt-3 w-full"
				href="https://wa.me/{data.complejo.whatsapp}?text={encodeURIComponent(mensaje)}"
				target="_blank"
				rel="noopener"
			>
				Enviar la captura por WhatsApp
			</a>
		{:else if r.estado !== 'confirmada'}
			<a class="boton-sol mt-6" href="/{page.params.complejo}">Ver horarios libres</a>
			<a
				class="boton-linea mt-3 w-full"
				href="https://wa.me/{data.complejo.whatsapp}?text={encodeURIComponent(`Hola, escribo por la reserva ${r.codigo}.`)}"
				target="_blank"
				rel="noopener"
			>
				Escribir al WhatsApp de la cancha
			</a>
		{/if}

		{#if r.estado === 'por_verificar' || r.estado === 'confirmada'}
			<button type="button" class="boton-linea mt-3 w-full" onclick={constancia}>
				{puedeCompartir ? 'Compartir la constancia' : 'Descargar la constancia'}
			</button>
			<p class="mt-2 text-sm opacity-70">
				Una imagen con tu código y tu horario, para mandarla al grupo de los peloteros.
			</p>
			{#if fallo}<p class="error mt-2" role="alert">{fallo}</p>{/if}
		{/if}

		<p class="mt-5 text-sm opacity-70">
			Guarda este enlace para ver el estado de tu reserva. Para cancelar, escribe al WhatsApp.
			Tolerancia de {data.complejo.minutosTolerancia} minutos después de la hora de inicio;
			pasado ese tiempo se pierde el adelanto.
		</p>
	</div>
</main>

<style>
	.boleta {
		background: var(--color-niebla);
		color: var(--color-noche);
		border-radius: 0.75rem;
		padding: 0.4rem 1rem;
	}
	.boleta div {
		display: flex;
		justify-content: space-between;
		align-items: baseline;
		gap: 1rem;
		padding: 0.6rem 0;
	}
	.boleta div + div {
		border-top: 1px dashed color-mix(in srgb, var(--color-cafe) 35%, var(--color-niebla));
	}
	.boleta dt {
		font-size: 0.85rem;
		color: var(--tenue);
	}
	.boleta dd {
		font-weight: 600;
		text-align: right;
	}

	/* El recado que el dueño deja en la boleta: va pegado a ella, no suelto en la página. */
	.recado {
		padding: 0.6rem 0.9rem;
		border-radius: 0.6rem;
		border-left: 3px solid var(--color-sol);
		background: color-mix(in srgb, var(--color-niebla) 12%, transparent);
		font-size: 0.9rem;
		white-space: pre-line;
		overflow-wrap: anywhere;
	}

	/* Es un aviso, no un enlace más: el triángulo y el amarillo lo separan del resto de la hoja, y
	   el texto subrayado se entiende igual sin ver el color. */
	.corregir summary {
		display: flex;
		align-items: center;
		gap: 0.45rem;
		font-size: 0.9rem;
		font-weight: 700;
		padding: 0.5rem 0;
		cursor: pointer;
		color: var(--color-sol);
		text-decoration: underline;
		text-underline-offset: 3px;
	}
	.pago label {
		display: block;
		font-size: 0.85rem;
		font-weight: 600;
	}
	.pago input {
		display: block;
		width: 100%;
		margin-top: 0.3rem;
		padding: 0.75rem 0.8rem;
		border-radius: 0.5rem;
		background: var(--color-niebla);
		color: var(--color-noche);
		font-size: 1.35rem;
		letter-spacing: 0.25em;
	}
	.ayuda {
		margin-top: 0.4rem;
		font-size: 0.8rem;
		opacity: 0.8;
	}
	.pista {
		display: block;
		width: 100%;
		max-width: 17rem;
		height: auto;
		margin-top: 0.5rem;
	}
	.error {
		margin-top: 0.6rem;
		padding: 0.5rem 0.7rem;
		border-left: 3px solid var(--color-sol);
		font-size: 0.9rem;
		font-weight: 600;
	}
</style>
