<script lang="ts">
	import { enhance } from '$app/forms';
	import { cubicOut } from 'svelte/easing';
	import { fly } from 'svelte/transition';
	import Icono from '#lib/Icono.svelte';
	import { afterNavigate, invalidateAll } from '$app/navigation';
	import atardecer from '#lib/assets/cancha-atardecer.webp';
	import logo from '#lib/assets/logo.webp';
	import { DIBUJO } from '#lib/dibujos.ts';
	import { adelantoDe, desdePorTamano, precioReserva, soles } from '#lib/dominio/precio.ts';
	import {
		canchasDeReserva,
		cuantasCanchas,
		MINUTOS_MAX,
		MINUTOS_MIN
	} from '#lib/dominio/reserva.ts';
	import { TAMANO, TAMANOS, type Tamano } from '#lib/dominio/tamano.ts';
	import { CORREO, TELEFONO, TIKTOK, WHATSAPP } from '#lib/marca.ts';
	import { BLOQUE_MIN, bloquesEntre, fechaCorta, horaDe, porHoras, sumarMinutos, tipoDia } from '#lib/dominio/tiempo.ts';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();

	// Una opción es una cancha alquilable en ese hueco: cada mitad por su cuenta, o el grupo entero.
	type Opcion = { canchaId: number; grande: boolean; tamano: Tamano; nombre: string; precio: number };

	let cel = $state<{ dia: string; inicio: string } | null>(null);
	let opcion = $state<Opcion | null>(null);
	let minutos = $state(MINUTOS_MIN);
	let enviando = $state(false);
	// Se guardan aquí y no solo en el campo porque la ventana de confirmación los repite.
	let nombre = $state('');
	let telefono = $state('');

	let confirmacion: HTMLDialogElement | undefined = $state();
	// El botón ya no manda la reserva: primero enseña el resumen. Sin `reportValidity` nadie avisaría
	// de un campo vacío, porque el envío sale desde la ventana y no desde el formulario a la vista.
	function revisar(formulario: HTMLFormElement | null | undefined) {
		if (formulario?.reportValidity()) confirmacion?.showModal();
	}

	// Enter en un campo manda el formulario con su primer botón de envío, que es el de la ventana de
	// confirmación: así se separaba el horario sin ver el resumen. Enter ahora abre la ventana.
	function enter(e: KeyboardEvent & { currentTarget: HTMLInputElement }) {
		if (e.key !== 'Enter') return;
		e.preventDefault();
		revisar(e.currentTarget.form);
	}

	afterNavigate(() => {
		cel = null;
		opcion = null;
	});

	const tomado = $derived(new Set(data.ocupacion.map((o) => `${o.canchaId}|${o.inicio}`)));
	const cierreDe = (dia: string) => `${dia}T${data.complejo.horaCierre}`;
	// Todos los días abren y cierran igual, así que las filas son las mismas para cada columna.
	const filas = $derived(
		bloquesEntre(`${data.dias[0]}T${data.complejo.horaApertura}`, cierreDe(data.dias[0])).map((b) =>
			b.slice(11)
		)
	);

	function libre(canchaId: number, inicio: string, mins: number) {
		const fin = sumarMinutos(inicio, mins);
		if (inicio < data.ahora || fin > cierreDe(inicio.slice(0, 10))) return false;
		return bloquesEntre(inicio, fin).every((b) => !tomado.has(`${canchaId}|${b}`));
	}

	// null cuando la franja no tiene tarifa cargada. Esas opciones no se ofrecen: el servidor las
	// rechazaría igual y mostrarlas en S/ 0.00 parecería que son gratis.
	function precio(canchaId: number, inicio: string, mins: number, grande: boolean): number | null {
		try {
			return precioReserva(data.tarifas, inicio, sumarMinutos(inicio, mins), grande);
		} catch {
			return null;
		}
	}

	// Qué se puede alquilar en ese bloque por una hora: las mitades sueltas y, si el grupo entero
	// está libre, también la cancha grande.
	function opcionesDe(inicio: string, mins = MINUTOS_MIN): Opcion[] {
		const sueltas = data.canchas.flatMap((c) => {
			const p = libre(c.id, inicio, mins) ? precio(c.id, inicio, mins, false) : null;
			return p === null
				? []
				: [{ canchaId: c.id, grande: false, tamano: c.tamano as Tamano, nombre: c.nombre, precio: p }];
		});

		const grupos = [...new Set(data.canchas.map((c) => c.grupoGrande).filter(Boolean))] as string[];
		const grandes = grupos.flatMap((grupo) => {
			const partes = data.canchas.filter((c) => c.grupoGrande === grupo);
			if (!partes.every((c) => libre(c.id, inicio, mins))) return [];
			const cabeza = partes[0];
			const p = precio(cabeza.id, inicio, mins, true);
			return p === null
				? []
				: [
						{
							canchaId: cabeza.id,
							grande: true,
							tamano: (cabeza.tamanoGrande ?? cabeza.tamano) as Tamano,
							nombre: grupo,
							precio: p
						}
					];
		});
		// Una fila por tamaño: al jugador le da igual qué número de cancha le toca, y entre dos del
		// mismo tamaño se queda con la más barata.
		const porTamano = new Map<Tamano, Opcion>();
		for (const o of [...sueltas, ...grandes]) {
			const previa = porTamano.get(o.tamano);
			if (!previa || o.precio < previa.precio) porTamano.set(o.tamano, o);
		}
		return TAMANOS.flatMap((t) => porTamano.get(t) ?? []);
	}

	// Cuántos días caben a la vez. Tres en un celular, cinco en una pantalla de escritorio.
	let columnas = $state(3);
	let anchoPc = $state(false);
	$effect(() => {
		const mediano = window.matchMedia('(min-width: 40rem)');
		const ancho = window.matchMedia('(min-width: 64rem)');
		const medir = () => {
			columnas = ancho.matches ? 5 : mediano.matches ? 4 : 3;
			anchoPc = mediano.matches;
		};
		medir();
		mediano.addEventListener('change', medir);
		ancho.addEventListener('change', medir);
		return () => {
			mediano.removeEventListener('change', medir);
			ancho.removeEventListener('change', medir);
		};
	});

	// El día elegido abre la cuadrícula, salvo al final de la ventana, donde se retrocede para no
	// dejar columnas vacías.
	const visibles = $derived.by(() => {
		const i = Math.max(0, data.dias.indexOf(data.fecha));
		const desde = Math.max(0, Math.min(i, data.dias.length - columnas));
		return data.dias.slice(desde, desde + columnas);
	});

	type Estado = 'libre' | 'ocupado' | 'pasado';
	const rejilla = $derived.by(() => {
		const m = new Map<string, { estado: Estado; pinta: Estado; resumen: string }>();
		for (const dia of visibles)
			for (const hora of filas) {
				const inicio = `${dia}T${hora}`;
				if (inicio < data.ahora) {
					m.set(inicio, { estado: 'pasado', pinta: 'pasado', resumen: '' });
					continue;
				}
				const nombres = [...new Set(opcionesDe(inicio).map((o) => TAMANO[o.tamano].nombre))];
				// `estado` dice si se puede empezar una reserva ahí y `pinta` qué se ve: la media hora
				// anterior a una reserva, y la última del día, están libres aunque ya no entre una hora.
				m.set(inicio, {
					estado: nombres.length ? 'libre' : 'ocupado',
					pinta:
						data.canchas.every((c) => tomado.has(`${c.id}|${inicio}`)) ||
						data.canchas.every((c) => precio(c.id, inicio, BLOQUE_MIN, false) === null)
							? 'ocupado'
							: 'libre',
					resumen: nombres.length ? `Libre: ${nombres.join(', ')}` : ''
				});
			}
		return m;
	});

	const nombreDia = (dia: string) => {
		const i = data.dias.indexOf(dia);
		return i === 0 ? 'hoy' : i === 1 ? 'mañana' : fechaCorta(dia);
	};

	// Primer hueco desde el día elegido en adelante; si ese día ya está lleno, salta al siguiente.
	const proximo = $derived.by(() => {
		for (const dia of data.dias.slice(Math.max(0, data.dias.indexOf(data.fecha))))
			for (const hora of filas) {
				const inicio = `${dia}T${hora}`;
				if (inicio >= data.ahora && opcionesDe(inicio).length) return inicio;
			}
		return null;
	});

	let tira: HTMLElement | undefined = $state();
	// Se centra el día elegido moviendo solo la tira. Con scrollIntoView la página entera subía
	// hasta ella y el jugador perdía de vista el horario que estaba mirando.
	$effect(() => {
		data.fecha;
		const hoy = tira?.querySelector<HTMLElement>('[aria-current]');
		if (tira && hoy)
			tira.scrollLeft +=
				hoy.getBoundingClientRect().left -
				tira.getBoundingClientRect().left -
				(tira.clientWidth - hoy.offsetWidth) / 2;
	});

	let panel: HTMLElement | undefined = $state();
	$effect(() => {
		if (cel) panel?.focus();
	});

	const quieto = () => matchMedia('(prefers-reduced-motion: reduce)').matches;

	// Al pasar de elegir cancha a los datos la hoja cambia de alto. Se mide antes y después del
	// cambio y se anima de uno al otro, porque un `height: auto` no se puede animar en CSS.
	let altoPrevio = 0;
	$effect.pre(() => {
		opcion;
		altoPrevio = panel?.offsetHeight ?? 0;
	});
	$effect(() => {
		opcion;
		const hoja = panel;
		if (!hoja || !altoPrevio || quieto()) return;
		const alto = hoja.offsetHeight;
		if (alto !== altoPrevio)
			hoja.animate([{ height: `${altoPrevio}px` }, { height: `${alto}px` }], {
				duration: 220,
				easing: 'cubic-bezier(0.2, 0.8, 0.3, 1)'
			});
	});

	function tocar(inicio: string) {
		cel = { dia: inicio.slice(0, 10), inicio };
		minutos = MINUTOS_MIN;
		// Siempre se elige cancha, aunque quede una sola: el jugador tiene que ver cuál está
		// tomando antes de que le pidan su nombre y su celular.
		opcion = null;
	}

	const fin = $derived(cel ? sumarMinutos(cel.inicio, minutos) : '');
	const idsSel = $derived(cel && opcion ? canchasDeReserva(data.canchas, opcion.canchaId, opcion.grande) : []);
	const total = $derived((cel && opcion && precio(opcion.canchaId, cel.inicio, minutos, opcion.grande)) || 0);
	const adelanto = $derived(adelantoDe(total, data.complejo));
	// Se mide sobre el bloque elegido: alargar media hora solo vale si las canchas de esa opción
	// siguen libres hasta el nuevo final.
	// shortcut: la opción quedó atada a una cancha concreta, la más barata de su tamaño. Si esa se
	// ocupa más tarde y otra del mismo tamaño sigue libre, no deja alargar aunque se podría.
	// Reelegir la cancha al cambiar la duración cuando alguien se queje.
	const cabe = (mins: number) => {
		const inicio = cel?.inicio;
		return !!inicio && !!opcion && idsSel.every((id) => libre(id, inicio, mins));
	};
	const puedeMas = $derived(minutos < MINUTOS_MAX && cabe(minutos + 30));
	const sigueLibre = $derived(cabe(minutos));

	// Se marca en cuanto se toca, aunque todavía no haya elegido tamaño: así ve cuál abrió.
	const elegida = (inicio: string) =>
		!!cel && cel.dia === inicio.slice(0, 10) && inicio >= cel.inicio && inicio < fin;

	// Una fila es una hora: junta dos medias horas y las pinta en diagonal cuando no coinciden.
	const horas = $derived(porHoras(filas));

	function bloque(dia: string, par: string[]) {
		const medias = par.map((h) => {
			const inicio = `${dia}T${h}`;
			const d = rejilla.get(inicio) ?? { estado: 'ocupado' as Estado, pinta: 'ocupado' as Estado, resumen: '' };
			return { inicio, libre: d.estado === 'libre', resumen: d.resumen, estado: elegida(inicio) ? 'elegido' : d.pinta };
		});
		// Se entra por la primera media hora que se pueda tomar: si la reserva de al lado termina a
		// y media, el toque arranca ahí y no en la hora en punto, que ya no está.
		// shortcut: con la hora entera libre siempre se empieza en punto. Para ofrecer las y media
		// con la cancha vacía habría que elegir el inicio dentro de la hoja de reserva.
		const util = medias.find((m) => m.libre) ?? medias[0];
		const unida = medias.every((m) => m.estado === medias[0].estado);
		return {
			medias,
			unida,
			libre: medias.some((m) => m.libre),
			elegido: medias.some((m) => m.estado === 'elegido'),
			destino: util.inicio,
			resumen: util.resumen,
			etiqueta: `${nombreDia(dia)} ${horaDe(util.inicio)}, ${util.resumen || (medias[0].estado === 'pasado' ? 'ya pasó' : 'sin cupo a esa hora')}`
		};
	}

	const duracion = (min: number) => (min % 60 ? `${Math.floor(min / 60)} h 30 min` : `${min / 60} h`);
	const tarifasDelDia = $derived(data.tarifas.filter((t) => t.tipoDia === tipoDia(data.fecha)));

	// La portada que subió el dueño; si no subió una, la primera foto del local, y si tampoco, la
	// de siempre.
	const portada = $derived(
		data.complejo.fotoPortada
			? `/fotos/${data.complejo.fotoPortada}`
			: data.complejo.fotos[0]
				? `/fotos/${data.complejo.fotos[0]}`
				: atardecer
	);
	const iniciales = $derived(
		data.complejo.nombre
			.split(' ')
			.filter(Boolean)
			.slice(0, 2)
			.map((p) => p[0])
			.join('')
			.toUpperCase()
	);

	// El piso de precio por tamaño sale del módulo de precio, igual que el total de la reserva.
	const precios = $derived(desdePorTamano(data.tarifas, data.canchas, data.fecha));
	const cuantas = $derived(cuantasCanchas(data.canchas));
	const desdeTodo = $derived(precios.length ? Math.min(...precios.map((x) => x.desde)) : null);

	// Una foto a pantalla completa, con el resto de la página desenfocado detrás.
	let visor: HTMLDialogElement | undefined = $state();
	let ampliada = $state<string | null>(null);
	function ampliar(clave: string) {
		ampliada = clave;
		visor?.showModal();
	}

	// En el celular los detalles se abren a pedido; en una pantalla ancha ya están a la vista.
	let detalles = $state(false);
	$effect(() => {
		detalles = anchoPc;
	});
