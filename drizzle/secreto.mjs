// Crea .dev.vars con un SESSION_SECRET aleatorio para desarrollo local, si no existe.
import { existsSync, writeFileSync } from 'node:fs';
import { randomBytes } from 'node:crypto';

if (existsSync('.dev.vars')) console.log('.dev.vars ya existe');
else {
	writeFileSync('.dev.vars', `SESSION_SECRET=${randomBytes(32).toString('hex')}\n`);
	console.log('.dev.vars creado');
}
