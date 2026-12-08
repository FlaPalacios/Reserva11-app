# Reserva11

Web móvil para reservar canchas de fútbol y pagar el adelanto por Yape. Trae una cancha de muestra, Arena 11, para que los dueños vean cómo queda su página.

El alcance y las decisiones están en [PLANIFICACION.md](PLANIFICACION.md). Las reglas para trabajar en el código, en [CLAUDE.md](CLAUDE.md).

## Correr en local

La base es PostgreSQL. El proyecto trae su propio clúster en `.postgres`, sin contraseña y sin
Docker, así que no hay nada que instalar aparte de PostgreSQL 17 (hace falta por `initdb` y
`pg_ctl`, que deben estar en el PATH).

```bash
npm install --legacy-peer-deps
```

La primera vez, crea el clúster y las dos bases:

```bash
initdb -D .postgres -U postgres --auth=trust --encoding=UTF8 --locale=C && npm run db:start && createdb -h localhost -p 5433 -U postgres reserva11 && createdb -h localhost -p 5433 -U postgres reserva11_pruebas
```

Escribe la conexión en `.dev.vars`, que es de donde la leen la app, las migraciones y la semilla:

```bash
echo "DATABASE_URL=postgres://postgres@localhost:5433/reserva11" >> .dev.vars
echo "SEED_SUPER_PASS=una-clave-tuya" >> .dev.vars
echo "SEED_TOKO_PASS=otra-clave-tuya" >> .dev.vars
```

Las dos últimas son las contraseñas de las cuentas que crea la semilla, de al menos 10 caracteres.

Después, cada vez:

```bash
npm run db:start && node drizzle/secreto.mjs && npm run db:reset && npm run dev
```

Queda en `http://localhost:5173/arena11`. El panel está en `/admin`: el super entra como
`flaspeed` y el dueño de Arena 11 como `toko`, con las claves de `.dev.vars`. La semilla no crea
encargados ni reservas; las reservas de muestra de octubre en adelante están en
`docs/reservas-demo.sql` y se cargan a mano con `psql "<DATABASE_URL>" -f docs/reservas-demo.sql`.

| Comando | Para qué |
|---|---|
| `npm run dev` | Servidor de desarrollo |
| `npm test` | Pruebas de precio, tiempo, sesión y base de datos |
| `npm run check` | Tipos y plantillas |
| `npm run db:start` | Levanta el Postgres del proyecto en el puerto 5433 |
| `npm run db:stop` | Lo apaga |
| `npm run db:reset` | Vacía la base y las fotos locales, migra y siembra las dos cuentas |
| `npm run db:generate` | Crea una migración tras cambiar el esquema |
| `npm run db:migrate` | Aplica las migraciones pendientes |

Las pruebas de `reservas.db.test.ts` usan la base `reserva11_pruebas` y la vacían en cada caso.
Si el clúster no está levantado, fallan diciendo qué comando correr.

`npm run db:reset` vacía la base, así que se niega a correr contra algo que no sea localhost.
Con `npm run dev` abierto no puede borrar las fotos locales y se detiene antes de tocar la base:
ciérralo primero.
El clúster local usa la colación `C` y Supabase usa `en_US.UTF-8`. No afecta a este código porque
todas las comparaciones de texto son sobre fechas de ancho fijo, pero conviene recordarlo antes de
ordenar por un campo con tildes.

## Publicar en Cloudflare

La base de producción va en Supabase. Crea el proyecto, copia la cadena de conexión del pool
(la que dice "Connection pooling", no la directa) y guárdala como secreto:

```bash
npx wrangler secret put DATABASE_URL
```

```bash
npx wrangler secret put SESSION_SECRET
```

Para el segundo, pega una cadena larga al azar
(`node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"`).

Aplica el esquema sobre la base remota, con `DATABASE_URL` apuntando a Supabase:

```bash
npm run db:migrate
```

```bash
npm run deploy
```

Ese comando ya compila, así que no hace falta `npm run build` aparte.

### Cargar los datos en producción

La base remota queda vacía. Sin esto no hay cuadrícula ni forma de entrar al panel. `drizzle/seed.mjs`
sirve de modelo para armar los INSERT del complejo, sus canchas, sus tarifas y la cuenta del
administrador; las contraseñas salen de variables, así que pon unas propias de producción.

### Probar la instalación

La PWA solo se instala sobre HTTPS, así que hay que probarla en la dirección `.workers.dev` que
imprime el deploy, no en `localhost`. En Android se abre con Chrome y aparece la opción de
instalar; en iPhone se usa Compartir y luego "Agregar a inicio".