</script>

<svelte:head>
	<title>{data.complejo.nombre} - Reserva tu cancha</title>
</svelte:head>

<header class="perfil">
	<!-- La misma foto, difuminada, llena los costados en pantallas anchas. -->
	<div class="escenario" style:--foto="url({portada})">
		<div class="portada">
			<img src={portada} alt="Portada de {data.complejo.nombre}" />
			<a class="mi-reserva" href="/{data.complejo.slug}/reserva">
				<Icono cual="pagina" />Mi reserva
			</a>
		</div>
	</div>
	<div class="cabeza px-4">
		<div class="identidad">
			{#if data.complejo.fotoPerfil}
				<img class="avatar" src="/fotos/{data.complejo.fotoPerfil}" alt="" />
			{:else}
				<p class="avatar marcador" aria-hidden="true">{iniciales}</p>
			{/if}
			<div>
				<h1 class="marcador text-3xl">{data.complejo.nombre}</h1>
				<p class="oficio">Cancha de fútbol &middot; {data.complejo.direccion}</p>
			</div>
		</div>

		<ul class="datos">
			<li>
				<strong>{cuantas}</strong>
				{cuantas === 1 ? 'cancha' : 'canchas'}
			</li>
			<li>
				Abierto de <strong>{data.complejo.horaApertura}</strong> a
				<strong>{data.complejo.horaCierre}</strong>
			</li>
			{#if desdeTodo !== null}
				<li>Desde <strong>{soles(desdeTodo)}</strong> la hora</li>
			{/if}
			<!-- Solo texto: el botón de WhatsApp de abajo va siempre al número principal. -->
			{#if data.complejo.telefono2}
				<li>Otro WhatsApp: <strong>{data.complejo.telefono2}</strong></li>
			{/if}
		</ul>

		<div class="acciones">
			{#if data.reservable}
				<!-- Baja suave hasta el calendario; sin cambiar la dirección, para que al recargar no
					 vuelva a bajar sola. -->
				<a
					class="accion sol principal"
					href="#horarios"
					onclick={(e) => {
						e.preventDefault();
						document.getElementById('horarios')?.scrollIntoView({ behavior: quieto() ? 'auto' : 'smooth' });
					}}
				>
					<Icono cual="dia" />Reservar
				</a>
			{/if}
			{#if data.complejo.whatsapp}
				<a
					class="accion"
					href="https://wa.me/{data.complejo.whatsapp}"
					target="_blank"
					rel="noopener"
				>
					<Icono cual="whatsapp" />WhatsApp
				</a>
			{/if}
			{#if data.complejo.mapaUrl}
				<a class="accion" href={data.complejo.mapaUrl} target="_blank" rel="noopener">
					<Icono cual="mapa" />Ubicación
				</a>
			{/if}
			{#if data.complejo.fotos.length}
				<a class="accion" href="#fotos"><Icono cual="fotos" />Fotos</a>
			{/if}
		</div>

		<details class="detalles" bind:open={detalles}>
			<summary>Ver detalles de {data.complejo.nombre}</summary>
			<div class="cuerpo">
				{#if data.complejo.descripcion}
					<p class="descripcion">{data.complejo.descripcion}</p>
				{/if}

				{#if precios.length}
					<h2>Precios por cancha</h2>
					<ul class="precios">
						{#each precios as x (x.tamano)}
							<li>
								<img
									class="dibujo"
									src={DIBUJO[x.tamano].src}
									alt=""
									width={DIBUJO[x.tamano].ancho}
									height={DIBUJO[x.tamano].alto}
									loading="lazy"
								/>
								<span class="grow">
									<strong>{TAMANO[x.tamano].nombre}</strong>
									<small>{TAMANO[x.tamano].ideal}</small>
								</span>
								<span class="desde">Desde<strong class="marcador">{soles(x.desde)}</strong></span>
							</li>
						{/each}
					</ul>
					<p class="nota">
						Es el precio de una hora. Según el horario puede subir: el total exacto sale al elegir tu
						bloque.
					</p>
				{/if}

				{#if data.complejo.servicios.length}
					<h2>Qué tiene el local</h2>
					<ul class="servicios">
						{#each data.complejo.servicios as s (s.clave)}
							<li>{s.nombre}</li>
						{/each}
					</ul>
				{/if}
			</div>
		</details>
	</div>
</header>

<main class="mx-auto max-w-3xl px-4" class:con-panel={cel}>
	{#if data.reservable}
	<section id="horarios" class="widget" aria-labelledby="titulo-horarios">
		<div class="widget-techo">
			<h2 id="titulo-horarios" class="marcador text-xl">Horarios libres</h2>
			<p class="proximo" aria-live="polite">
				{#if proximo}
					Primer horario libre {nombreDia(proximo.slice(0, 10))},
					<strong class="marcador">{horaDe(proximo)}</strong>
				{:else}
					<span>No queda ningún horario libre en los próximos días</span>
				{/if}
			</p>
			<p class="pista">Toca la hora en que quieres empezar y ahí eliges cuánto vas a jugar.</p>
		</div>

		<nav class="tira mt-4" aria-label="Elegir día" bind:this={tira}>
			{#each data.dias as dia (dia)}
				<a
					href="?fecha={dia}"
					aria-current={dia === data.fecha ? 'date' : undefined}
					data-sveltekit-reset="false"
				>
					<span>{dia === data.dias[0] ? 'Hoy' : fechaCorta(dia).split(' ')[0]}</span>
					<strong class="marcador">{Number(dia.slice(8))}</strong>
				</a>
			{/each}
		</nav>

		<div class="calendario">
			<div class="techo">
				<div class="hora"></div>
				{#each visibles as dia (dia)}
					<div class="dia" class:elegido={dia === data.fecha}>
						<span>{dia === data.dias[0] ? 'Hoy' : fechaCorta(dia).split(' ')[0]}</span>
						<strong>{Number(dia.slice(8))}</strong>
					</div>
				{/each}
			</div>

			{#each horas as par, j (par[0])}
				<div class="fila" class:franja={j % 4 >= 2}>
					<div class="hora">{par[0]}</div>
					{#each visibles as dia (dia)}
						{@const d = bloque(dia, par)}
						<button
							type="button"
							class="celda {d.unida ? d.medias[0].estado : 'partida'}"
							class:libre={d.libre}
							disabled={!d.libre}
							aria-pressed={d.elegido}
							aria-label={d.etiqueta}
							data-libre={d.resumen}
							onclick={() => tocar(d.destino)}
						>
							{#if !d.unida}
								{#each d.medias as m, k (m.inicio)}
									<i class="mitad {m.estado} {k ? 'abajo' : 'arriba'}"></i>
								{/each}
							{/if}
						</button>
					{/each}
				</div>
			{/each}
		</div>

		<ul class="leyenda mt-3" aria-label="Significado de los colores">
			<li><i class="celda libre"></i>Libre</li>
			<li><i class="celda ocupado"></i>Ocupado</li>
			<li><i class="celda pasado"></i>Ya pasó</li>
		</ul>
	</section>
	{:else}
		<section class="widget" aria-labelledby="titulo-horarios">
			<h2 id="titulo-horarios" class="marcador text-xl">Horarios libres</h2>
			<p class="mt-2">Esta cancha todavía está armando su página. Pronto vas a poder reservar aquí.</p>
		</section>
	{/if}

	<section class="tarjeta-local" aria-labelledby="titulo-local">
		<h2 id="titulo-local" class="marcador text-xl">El local</h2>
		<div class="local">
			<div>
				<h3>Dónde queda</h3>
				{#if data.complejo.mapa}
					<iframe
						class="mapa"
						src={data.complejo.mapa}
						title="Mapa de {data.complejo.nombre}"
						loading="lazy"
						referrerpolicy="no-referrer-when-downgrade"
					></iframe>
				{:else}
					<div class="vacio">
						<Icono cual="mapa" />
						<p>
							{data.complejo.mapaUrl
								? 'Mira la ubicación con el botón "Ubicación" de arriba.'
								: 'Esta cancha todavía no cargó su ubicación en el mapa.'}
						</p>
					</div>
				{/if}
				<p class="nota">{data.complejo.direccion}</p>
			</div>

			<div id="fotos">
				<h3>Fotos</h3>
				{#if data.complejo.fotos.length}
					<ul class="fotos" style:--cuantas={Math.min(data.complejo.fotos.length, 2)}>
						{#each data.complejo.fotos as clave, i (clave)}
							<li>
								<button type="button" onclick={() => ampliar(clave)}>
									<img
										src="/fotos/{clave}"
										alt="Foto {i + 1} de {data.complejo.nombre}"
										loading="lazy"
									/>
								</button>
							</li>
						{/each}
					</ul>
					<p class="nota">Toca una foto para verla en grande.</p>
				{:else}
					<div class="vacio">
						<img
							src={DIBUJO.mediana.src}
							alt=""
							width={DIBUJO.mediana.ancho}
							height={DIBUJO.mediana.alto}
							loading="lazy"
						/>
						<p>Esta cancha todavía no subió fotos del local.</p>
					</div>
				{/if}
			</div>
		</div>
	</section>

	<p class="mt-5 text-sm" style:color="var(--tenue)" hidden={!data.complejo.whatsapp}>
		Para cancelar o cambiar una reserva, escribe al
		<a class="underline" href="https://wa.me/{data.complejo.whatsapp}" target="_blank" rel="noopener">
			WhatsApp de la cancha
		</a>.
	</p>
</main>

<footer class="pie-r11 fondo-cafe">
	<div class="pie-dentro">
		<div>
			<a class="pie-marca" href="/">
				<img src={logo} alt="Reserva11" width="480" height="138" />
			</a>
			<p class="pie-texto">
				Esta cancha reserva en línea con Reserva11. ¿Tienes una cancha y quieres tu página?
			</p>
		</div>

		<nav aria-label="Reserva11">
			<a href="/como-reservar">Cómo reservar paso a paso</a>
			<a href="/">Reserva11 para tu cancha</a>
		</nav>

		<ul class="pie-redes">
			<li>
				<a href="https://wa.me/{WHATSAPP}" target="_blank" rel="noopener">
					<Icono cual="whatsapp" /><span>{TELEFONO}</span>
				</a>
			</li>
			<li>
				<a href="mailto:{CORREO}"><Icono cual="correo" /><span>{CORREO}</span></a>
			</li>
			<li>
				<a href="https://www.tiktok.com/{TIKTOK}" target="_blank" rel="noopener">
					<Icono cual="tiktok" /><span>{TIKTOK}</span>
				</a>
			</li>
		</ul>
	</div>
</footer>

<!-- Tocar fuera de un bloque suelta lo elegido, igual que Esc: también los encabezados, el espacio
	 entre celdas y la cabecera de la hoja. Sus botones y todo su formulario no, para que lo escrito
	 no se pierda y la reserva alcance a enviarse. Con una ventana abierta encima, el toque es de ella. -->
<svelte:window
	onkeydown={(e) => e.key === 'Escape' && !visor?.open && !confirmacion?.open && cel && (cel = null)}
	onpointerdown={(e) => {
		if (!cel || visor?.open || confirmacion?.open) return;
		if (!(e.target as Element | null)?.closest('.calendario .celda:not(:disabled), [data-hoja] :is(form, button, a, input, select, textarea, label)')) cel = null;
	}}
/>

<dialog
	class="visor"
	aria-label="Foto ampliada"
	bind:this={visor}
	onclose={() => (ampliada = null)}
	onclick={() => visor?.close()}
>
	{#if ampliada}
		<img
			src="/fotos/{ampliada}"
			alt="Foto {data.complejo.fotos.indexOf(ampliada) + 1} de {data.complejo.nombre}"
		/>
	{/if}
	<button type="button" onclick={() => visor?.close()}>Cerrar</button>
</dialog>

{#if cel}
	<!-- svelte-ignore a11y_no_noninteractive_element_to_interactive_role -->
	<!-- shortcut: al cerrarse, Svelte deja la hoja en el documento, inerte y fuera de la pantalla,
		 en vez de borrarla. No se ve, no se puede tocar y no se repite: la misma hoja se reusa al
		 abrir la siguiente. Revisar cuando suba la versión de Svelte. -->
	<div
		class="panel fondo-cafe"
		data-hoja
		transition:fly={{ y: '100%', opacity: 1, duration: quieto() ? 0 : 300, easing: cubicOut }}
		role="dialog"
		aria-label="Reservar {nombreDia(cel.dia)} a las {horaDe(cel.inicio)}"
		tabindex="-1"
		bind:this={panel}
	>
		<div class="mx-auto max-w-xl">
			<div class="flex items-start justify-between gap-3">
				<div>
					<p class="marcador text-2xl">{nombreDia(cel.dia)}, {horaDe(cel.inicio)}</p>
					<p class="text-sm opacity-80">{fechaCorta(cel.dia)}</p>
				</div>
				<button type="button" class="cerrar" onclick={() => (cel = null)}>Cerrar</button>
			</div>

			{#if !opcion}
				<p class="mt-3 text-sm">Elige el tamaño de cancha que quieres a esa hora.</p>
				<ul class="opciones mt-2">
					{#each opcionesDe(cel.inicio) as o (o.tamano)}
						<li>
							<button type="button" onclick={() => (opcion = o)}>
								<img
									class="dibujo"
									src={DIBUJO[o.tamano].src}
									alt=""
									width={DIBUJO[o.tamano].ancho}
									height={DIBUJO[o.tamano].alto}
								/>
								<span class="grow text-left">
									<strong>{TAMANO[o.tamano].nombre}</strong>
									<small>{TAMANO[o.tamano].ideal}</small>
									<small>{o.nombre}</small>
								</span>
								<span class="marcador text-lg whitespace-nowrap">{soles(o.precio)}</span>
							</button>
						</li>
					{/each}
				</ul>
			{:else}
				<form
					method="POST"
					use:enhance={({ formData }) => {
						enviando = true;
						const quien = String(formData.get('nombre') ?? '').trim();
						return async ({ result, update }) => {
							// Ya hay respuesta: la ventana de confirmación deja ver lo que pasó detrás.
							confirmacion?.close();
							// El nombre se queda en este navegador: la página de la reserva es pública y
							// no puede devolverlo, pero así el jugador se presenta en su mensaje.
							if (result.type === 'redirect')
								try {
									localStorage.setItem('r11-jugador', `${result.location.split('/').pop()}|${quien}`);
								} catch {
									// Navegador sin almacenamiento: el mensaje sale sin nombre y ya.
								}
							await update({ reset: false });
							enviando = false;
							// Si salió bien ya estamos en la boleta y esta página se desmontó.
							if (result.type !== 'failure') return;
							await invalidateAll();
							if (!sigueLibre) cel = null;
						};
					}}
				>
					<input type="hidden" name="canchaId" value={opcion.canchaId} />
					<input type="hidden" name="inicio" value={cel.inicio} />
					<input type="hidden" name="fin" value={fin} />
					<input type="hidden" name="esGrande" value={opcion.grande ? 'si' : 'no'} />

					<div class="escogida mt-3">
						<img
							class="dibujo"
							src={DIBUJO[opcion.tamano].src}
							alt=""
							width={DIBUJO[opcion.tamano].ancho}
							height={DIBUJO[opcion.tamano].alto}
						/>
						<div class="grow">
							<p class="font-bold">{TAMANO[opcion.tamano].nombre}, {opcion.nombre}</p>
							<p class="text-sm opacity-80">{horaDe(cel.inicio)} a {horaDe(fin)}</p>
						</div>
						<button type="button" class="cerrar" onclick={() => (opcion = null)}>Cambiar</button>
					</div>

					<div class="pasos mt-3" role="group" aria-label="Duración">
						<button type="button" disabled={minutos <= MINUTOS_MIN} onclick={() => (minutos -= 30)} aria-label="Media hora menos">&minus;</button>
						<output>{duracion(minutos)}</output>
						<button type="button" disabled={!puedeMas} onclick={() => (minutos += 30)} aria-label="Media hora más">+</button>
					</div>

					<div class="campos mt-3">
						<label>Nombre<input name="nombre" required minlength="2" maxlength="60" autocomplete="name" onkeydown={enter} bind:value={nombre} /></label>
						<label>Celular<input name="telefono" required inputmode="numeric" pattern="9[0-9]{'{8}'}" maxlength="9" autocomplete="tel-national" placeholder="9XXXXXXXX" onkeydown={enter} bind:value={telefono} /></label>
					</div>

					{#if form?.error}<p class="error" role="alert">{form.error}</p>{/if}

					{#if data.complejo.reglas}
						<div class="reglas mt-3">
							<p class="font-bold">Antes de reservar</p>
							<p>{data.complejo.reglas}</p>
						</div>
					{/if}

					<div class="mt-3 flex items-baseline justify-between text-sm">
						<span>Total {soles(total)}</span>
						<span>Adelanto por Yape <strong class="text-base">{soles(adelanto)}</strong></span>
					</div>
					<button
						type="button"
						class="boton-sol mt-2"
						disabled={enviando || !sigueLibre}
						onclick={(e) => revisar(e.currentTarget.form)}
					>
						Separar horario
					</button>
					<p class="mt-2 text-xs opacity-70">
						Tienes {data.complejo.minutosRetencion} minutos para yapear el adelanto y escribir el código
						de operación. Usamos tu nombre y celular solo para gestionar esta reserva (Ley 29733).
					</p>

					<!-- Última mirada antes de separar, con la página desenfocada detrás: el dedazo en el
						 celular se corrige aquí y no en el panel del dueño. -->
					<dialog class="confirmar" bind:this={confirmacion} aria-label="Confirmar tu reserva">
						<p class="marcador text-2xl">Revisa antes de separar</p>
						<dl class="resumen">
							<div><dt>Cancha</dt><dd>{TAMANO[opcion.tamano].nombre}, {opcion.nombre}</dd></div>
							<div><dt>Día</dt><dd>{fechaCorta(cel.dia)}</dd></div>
							<div><dt>Hora</dt><dd>{horaDe(cel.inicio)} a {horaDe(fin)}, {duracion(minutos)}</dd></div>
							<div><dt>A nombre de</dt><dd>{nombre}</dd></div>
							<div><dt>Celular</dt><dd>{telefono}</dd></div>
							<div><dt>Total</dt><dd>{soles(total)}</dd></div>
							<div><dt>Adelanto por Yape</dt><dd>{soles(adelanto)}</dd></div>
						</dl>
						<p class="aviso">
							El horario queda apartado {data.complejo.minutosRetencion} minutos para que yapees el adelanto.
						</p>
						<button class="boton-sol" disabled={enviando}>
							{enviando ? 'Separando...' : 'Confirmar reserva'}
						</button>
						<button type="button" class="cancelar" onclick={() => confirmacion?.close()}>Cancelar</button>
					</dialog>
				</form>
			{/if}
		</div>
	</div>
{/if}

<style>
	/* Las reglas de la cancha, tal como las escribió el dueño: una por línea. */
	.reglas {
		padding: 0.7rem 0.8rem;
		border-radius: 0.6rem;
		border-left: 3px solid var(--color-sol);
		background: color-mix(in srgb, var(--color-niebla) 10%, transparent);
		font-size: 0.85rem;
		white-space: pre-line;
		overflow-wrap: anywhere;
	}
	.reglas p + p {
		margin-top: 0.2rem;
	}

	/* Pie de Reserva11: discreto, para que el jugador sepa dónde está y el dueño de otra cancha
	   encuentre de dónde salió la página. */
	.pie-r11 {
		margin-top: 2.5rem;
		padding: 2rem 1rem calc(2rem + env(safe-area-inset-bottom));
	}
	.pie-dentro {
		display: grid;
		gap: 1.5rem;
		max-width: 64rem;
		margin-inline: auto;
	}
	@media (min-width: 46rem) {
		.pie-dentro {
			grid-template-columns: 1.3fr 1fr 1fr;
			gap: 2rem;
		}
	}
	.pie-marca {
		display: inline-block;
		line-height: 0;
		transition: transform 0.2s ease;
	}
	.pie-marca:hover {
		transform: scale(1.04);
	}
	.pie-marca img {
		width: 8rem;
		height: auto;
	}
	.pie-texto {
		margin-top: 0.7rem;
		max-width: 34ch;
		font-size: 0.85rem;
		opacity: 0.85;
	}
	.pie-r11 nav {
		display: grid;
		align-content: start;
		gap: 0.5rem;
		font-size: 0.9rem;
	}
	.pie-r11 nav a {
		text-decoration: underline;
		text-underline-offset: 3px;
		transition: opacity 0.16s ease;
	}
	.pie-redes {
		display: grid;
		align-content: start;
		gap: 0.5rem;
		font-size: 0.9rem;
	}
	.pie-redes a {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		transition: opacity 0.16s ease;
	}
	.pie-r11 nav a:hover,
	.pie-redes a:hover {
		opacity: 0.75;
	}

	/* Cabecera tipo perfil: portada, foto redonda encima y los datos debajo. */
	.perfil {
		position: relative;
		background: var(--color-blanco);
		border-bottom: 1px solid var(--linea);
	}
	/* Entrada a la consulta por código, en la esquina de la portada: quien ya reservó no tiene que
	   bajar por toda la página para saber cómo va lo suyo. */
	.mi-reserva {
		position: absolute;
		top: 0.7rem;
		right: 0.7rem;
		display: inline-flex;
		align-items: center;
		gap: 0.4rem;
		padding: 0.45rem 0.85rem;
		border: 1px solid color-mix(in srgb, var(--color-niebla) 45%, transparent);
		border-radius: 999px;
		background: color-mix(in srgb, var(--color-noche) 55%, transparent);
		backdrop-filter: blur(4px);
		color: var(--color-niebla);
		font-size: 0.82rem;
		font-weight: 700;
		transition: background 0.16s ease;
	}
	.mi-reserva:hover,
	.mi-reserva:focus-visible {
		background: var(--color-noche);
	}
	/* Portada 3:1 recortada al centro, nunca estirada. En el celular ocupa todo el ancho; desde
	   48rem es un rectángulo redondeado del ancho del contenido y a sus costados va la misma foto
	   difuminada, que se apaga hacia abajo hasta el blanco de la cabecera. */
	.escenario {
		position: relative;
		overflow: hidden;
	}
	.portada {
		position: relative;
		max-width: 68.75rem;
		margin-inline: auto;
		aspect-ratio: 3 / 1;
		overflow: hidden;
		background: var(--color-cafe);
	}
	.portada img {
		display: block;
		width: 100%;
		height: 100%;
		object-fit: cover;
		object-position: center;
	}
	@media (min-width: 48rem) {
		.escenario {
			padding: 1rem 1rem 0;
		}
		.escenario::before {
			content: '';
			position: absolute;
			inset: -3rem;
			background: var(--foto) center / cover;
			filter: blur(48px) saturate(1.2);
			opacity: 0.85;
			mask-image: linear-gradient(to bottom, #000 35%, transparent 92%);
		}
		.portada {
			border-radius: 1rem;
		}
	}
	/* Nombre, datos y botones al ancho de la portada, con la foto redonda sobre su esquina. */
	.cabeza {
		max-width: 68.75rem;
		margin-inline: auto;
	}
	@media (min-width: 48rem) {
		.cabeza {
			padding-inline: 2rem;
		}
	}
	.detalles .cuerpo {
		max-width: 48rem;
	}
	/* En el celular la foto va arriba y el nombre debajo, como en el perfil de una red. Solo la
	   foto se mete dentro de la portada: el nombre siempre arranca por debajo de ella. */
	.identidad {
		display: grid;
		gap: 0.55rem;
	}
	@media (min-width: 40rem) {
		.identidad {
			grid-template-columns: auto 1fr;
			align-items: start;
			gap: 1.1rem;
		}
	}
	.avatar {
		position: relative;
		justify-self: start;
		margin-top: -2.6rem;
		flex: none;
		display: grid;
		place-items: center;
		width: 5.2rem;
		height: 5.2rem;
		object-fit: cover;
		border-radius: 50%;
		border: 4px solid var(--color-blanco);
		background: linear-gradient(160deg, var(--color-cafe), var(--color-noche));
		color: var(--color-sol);
		font-size: 1.55rem;
	}
	@media (min-width: 48rem) {
		.avatar {
			width: 7.5rem;
			height: 7.5rem;
			margin-top: -3.75rem;
			font-size: 2.2rem;
		}
	}
	.oficio {
		margin-top: 0.15rem;
		font-size: 0.85rem;
		color: var(--tenue);
	}
	.datos {
		display: flex;
		flex-wrap: wrap;
		gap: 0.2rem 1.1rem;
		margin-top: 0.9rem;
		font-size: 0.85rem;
		color: var(--tenue);
	}
	.datos strong {
		color: var(--color-noche);
	}
	.acciones {
		display: flex;
		flex-wrap: wrap;
		gap: 0.6rem;
		margin-top: 1rem;
	}
	.accion {
		display: flex;
		align-items: center;
		justify-content: center;
		gap: 0.45rem;
		flex: 1 1 8rem;
		min-width: 0;
		padding: 0.7rem 1rem;
		border: 1px solid var(--borde-celda);
		border-radius: 0.6rem;
		font-size: 0.9rem;
		font-weight: 700;
	}
	.accion.sol {
		background: var(--color-sol);
		border-color: var(--color-sol);
	}
	/* Reservar es lo principal: en el celular va sola arriba y lo demás debajo. */
	.principal {
		flex-basis: 100%;
	}
	@media (min-width: 40rem) {
		.principal {
			flex-basis: 8rem;
		}
	}

	.detalles {
		margin-top: 0.9rem;
		padding-bottom: 1.2rem;
	}
	.detalles summary {
		padding: 0.65rem 0;
		font-size: 0.9rem;
		font-weight: 700;
		cursor: pointer;
	}
	.cuerpo h2 {
		margin-top: 1rem;
		margin-bottom: 0.5rem;
		font-size: 0.8rem;
		font-weight: 700;
		color: var(--tenue);
	}
	.descripcion {
		max-width: 52ch;
		font-size: 0.9rem;
		line-height: 1.55;
	}
	.precios {
		display: grid;
		gap: 0.5rem;
	}
	.precios li {
		display: flex;
		align-items: center;
		gap: 0.75rem;
		padding: 0.5rem 0.7rem;
		border: 1px solid var(--linea);
		border-radius: 0.6rem;
	}
	.precios strong,
	.precios small {
		display: block;
	}
	.precios small {
		font-size: 0.75rem;
		color: var(--tenue);
	}
	.desde {
		font-size: 0.7rem;
		color: var(--tenue);
		text-align: right;
		white-space: nowrap;
	}
	.desde strong {
		display: block;
		font-size: 1.15rem;
		color: var(--color-noche);
	}
	.nota {
		margin-top: 0.5rem;
		font-size: 0.75rem;
		color: var(--tenue);
	}
	.servicios {
		display: flex;
		flex-wrap: wrap;
		gap: 0.4rem;
	}
	.servicios li {
		padding: 0.2rem 0.6rem;
		border: 1px solid var(--borde-celda);
		border-radius: 999px;
		font-size: 0.75rem;
	}

	/* El bloque de horarios: oscuro, levantado del fondo y con su propia sombra. */
	.widget {
		scroll-margin-top: 0.75rem;
		--bloque-fondo: var(--bloque-libre);
		--franja-libre: color-mix(in srgb, var(--color-cafe) 5%, var(--bloque-libre));
		--franja: color-mix(in srgb, var(--color-niebla) 8%, transparent);
		margin-top: 1.1rem;
		padding: 1rem 0.85rem 1.2rem;
		border-radius: 1.1rem;
		background: linear-gradient(160deg, var(--color-cafe), var(--color-noche));
		color: var(--color-niebla);
		box-shadow: 0 20px 38px -22px color-mix(in srgb, var(--color-noche) 75%, transparent);
	}
	.widget :focus-visible {
		outline-color: var(--color-sol);
	}
	.widget-techo {
		display: grid;
		gap: 0.6rem;
	}
	.proximo {
		justify-self: start;
		padding: 0.35rem 0.85rem;
		border-radius: 999px;
		background: var(--color-sol);
		color: var(--color-noche);
		font-size: 0.85rem;
	}
	.proximo strong {
		font-size: 1.2rem;
		vertical-align: -0.08rem;
	}
	.pista {
		max-width: 44ch;
		font-size: 0.85rem;
		opacity: 0.8;
	}
	.widget .celda.libre {
		border-color: color-mix(in srgb, var(--color-niebla) 50%, transparent);
	}
	/* El rojo puro sobre el degrade oscuro queda en 2.3:1 y el bloque ocupado se pierde; aclarado
	   con niebla llega a 3.2:1, que es lo que pide un elemento de interfaz. */
	.widget .celda.ocupado {
		background: color-mix(in srgb, var(--color-rojo) 80%, var(--color-niebla));
		border-color: color-mix(in srgb, var(--color-rojo) 80%, var(--color-niebla));
	}
	/* La leyenda declara los colores del calendario del panel; aquí manda el del jugador. */
	.widget .leyenda {
		--bloque-fondo: var(--bloque-libre);
	}
	.widget .hora {
		color: color-mix(in srgb, var(--color-niebla) 72%, var(--color-cafe));
	}
	.widget .dia {
		border-radius: 0.3rem;
		background: var(--color-niebla);
		color: var(--color-noche);
	}

	.tarjeta-local {
		margin-top: 1.1rem;
		padding: 1.1rem 0.9rem 1.2rem;
		border-radius: 1.1rem;
		border: 1px solid var(--linea);
		background: var(--color-blanco);
		scroll-margin-top: 1rem;
	}
	.local {
		display: grid;
		gap: 1.3rem;
		margin-top: 0.9rem;
	}
	.local h3 {
		margin-bottom: 0.5rem;
		font-size: 0.8rem;
		font-weight: 700;
		color: var(--tenue);
	}
	#fotos {
		scroll-margin-top: 1rem;
	}
	/* Sin mapa o sin fotos, el hueco se llena con un dibujo y una línea, no con un espacio vacío. */
	.vacio {
		display: grid;
		justify-items: center;
		align-content: center;
		gap: 0.6rem;
		min-height: 11rem;
		padding: 1rem;
		border: 1px dashed var(--borde-celda);
		border-radius: 0.7rem;
		background: var(--color-niebla);
		color: var(--tenue);
		font-size: 0.85rem;
		text-align: center;
	}
	.vacio img {
		width: 5rem;
		height: auto;
		opacity: 0.8;
	}
	.mapa {
		display: block;
		width: 100%;
		height: 13rem;
		border: 0;
		border-radius: 0.7rem;
	}
	.fotos {
		display: grid;
		grid-template-columns: repeat(var(--cuantas), minmax(0, 1fr));
		gap: 0.45rem;
	}
	.fotos button {
		display: block;
		width: 100%;
		border-radius: 0.6rem;
		overflow: hidden;
	}
	.fotos img {
		width: 100%;
		aspect-ratio: 4 / 3;
		object-fit: cover;
		display: block;
	}

	/* La foto en grande, con el resto de la página desenfocado detrás. */
	.visor {
		margin: auto;
		max-width: min(94vw, 60rem);
		padding: 0;
		border: 0;
		background: none;
		color: var(--color-niebla);
		text-align: center;
	}
	.visor img {
		width: 100%;
		max-height: 82dvh;
		object-fit: contain;
		border-radius: 0.8rem;
	}
	.visor button {
		margin-top: 0.7rem;
		padding: 0.35rem 1.1rem;
		border: 1px solid color-mix(in srgb, var(--color-niebla) 45%, transparent);
		border-radius: 999px;
		font-size: 0.85rem;
	}
	.visor::backdrop {
		background: color-mix(in srgb, var(--color-noche) 60%, transparent);
		backdrop-filter: blur(6px);
	}
	@media (min-width: 42rem) {
		.local {
			grid-template-columns: 1.15fr 1fr;
			align-items: start;
		}
	}

	/* Diez días en una tira que se arrastra de lado. */
	.tira {
		display: flex;
		gap: 0.35rem;
		overflow-x: auto;
		scroll-snap-type: x proximity;
		scrollbar-width: none;
		padding-bottom: 0.2rem;
	}
	.tira::-webkit-scrollbar {
		display: none;
	}
	.tira a {
		flex: 0 0 3.2rem;
		display: grid;
		justify-items: center;
		scroll-snap-align: center;
		padding: 0.45rem 0;
		border-radius: 0.5rem;
		border: 1px solid color-mix(in srgb, var(--color-niebla) 22%, transparent);
		font-size: 0.75rem;
	}
	.tira strong {
		font-size: 1.15rem;
	}
	.tira a[aria-current] {
		background: var(--color-niebla);
		color: var(--color-noche);
		border-color: var(--color-niebla);
	}

	/* Una fila por hora dentro del bloque oscuro; la franja cada dos horas ayuda a no perder la
	   fila de vista al cruzar la pantalla. */
	.calendario {
		margin-top: 0.75rem;
	}
	.techo,
	.fila {
		display: flex;
		gap: 4px;
		margin-inline: -0.85rem;
		padding-inline: 0.85rem;
	}
	.techo {
		position: sticky;
		top: 0;
		z-index: 2;
		padding-block: 0.4rem;
	}
	.fila {
		margin-top: 4px;
		align-items: center;
	}
	.dia {
		display: grid;
		flex: 1 1 0;
		min-width: 0;
		justify-items: center;
		font-size: 0.7rem;
		line-height: 1.25;
	}
	.dia strong {
		font-size: 1.1rem;
	}
	.dia.elegido {
		border-bottom: 3px solid var(--color-sol);
	}
	.hora {
		flex: 0 0 2.6rem;
		font-size: 0.7rem;
		color: var(--tenue);
	}
	.calendario .celda {
		position: relative;
		flex: 1 1 0;
		min-width: 0;
		/* Compacto como en el panel, con el mismo piso: 2.9rem es lo que necesita el dedo. */
		height: max(var(--alto-celda), 2.9rem);
	}

	/* En pantallas con mouse el bloque crece un poco y dice qué hay libre. */
	@media (hover: hover) {
		.calendario .celda.libre {
			transition: transform 120ms ease;
		}
		.calendario .celda.libre:hover {
			transform: scale(1.08);
			z-index: 3;
		}
		.widget .celda.libre:hover {
			background: var(--bloque-hover);
		}
		.calendario .celda.libre:hover::before,
		.calendario .celda.libre:focus-visible::before {
			content: attr(data-libre);
			position: absolute;
			bottom: calc(100% + 6px);
			left: 50%;
			translate: -50% 0;
			z-index: 4;
			padding: 0.3rem 0.5rem;
			border-radius: 0.4rem;
			background: var(--color-noche);
			color: var(--color-niebla);
			font-size: 0.7rem;
			font-weight: 600;
			white-space: nowrap;
			pointer-events: none;
		}
	}
	@media (prefers-reduced-motion: reduce) {
		.calendario .celda.libre {
			transition: none;
		}
		.calendario .celda.libre:hover {
			transform: none;
		}
	}

	/* El panel llega a 85dvh: se deja ese mismo hueco para que no tape la última fila. El hueco se
	   cierra al mismo ritmo que la hoja baja, para que la página no pegue un salto al cerrarla. */
	main {
		transition: padding-bottom 0.3s cubic-bezier(0.2, 0.8, 0.3, 1);
	}
	main.con-panel {
		padding-bottom: 85dvh;
	}
	@media (prefers-reduced-motion: reduce) {
		main {
			transition: none;
		}
	}
	.panel {
		position: fixed;
		inset: auto 0 0 0;
		z-index: 5;
		max-height: 85dvh;
		overflow-y: auto;
		padding: 1rem 1rem calc(1rem + env(safe-area-inset-bottom));
		border-radius: 1rem 1rem 0 0;
		box-shadow: 0 -10px 30px color-mix(in srgb, var(--color-noche) 30%, transparent);
	}
	.cerrar {
		font-size: 0.85rem;
		text-decoration: underline;
		padding: 0.25rem;
	}

	/* La confirmación: la hoja de reserva se queda desenfocada detrás y solo manda el resumen. */
	.confirmar {
		margin: auto;
		width: min(92vw, 26rem);
		padding: 1.2rem 1.1rem 1.1rem;
		border: 0;
		border-radius: 1rem;
		background: linear-gradient(160deg, var(--color-cafe), var(--color-noche));
		color: var(--color-niebla);
	}
	.confirmar::backdrop {
		background: color-mix(in srgb, var(--color-noche) 55%, transparent);
		backdrop-filter: blur(6px);
	}
	.resumen {
		display: grid;
		gap: 0.35rem;
		margin-top: 0.9rem;
		font-size: 0.9rem;
	}
	.resumen div {
		display: flex;
		justify-content: space-between;
		gap: 1rem;
	}
	.resumen dt {
		opacity: 0.8;
	}
	.resumen dd {
		font-weight: 700;
		text-align: right;
	}
	.aviso {
		margin: 0.9rem 0;
		font-size: 0.8rem;
		opacity: 0.75;
	}
	.cancelar {
		display: block;
		width: 100%;
		margin-top: 0.6rem;
		padding: 0.5rem;
		font-size: 0.9rem;
		text-decoration: underline;
	}
	.dibujo {
		width: 3rem;
		height: auto;
		flex: none;
	}
	.opciones {
		display: grid;
		gap: 0.5rem;
	}
	.opciones button {
		display: flex;
		align-items: center;
		gap: 0.75rem;
		width: 100%;
		padding: 0.6rem 0.75rem;
		border-radius: 0.6rem;
		border: 1px solid color-mix(in srgb, var(--color-niebla) 40%, transparent);
	}
	.opciones strong,
	.opciones small {
		display: block;
	}
	.opciones small {
		font-size: 0.75rem;
		opacity: 0.8;
	}
	.escogida {
		display: flex;
		align-items: center;
		gap: 0.75rem;
	}
	.pasos {
		display: flex;
		align-items: center;
		gap: 0.6rem;
	}
	.pasos button {
		width: 2.75rem;
		height: 2.75rem;
		border-radius: 0.5rem;
		border: 1px solid color-mix(in srgb, var(--color-niebla) 40%, transparent);
		font-size: 1.3rem;
	}
	.pasos button:disabled {
		opacity: 0.35;
	}
	.pasos output {
		min-width: 5rem;
		text-align: center;
		font-weight: 700;
	}
	.campos {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 0.6rem;
	}
	.campos label {
		font-size: 0.8rem;
	}
	.campos input {
		display: block;
		width: 100%;
		margin-top: 0.2rem;
		padding: 0.65rem 0.7rem;
		border-radius: 0.5rem;
		background: var(--color-niebla);
		color: var(--color-noche);
		font-size: 1rem;
	}
	.error {
		margin-top: 0.6rem;
		padding: 0.5rem 0.7rem;
		border-left: 3px solid var(--color-sol);
		font-size: 0.9rem;
		font-weight: 600;
	}
</style>
