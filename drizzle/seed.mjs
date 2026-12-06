// Siembra Toto Gol y reservas simuladas en la base local. Uso: npm run db:seed
import { webcrypto as crypto } from 'node:crypto';
import { conectar } from './conexion.mjs';

// Credenciales de prueba del admin, solo para la base local. En producción el admin se crea con otra contraseña.
const ADMIN_USUARIO = 'beto';
const ADMIN_EMAIL = 'admin@totogol.local';
const ADMIN_PASSWORD = 'totogol-2026';
// El encargado de la cancha: atiende reservas y cobra, pero no ve el negocio.
const ENCARGADO_USUARIO = 'jhon';
const ENCARGADO_PASSWORD = 'encargado-2026';
// La cuenta de Reserva11: ve todas las canchas y entra al panel de cualquiera.
const SUPER_USUARIO = 'flavio';
const SUPER_EMAIL = 'flavio@reserva11.com';
const SUPER_PASSWORD = 'reserva11-2026';

async function hashPassword(password) {
	const salt = crypto.getRandomValues(new Uint8Array(16));
	const key = await crypto.subtle.importKey('raw', new TextEncoder().encode(password), 'PBKDF2', false, ['deriveBits']);
	const bits = await crypto.subtle.deriveBits({ name: 'PBKDF2', hash: 'SHA-256', salt, iterations: 100000 }, key, 256);
	const b64 = (u8) => Buffer.from(u8).toString('base64');
	return `pbkdf2$100000$${b64(salt)}$${b64(new Uint8Array(bits))}`;
}

// Fecha y hora de Lima como 'YYYY-MM-DDTHH:MM'; misma lógica que ahoraLima() en src/lib/dominio/tiempo.ts.
const ahoraLima = new Intl.DateTimeFormat('en-CA', {
	timeZone: 'America/Lima', year: 'numeric', month: '2-digit', day: '2-digit', hour: '2-digit', minute: '2-digit', hour12: false
}).format(new Date()).replace(', ', 'T').replace('T24:', 'T00:');

function fechaLima(diasDesdeHoy) {
	const [y, m, d] = ahoraLima.slice(0, 10).split('-').map(Number);
	return new Date(Date.UTC(y, m - 1, d + diasDesdeHoy)).toISOString().slice(0, 10);
}

function bloques(inicio, fin) {
	const out = [];
	for (let t = new Date(inicio + ':00Z'); t < new Date(fin + ':00Z'); t.setUTCMinutes(t.getUTCMinutes() + 30))
		out.push(t.toISOString().slice(0, 16));
	return out;
}

const q = (s) => `'${String(s).replace(/'/g, "''")}'`;

// Las que en la simulación entraron por teléfono o las puso el dueño: no cuentan para la comisión.
const ANOTADAS_POR_LA_CANCHA = new Set([2, 4, 6]);

// Reservas simuladas: [id, estado, canchas, fecha relativa, inicio, fin, nombre, telefono, total, adelanto, pagado, boleta]
// Los montos están escritos a mano con la tarifa de un día de semana; si el seed cae en fin de semana, difieren del cálculo real.
const reservas = [
	[1, 'confirmada', [1], 1, '12:00', '14:00', 'Flavio Palacios', '984000001', 6000, 3000, 3000, 881],
	[2, 'confirmada', [3, 4], 1, '18:00', '19:30', 'Equipo Los Andes', '984000002', 15000, 7500, 7500, 882],
	[3, 'pendiente', [2], 1, '20:00', '21:00', 'Carlos Quispe', '984000003', 5000, 2500, 0, null],
	[4, 'bloqueo', [1, 2, 3, 4], 2, '09:00', '11:00', null, null, 0, 0, 0, null],
	[5, 'confirmada', [3], 2, '15:00', '16:00', 'María Huamán', '984000004', 4000, 2000, 2000, 883],
	[6, 'cancelada', [1], 2, '17:00', '18:00', 'Jorge Mamani', '984000005', 5000, 2500, 2500, null],
	[7, 'confirmada', [2], 3, '19:00', '21:00', 'Los Pumas FC', '984000006', 10000, 5000, 5000, 884],
	[8, 'por_verificar', [1], 2, '20:00', '21:00', 'Rosa Ccahuana', '984000007', 5000, 2500, 0, null],
	[9, 'confirmada', [3, 4], 5, '16:00', '17:30', 'Barrio Wanchaq', '984000008', 15000, 7500, 7500, 885]
];

