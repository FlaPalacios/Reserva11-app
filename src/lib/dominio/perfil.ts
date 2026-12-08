// Perfil público de la cancha: lo que el jugador pregunta por WhatsApp antes de ir.

export const SERVICIOS = [
	{ clave: 'techo', nombre: 'Cancha techada' },
	{ clave: 'luz', nombre: 'Iluminación de noche' },
	{ clave: 'vestuarios', nombre: 'Vestuarios' },
	{ clave: 'estacionamiento', nombre: 'Estacionamiento' },
	{ clave: 'balon', nombre: 'Alquiler de balón' },
	{ clave: 'chalecos', nombre: 'Alquiler de chalecos' },
	{ clave: 'tienda', nombre: 'Tienda dentro del local' }
] as const;

export const MAX_FOTOS = 3;
export const MAX_DESCRIPCION = 400;
// Lo que el jugador tiene que saber antes de reservar, y el recado del dueño en la boleta. Cortos
// a propósito: van dentro de la hoja de reserva y de la boleta, no en una página aparte.
export const MAX_REGLAS = 400;
export const MAX_MENSAJE_BOLETA = 160;

// Lo que el dueño escribe a mano. Postgres rechaza el byte cero; el navegador cuenta el tope
// con un salto de línea y luego manda dos caracteres, que se pasarían del tope en el
// servidor; y un campo de una línea no puede llegar convertido en veinte renglones vacíos.
export function textoLibre(valor: string, unaLinea = false): string {
	const texto = valor.replace(/\u0000/g, '').replace(/\r\n?/g, '\n');
	return (unaLinea ? texto.replace(/\s*\n\s*/g, ' ') : texto.replace(/\n{3,}/g, '\n\n')).trim();
}

export const MAX_ENLACE = 300;

// Se guardan como claves separadas por coma. Leer y guardar pasan por el catálogo, así una clave
// inventada nunca entra y el orden en pantalla es siempre el mismo.
export const serviciosDe = (guardado: string | null) =>
	SERVICIOS.filter((s) => (guardado ?? '').split(',').includes(s.clave));

export const serviciosAGuardar = (elegidos: string[]) =>
	SERVICIOS.filter((s) => elegidos.includes(s.clave))
		.map((s) => s.clave)
		.join(',');

// El enlace del mapa acaba en un href: solo https, y con tope de largo porque la columna lo tiene.
// Un enlace nunca se recorta, porque recortado está roto.
export const enlaceValido = (url: string) =>
	url.startsWith('https://') && url.length <= MAX_ENLACE ? url : null;

// Las fotos viven en el bucket de Cloudflare y la base solo anota su clave, una por línea. La
// página nunca arma una ruta distinta de esta forma, así que no sirve para pedir otro archivo.
export const TIPOS_FOTO: Record<string, 'webp' | 'jpg' | 'png'> = {
	'image/webp': 'webp',
	'image/jpeg': 'jpg',
	'image/png': 'png'
};
export const MAX_PESO_FOTO = 4 * 1024 * 1024;
const CLAVE = /^complejos\/\d+\/[0-9a-f-]{36}\.(webp|jpg|png)$/;

// La ruta que sirve las fotos es pública y recibe lo que el visitante escriba: solo una clave
// con esta forma llega a pedirle algo al bucket.
export const claveValida = (clave: string) => CLAVE.test(clave);

export const clavesDe = (guardado: string | null): string[] =>
	(guardado ?? '')
		.split('\n')
		.map((l) => l.trim())
		.filter((l) => claveValida(l))
		.slice(0, MAX_FOTOS);

export const claveNueva = (complejoId: number, tipo: string) =>
	`complejos/${complejoId}/${crypto.randomUUID()}.${TIPOS_FOTO[tipo]}`;

export const tipoDeClave = (clave: string): string | null =>
	claveValida(clave)
		? (Object.entries(TIPOS_FOTO).find(([, ext]) => clave.endsWith('.' + ext))?.[0] ?? null)
		: null;

// El dueño pega el enlace que comparte Google Maps y de ahí salen las coordenadas del mapa que ve
// el jugador. Si el enlace no las trae, no hay mapa incrustado y queda solo el botón de cómo llegar.
export const coordenadasDe = (url: string): string | null => {
	const m = url.match(/(-?\d{1,3}\.\d{4,}),\s*\+?(-?\d{1,3}\.\d{4,})/);
	if (!m) return null;
	const lat = Number(m[1]);
	const lng = Number(m[2]);
	return Math.abs(lat) <= 90 && Math.abs(lng) <= 180 ? `${lat},${lng}` : null;
};

export const mapaIncrustado = (coordenadas: string) =>
	`https://www.google.com/maps?q=${encodeURIComponent(coordenadas)}&z=16&hl=es&output=embed`;

// Lo que le falta a una cancha para tomar reservas por la web. Vacío: ya está lista. Sin WhatsApp
// el jugador no tiene a quién yapear; sin canchas o sin tarifas no hay horario que vender.
export function faltantes(c: { whatsapp: string }, canchas: number, tarifas: number): string[] {
	const falta: string[] = [];
	if (!c.whatsapp) falta.push('tu WhatsApp');
	if (!canchas) falta.push('tus canchas');
	if (!tarifas) falta.push('tus tarifas');
	return falta;
}

// Celular peruano como lo pega el dueño (+51 987 654 321, 987654321): devuelve los 9 dígitos o ''.
export function celular(texto: string): string {
	const d = texto.replace(/\D/g, '').replace(/^51(?=\d{9}$)/, '');
	return /^9\d{8}$/.test(d) ? d : '';
}
