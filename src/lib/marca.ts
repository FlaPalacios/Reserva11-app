// El contacto de Reserva11, en un solo sitio: la landing, la página de planes, la guía del
// jugador y el pie de la web de cada cancha mandan todas al mismo WhatsApp.
import { PRUEBA_DIAS } from '#lib/planes.ts';

export const WHATSAPP = '51960651744';
export const TELEFONO = '960 651 744';
export const CORREO = 'hola@reserva11.com';
export const TIKTOK = '@reserva11.pe';

const escribir = (texto: string) =>
	`https://wa.me/${WHATSAPP}?text=${encodeURIComponent(texto)}`;

export const QUIERO = escribir('Hola, tengo una cancha y quiero mi página en Reserva11.');
export const PROBAR = escribir(
	`Hola, quiero probar gratis ${PRUEBA_DIAS} días la plataforma para mi cancha.`
);
