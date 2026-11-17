import { defineConfig } from 'drizzle-kit';

// Solo se usa para generar migraciones; D1 las aplica con wrangler.
export default defineConfig({
	schema: './src/lib/server/db/schema.ts',
	out: './drizzle',
	dialect: 'sqlite'
});
