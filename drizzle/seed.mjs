// Siembra la base local con lo mínimo para entrar: la cuenta de Reserva11 y Arena 11 con su
// dueño, ya armada para que no pase por el asistente. Sin encargados ni reservas: las reservas de
// muestra están en docs/reservas-demo.sql y se corren a mano. Uso: npm run db:seed
import { webcrypto as crypto } from 'node:crypto';
import { conectar } from './conexion.mjs';

// conectar() carga .dev.vars, de donde salen también las contraseñas.
const base = conectar();

// Las contraseñas no viven en el código: cada quien pone las suyas en .dev.vars.
function clave(nombre) {
	const valor = process.env[nombre];
	// 10 es MIN_PASSWORD de src/lib/server/sesion.ts: con menos, el panel no dejaría cambiarla igual.
	if (!valor || valor.length < 10) throw new Error(`Falta ${nombre} en .dev.vars (al menos 10 caracteres).`);
	return valor;
}
const SUPER = { usuario: 'flaspeed', nombre: 'Flavio Palacios', password: clave('SEED_SUPER_PASS') };
const TOKO = { usuario: 'toko', nombre: 'Toko Arena 11', password: clave('SEED_TOKO_PASS') };

async function hashPassword(password) {
	const salt = crypto.getRandomValues(new Uint8Array(16));
	const key = await crypto.subtle.importKey('raw', new TextEncoder().encode(password), 'PBKDF2', false, ['deriveBits']);
	const bits = await crypto.subtle.deriveBits({ name: 'PBKDF2', hash: 'SHA-256', salt, iterations: 100000 }, key, 256);
	const b64 = (u8) => Buffer.from(u8).toString('base64');
	return `pbkdf2$100000$${b64(salt)}$${b64(new Uint8Array(bits))}`;
}

const q = (s) => `'${String(s).replace(/'/g, "''")}'`;

// WhatsApp, canchas y tarifas puestos: con los tres, el panel no le abre el asistente a Toko y la
// página pública ya deja reservar.
const sql = [
	`INSERT INTO complejos (id, slug, prefijo, nombre, whatsapp, direccion, descripcion, reglas, mensaje_boleta, servicios, hora_apertura, hora_cierre)
   VALUES (1, 'arena11', 'AR', 'Arena 11', '51900000011', 'Av. de Muestra 123, Cusco',
   'Cancha de muestra de Reserva11: asi se ve la pagina de tu local. Cuatro canchas de grass sintetico con techo, luz y vestuarios. Abierto todos los dias de 9 de la manana a 10 de la noche.',
   'Si llueve se juega igual: la cancha es techada.
Solo zapatillas de losa o de grass sintetico, sin tacos de aluminio.
Para cancelar, avisa por WhatsApp al menos 12 horas antes.',
   'Llega 10 minutos antes y pregunta por Toko en la entrada.',
   'techo,luz,vestuarios,estacionamiento,balon,chalecos',
   '09:00', '22:00');`,
	// Las canchas 1 y 2 van por su cuenta. La 3 y la 4 se alquilan por separado o juntas como
	// "Cancha grande".
	`INSERT INTO canchas (id, complejo_id, numero, nombre, tamano, grupo_grande, tamano_grande, orden) VALUES
   (1, 1, 1, 'Cancha 1', 'mediana', NULL, NULL, 1), (2, 1, 2, 'Cancha 2', 'mediana', NULL, NULL, 2),
   (3, 1, 3, 'Cancha 3', 'mediana', 'Cancha grande', 'grande', 3),
   (4, 1, 4, 'Cancha 4', 'mediana', 'Cancha grande', 'grande', 4);`,
	`INSERT INTO tarifas (complejo_id, tipo_dia, hora_inicio, hora_fin, precio_media, precio_grande) VALUES
   (1, 'semana', '09:00', '14:00', 3000, 6000), (1, 'semana', '14:00', '17:00', 4000, 8000),
   (1, 'semana', '17:00', '22:00', 5000, 10000), (1, 'finde', '09:00', '17:00', 4000, 8000),
   (1, 'finde', '17:00', '22:00', 5000, 10000);`,
	`INSERT INTO admins (complejo_id, nombre, usuario, password_hash, rol) VALUES
   (1, ${q(TOKO.nombre)}, ${q(TOKO.usuario)}, ${q(await hashPassword(TOKO.password))}, 'duenio'),
   (NULL, ${q(SUPER.nombre)}, ${q(SUPER.usuario)}, ${q(await hashPassword(SUPER.password))}, 'super');`
];

// Las filas llevan id a mano, así que hay que adelantar los contadores o el siguiente INSERT choca.
for (const tabla of ['complejos', 'canchas'])
	sql.push(`SELECT setval(pg_get_serial_sequence('${tabla}', 'id'), (SELECT MAX(id) FROM ${tabla}));`);

for (const sentencia of sql) await base.unsafe(sentencia);
await base.end();
console.log(`Semilla lista. Super: ${SUPER.usuario}. Dueño de Arena 11: ${TOKO.usuario}. Claves: las de .dev.vars.`);
