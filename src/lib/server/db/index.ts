import { env } from 'cloudflare:workers';
import { drizzle } from 'drizzle-orm/postgres-js';
import type { PgDatabase, PgQueryResultHKT } from 'drizzle-orm/pg-core';
import postgres from 'postgres';
import * as schema from './schema';

// Un cliente por llamada, no uno global: en Workers un socket abierto durante una petición no se
// puede usar desde otra, y el error solo aparece al desplegar. `prepare: false` es obligatorio
// detrás de un pool como el de Supabase, que no garantiza la misma sesión entre consultas.
// shortcut: una conexión por petición pesa; al desplegar en Cloudflare, pasar por Hyperdrive.
export function conectar(): DB {
	const url = env.DATABASE_URL;
	if (!url) throw new Error('Falta DATABASE_URL.');
	return drizzle(postgres(url, { prepare: false, max: 1, idle_timeout: 20 }), { schema });
}

// Sirve igual para la base y para una transacción, que es lo que reciben las funciones de negocio.
export type DB = PgDatabase<PgQueryResultHKT, typeof schema>;
