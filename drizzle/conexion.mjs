// La conexión vive en .dev.vars, el mismo archivo que usa la app en local.
import postgres from 'postgres';

export function conectar() {
	try {
		process.loadEnvFile('.dev.vars');
	} catch {
		// En producción las variables ya vienen del entorno.
	}
	const url = process.env.DATABASE_URL;
	if (!url) throw new Error('Falta DATABASE_URL. Ponlo en .dev.vars (mira el README).');
	// Vaciar y sembrar son destructivos: contra una base que no sea la de esta máquina, no.
	if (!/@(localhost|127\.0\.0\.1)[:/]/.test(url))
		throw new Error(`DATABASE_URL no apunta a una base local. Esto borra datos, así que no sigue.`);
	return postgres(url, { prepare: false, max: 1 });
}