const ahora = ahoraLima;
const sql = [
	`INSERT INTO complejos (id, slug, nombre, whatsapp, direccion, descripcion, reglas, mensaje_boleta, mapa_url, coordenadas, servicios, hora_apertura, hora_cierre, siguiente_boleta)
   VALUES (1, 'totogol', 'Arena 11', '51984970301', 'Av. Camino Real / Av. Manantiales B-20, Cusco',
   'Tres canchas de grass sintetico con techo e iluminacion, vestuarios y estacionamiento. Abierto todos los dias de 9 de la manana a 11 de la noche.',
   'Si llueve se juega igual: la cancha es techada.
Solo zapatillas de losa o de grass sintetico, sin tacos de aluminio.
Para cancelar, avisa por WhatsApp al menos 12 horas antes.',
   'Llega 10 minutos antes y pregunta por Beto en la entrada.',
   'https://maps.app.goo.gl/E8LVEHoctmp1G9Yk8', '-13.524206,-71.944457',
   'techo,luz,vestuarios,estacionamiento,balon,chalecos',
   '09:00', '23:00', 886);`,
	// Toto Gol: las canchas 1 y 2 son medianas y van por su cuenta. La 3 y la 4 son las mitades
	// de la media grande, que se alquila entera como "cancha grande" o por mitades.
	`INSERT INTO canchas (id, complejo_id, numero, nombre, tamano, grupo_grande, tamano_grande, orden) VALUES
   (1, 1, 1, 'Cancha 1', 'mediana', NULL, NULL, 1), (2, 1, 2, 'Cancha 2', 'mediana', NULL, NULL, 2),
   (3, 1, 3, 'Cancha 3', 'mediana', 'Cancha grande', 'media_grande', 3),
   (4, 1, 4, 'Cancha 4', 'mediana', 'Cancha grande', 'media_grande', 4);`,
	`INSERT INTO tarifas (complejo_id, tipo_dia, hora_inicio, hora_fin, precio_media, precio_grande) VALUES
   (1, 'semana', '09:00', '14:00', 3000, 6000), (1, 'semana', '14:00', '17:00', 4000, 8000),
   (1, 'semana', '17:00', '23:00', 5000, 10000), (1, 'finde', '09:00', '17:00', 4000, 8000),
   (1, 'finde', '17:00', '23:00', 5000, 10000);`,
	`INSERT INTO admins (complejo_id, nombre, usuario, email, password_hash, rol) VALUES
   (1, 'Beto Alvarez', ${q(ADMIN_USUARIO)}, ${q(ADMIN_EMAIL)}, ${q(await hashPassword(ADMIN_PASSWORD))}, 'duenio'),
   (1, 'Jhon Quispe', ${q(ENCARGADO_USUARIO)}, NULL, ${q(await hashPassword(ENCARGADO_PASSWORD))}, 'encargado'),
   (NULL, 'Flavio Palacios', ${q(SUPER_USUARIO)}, ${q(SUPER_EMAIL)}, ${q(await hashPassword(SUPER_PASSWORD))}, 'super');`
];

for (const [id, estado, canchas, dia, hIni, hFin, nombre, tel, total, adelanto, pagado, boleta] of reservas) {
	const inicio = `${fechaLima(dia)}T${hIni}`;
	const fin = `${fechaLima(dia)}T${hFin}`;
	const activa = ['confirmada', 'pendiente', 'por_verificar', 'bloqueo'].includes(estado);
	sql.push(
		`INSERT INTO reservas (id, complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, creada_en, confirmada_en)
     VALUES (${id}, 1, 'R11-SEED${id}', ${q(estado)}, ${canchas.length === 2}, ${nombre ? q(nombre) : 'NULL'}, ${tel ? q(tel) : 'NULL'},
     ${q(inicio)}, ${q(fin)}, ${total}, ${adelanto}, ${pagado}, ${boleta ?? 'NULL'}, ${estado === 'por_verificar' ? q('70154893') : 'NULL'}, ${q(ANOTADAS_POR_LA_CANCHA.has(id) ? 'admin' : 'web')}, ${q(ahora)}, ${boleta ? q(ahora) : 'NULL'});`
	);
	const filas = canchas.flatMap((c) => bloques(inicio, fin).map((b) => `(${id}, ${c}, ${q(b)}, ${activa})`));
	sql.push(`INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa) VALUES ${filas.join(', ')};`);
}

// Las filas llevan id a mano, así que hay que adelantar los contadores o el siguiente INSERT choca.
for (const tabla of ['complejos', 'canchas', 'tarifas', 'reservas', 'reserva_bloques', 'admins'])
	sql.push(
		`SELECT setval(pg_get_serial_sequence('${tabla}', 'id'), GREATEST((SELECT COALESCE(MAX(id), 0) FROM ${tabla}), 1));`
	);

const base = conectar();
for (const sentencia of sql) await base.unsafe(sentencia);
await base.end();
console.log(`Semilla lista. Dueño: ${ADMIN_USUARIO} / ${ADMIN_PASSWORD}`);
console.log(`Encargado: ${ENCARGADO_USUARIO} / ${ENCARGADO_PASSWORD}`);
console.log(`Super: ${SUPER_USUARIO} / ${SUPER_PASSWORD}`);
