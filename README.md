# Intigol

Web móvil para reservar canchas de fútbol y pagar el adelanto por Yape. Piloto con Toto Gol (Camino Real, Cusco).

El alcance y las decisiones están en [PLANIFICACION.md](PLANIFICACION.md). Las reglas para trabajar en el código, en [CLAUDE.md](CLAUDE.md).

## Correr en local

```bash
npm install --legacy-peer-deps
```

```bash
node drizzle/secreto.mjs && npm run db:reset && npm run dev
```

Queda en `http://localhost:5173/totogol`. El panel está en `/admin`, con el correo y la contraseña de prueba que define `drizzle/seed.mjs`.

| Comando | Para qué |
|---|---|
| `npm run dev` | Servidor de desarrollo |
| `npm test` | Pruebas de precio, tiempo y sesión |
| `npm run check` | Tipos y plantillas |
| `npm run db:reset` | Rehace la base local con datos de prueba |
| `npm run db:generate` | Crea una migración tras cambiar el esquema |

## Publicar en Cloudflare

La primera vez, con la cuenta de Cloudflare ya conectada (`npx wrangler login`):

```bash
npx wrangler d1 create intigol
```

Copia el `database_id` que imprime y reemplázalo en `wrangler.jsonc`. Después:

```bash
npx wrangler d1 migrations apply intigol --remote
```

```bash
npx wrangler secret put SESSION_SECRET
```

Pega ahí una cadena larga al azar (`node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"`). Luego:

```bash
npm run deploy
```

Falta cargar en la base de producción el complejo, sus canchas, sus tarifas y la cuenta del administrador. `drizzle/seed.mjs` sirve de guía, pero la contraseña debe ser otra: la de ahí es solo para la base local.
