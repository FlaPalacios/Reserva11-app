import { redirect } from '@sveltejs/kit';

// shortcut: un solo complejo en el piloto, reemplazar por portada de Reserva11 al sumar el segundo
export const load = () => redirect(307, '/totogol');
