// Cómo quiere ver el panel quien entra: tamaño de letra y de bloques, tema y accesibilidad.
// Viaja en una cookie corta para que el servidor ya mande el HTML con todo puesto; así no hay
// parpadeo al cargar ni hace falta esperar a que corra nada en el navegador.
export const OPCIONES = {
	texto: ['normal', 'grande', 'enorme'],
	bloques: ['compacto', 'mediano', 'grande'],
	tema: ['claro', 'oscuro', 'sistema'],
	contraste: ['normal', 'alto'],
	animaciones: ['si', 'no']
} as const;

export type Ajuste = keyof typeof OPCIONES;
export type Preferencias = { [K in Ajuste]: (typeof OPCIONES)[K][number] };

export const POR_DEFECTO: Preferencias = {
	texto: 'normal',
	bloques: 'compacto',
	tema: 'claro',
	contraste: 'normal',
	animaciones: 'si'
};

export const COOKIE_PREFS = 'prefs';

const AJUSTES = Object.keys(OPCIONES) as Ajuste[];

const vale = <K extends Ajuste>(ajuste: K, valor: string | null): valor is Preferencias[K] =>
	!!valor && (OPCIONES[ajuste] as readonly string[]).includes(valor);

// Lo que no se entienda vuelve a lo que viene puesto: la cookie la escribe el navegador y el
// formulario lo manda quien quiera, así que los dos pueden llegar viejos, a medias o retocados.
function armar(traer: (ajuste: Ajuste) => string | null): Preferencias {
	const prefs = { ...POR_DEFECTO };
	for (const ajuste of AJUSTES) {
		const valor = traer(ajuste);
		if (vale(ajuste, valor)) prefs[ajuste] = valor as never;
	}
	return prefs;
}

export function leerPreferencias(cookie: string | undefined): Preferencias {
	const guardado = new URLSearchParams(cookie ?? '');
	return armar((ajuste) => guardado.get(ajuste));
}

// Lo que llega del formulario de configuración, campo por campo.
export function desdeFormulario(datos: FormData): Preferencias {
	return armar((ajuste) => {
		const valor = datos.get(ajuste);
		return typeof valor === 'string' ? valor : null;
	});
}

// Solo lo que se apartó de lo que viene puesto, que la cookie viaja en cada pedido.
export function escribirPreferencias(prefs: Preferencias): string {
	const guardado = new URLSearchParams();
	for (const ajuste of AJUSTES)
		if (prefs[ajuste] !== POR_DEFECTO[ajuste]) guardado.set(ajuste, prefs[ajuste]);
	return guardado.toString();
}
