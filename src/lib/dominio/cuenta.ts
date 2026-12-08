// Reglas de las cuentas del panel: cómo se escribe un usuario y cuándo el ingreso queda cerrado
// por intentar de más. Las comparte el alta, el ingreso y los formularios.

export const MIN_USUARIO = 3;
export const MAX_USUARIO = 20;

// Minúsculas, números, punto, guion y guion bajo: lo que se dicta por teléfono sin dudar.
const FORMA = new RegExp(`^[a-z0-9._-]{${MIN_USUARIO},${MAX_USUARIO}}$`);

export const normalizarUsuario = (valor: string) => valor.trim().toLowerCase();
export const esUsuario = (valor: string) => FORMA.test(valor);

// Los encargados nuevos entran como "<prefijo>-<lo que escribió el dueño>" (ar-carlos). Si el dueño
// ya puso el prefijo, no se lo repite. Lo que escribe el dueño también tiene que llegar al mínimo:
// sin esto, un campo vacío daría el usuario "ar-". Vacío hace que `esUsuario` lo rechace.
export function usuarioDeEncargado(prefijo: string, parte: string) {
	const p = `${prefijo.toLowerCase()}-`;
	const limpia = normalizarUsuario(parte);
	const propia = limpia.startsWith(p) ? limpia.slice(p.length) : limpia;
	return propia.length < MIN_USUARIO ? '' : p + propia;
}

// Tres fallos seguidos cierran esa cuenta un rato. Nadie tiene que abrirla: se abre sola al pasar
// el tiempo, así un dedazo repetido no deja al dueño esperando a Reserva11.
// shortcut: el límite es por cuenta, así que no frena a quien prueba una clave en muchas cuentas;
// eso lo tapa una regla de rate limiting de Cloudflare sobre /admin/login antes de producción.
export const MAX_INTENTOS = 3;
// Cuentas de encargado activas que puede tener una cancha a la vez.
export const MAX_ENCARGADOS = 2;
export const MINUTOS_CIERRE = 15;

export const estaCerrada = (cuenta: { bloqueadoHasta: string | null }, ahora: string) =>
	!!cuenta.bloqueadoHasta && cuenta.bloqueadoHasta > ahora;
