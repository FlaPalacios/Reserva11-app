// Borra la base D1 local para volver a migrar y sembrar desde cero.
import { rmSync } from 'node:fs';

rmSync('.wrangler/state/v3/d1', { recursive: true, force: true });
console.log('Base D1 local borrada');
