# Reserva11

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
npx wrangler d1 create reserva11
```

Copia el `database_id` que imprime y reemplázalo en `wrangler.jsonc`, borrando el comentario `shortcut:` que está sobre esa línea. Con el id de ceros el deploy falla con un mensaje confuso. Después:

```bash
npx wrangler d1 migrations apply reserva11 --remote
```

```bash
npx wrangler secret put SESSION_SECRET
```

Pega ahí una cadena larga al azar (`node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"`). Si pregunta por crear el Worker `reserva11`, responde que sí. Luego:

```bash
npm run deploy
```

Ese comando ya compila, así que no hace falta `npm run build` aparte.

### Cargar los datos en producción

La base remota queda vacía. Sin esto no hay cuadrícula ni forma de entrar al panel. Hay que insertar el complejo, sus canchas, sus tarifas y la cuenta del administrador con `npx wrangler d1 execute reserva11 --remote --file <archivo.sql>`. `drizzle/seed.mjs` sirve de modelo para armar ese SQL, con dos diferencias: no cargues las reservas de prueba y genera otra contraseña, porque la de ese archivo es solo para la base local.

### Probar la instalación

La PWA solo se instala sobre HTTPS, así que hay que probarla en la dirección `.workers.dev` que imprime el deploy, no en `localhost`. En Android se abre con Chrome y aparece la opción de instalar; en iPhone se usa Compartir y luego "Agregar a inicio".
