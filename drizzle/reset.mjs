// Deja la base vacía para volver a migrar y sembrar desde cero.
import { conectar } from './conexion.mjs';

const sql = conectar();
// Drizzle lleva su registro de migraciones en su propio esquema. Si solo se borra public, el
// registro sobrevive, la migración se da por aplicada y la base queda sin tablas.
await sql.unsafe(`
	DROP SCHEMA IF EXISTS public CASCADE;
	DROP SCHEMA IF EXISTS drizzle CASCADE;
	CREATE SCHEMA public;
`);
await sql.end();
console.log('Base vacía');
