// Deja la base vacía para volver a migrar y sembrar desde cero. conectar() se niega si DATABASE_URL
// no apunta a esta máquina: esto borra todo.
import { rmSync } from 'node:fs';
import { conectar } from './conexion.mjs';

const sql = conectar();
// Las fotos locales las guarda miniflare aquí; sin las claves de la base quedarían huérfanas. Van
// primero: con `npm run dev` abierto Windows no las suelta, y así la base no queda a medio borrar.
try {
	rmSync('.wrangler/state/v3/r2', { recursive: true, force: true });
} catch (e) {
	await sql.end();
	if (e.code !== 'EBUSY' && e.code !== 'EPERM') throw e;
	console.error('Las fotos locales están en uso. Cierra npm run dev y vuelve a correr npm run db:reset.');
	process.exit(1);
}
// Drizzle lleva su registro de migraciones en su propio esquema. Si solo se borra public, el
// registro sobrevive, la migración se da por aplicada y la base queda sin tablas.
await sql.unsafe(`
	DROP SCHEMA IF EXISTS public CASCADE;
	DROP SCHEMA IF EXISTS drizzle CASCADE;
	CREATE SCHEMA public;
`);
await sql.end();
console.log('Base vacía y fotos locales borradas');
