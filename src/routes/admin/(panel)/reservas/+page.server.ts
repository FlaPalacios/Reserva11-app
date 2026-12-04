import { redirect } from '@sveltejs/kit';
import type { PageServerLoad } from './$types';

// /admin/reservas no es una pantalla: la primera pestaña es el día de hoy.
export const load: PageServerLoad = () => redirect(307, '/admin/reservas/dia');
