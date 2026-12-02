import { defineConfig } from 'drizzle-kit';

// Este archivo lo corre drizzle-kit en Node. Se declara lo justo para no traer los tipos de Node
// a todo el proyecto, donde harían pasar por buenos usos de process en código de navegador.
declare const process: { loadEnvFile(ruta: string): void; env: Record<string, string | undefined> };

try {
	process.loadEnvFile('.dev.vars');
} catch {
	// En producción las variables ya vienen del entorno.
}

export default defineConfig({
	schema: './src/lib/server/db/schema.ts',
	out: './drizzle/migraciones',
	dialect: 'postgresql',
	dbCredentials: { url: process.env.DATABASE_URL ?? '' }
});
