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

// Se guardan como claves separadas por coma. Leer y guardar pasan por el catálogo, así una clave
// inventada nunca entra y el orden en pantalla es siempre el mismo.
export const serviciosDe = (guardado: string | null) =>
	SERVICIOS.filter((s) => (guardado ?? '').split(',').includes(s.clave));

export const serviciosAGuardar = (elegidos: string[]) =>
	SERVICIOS.filter((s) => elegidos.includes(s.clave))
		.map((s) => s.clave)
		.join(',');

export const MAX_ENLACE = 300;

// El enlace del mapa y el de cada foto acaban en un href o en un src: solo https, y con tope de
// largo porque la columna lo tiene. Un enlace nunca se recorta, porque recortado está roto.
export const enlaceValido = (url: string) =>
	url.startsWith('https://') && url.length <= MAX_ENLACE ? url : null;

// Una URL por línea.
// shortcut: el dueño pega las URL de Cloudinary a mano y se acepta cualquier host https; subir el
// archivo desde el panel y limitar el host cuando exista la cuenta y el MVP admita archivos.
export const fotosDe = (guardado: string | null): string[] =>
	(guardado ?? '')
		.split('\n')
		.map((l) => l.trim())
		.filter((l) => enlaceValido(l))
		.slice(0, MAX_FOTOS);
