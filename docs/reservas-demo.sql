-- Reservas ficticias de Arena 11 del 1 de octubre al 2026-12-08: confirmadas, pendientes de hoy y bloqueos.
-- Generado a mano para la demo. Correr una sola vez, sobre la base recién sembrada (npm run db:reset):
--   psql "postgres://...localhost:5433/reserva11" -f docs/reservas-demo.sql
-- Cada reserva toma su boleta del correlativo de la cancha y sus bloques de 30 minutos, así que
-- si un horario ya está ocupado el índice único lo rechaza y la transacción entera se deshace.
-- Las pendientes nacen con la hora en que se corre el archivo y vencen como cualquier otra.
BEGIN;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-C7Y9QE', 'confirmada', false, 'Juventud Tica Tica', '963064646', '2026-10-01T19:00', '2026-10-01T20:00', 5000, 2500, 5000, b.n, '79334007', 'web', NULL, '2026-09-27T09:12', '2026-09-27T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-01T19:00'), (2, '2026-10-01T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-EWHX3B', 'confirmada', false, 'Familia Quispe', '914942681', '2026-10-01T20:00', '2026-10-01T21:00', 5000, 2500, 5000, b.n, '60206824', 'web', NULL, '2026-09-29T21:47', '2026-09-29T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-01T20:00'), (1, '2026-10-01T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-5V6V2V', 'confirmada', false, 'Los de Larapa', '972683525', '2026-10-01T19:00', '2026-10-01T20:30', 7500, 3750, 7500, b.n, '92920340', 'web', NULL, '2026-09-30T12:05', '2026-09-30T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-01T19:00'), (3, '2026-10-01T19:30'), (3, '2026-10-01T20:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-33QG8D', 'confirmada', false, 'Juventud Tica Tica', '929140222', '2026-10-01T14:00', '2026-10-01T15:00', 4000, 2000, 4000, b.n, '99821460', 'web', NULL, '2026-09-28T10:40', '2026-09-28T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-01T14:00'), (3, '2026-10-01T14:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-92C33P', 'confirmada', false, 'Real San Blas', '913288402', '2026-10-01T15:00', '2026-10-01T16:30', 6000, 3000, 6000, b.n, NULL, 'admin', NULL, '2026-09-30T12:05', '2026-09-30T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-01T15:00'), (2, '2026-10-01T15:30'), (2, '2026-10-01T16:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-37T2ZW', 'confirmada', false, 'Colegio Ciencias Ex', '984755969', '2026-10-01T20:00', '2026-10-01T21:00', 5000, 2500, 5000, b.n, '53844525', 'web', NULL, '2026-09-29T09:12', '2026-09-29T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-01T20:00'), (4, '2026-10-01T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-VXRB2V', 'confirmada', false, 'Familia Quispe', '988820374', '2026-10-02T10:00', '2026-10-02T11:00', 3000, 1500, 3000, b.n, NULL, 'admin', NULL, '2026-09-28T09:12', '2026-09-28T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-02T10:00'), (4, '2026-10-02T10:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-DDCGVW', 'confirmada', false, 'Los de Larapa', '955542445', '2026-10-02T11:30', '2026-10-02T12:30', 3000, 1500, 3000, b.n, '13417756', 'web', NULL, '2026-09-28T12:05', '2026-09-28T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-02T11:30'), (3, '2026-10-02T12:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-3L6LPN', 'confirmada', false, 'Sporting Magisterio', '974576663', '2026-10-02T17:00', '2026-10-02T18:00', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-10-01T21:47', '2026-10-01T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-02T17:00'), (3, '2026-10-02T17:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-CGNXZC', 'confirmada', false, 'Amigos del Viernes', NULL, '2026-10-02T15:00', '2026-10-02T17:00', 8000, 4000, 8000, b.n, NULL, 'admin', NULL, '2026-09-29T21:47', '2026-09-29T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-02T15:00'), (2, '2026-10-02T15:30'), (2, '2026-10-02T16:00'), (2, '2026-10-02T16:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-J5MK96', 'confirmada', false, 'Los Halcones', '994140946', '2026-10-02T19:00', '2026-10-02T21:00', 10000, 5000, 10000, b.n, NULL, 'admin', NULL, '2026-09-30T15:33', '2026-09-30T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-02T19:00'), (2, '2026-10-02T19:30'), (2, '2026-10-02T20:00'), (2, '2026-10-02T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-HP4RUZ', 'confirmada', false, 'Real San Blas', NULL, '2026-10-03T18:00', '2026-10-03T19:00', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-09-30T18:21', '2026-09-30T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-03T18:00'), (4, '2026-10-03T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-DQ6Z77', 'confirmada', false, 'Sporting Magisterio', '973521387', '2026-10-03T17:00', '2026-10-03T18:00', 5000, 2500, 5000, b.n, '32352810', 'web', NULL, '2026-09-29T21:47', '2026-09-29T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-03T17:00'), (2, '2026-10-03T17:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-237YLC', 'confirmada', false, 'Los Halcones', '934423959', '2026-10-03T17:00', '2026-10-03T19:00', 10000, 5000, 10000, b.n, '38253734', 'web', NULL, '2026-09-30T21:47', '2026-09-30T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-03T17:00'), (3, '2026-10-03T17:30'), (3, '2026-10-03T18:00'), (3, '2026-10-03T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-WYYCJ6', 'confirmada', false, 'Barrio Wanchaq', '934179237', '2026-10-03T18:30', '2026-10-03T20:00', 7500, 3750, 7500, b.n, '34388586', 'web', NULL, '2026-10-01T18:21', '2026-10-01T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-03T18:30'), (2, '2026-10-03T19:00'), (2, '2026-10-03T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-BWX79F', 'confirmada', false, 'Amigos del Viernes', '964161777', '2026-10-03T09:00', '2026-10-03T10:00', 4000, 2000, 4000, b.n, '22156629', 'web', NULL, '2026-09-29T21:47', '2026-09-29T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-03T09:00'), (1, '2026-10-03T09:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-YUZ2N3', 'confirmada', true, 'Real San Blas', '907782498', '2026-10-03T20:00', '2026-10-03T21:30', 15000, 7500, 15000, b.n, '90502602', 'web', NULL, '2026-10-01T18:21', '2026-10-01T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-03T20:00'), (4, '2026-10-03T20:00'), (3, '2026-10-03T20:30'), (4, '2026-10-03T20:30'), (3, '2026-10-03T21:00'), (4, '2026-10-03T21:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-W4EN8W', 'confirmada', true, 'Los de Larapa', '931510448', '2026-10-03T16:00', '2026-10-03T17:00', 8000, 4000, 8000, b.n, '52996797', 'web', NULL, '2026-09-30T15:33', '2026-09-30T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-03T16:00'), (4, '2026-10-03T16:00'), (3, '2026-10-03T16:30'), (4, '2026-10-03T16:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-LFZ9YZ', 'confirmada', false, 'Amigos del Viernes', '984101843', '2026-10-03T17:00', '2026-10-03T19:00', 10000, 5000, 10000, b.n, '13009803', 'web', NULL, '2026-10-01T09:12', '2026-10-01T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-03T17:00'), (1, '2026-10-03T17:30'), (1, '2026-10-03T18:00'), (1, '2026-10-03T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-WULBB3', 'confirmada', false, 'Sporting Magisterio', '955477190', '2026-10-03T09:00', '2026-10-03T10:00', 4000, 2000, 4000, b.n, '40865101', 'web', NULL, '2026-10-02T10:40', '2026-10-02T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-03T09:00'), (3, '2026-10-03T09:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-HSJ2EF', 'confirmada', false, 'Atlético Huancaro', '968848192', '2026-10-04T14:00', '2026-10-04T15:00', 4000, 2000, 4000, b.n, '33492470', 'web', NULL, '2026-10-02T09:12', '2026-10-02T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-04T14:00'), (3, '2026-10-04T14:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-SPZQG9', 'confirmada', false, 'Colegio Ciencias Ex', '961601853', '2026-10-04T17:00', '2026-10-04T19:00', 10000, 5000, 10000, b.n, '23307125', 'web', NULL, '2026-10-03T10:40', '2026-10-03T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-04T17:00'), (4, '2026-10-04T17:30'), (4, '2026-10-04T18:00'), (4, '2026-10-04T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-6CJ84K', 'confirmada', false, 'Deportivo Santiago', '906748357', '2026-10-04T20:00', '2026-10-04T21:00', 5000, 2500, 5000, b.n, '87743596', 'web', NULL, '2026-10-01T12:05', '2026-10-01T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-04T20:00'), (4, '2026-10-04T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-GB3DB4', 'confirmada', false, 'Los Veteranos', '939540970', '2026-10-04T18:30', '2026-10-04T19:30', 5000, 2500, 5000, b.n, '60624366', 'web', NULL, '2026-09-30T12:05', '2026-09-30T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-04T18:30'), (2, '2026-10-04T19:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-NLWQWV', 'confirmada', false, 'Los Pumas FC', '949572122', '2026-10-04T19:00', '2026-10-04T20:00', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-10-01T15:33', '2026-10-01T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-04T19:00'), (4, '2026-10-04T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-PZLA3M', 'confirmada', false, 'Amigos del Viernes', '924037492', '2026-10-04T09:00', '2026-10-04T10:30', 6000, 3000, 6000, b.n, NULL, 'admin', NULL, '2026-09-30T10:40', '2026-09-30T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-04T09:00'), (1, '2026-10-04T09:30'), (1, '2026-10-04T10:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-4PT5W2', 'confirmada', true, 'Los de Larapa', '975550699', '2026-10-05T19:00', '2026-10-05T20:00', 10000, 5000, 10000, b.n, '77625183', 'web', NULL, '2026-10-02T12:05', '2026-10-02T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-05T19:00'), (4, '2026-10-05T19:00'), (3, '2026-10-05T19:30'), (4, '2026-10-05T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-WNL7U8', 'confirmada', true, 'Los Halcones', '955337381', '2026-10-05T20:00', '2026-10-05T21:00', 10000, 5000, 10000, b.n, '57120575', 'web', NULL, '2026-10-03T15:33', '2026-10-03T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-05T20:00'), (4, '2026-10-05T20:00'), (3, '2026-10-05T20:30'), (4, '2026-10-05T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-JHKTDH', 'confirmada', false, 'Barrio Wanchaq', '983634808', '2026-10-05T19:00', '2026-10-05T20:30', 7500, 3750, 7500, b.n, '71628311', 'web', NULL, '2026-10-02T18:21', '2026-10-02T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-05T19:00'), (2, '2026-10-05T19:30'), (2, '2026-10-05T20:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-9M7SUN', 'confirmada', false, 'Deportivo Santiago', '913353693', '2026-10-05T15:00', '2026-10-05T16:00', 4000, 2000, 4000, b.n, '44237960', 'web', NULL, '2026-10-04T12:05', '2026-10-04T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-05T15:00'), (3, '2026-10-05T15:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-BNFE5W', 'confirmada', true, 'Deportivo Santiago', '962013190', '2026-10-05T10:00', '2026-10-05T11:00', 6000, 3000, 6000, b.n, '48468005', 'web', NULL, '2026-10-02T15:33', '2026-10-02T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-05T10:00'), (4, '2026-10-05T10:00'), (3, '2026-10-05T10:30'), (4, '2026-10-05T10:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-CTZFTW', 'confirmada', false, 'Barrio Wanchaq', '927330902', '2026-10-06T18:00', '2026-10-06T19:00', 5000, 2500, 5000, b.n, '62264161', 'web', NULL, '2026-10-05T18:21', '2026-10-05T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-06T18:00'), (2, '2026-10-06T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-2CD9H3', 'confirmada', false, 'Los Pumas FC', '989274193', '2026-10-06T17:00', '2026-10-06T18:00', 5000, 2500, 5000, b.n, '48647198', 'web', NULL, '2026-10-03T18:21', '2026-10-03T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-06T17:00'), (4, '2026-10-06T17:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-M4V4ST', 'confirmada', false, 'Taller Mecánico Ccollana', '973655092', '2026-10-06T20:30', '2026-10-06T21:30', 5000, 2500, 5000, b.n, '85811081', 'web', NULL, '2026-10-02T15:33', '2026-10-02T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-06T20:30'), (4, '2026-10-06T21:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-RG3UGK', 'confirmada', false, 'Los Pumas FC', '904065233', '2026-10-06T18:00', '2026-10-06T20:00', 10000, 5000, 10000, b.n, '16783014', 'web', NULL, '2026-10-05T12:05', '2026-10-05T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-06T18:00'), (4, '2026-10-06T18:30'), (4, '2026-10-06T19:00'), (4, '2026-10-06T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-9WSGKZ', 'confirmada', false, 'Colegio Ciencias Ex', '901010572', '2026-10-07T17:00', '2026-10-07T18:00', 5000, 2500, 5000, b.n, '21439355', 'web', NULL, '2026-10-05T12:05', '2026-10-05T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-07T17:00'), (3, '2026-10-07T17:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-D49T89', 'confirmada', true, 'Los Veteranos', '979450452', '2026-10-07T11:30', '2026-10-07T13:00', 9000, 4500, 9000, b.n, NULL, 'admin', NULL, '2026-10-04T12:05', '2026-10-04T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-07T11:30'), (4, '2026-10-07T11:30'), (3, '2026-10-07T12:00'), (4, '2026-10-07T12:00'), (3, '2026-10-07T12:30'), (4, '2026-10-07T12:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-AC22DX', 'confirmada', false, 'Los Pumas FC', '913016155', '2026-10-07T18:30', '2026-10-07T19:30', 5000, 2500, 5000, b.n, '76058789', 'web', NULL, '2026-10-03T21:47', '2026-10-03T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-07T18:30'), (2, '2026-10-07T19:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-46PJJ6', 'confirmada', false, 'Los Veteranos', '924021387', '2026-10-07T18:00', '2026-10-07T20:00', 10000, 5000, 10000, b.n, '74025446', 'web', NULL, '2026-10-03T10:40', '2026-10-03T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-07T18:00'), (1, '2026-10-07T18:30'), (1, '2026-10-07T19:00'), (1, '2026-10-07T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-F9QULM', 'confirmada', false, 'Barrio Wanchaq', '945217373', '2026-10-07T18:00', '2026-10-07T19:00', 5000, 2500, 5000, b.n, '20475624', 'web', NULL, '2026-10-06T10:40', '2026-10-06T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-07T18:00'), (3, '2026-10-07T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-LJ6SE9', 'confirmada', false, 'Taller Mecánico Ccollana', '933709526', '2026-10-07T14:00', '2026-10-07T15:30', 6000, 3000, 6000, b.n, '20039787', 'web', NULL, '2026-10-06T12:05', '2026-10-06T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-07T14:00'), (4, '2026-10-07T14:30'), (4, '2026-10-07T15:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-V9LUDE', 'confirmada', false, 'Juventud Tica Tica', '938623619', '2026-10-08T17:00', '2026-10-08T18:00', 5000, 2500, 5000, b.n, '74260749', 'web', NULL, '2026-10-05T21:47', '2026-10-05T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-08T17:00'), (4, '2026-10-08T17:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-865HVV', 'confirmada', true, 'Selección Ingeniería', NULL, '2026-10-08T20:00', '2026-10-08T21:00', 10000, 5000, 10000, b.n, NULL, 'admin', NULL, '2026-10-07T12:05', '2026-10-07T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-08T20:00'), (4, '2026-10-08T20:00'), (3, '2026-10-08T20:30'), (4, '2026-10-08T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-PBBU6K', 'confirmada', false, 'Los Halcones', '951658475', '2026-10-08T18:30', '2026-10-08T19:30', 5000, 2500, 5000, b.n, '42646292', 'web', NULL, '2026-10-04T12:05', '2026-10-04T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-08T18:30'), (1, '2026-10-08T19:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-3XFQW7', 'confirmada', false, 'Deportivo Santiago', '929560545', '2026-10-08T19:00', '2026-10-08T20:00', 5000, 2500, 5000, b.n, '58475037', 'web', NULL, '2026-10-04T10:40', '2026-10-04T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-08T19:00'), (2, '2026-10-08T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-ZCUBC4', 'confirmada', false, 'Deportivo Santiago', '920892941', '2026-10-09T16:00', '2026-10-09T17:00', 4000, 2000, 4000, b.n, NULL, 'admin', NULL, '2026-10-06T15:33', '2026-10-06T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-09T16:00'), (4, '2026-10-09T16:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-3RRXTL', 'confirmada', false, 'Barrio Wanchaq', '968972462', '2026-10-09T18:00', '2026-10-09T19:00', 5000, 2500, 5000, b.n, '64818772', 'web', NULL, '2026-10-06T09:12', '2026-10-06T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-09T18:00'), (1, '2026-10-09T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-QEMKA7', 'confirmada', false, 'Juventud Tica Tica', '950694656', '2026-10-09T18:00', '2026-10-09T19:00', 5000, 2500, 5000, b.n, '51954898', 'web', NULL, '2026-10-05T18:21', '2026-10-05T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-09T18:00'), (3, '2026-10-09T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-V29QPQ', 'confirmada', false, 'Sporting Magisterio', '963566040', '2026-10-09T20:30', '2026-10-09T21:30', 5000, 2500, 5000, b.n, '99802524', 'web', NULL, '2026-10-08T15:33', '2026-10-08T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-09T20:30'), (4, '2026-10-09T21:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-FDYWER', 'confirmada', false, 'Taller Mecánico Ccollana', '925424766', '2026-10-09T20:00', '2026-10-09T21:00', 5000, 2500, 5000, b.n, '80234564', 'web', NULL, '2026-10-07T15:33', '2026-10-07T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-09T20:00'), (2, '2026-10-09T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-U7XZ24', 'confirmada', false, 'Atlético Huancaro', '915837061', '2026-10-09T20:30', '2026-10-09T21:30', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-10-05T18:21', '2026-10-05T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-09T20:30'), (1, '2026-10-09T21:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-LMUMR5', 'confirmada', false, 'Barrio Wanchaq', '902158296', '2026-10-09T19:00', '2026-10-09T20:00', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-10-06T21:47', '2026-10-06T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-09T19:00'), (4, '2026-10-09T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-LPZLLY', 'confirmada', false, 'Deportivo Santiago', '948492556', '2026-10-10T20:30', '2026-10-10T21:30', 5000, 2500, 5000, b.n, '18354163', 'web', NULL, '2026-10-08T18:21', '2026-10-08T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-10T20:30'), (1, '2026-10-10T21:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-PDQPEF', 'confirmada', false, 'Real San Blas', '989899161', '2026-10-10T17:00', '2026-10-10T18:30', 7500, 3750, 7500, b.n, '83473332', 'web', NULL, '2026-10-07T18:21', '2026-10-07T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-10T17:00'), (4, '2026-10-10T17:30'), (4, '2026-10-10T18:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-AMLUNR', 'confirmada', false, 'Deportivo Santiago', '979817458', '2026-10-10T18:00', '2026-10-10T19:30', 7500, 3750, 7500, b.n, '18620008', 'web', NULL, '2026-10-06T18:21', '2026-10-06T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-10T18:00'), (3, '2026-10-10T18:30'), (3, '2026-10-10T19:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-NJA5XD', 'confirmada', false, 'Oficina Contable Sur', '938746619', '2026-10-10T18:00', '2026-10-10T20:00', 10000, 5000, 10000, b.n, NULL, 'admin', NULL, '2026-10-09T21:47', '2026-10-09T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-10T18:00'), (1, '2026-10-10T18:30'), (1, '2026-10-10T19:00'), (1, '2026-10-10T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-9D5EDL', 'confirmada', false, 'Los Veteranos', '979043257', '2026-10-10T18:00', '2026-10-10T19:00', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-10-07T10:40', '2026-10-07T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-10T18:00'), (2, '2026-10-10T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-P3RY4Q', 'confirmada', false, 'Promo 2015', '916022825', '2026-10-10T09:00', '2026-10-10T10:30', 6000, 3000, 6000, b.n, '29361646', 'web', NULL, '2026-10-08T21:47', '2026-10-08T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-10T09:00'), (2, '2026-10-10T09:30'), (2, '2026-10-10T10:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-PCYSKG', 'confirmada', false, 'Real San Blas', '988101628', '2026-10-10T15:00', '2026-10-10T16:00', 4000, 2000, 4000, b.n, '76434658', 'web', NULL, '2026-10-09T12:05', '2026-10-09T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-10T15:00'), (3, '2026-10-10T15:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-E43PEB', 'confirmada', false, 'Los Pumas FC', '936492970', '2026-10-10T11:30', '2026-10-10T12:30', 4000, 2000, 4000, b.n, '79113605', 'web', NULL, '2026-10-09T15:33', '2026-10-09T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-10T11:30'), (3, '2026-10-10T12:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-SZZG27', 'confirmada', false, 'Los Pumas FC', '934614571', '2026-10-11T18:30', '2026-10-11T20:30', 10000, 5000, 10000, b.n, '30499136', 'web', NULL, '2026-10-07T10:40', '2026-10-07T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-11T18:30'), (3, '2026-10-11T19:00'), (3, '2026-10-11T19:30'), (3, '2026-10-11T20:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-FFLL6F', 'confirmada', true, 'Los Pumas FC', '915858985', '2026-10-11T16:00', '2026-10-11T17:00', 8000, 4000, 8000, b.n, '56294259', 'web', NULL, '2026-10-10T10:40', '2026-10-10T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-11T16:00'), (4, '2026-10-11T16:00'), (3, '2026-10-11T16:30'), (4, '2026-10-11T16:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-ZPW8YC', 'confirmada', false, 'Atlético Huancaro', '952628171', '2026-10-11T18:30', '2026-10-11T20:00', 7500, 3750, 7500, b.n, '14375036', 'web', NULL, '2026-10-09T10:40', '2026-10-09T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-11T18:30'), (2, '2026-10-11T19:00'), (2, '2026-10-11T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-4D7DYL', 'confirmada', false, 'Juventud Tica Tica', '980379080', '2026-10-11T14:00', '2026-10-11T16:00', 8000, 4000, 8000, b.n, '20287215', 'web', NULL, '2026-10-09T21:47', '2026-10-09T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-11T14:00'), (4, '2026-10-11T14:30'), (4, '2026-10-11T15:00'), (4, '2026-10-11T15:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-5U2RT7', 'confirmada', false, 'Inti Raymi FC', '941465413', '2026-10-11T16:00', '2026-10-11T17:30', 6500, 3250, 6500, b.n, '23654192', 'web', NULL, '2026-10-08T12:05', '2026-10-08T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-11T16:00'), (1, '2026-10-11T16:30'), (1, '2026-10-11T17:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-A5LQ6D', 'confirmada', false, 'Colegio Ciencias Ex', '913257372', '2026-10-11T11:30', '2026-10-11T13:00', 6000, 3000, 6000, b.n, '36283000', 'web', NULL, '2026-10-08T10:40', '2026-10-08T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-11T11:30'), (3, '2026-10-11T12:00'), (3, '2026-10-11T12:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-8SK37P', 'confirmada', false, 'Familia Quispe', '935542643', '2026-10-11T20:30', '2026-10-11T21:30', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-10-07T18:21', '2026-10-07T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-11T20:30'), (1, '2026-10-11T21:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-UUZ5NT', 'confirmada', false, 'Equipo Los Andes', '981771674', '2026-10-11T14:00', '2026-10-11T15:00', 4000, 2000, 4000, b.n, '88464236', 'web', NULL, '2026-10-08T18:21', '2026-10-08T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-11T14:00'), (1, '2026-10-11T14:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-WEYUPY', 'confirmada', true, 'Juventud Tica Tica', '996535170', '2026-10-12T15:00', '2026-10-12T16:00', 8000, 4000, 8000, b.n, NULL, 'admin', NULL, '2026-10-09T15:33', '2026-10-09T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-12T15:00'), (4, '2026-10-12T15:00'), (3, '2026-10-12T15:30'), (4, '2026-10-12T15:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-RVBQ4C', 'confirmada', false, 'Amigos del Viernes', '960476970', '2026-10-12T14:00', '2026-10-12T15:00', 4000, 2000, 4000, b.n, NULL, 'admin', NULL, '2026-10-11T18:21', '2026-10-11T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-12T14:00'), (4, '2026-10-12T14:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-6YZ6Q2', 'confirmada', false, 'Atlético Huancaro', NULL, '2026-10-12T14:00', '2026-10-12T15:00', 4000, 2000, 4000, b.n, NULL, 'admin', NULL, '2026-10-08T10:40', '2026-10-08T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-12T14:00'), (3, '2026-10-12T14:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-YVVTTH', 'confirmada', false, 'Los Cóndores', '980048179', '2026-10-12T11:30', '2026-10-12T12:30', 3000, 1500, 3000, b.n, NULL, 'admin', NULL, '2026-10-09T12:05', '2026-10-09T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-12T11:30'), (3, '2026-10-12T12:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-3VZ3JD', 'confirmada', true, 'Taller Mecánico Ccollana', '904647707', '2026-10-12T20:00', '2026-10-12T21:00', 10000, 5000, 10000, b.n, '68642081', 'web', NULL, '2026-10-08T10:40', '2026-10-08T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-12T20:00'), (4, '2026-10-12T20:00'), (3, '2026-10-12T20:30'), (4, '2026-10-12T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-BGHVF2', 'confirmada', false, 'Amigos del Viernes', NULL, '2026-10-12T20:30', '2026-10-12T21:30', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-10-09T12:05', '2026-10-09T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-12T20:30'), (2, '2026-10-12T21:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-7QWJBD', 'confirmada', false, 'Selección Ingeniería', '903820717', '2026-10-12T19:00', '2026-10-12T20:00', 5000, 2500, 5000, b.n, '33157004', 'web', NULL, '2026-10-09T18:21', '2026-10-09T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-12T19:00'), (1, '2026-10-12T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (SELECT NULL::int AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-TGRF56', 'bloqueo', false, NULL, NULL, '2026-10-13T09:00', '2026-10-13T11:00', 0, 0, 0, NULL, NULL, 'admin', 'Mantenimiento del grass', '2026-10-12T10:40', NULL, NULL FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-13T09:00'), (4, '2026-10-13T09:30'), (4, '2026-10-13T10:00'), (4, '2026-10-13T10:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-M3JD7M', 'confirmada', false, 'Los Cóndores', '927406752', '2026-10-13T15:00', '2026-10-13T16:00', 4000, 2000, 4000, b.n, '71920156', 'web', NULL, '2026-10-09T12:05', '2026-10-09T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-13T15:00'), (1, '2026-10-13T15:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-TEGF2L', 'confirmada', false, 'Los de Larapa', '921247959', '2026-10-13T20:30', '2026-10-13T21:30', 5000, 2500, 5000, b.n, '39498550', 'web', NULL, '2026-10-11T10:40', '2026-10-11T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-13T20:30'), (4, '2026-10-13T21:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-2ZNU3G', 'confirmada', false, 'Amigos del Viernes', '906316304', '2026-10-13T20:00', '2026-10-13T21:00', 5000, 2500, 5000, b.n, '85883621', 'web', NULL, '2026-10-11T18:21', '2026-10-11T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-13T20:00'), (3, '2026-10-13T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-856FNX', 'confirmada', false, 'Equipo Los Andes', '929340508', '2026-10-13T18:00', '2026-10-13T19:00', 5000, 2500, 5000, b.n, '12899575', 'web', NULL, '2026-10-11T15:33', '2026-10-11T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-13T18:00'), (4, '2026-10-13T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-4Y3XKR', 'confirmada', false, 'Los Pumas FC', '938702559', '2026-10-13T10:00', '2026-10-13T11:30', 4500, 2250, 4500, b.n, NULL, 'admin', NULL, '2026-10-09T18:21', '2026-10-09T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-13T10:00'), (2, '2026-10-13T10:30'), (2, '2026-10-13T11:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-BUM3EQ', 'confirmada', false, 'Oficina Contable Sur', NULL, '2026-10-14T19:00', '2026-10-14T20:00', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-10-10T15:33', '2026-10-10T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-14T19:00'), (3, '2026-10-14T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-AHXE8N', 'confirmada', false, 'Los Halcones', '969425535', '2026-10-14T15:00', '2026-10-14T16:00', 4000, 2000, 4000, b.n, '88948740', 'web', NULL, '2026-10-13T21:47', '2026-10-13T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-14T15:00'), (2, '2026-10-14T15:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-JDTNZ7', 'confirmada', false, 'Barrio Wanchaq', NULL, '2026-10-14T17:00', '2026-10-14T19:00', 10000, 5000, 10000, b.n, NULL, 'admin', NULL, '2026-10-13T21:47', '2026-10-13T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-14T17:00'), (1, '2026-10-14T17:30'), (1, '2026-10-14T18:00'), (1, '2026-10-14T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-ZSSU58', 'confirmada', false, 'Familia Quispe', '916849100', '2026-10-15T14:00', '2026-10-15T15:30', 6000, 3000, 6000, b.n, NULL, 'admin', NULL, '2026-10-12T10:40', '2026-10-12T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-15T14:00'), (2, '2026-10-15T14:30'), (2, '2026-10-15T15:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-8UT585', 'confirmada', false, 'Colegio Ciencias Ex', '953534972', '2026-10-15T16:00', '2026-10-15T18:00', 9000, 4500, 9000, b.n, '81513388', 'web', NULL, '2026-10-13T15:33', '2026-10-13T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-15T16:00'), (2, '2026-10-15T16:30'), (2, '2026-10-15T17:00'), (2, '2026-10-15T17:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-65UXMC', 'confirmada', false, 'Taller Mecánico Ccollana', '980581688', '2026-10-15T15:00', '2026-10-15T17:00', 8000, 4000, 8000, b.n, '53148910', 'web', NULL, '2026-10-14T15:33', '2026-10-14T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-15T15:00'), (4, '2026-10-15T15:30'), (4, '2026-10-15T16:00'), (4, '2026-10-15T16:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-3JU7YJ', 'confirmada', false, 'Deportivo Santiago', NULL, '2026-10-15T18:30', '2026-10-15T19:30', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-10-11T09:12', '2026-10-11T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-15T18:30'), (1, '2026-10-15T19:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-9S53F3', 'confirmada', false, 'Los de Larapa', '925787615', '2026-10-15T16:00', '2026-10-15T18:00', 9000, 4500, 9000, b.n, '46978756', 'web', NULL, '2026-10-11T15:33', '2026-10-11T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-15T16:00'), (3, '2026-10-15T16:30'), (3, '2026-10-15T17:00'), (3, '2026-10-15T17:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-NUJJ5G', 'confirmada', false, 'Los Pumas FC', '975663867', '2026-10-15T18:00', '2026-10-15T19:00', 5000, 2500, 5000, b.n, '85896643', 'web', NULL, '2026-10-13T15:33', '2026-10-13T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-15T18:00'), (4, '2026-10-15T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-6RSK7S', 'confirmada', false, 'Familia Quispe', '906623697', '2026-10-15T16:00', '2026-10-15T17:00', 4000, 2000, 4000, b.n, NULL, 'admin', NULL, '2026-10-13T12:05', '2026-10-13T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-15T16:00'), (1, '2026-10-15T16:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-FVUMSD', 'confirmada', false, 'Promo 2015', '968112790', '2026-10-15T18:00', '2026-10-15T20:00', 10000, 5000, 10000, b.n, '90603673', 'web', NULL, '2026-10-14T18:21', '2026-10-14T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-15T18:00'), (2, '2026-10-15T18:30'), (2, '2026-10-15T19:00'), (2, '2026-10-15T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-EZ9L73', 'confirmada', true, 'Real San Blas', '919925692', '2026-10-16T17:00', '2026-10-16T18:00', 10000, 5000, 10000, b.n, '43123902', 'web', NULL, '2026-10-12T10:40', '2026-10-12T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-16T17:00'), (4, '2026-10-16T17:00'), (3, '2026-10-16T17:30'), (4, '2026-10-16T17:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-7BKUCU', 'confirmada', false, 'Los Veteranos', '993930721', '2026-10-16T18:00', '2026-10-16T19:00', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-10-15T09:12', '2026-10-15T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-16T18:00'), (4, '2026-10-16T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-Q96QLA', 'confirmada', false, 'Los Pumas FC', '923651030', '2026-10-16T20:00', '2026-10-16T21:00', 5000, 2500, 5000, b.n, '93623503', 'web', NULL, '2026-10-14T12:05', '2026-10-14T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-16T20:00'), (1, '2026-10-16T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-TMYVYL', 'confirmada', false, 'Taller Mecánico Ccollana', '962476038', '2026-10-16T18:00', '2026-10-16T19:00', 5000, 2500, 5000, b.n, '18603303', 'web', NULL, '2026-10-13T21:47', '2026-10-13T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-16T18:00'), (3, '2026-10-16T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-LCBN53', 'confirmada', false, 'Los Pumas FC', '902142015', '2026-10-16T19:00', '2026-10-16T20:00', 5000, 2500, 5000, b.n, '25612392', 'web', NULL, '2026-10-15T18:21', '2026-10-15T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-16T19:00'), (3, '2026-10-16T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-L9D9UU', 'confirmada', false, 'Barrio Wanchaq', '939257180', '2026-10-17T10:00', '2026-10-17T11:30', 6000, 3000, 6000, b.n, NULL, 'admin', NULL, '2026-10-14T10:40', '2026-10-14T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-17T10:00'), (1, '2026-10-17T10:30'), (1, '2026-10-17T11:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-LC39RT', 'confirmada', false, 'Los Pumas FC', '915614464', '2026-10-17T20:00', '2026-10-17T21:00', 5000, 2500, 5000, b.n, '42880443', 'web', NULL, '2026-10-13T18:21', '2026-10-13T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-17T20:00'), (4, '2026-10-17T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-AJEHGZ', 'confirmada', false, 'Taller Mecánico Ccollana', '944701242', '2026-10-17T18:30', '2026-10-17T19:30', 5000, 2500, 5000, b.n, '19535660', 'web', NULL, '2026-10-16T18:21', '2026-10-16T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-17T18:30'), (2, '2026-10-17T19:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-9B9U53', 'confirmada', true, 'Atlético Huancaro', '986921632', '2026-10-17T18:00', '2026-10-17T19:00', 10000, 5000, 10000, b.n, '56957100', 'web', NULL, '2026-10-15T12:05', '2026-10-15T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-17T18:00'), (4, '2026-10-17T18:00'), (3, '2026-10-17T18:30'), (4, '2026-10-17T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-43FVVQ', 'confirmada', false, 'Juventud Tica Tica', '952502393', '2026-10-17T15:00', '2026-10-17T16:30', 6000, 3000, 6000, b.n, NULL, 'admin', NULL, '2026-10-14T21:47', '2026-10-14T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-17T15:00'), (1, '2026-10-17T15:30'), (1, '2026-10-17T16:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-NNJ4CS', 'confirmada', false, 'Equipo Los Andes', '951439752', '2026-10-17T17:00', '2026-10-17T18:00', 5000, 2500, 5000, b.n, '24686177', 'web', NULL, '2026-10-14T15:33', '2026-10-14T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-17T17:00'), (1, '2026-10-17T17:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-VFNHBU', 'confirmada', false, 'Los Halcones', '952705585', '2026-10-17T14:00', '2026-10-17T15:00', 4000, 2000, 4000, b.n, '99763589', 'web', NULL, '2026-10-13T21:47', '2026-10-13T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-17T14:00'), (1, '2026-10-17T14:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-XWCFBY', 'confirmada', false, 'Selección Ingeniería', '922325563', '2026-10-17T15:00', '2026-10-17T17:00', 8000, 4000, 8000, b.n, '99178816', 'web', NULL, '2026-10-13T18:21', '2026-10-13T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-17T15:00'), (4, '2026-10-17T15:30'), (4, '2026-10-17T16:00'), (4, '2026-10-17T16:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-HK7V9W', 'confirmada', false, 'Los Pumas FC', '965963250', '2026-10-18T20:00', '2026-10-18T21:00', 5000, 2500, 5000, b.n, '32182812', 'web', NULL, '2026-10-15T12:05', '2026-10-15T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-18T20:00'), (4, '2026-10-18T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-LFD7LX', 'confirmada', false, 'Los de Larapa', '982597053', '2026-10-18T20:30', '2026-10-18T21:30', 5000, 2500, 5000, b.n, '40462458', 'web', NULL, '2026-10-15T18:21', '2026-10-15T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-18T20:30'), (1, '2026-10-18T21:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-6DJ56Q', 'confirmada', true, 'Barrio Wanchaq', '940234330', '2026-10-18T17:00', '2026-10-18T19:00', 20000, 10000, 20000, b.n, '59114626', 'web', NULL, '2026-10-14T09:12', '2026-10-14T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-18T17:00'), (4, '2026-10-18T17:00'), (3, '2026-10-18T17:30'), (4, '2026-10-18T17:30'), (3, '2026-10-18T18:00'), (4, '2026-10-18T18:00'), (3, '2026-10-18T18:30'), (4, '2026-10-18T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-KLXBBB', 'confirmada', false, 'Promo 2015', '906164228', '2026-10-18T16:00', '2026-10-18T17:00', 4000, 2000, 4000, b.n, NULL, 'admin', NULL, '2026-10-14T18:21', '2026-10-14T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-18T16:00'), (2, '2026-10-18T16:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-D4D6NG', 'confirmada', true, 'Promo 2015', '979372775', '2026-10-18T09:00', '2026-10-18T10:00', 8000, 4000, 8000, b.n, '66275094', 'web', NULL, '2026-10-14T10:40', '2026-10-14T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-18T09:00'), (4, '2026-10-18T09:00'), (3, '2026-10-18T09:30'), (4, '2026-10-18T09:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-3ZRXLT', 'confirmada', true, 'Inti Raymi FC', '962211561', '2026-10-18T19:00', '2026-10-18T20:00', 10000, 5000, 10000, b.n, '12488360', 'web', NULL, '2026-10-14T21:47', '2026-10-14T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-18T19:00'), (4, '2026-10-18T19:00'), (3, '2026-10-18T19:30'), (4, '2026-10-18T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-4C2FCL', 'confirmada', false, 'Real San Blas', '969514515', '2026-10-18T11:30', '2026-10-18T13:00', 6000, 3000, 6000, b.n, '55324085', 'web', NULL, '2026-10-17T21:47', '2026-10-17T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-18T11:30'), (1, '2026-10-18T12:00'), (1, '2026-10-18T12:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-9GHTSB', 'confirmada', false, 'Inti Raymi FC', '907045197', '2026-10-18T15:00', '2026-10-18T17:00', 8000, 4000, 8000, b.n, '37724966', 'web', NULL, '2026-10-14T18:21', '2026-10-14T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-18T15:00'), (3, '2026-10-18T15:30'), (3, '2026-10-18T16:00'), (3, '2026-10-18T16:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-73TAKJ', 'confirmada', false, 'Oficina Contable Sur', '997822737', '2026-10-19T10:00', '2026-10-19T11:00', 3000, 1500, 3000, b.n, '57457224', 'web', NULL, '2026-10-17T10:40', '2026-10-17T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-19T10:00'), (2, '2026-10-19T10:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-XJM26U', 'confirmada', false, 'Atlético Huancaro', '937224578', '2026-10-19T18:00', '2026-10-19T19:00', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-10-16T21:47', '2026-10-16T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-19T18:00'), (2, '2026-10-19T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-6XRYFH', 'confirmada', false, 'Colegio Ciencias Ex', '969835090', '2026-10-19T11:30', '2026-10-19T13:00', 4500, 2250, 4500, b.n, '58703765', 'web', NULL, '2026-10-16T15:33', '2026-10-16T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-19T11:30'), (1, '2026-10-19T12:00'), (1, '2026-10-19T12:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-TQG5E5', 'confirmada', false, 'Sporting Magisterio', '902547299', '2026-10-19T19:00', '2026-10-19T20:30', 7500, 3750, 7500, b.n, '38082161', 'web', NULL, '2026-10-16T12:05', '2026-10-16T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-19T19:00'), (1, '2026-10-19T19:30'), (1, '2026-10-19T20:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-7VRJS9', 'confirmada', false, 'Juventud Tica Tica', '942212784', '2026-10-19T17:00', '2026-10-19T19:00', 10000, 5000, 10000, b.n, '98432440', 'web', NULL, '2026-10-18T15:33', '2026-10-18T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-19T17:00'), (3, '2026-10-19T17:30'), (3, '2026-10-19T18:00'), (3, '2026-10-19T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-5FUHXZ', 'confirmada', true, 'Los de Larapa', NULL, '2026-10-19T20:00', '2026-10-19T21:00', 10000, 5000, 10000, b.n, NULL, 'admin', NULL, '2026-10-18T21:47', '2026-10-18T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-19T20:00'), (4, '2026-10-19T20:00'), (3, '2026-10-19T20:30'), (4, '2026-10-19T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-8BTJVP', 'confirmada', false, 'Inti Raymi FC', '938603496', '2026-10-19T19:00', '2026-10-19T20:00', 5000, 2500, 5000, b.n, '59410752', 'web', NULL, '2026-10-17T18:21', '2026-10-17T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-19T19:00'), (3, '2026-10-19T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-PE7BDL', 'confirmada', false, 'Barrio Wanchaq', '983608332', '2026-10-20T17:00', '2026-10-20T18:00', 5000, 2500, 5000, b.n, '78374849', 'web', NULL, '2026-10-19T21:47', '2026-10-19T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-20T17:00'), (2, '2026-10-20T17:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-Q7BTGM', 'confirmada', false, 'Equipo Los Andes', '918814754', '2026-10-20T19:00', '2026-10-20T21:00', 10000, 5000, 10000, b.n, NULL, 'admin', NULL, '2026-10-19T12:05', '2026-10-19T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-20T19:00'), (2, '2026-10-20T19:30'), (2, '2026-10-20T20:00'), (2, '2026-10-20T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-4C9LMT', 'confirmada', false, 'Amigos del Viernes', '920165157', '2026-10-20T09:00', '2026-10-20T10:00', 3000, 1500, 3000, b.n, NULL, 'admin', NULL, '2026-10-19T10:40', '2026-10-19T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-20T09:00'), (3, '2026-10-20T09:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-PSQ487', 'confirmada', false, 'Sporting Magisterio', '923873209', '2026-10-20T17:00', '2026-10-20T18:00', 5000, 2500, 5000, b.n, '37505626', 'web', NULL, '2026-10-17T09:12', '2026-10-17T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-20T17:00'), (3, '2026-10-20T17:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-2NFUF9', 'confirmada', false, 'Los Pumas FC', '985636085', '2026-10-20T20:30', '2026-10-20T21:30', 5000, 2500, 5000, b.n, '27631747', 'web', NULL, '2026-10-17T21:47', '2026-10-17T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-20T20:30'), (4, '2026-10-20T21:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-BDFLN4', 'confirmada', false, 'Atlético Huancaro', '968751764', '2026-10-20T18:00', '2026-10-20T19:30', 7500, 3750, 7500, b.n, NULL, 'admin', NULL, '2026-10-19T15:33', '2026-10-19T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-20T18:00'), (1, '2026-10-20T18:30'), (1, '2026-10-20T19:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-WNZY5K', 'confirmada', false, 'Los Cóndores', '924452233', '2026-10-20T11:30', '2026-10-20T13:30', 6000, 3000, 6000, b.n, '43177444', 'web', NULL, '2026-10-17T21:47', '2026-10-17T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-20T11:30'), (2, '2026-10-20T12:00'), (2, '2026-10-20T12:30'), (2, '2026-10-20T13:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-WFSK6E', 'confirmada', false, 'Juventud Tica Tica', '900107538', '2026-10-21T19:00', '2026-10-21T20:30', 7500, 3750, 7500, b.n, '95493300', 'web', NULL, '2026-10-19T09:12', '2026-10-19T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-21T19:00'), (4, '2026-10-21T19:30'), (4, '2026-10-21T20:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-UWFZX3', 'confirmada', false, 'Amigos del Viernes', '964958286', '2026-10-21T09:00', '2026-10-21T10:00', 3000, 1500, 3000, b.n, '14512891', 'web', NULL, '2026-10-17T18:21', '2026-10-17T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-21T09:00'), (3, '2026-10-21T09:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-SN32YN', 'confirmada', false, 'Los Veteranos', '910546708', '2026-10-21T15:00', '2026-10-21T17:00', 8000, 4000, 8000, b.n, '82570814', 'web', NULL, '2026-10-18T09:12', '2026-10-18T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-21T15:00'), (1, '2026-10-21T15:30'), (1, '2026-10-21T16:00'), (1, '2026-10-21T16:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-MH5B5R', 'confirmada', false, 'Real San Blas', '940976098', '2026-10-21T20:30', '2026-10-21T21:30', 5000, 2500, 5000, b.n, '29841040', 'web', NULL, '2026-10-19T09:12', '2026-10-19T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-21T20:30'), (1, '2026-10-21T21:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-G8E4NJ', 'confirmada', false, 'Sporting Magisterio', NULL, '2026-10-21T17:00', '2026-10-21T18:30', 7500, 3750, 7500, b.n, NULL, 'admin', NULL, '2026-10-18T10:40', '2026-10-18T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-21T17:00'), (2, '2026-10-21T17:30'), (2, '2026-10-21T18:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-B2QP6D', 'confirmada', false, 'Deportivo Santiago', '913945227', '2026-10-21T11:30', '2026-10-21T12:30', 3000, 1500, 3000, b.n, '46053188', 'web', NULL, '2026-10-20T12:05', '2026-10-20T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-21T11:30'), (4, '2026-10-21T12:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (SELECT NULL::int AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-UTRDSD', 'bloqueo', false, NULL, NULL, '2026-10-22T09:00', '2026-10-22T11:00', 0, 0, 0, NULL, NULL, 'admin', 'Mantenimiento del grass', '2026-10-20T10:40', NULL, NULL FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-22T09:00'), (3, '2026-10-22T09:30'), (3, '2026-10-22T10:00'), (3, '2026-10-22T10:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-XV7EHH', 'confirmada', false, 'Barrio Wanchaq', NULL, '2026-10-22T18:00', '2026-10-22T19:00', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-10-18T15:33', '2026-10-18T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-22T18:00'), (4, '2026-10-22T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-WDGCEU', 'confirmada', false, 'Taller Mecánico Ccollana', '990888476', '2026-10-22T15:00', '2026-10-22T16:00', 4000, 2000, 4000, b.n, '73959118', 'web', NULL, '2026-10-19T15:33', '2026-10-19T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-22T15:00'), (1, '2026-10-22T15:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-HFRKAJ', 'confirmada', false, 'Los Pumas FC', '971276289', '2026-10-22T20:00', '2026-10-22T21:00', 5000, 2500, 5000, b.n, '69762770', 'web', NULL, '2026-10-20T10:40', '2026-10-20T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-22T20:00'), (2, '2026-10-22T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-XNA6G3', 'confirmada', false, 'Barrio Wanchaq', NULL, '2026-10-22T09:00', '2026-10-22T10:30', 4500, 2250, 4500, b.n, NULL, 'admin', NULL, '2026-10-21T12:05', '2026-10-21T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-22T09:00'), (2, '2026-10-22T09:30'), (2, '2026-10-22T10:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-739GYG', 'confirmada', false, 'Sporting Magisterio', '991492426', '2026-10-23T17:00', '2026-10-23T19:00', 10000, 5000, 10000, b.n, '36444531', 'web', NULL, '2026-10-20T21:47', '2026-10-20T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-23T17:00'), (3, '2026-10-23T17:30'), (3, '2026-10-23T18:00'), (3, '2026-10-23T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-Z3L2AB', 'confirmada', true, 'Los Cóndores', '960882860', '2026-10-23T11:30', '2026-10-23T13:00', 9000, 4500, 9000, b.n, '41529709', 'web', NULL, '2026-10-19T15:33', '2026-10-19T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-23T11:30'), (4, '2026-10-23T11:30'), (3, '2026-10-23T12:00'), (4, '2026-10-23T12:00'), (3, '2026-10-23T12:30'), (4, '2026-10-23T12:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-W844AR', 'confirmada', false, 'Los Pumas FC', '993485042', '2026-10-23T19:00', '2026-10-23T20:00', 5000, 2500, 5000, b.n, '33535922', 'web', NULL, '2026-10-19T09:12', '2026-10-19T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-23T19:00'), (1, '2026-10-23T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-KX3PGP', 'confirmada', false, 'Equipo Los Andes', NULL, '2026-10-23T11:30', '2026-10-23T12:30', 3000, 1500, 3000, b.n, NULL, 'admin', NULL, '2026-10-22T21:47', '2026-10-22T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-23T11:30'), (2, '2026-10-23T12:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-KDHBEU', 'confirmada', false, 'Los de Larapa', '970943593', '2026-10-24T18:00', '2026-10-24T19:00', 5000, 2500, 5000, b.n, '91708196', 'web', NULL, '2026-10-20T18:21', '2026-10-20T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-24T18:00'), (4, '2026-10-24T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-8X2APY', 'confirmada', false, 'Amigos del Viernes', '912824702', '2026-10-24T20:30', '2026-10-24T22:00', 7500, 3750, 7500, b.n, '63705615', 'web', NULL, '2026-10-20T21:47', '2026-10-20T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-24T20:30'), (3, '2026-10-24T21:00'), (3, '2026-10-24T21:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-TUYL3V', 'confirmada', false, 'Juventud Tica Tica', '959332621', '2026-10-24T18:30', '2026-10-24T20:00', 7500, 3750, 7500, b.n, NULL, 'admin', NULL, '2026-10-23T15:33', '2026-10-23T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-24T18:30'), (2, '2026-10-24T19:00'), (2, '2026-10-24T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-XDHSX2', 'confirmada', false, 'Los Halcones', '928956365', '2026-10-24T18:00', '2026-10-24T19:30', 7500, 3750, 7500, b.n, '66882185', 'web', NULL, '2026-10-23T12:05', '2026-10-23T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-24T18:00'), (1, '2026-10-24T18:30'), (1, '2026-10-24T19:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-WJJKYM', 'confirmada', false, 'Selección Ingeniería', '993126440', '2026-10-24T15:00', '2026-10-24T16:30', 6000, 3000, 6000, b.n, NULL, 'admin', NULL, '2026-10-23T09:12', '2026-10-23T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-24T15:00'), (3, '2026-10-24T15:30'), (3, '2026-10-24T16:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-R4PUTV', 'confirmada', false, 'Los Halcones', '960198557', '2026-10-24T20:30', '2026-10-24T21:30', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-10-20T21:47', '2026-10-20T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-24T20:30'), (4, '2026-10-24T21:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-MAWCZN', 'confirmada', false, 'Equipo Los Andes', '953696265', '2026-10-24T18:00', '2026-10-24T19:30', 7500, 3750, 7500, b.n, '25477558', 'web', NULL, '2026-10-21T10:40', '2026-10-21T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-24T18:00'), (3, '2026-10-24T18:30'), (3, '2026-10-24T19:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-CF2KBY', 'confirmada', false, 'Los de Larapa', '930994880', '2026-10-24T09:00', '2026-10-24T10:00', 4000, 2000, 4000, b.n, '25320552', 'web', NULL, '2026-10-21T09:12', '2026-10-21T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-24T09:00'), (4, '2026-10-24T09:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (SELECT NULL::int AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-KHGQQJ', 'bloqueo', false, NULL, NULL, '2026-10-25T09:00', '2026-10-25T11:00', 0, 0, 0, NULL, NULL, 'admin', 'Mantenimiento del grass', '2026-10-21T21:47', NULL, NULL FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-25T09:00'), (3, '2026-10-25T09:30'), (3, '2026-10-25T10:00'), (3, '2026-10-25T10:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-6WV2W5', 'confirmada', false, 'Los Pumas FC', '997058269', '2026-10-25T20:30', '2026-10-25T21:30', 5000, 2500, 5000, b.n, '24245265', 'web', NULL, '2026-10-21T21:47', '2026-10-21T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-25T20:30'), (2, '2026-10-25T21:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-WAYTU6', 'confirmada', false, 'Equipo Los Andes', NULL, '2026-10-25T18:00', '2026-10-25T20:00', 10000, 5000, 10000, b.n, NULL, 'admin', NULL, '2026-10-23T18:21', '2026-10-23T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-25T18:00'), (1, '2026-10-25T18:30'), (1, '2026-10-25T19:00'), (1, '2026-10-25T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-H7AF9U', 'confirmada', false, 'Selección Ingeniería', '991645538', '2026-10-25T18:00', '2026-10-25T19:00', 5000, 2500, 5000, b.n, '18703628', 'web', NULL, '2026-10-21T18:21', '2026-10-21T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-25T18:00'), (4, '2026-10-25T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-KKG8SR', 'confirmada', false, 'Real San Blas', '941829717', '2026-10-25T19:00', '2026-10-25T20:30', 7500, 3750, 7500, b.n, NULL, 'admin', NULL, '2026-10-21T09:12', '2026-10-21T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-25T19:00'), (4, '2026-10-25T19:30'), (4, '2026-10-25T20:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-B6JPE6', 'confirmada', false, 'Los Cóndores', NULL, '2026-10-25T18:00', '2026-10-25T20:00', 10000, 5000, 10000, b.n, NULL, 'admin', NULL, '2026-10-24T10:40', '2026-10-24T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-25T18:00'), (3, '2026-10-25T18:30'), (3, '2026-10-25T19:00'), (3, '2026-10-25T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-T8MZ9C', 'confirmada', true, 'Los Cóndores', '969292736', '2026-10-25T11:30', '2026-10-25T13:30', 16000, 8000, 16000, b.n, '12486085', 'web', NULL, '2026-10-23T18:21', '2026-10-23T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-25T11:30'), (4, '2026-10-25T11:30'), (3, '2026-10-25T12:00'), (4, '2026-10-25T12:00'), (3, '2026-10-25T12:30'), (4, '2026-10-25T12:30'), (3, '2026-10-25T13:00'), (4, '2026-10-25T13:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-WXLJP5', 'confirmada', true, 'Barrio Wanchaq', '916083785', '2026-10-26T20:00', '2026-10-26T21:00', 10000, 5000, 10000, b.n, '35760739', 'web', NULL, '2026-10-23T10:40', '2026-10-23T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-26T20:00'), (4, '2026-10-26T20:00'), (3, '2026-10-26T20:30'), (4, '2026-10-26T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-G8DQG3', 'confirmada', false, 'Real San Blas', '907748770', '2026-10-26T18:00', '2026-10-26T19:00', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-10-25T10:40', '2026-10-25T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-26T18:00'), (3, '2026-10-26T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-ZDDTYT', 'confirmada', false, 'Familia Quispe', '999666059', '2026-10-26T18:30', '2026-10-26T20:00', 7500, 3750, 7500, b.n, '41076974', 'web', NULL, '2026-10-22T21:47', '2026-10-22T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-26T18:30'), (2, '2026-10-26T19:00'), (2, '2026-10-26T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-GHYCQ5', 'confirmada', false, 'Sporting Magisterio', '936237823', '2026-10-26T18:00', '2026-10-26T19:30', 7500, 3750, 7500, b.n, '90081801', 'web', NULL, '2026-10-23T09:12', '2026-10-23T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-26T18:00'), (1, '2026-10-26T18:30'), (1, '2026-10-26T19:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-TZJUMH', 'confirmada', false, 'Selección Ingeniería', '946786963', '2026-10-26T17:00', '2026-10-26T18:00', 5000, 2500, 5000, b.n, '77219279', 'web', NULL, '2026-10-25T18:21', '2026-10-25T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-26T17:00'), (2, '2026-10-26T17:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (SELECT NULL::int AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-TY6973', 'bloqueo', false, NULL, NULL, '2026-10-27T09:00', '2026-10-27T11:00', 0, 0, 0, NULL, NULL, 'admin', 'Mantenimiento del grass', '2026-10-26T21:47', NULL, NULL FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-27T09:00'), (1, '2026-10-27T09:30'), (1, '2026-10-27T10:00'), (1, '2026-10-27T10:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-VG6AXM', 'confirmada', true, 'Juventud Tica Tica', '943495213', '2026-10-27T18:30', '2026-10-27T19:30', 10000, 5000, 10000, b.n, '25726831', 'web', NULL, '2026-10-25T10:40', '2026-10-25T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-27T18:30'), (4, '2026-10-27T18:30'), (3, '2026-10-27T19:00'), (4, '2026-10-27T19:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-E4F3VF', 'confirmada', false, 'Taller Mecánico Ccollana', '986942732', '2026-10-27T19:00', '2026-10-27T21:00', 10000, 5000, 10000, b.n, NULL, 'admin', NULL, '2026-10-24T18:21', '2026-10-24T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-27T19:00'), (1, '2026-10-27T19:30'), (1, '2026-10-27T20:00'), (1, '2026-10-27T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-B5C7ZA', 'confirmada', false, 'Taller Mecánico Ccollana', '952034330', '2026-10-27T20:00', '2026-10-27T21:00', 5000, 2500, 5000, b.n, '32051234', 'web', NULL, '2026-10-25T21:47', '2026-10-25T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-27T20:00'), (2, '2026-10-27T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-K5U5CP', 'confirmada', false, 'Amigos del Viernes', '901821827', '2026-10-27T20:30', '2026-10-27T21:30', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-10-25T18:21', '2026-10-25T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-27T20:30'), (3, '2026-10-27T21:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-CHPWZN', 'confirmada', false, 'Los de Larapa', '916214084', '2026-10-27T17:00', '2026-10-27T18:00', 5000, 2500, 5000, b.n, '70909835', 'web', NULL, '2026-10-24T12:05', '2026-10-24T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-27T17:00'), (3, '2026-10-27T17:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-SB789L', 'confirmada', false, 'Colegio Ciencias Ex', '917763447', '2026-10-28T17:00', '2026-10-28T18:00', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-10-27T12:05', '2026-10-27T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-28T17:00'), (3, '2026-10-28T17:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-NNBNME', 'confirmada', false, 'Selección Ingeniería', '955751657', '2026-10-28T20:00', '2026-10-28T21:00', 5000, 2500, 5000, b.n, '72800125', 'web', NULL, '2026-10-26T10:40', '2026-10-26T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-28T20:00'), (2, '2026-10-28T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-9SJGDW', 'confirmada', false, 'Sporting Magisterio', NULL, '2026-10-28T18:30', '2026-10-28T19:30', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-10-25T18:21', '2026-10-25T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-28T18:30'), (3, '2026-10-28T19:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-SSKSML', 'confirmada', false, 'Equipo Los Andes', NULL, '2026-10-29T14:00', '2026-10-29T15:30', 6000, 3000, 6000, b.n, NULL, 'admin', NULL, '2026-10-26T10:40', '2026-10-26T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-29T14:00'), (2, '2026-10-29T14:30'), (2, '2026-10-29T15:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-YGW5DT', 'confirmada', true, 'Oficina Contable Sur', '964654481', '2026-10-29T18:00', '2026-10-29T19:00', 10000, 5000, 10000, b.n, '95127723', 'web', NULL, '2026-10-27T12:05', '2026-10-27T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-29T18:00'), (4, '2026-10-29T18:00'), (3, '2026-10-29T18:30'), (4, '2026-10-29T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-LGAKLA', 'confirmada', false, 'Amigos del Viernes', '911939394', '2026-10-29T15:00', '2026-10-29T16:30', 6000, 3000, 6000, b.n, '26344837', 'web', NULL, '2026-10-28T15:33', '2026-10-28T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-29T15:00'), (4, '2026-10-29T15:30'), (4, '2026-10-29T16:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-AEYRCQ', 'confirmada', false, 'Inti Raymi FC', '979221725', '2026-10-29T18:30', '2026-10-29T20:00', 7500, 3750, 7500, b.n, '86124438', 'web', NULL, '2026-10-27T10:40', '2026-10-27T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-29T18:30'), (1, '2026-10-29T19:00'), (1, '2026-10-29T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-82HN4U', 'confirmada', false, 'Barrio Wanchaq', '908751797', '2026-10-29T19:00', '2026-10-29T20:00', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-10-26T12:05', '2026-10-26T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-29T19:00'), (3, '2026-10-29T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-PZ54GB', 'confirmada', false, 'Atlético Huancaro', '971913921', '2026-10-30T20:00', '2026-10-30T21:00', 5000, 2500, 5000, b.n, '73447041', 'web', NULL, '2026-10-28T18:21', '2026-10-28T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-30T20:00'), (2, '2026-10-30T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-L8F7J5', 'confirmada', true, 'Oficina Contable Sur', '941726481', '2026-10-30T15:00', '2026-10-30T17:00', 16000, 8000, 16000, b.n, '21601422', 'web', NULL, '2026-10-26T10:40', '2026-10-26T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-30T15:00'), (4, '2026-10-30T15:00'), (3, '2026-10-30T15:30'), (4, '2026-10-30T15:30'), (3, '2026-10-30T16:00'), (4, '2026-10-30T16:00'), (3, '2026-10-30T16:30'), (4, '2026-10-30T16:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-2GJ6G5', 'confirmada', false, 'Juventud Tica Tica', NULL, '2026-10-30T17:00', '2026-10-30T19:00', 10000, 5000, 10000, b.n, NULL, 'admin', NULL, '2026-10-27T18:21', '2026-10-27T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-30T17:00'), (1, '2026-10-30T17:30'), (1, '2026-10-30T18:00'), (1, '2026-10-30T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-VXLC4V', 'confirmada', false, 'Oficina Contable Sur', '960848724', '2026-10-30T10:00', '2026-10-30T11:00', 3000, 1500, 3000, b.n, '11833053', 'web', NULL, '2026-10-29T09:12', '2026-10-29T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-30T10:00'), (2, '2026-10-30T10:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-VHRQQC', 'confirmada', true, 'Los Veteranos', NULL, '2026-10-30T20:30', '2026-10-30T22:00', 15000, 7500, 15000, b.n, NULL, 'admin', NULL, '2026-10-28T09:12', '2026-10-28T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-30T20:30'), (4, '2026-10-30T20:30'), (3, '2026-10-30T21:00'), (4, '2026-10-30T21:00'), (3, '2026-10-30T21:30'), (4, '2026-10-30T21:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-HFKWQC', 'confirmada', false, 'Real San Blas', '982026091', '2026-10-31T14:00', '2026-10-31T15:00', 4000, 2000, 4000, b.n, '52136494', 'web', NULL, '2026-10-27T12:05', '2026-10-27T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-31T14:00'), (3, '2026-10-31T14:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-HT7GKM', 'confirmada', false, 'Sporting Magisterio', '934819376', '2026-10-31T15:00', '2026-10-31T16:00', 4000, 2000, 4000, b.n, '59103489', 'web', NULL, '2026-10-27T15:33', '2026-10-27T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-31T15:00'), (1, '2026-10-31T15:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-XD2BHR', 'confirmada', false, 'Inti Raymi FC', '963312959', '2026-10-31T19:00', '2026-10-31T20:30', 7500, 3750, 7500, b.n, '12737698', 'web', NULL, '2026-10-27T18:21', '2026-10-27T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-31T19:00'), (4, '2026-10-31T19:30'), (4, '2026-10-31T20:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-DZZ68K', 'confirmada', true, 'Real San Blas', '998424816', '2026-10-31T17:00', '2026-10-31T18:00', 10000, 5000, 10000, b.n, '88780640', 'web', NULL, '2026-10-30T10:40', '2026-10-30T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-31T17:00'), (4, '2026-10-31T17:00'), (3, '2026-10-31T17:30'), (4, '2026-10-31T17:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-6K9PVF', 'confirmada', false, 'Los Cóndores', '910576891', '2026-10-31T10:00', '2026-10-31T11:00', 4000, 2000, 4000, b.n, '59845809', 'web', NULL, '2026-10-30T12:05', '2026-10-30T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-10-31T10:00'), (2, '2026-10-31T10:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-YL54TC', 'confirmada', false, 'Amigos del Viernes', '913341176', '2026-10-31T14:00', '2026-10-31T15:00', 4000, 2000, 4000, b.n, '68377476', 'web', NULL, '2026-10-30T21:47', '2026-10-30T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-10-31T14:00'), (4, '2026-10-31T14:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-QPKH4C', 'confirmada', false, 'Familia Quispe', '961752581', '2026-10-31T17:00', '2026-10-31T19:00', 10000, 5000, 10000, b.n, '18735654', 'web', NULL, '2026-10-29T18:21', '2026-10-29T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-10-31T17:00'), (1, '2026-10-31T17:30'), (1, '2026-10-31T18:00'), (1, '2026-10-31T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-V3CZFM', 'confirmada', true, 'Los de Larapa', '959086358', '2026-10-31T11:30', '2026-10-31T12:30', 8000, 4000, 8000, b.n, '35545261', 'web', NULL, '2026-10-30T21:47', '2026-10-30T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-10-31T11:30'), (4, '2026-10-31T11:30'), (3, '2026-10-31T12:00'), (4, '2026-10-31T12:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (SELECT NULL::int AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-T6WK2Q', 'bloqueo', false, NULL, NULL, '2026-11-01T09:00', '2026-11-01T11:00', 0, 0, 0, NULL, NULL, 'admin', 'Mantenimiento del grass', '2026-10-30T12:05', NULL, NULL FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-01T09:00'), (2, '2026-11-01T09:00'), (3, '2026-11-01T09:00'), (4, '2026-11-01T09:00'), (1, '2026-11-01T09:30'), (2, '2026-11-01T09:30'), (3, '2026-11-01T09:30'), (4, '2026-11-01T09:30'), (1, '2026-11-01T10:00'), (2, '2026-11-01T10:00'), (3, '2026-11-01T10:00'), (4, '2026-11-01T10:00'), (1, '2026-11-01T10:30'), (2, '2026-11-01T10:30'), (3, '2026-11-01T10:30'), (4, '2026-11-01T10:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-S9UBNM', 'confirmada', false, 'Juventud Tica Tica', '924092721', '2026-11-01T15:00', '2026-11-01T16:30', 6000, 3000, 6000, b.n, NULL, 'admin', NULL, '2026-10-29T18:21', '2026-10-29T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-11-01T15:00'), (4, '2026-11-01T15:30'), (4, '2026-11-01T16:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-28Z6LA', 'confirmada', false, 'Los Cóndores', '976808059', '2026-11-01T18:30', '2026-11-01T20:00', 7500, 3750, 7500, b.n, NULL, 'admin', NULL, '2026-10-28T12:05', '2026-10-28T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-01T18:30'), (3, '2026-11-01T19:00'), (3, '2026-11-01T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-PW7SJH', 'confirmada', false, 'Barrio Wanchaq', '964050778', '2026-11-01T19:00', '2026-11-01T21:00', 10000, 5000, 10000, b.n, '10900986', 'web', NULL, '2026-10-30T15:33', '2026-10-30T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-11-01T19:00'), (2, '2026-11-01T19:30'), (2, '2026-11-01T20:00'), (2, '2026-11-01T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-E54XXK', 'confirmada', false, 'Promo 2015', '960067963', '2026-11-01T18:00', '2026-11-01T19:00', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-10-29T12:05', '2026-10-29T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-11-01T18:00'), (2, '2026-11-01T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-C9RPV8', 'confirmada', false, 'Barrio Wanchaq', '920588842', '2026-11-01T14:00', '2026-11-01T15:00', 4000, 2000, 4000, b.n, '65612325', 'web', NULL, '2026-10-29T09:12', '2026-10-29T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-11-01T14:00'), (4, '2026-11-01T14:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-4S8N88', 'confirmada', false, 'Inti Raymi FC', '945525455', '2026-11-01T19:00', '2026-11-01T20:00', 5000, 2500, 5000, b.n, '56863126', 'web', NULL, '2026-10-31T15:33', '2026-10-31T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-01T19:00'), (1, '2026-11-01T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-Z59QUC', 'confirmada', false, 'Los Halcones', '980780124', '2026-11-01T14:00', '2026-11-01T15:30', 6000, 3000, 6000, b.n, '64057111', 'web', NULL, '2026-10-31T10:40', '2026-10-31T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-11-01T14:00'), (2, '2026-11-01T14:30'), (2, '2026-11-01T15:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-CKU7SJ', 'confirmada', false, 'Familia Quispe', '923664343', '2026-11-02T14:00', '2026-11-02T15:00', 4000, 2000, 4000, b.n, '61713689', 'web', NULL, '2026-11-01T18:21', '2026-11-01T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-02T14:00'), (3, '2026-11-02T14:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-GW7EY2', 'confirmada', false, 'Equipo Los Andes', '946470087', '2026-11-02T20:00', '2026-11-02T21:00', 5000, 2500, 5000, b.n, '88285520', 'web', NULL, '2026-10-30T21:47', '2026-10-30T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-02T20:00'), (1, '2026-11-02T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-PP2HYM', 'confirmada', false, 'Los Halcones', '957127606', '2026-11-02T18:00', '2026-11-02T19:00', 5000, 2500, 5000, b.n, '91023557', 'web', NULL, '2026-10-31T18:21', '2026-10-31T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-11-02T18:00'), (4, '2026-11-02T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-X5SBKY', 'confirmada', false, 'Colegio Ciencias Ex', '970245611', '2026-11-02T09:00', '2026-11-02T10:30', 4500, 2250, 4500, b.n, '72625170', 'web', NULL, '2026-10-31T18:21', '2026-10-31T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-11-02T09:00'), (4, '2026-11-02T09:30'), (4, '2026-11-02T10:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-C7CLNV', 'confirmada', false, 'Los Pumas FC', '986758321', '2026-11-02T17:00', '2026-11-02T18:00', 5000, 2500, 5000, b.n, '38780252', 'web', NULL, '2026-11-01T18:21', '2026-11-01T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-02T17:00'), (3, '2026-11-02T17:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-7V5PJZ', 'confirmada', false, 'Deportivo Santiago', NULL, '2026-11-02T15:00', '2026-11-02T16:00', 4000, 2000, 4000, b.n, NULL, 'admin', NULL, '2026-10-29T10:40', '2026-10-29T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-02T15:00'), (3, '2026-11-02T15:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-S5B2LK', 'confirmada', false, 'Oficina Contable Sur', NULL, '2026-11-02T17:00', '2026-11-02T18:30', 7500, 3750, 7500, b.n, NULL, 'admin', NULL, '2026-11-01T21:47', '2026-11-01T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-02T17:00'), (1, '2026-11-02T17:30'), (1, '2026-11-02T18:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-3NC58Y', 'confirmada', false, 'Equipo Los Andes', '996342885', '2026-11-03T18:30', '2026-11-03T19:30', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-10-30T09:12', '2026-10-30T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-11-03T18:30'), (4, '2026-11-03T19:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-KHCE3B', 'confirmada', true, 'Equipo Los Andes', '946967983', '2026-11-03T10:00', '2026-11-03T11:00', 6000, 3000, 6000, b.n, NULL, 'admin', NULL, '2026-11-01T10:40', '2026-11-01T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-03T10:00'), (4, '2026-11-03T10:00'), (3, '2026-11-03T10:30'), (4, '2026-11-03T10:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-WMP7CE', 'confirmada', false, 'Selección Ingeniería', NULL, '2026-11-03T17:00', '2026-11-03T18:00', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-11-02T12:05', '2026-11-02T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-03T17:00'), (3, '2026-11-03T17:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-V4B4SX', 'confirmada', false, 'Colegio Ciencias Ex', '949304890', '2026-11-03T19:00', '2026-11-03T20:00', 5000, 2500, 5000, b.n, '69548322', 'web', NULL, '2026-10-31T18:21', '2026-10-31T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-03T19:00'), (1, '2026-11-03T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-AQ7QUM', 'confirmada', true, 'Los Halcones', NULL, '2026-11-04T11:30', '2026-11-04T12:30', 6000, 3000, 6000, b.n, NULL, 'admin', NULL, '2026-11-01T18:21', '2026-11-01T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-04T11:30'), (4, '2026-11-04T11:30'), (3, '2026-11-04T12:00'), (4, '2026-11-04T12:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-7LEW3T', 'confirmada', false, 'Sporting Magisterio', '970730602', '2026-11-04T10:00', '2026-11-04T11:00', 3000, 1500, 3000, b.n, '21699377', 'web', NULL, '2026-11-01T12:05', '2026-11-01T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-04T10:00'), (3, '2026-11-04T10:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-QHV6WA', 'confirmada', false, 'Barrio Wanchaq', '906365060', '2026-11-04T15:00', '2026-11-04T16:00', 4000, 2000, 4000, b.n, NULL, 'admin', NULL, '2026-11-02T09:12', '2026-11-02T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-04T15:00'), (3, '2026-11-04T15:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-MHJFYZ', 'confirmada', true, 'Los Pumas FC', '993751350', '2026-11-04T18:30', '2026-11-04T19:30', 10000, 5000, 10000, b.n, '22793321', 'web', NULL, '2026-10-31T21:47', '2026-10-31T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-04T18:30'), (4, '2026-11-04T18:30'), (3, '2026-11-04T19:00'), (4, '2026-11-04T19:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-ANDQ84', 'confirmada', false, 'Sporting Magisterio', '989957392', '2026-11-04T09:00', '2026-11-04T10:30', 4500, 2250, 4500, b.n, '19451428', 'web', NULL, '2026-10-31T10:40', '2026-10-31T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-11-04T09:00'), (2, '2026-11-04T09:30'), (2, '2026-11-04T10:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-K48AK5', 'confirmada', true, 'Juventud Tica Tica', '998770940', '2026-11-05T18:00', '2026-11-05T19:30', 15000, 7500, 15000, b.n, NULL, 'admin', NULL, '2026-11-01T21:47', '2026-11-01T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-05T18:00'), (4, '2026-11-05T18:00'), (3, '2026-11-05T18:30'), (4, '2026-11-05T18:30'), (3, '2026-11-05T19:00'), (4, '2026-11-05T19:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-3KCGSS', 'confirmada', false, 'Real San Blas', '935642951', '2026-11-05T20:30', '2026-11-05T21:30', 5000, 2500, 5000, b.n, '16703779', 'web', NULL, '2026-11-01T15:33', '2026-11-01T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-11-05T20:30'), (2, '2026-11-05T21:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-NSDKSZ', 'confirmada', false, 'Promo 2015', '900318169', '2026-11-05T20:30', '2026-11-05T21:30', 5000, 2500, 5000, b.n, '97539857', 'web', NULL, '2026-11-01T18:21', '2026-11-01T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-11-05T20:30'), (4, '2026-11-05T21:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-BHQ6MQ', 'confirmada', false, 'Atlético Huancaro', '955480420', '2026-11-05T17:00', '2026-11-05T18:00', 5000, 2500, 5000, b.n, '27520521', 'web', NULL, '2026-11-03T10:40', '2026-11-03T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-11-05T17:00'), (2, '2026-11-05T17:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-WKVABZ', 'confirmada', false, 'Los de Larapa', '946277999', '2026-11-06T17:00', '2026-11-06T18:00', 5000, 2500, 5000, b.n, '76063708', 'web', NULL, '2026-11-05T15:33', '2026-11-05T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-11-06T17:00'), (4, '2026-11-06T17:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-JM84DN', 'confirmada', false, 'Amigos del Viernes', '965551388', '2026-11-06T16:00', '2026-11-06T17:00', 4000, 2000, 4000, b.n, '81919217', 'web', NULL, '2026-11-02T10:40', '2026-11-02T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-06T16:00'), (1, '2026-11-06T16:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-NT7ZBS', 'confirmada', false, 'Taller Mecánico Ccollana', '918338000', '2026-11-06T14:00', '2026-11-06T16:00', 8000, 4000, 8000, b.n, '25619160', 'web', NULL, '2026-11-02T12:05', '2026-11-02T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-11-06T14:00'), (4, '2026-11-06T14:30'), (4, '2026-11-06T15:00'), (4, '2026-11-06T15:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-UTQV8B', 'confirmada', false, 'Los Halcones', '953405225', '2026-11-06T19:00', '2026-11-06T20:00', 5000, 2500, 5000, b.n, '60193861', 'web', NULL, '2026-11-02T21:47', '2026-11-02T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-06T19:00'), (3, '2026-11-06T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-P8NC66', 'confirmada', false, 'Los Veteranos', '982494091', '2026-11-06T18:30', '2026-11-06T19:30', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-11-04T15:33', '2026-11-04T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-11-06T18:30'), (4, '2026-11-06T19:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-4AZPVN', 'confirmada', false, 'Familia Quispe', '992695474', '2026-11-07T20:00', '2026-11-07T21:00', 5000, 2500, 5000, b.n, '91715148', 'web', NULL, '2026-11-03T21:47', '2026-11-03T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-07T20:00'), (1, '2026-11-07T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-L6B9JW', 'confirmada', false, 'Los Pumas FC', NULL, '2026-11-07T17:00', '2026-11-07T18:00', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-11-03T15:33', '2026-11-03T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-07T17:00'), (3, '2026-11-07T17:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-84XS4Z', 'confirmada', false, 'Deportivo Santiago', '993607166', '2026-11-07T20:00', '2026-11-07T21:00', 5000, 2500, 5000, b.n, '76714702', 'web', NULL, '2026-11-06T18:21', '2026-11-06T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-07T20:00'), (3, '2026-11-07T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-TYK2FG', 'confirmada', false, 'Familia Quispe', '950297152', '2026-11-07T18:30', '2026-11-07T19:30', 5000, 2500, 5000, b.n, '20128396', 'web', NULL, '2026-11-04T09:12', '2026-11-04T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-07T18:30'), (1, '2026-11-07T19:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-8Z3VNC', 'confirmada', false, 'Barrio Wanchaq', '934092405', '2026-11-07T20:00', '2026-11-07T22:00', 10000, 5000, 10000, b.n, '46019287', 'web', NULL, '2026-11-05T15:33', '2026-11-05T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-11-07T20:00'), (4, '2026-11-07T20:30'), (4, '2026-11-07T21:00'), (4, '2026-11-07T21:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-2R5ANL', 'confirmada', false, 'Los de Larapa', '937355756', '2026-11-07T18:30', '2026-11-07T19:30', 5000, 2500, 5000, b.n, '75501131', 'web', NULL, '2026-11-04T09:12', '2026-11-04T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-11-07T18:30'), (2, '2026-11-07T19:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-XAJNHB', 'confirmada', false, 'Barrio Wanchaq', '974960461', '2026-11-07T16:00', '2026-11-07T17:00', 4000, 2000, 4000, b.n, '74274074', 'web', NULL, '2026-11-03T15:33', '2026-11-03T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-11-07T16:00'), (4, '2026-11-07T16:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-UUUU4J', 'confirmada', false, 'Sporting Magisterio', '946413064', '2026-11-07T11:30', '2026-11-07T13:30', 8000, 4000, 8000, b.n, '95015403', 'web', NULL, '2026-11-06T10:40', '2026-11-06T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-07T11:30'), (1, '2026-11-07T12:00'), (1, '2026-11-07T12:30'), (1, '2026-11-07T13:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-LVYPHY', 'confirmada', false, 'Atlético Huancaro', NULL, '2026-11-07T18:00', '2026-11-07T20:00', 10000, 5000, 10000, b.n, NULL, 'admin', NULL, '2026-11-04T09:12', '2026-11-04T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-07T18:00'), (3, '2026-11-07T18:30'), (3, '2026-11-07T19:00'), (3, '2026-11-07T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-GUDRMV', 'confirmada', false, 'Promo 2015', '926608216', '2026-11-08T18:30', '2026-11-08T19:30', 5000, 2500, 5000, b.n, '45757912', 'web', NULL, '2026-11-04T15:33', '2026-11-04T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-08T18:30'), (1, '2026-11-08T19:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-T8H8DS', 'confirmada', false, 'Real San Blas', '973806455', '2026-11-08T19:00', '2026-11-08T20:30', 7500, 3750, 7500, b.n, '81108246', 'web', NULL, '2026-11-04T09:12', '2026-11-04T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-08T19:00'), (3, '2026-11-08T19:30'), (3, '2026-11-08T20:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-Y5Q3VF', 'confirmada', false, 'Amigos del Viernes', '965379834', '2026-11-08T20:00', '2026-11-08T22:00', 10000, 5000, 10000, b.n, NULL, 'admin', NULL, '2026-11-06T15:33', '2026-11-06T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-08T20:00'), (1, '2026-11-08T20:30'), (1, '2026-11-08T21:00'), (1, '2026-11-08T21:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-PLBS96', 'confirmada', false, 'Sporting Magisterio', '978067791', '2026-11-08T14:00', '2026-11-08T15:30', 6000, 3000, 6000, b.n, '29563528', 'web', NULL, '2026-11-07T12:05', '2026-11-07T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-11-08T14:00'), (2, '2026-11-08T14:30'), (2, '2026-11-08T15:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-K5VA9C', 'confirmada', false, 'Deportivo Santiago', '913822677', '2026-11-08T18:30', '2026-11-08T20:30', 10000, 5000, 10000, b.n, '13103439', 'web', NULL, '2026-11-05T21:47', '2026-11-05T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-11-08T18:30'), (2, '2026-11-08T19:00'), (2, '2026-11-08T19:30'), (2, '2026-11-08T20:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-7D4JA5', 'confirmada', false, 'Los Pumas FC', '989920639', '2026-11-09T20:00', '2026-11-09T21:00', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-11-06T12:05', '2026-11-06T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-11-09T20:00'), (2, '2026-11-09T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-L3GQ2Y', 'confirmada', false, 'Deportivo Santiago', '910221439', '2026-11-09T17:00', '2026-11-09T18:00', 5000, 2500, 5000, b.n, '31993456', 'web', NULL, '2026-11-05T18:21', '2026-11-05T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-09T17:00'), (3, '2026-11-09T17:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-AVKVJL', 'confirmada', true, 'Promo 2015', NULL, '2026-11-09T18:30', '2026-11-09T19:30', 10000, 5000, 10000, b.n, NULL, 'admin', NULL, '2026-11-07T21:47', '2026-11-07T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-09T18:30'), (4, '2026-11-09T18:30'), (3, '2026-11-09T19:00'), (4, '2026-11-09T19:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-LN3DPB', 'confirmada', false, 'Oficina Contable Sur', '926201808', '2026-11-09T15:00', '2026-11-09T16:00', 4000, 2000, 4000, b.n, NULL, 'admin', NULL, '2026-11-06T15:33', '2026-11-06T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-09T15:00'), (3, '2026-11-09T15:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-9XJXPH', 'confirmada', false, 'Real San Blas', '927545562', '2026-11-09T15:00', '2026-11-09T17:00', 8000, 4000, 8000, b.n, '33054380', 'web', NULL, '2026-11-08T12:05', '2026-11-08T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-09T15:00'), (1, '2026-11-09T15:30'), (1, '2026-11-09T16:00'), (1, '2026-11-09T16:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (SELECT NULL::int AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-LL2UZ4', 'bloqueo', false, NULL, NULL, '2026-11-10T09:00', '2026-11-10T11:00', 0, 0, 0, NULL, NULL, 'admin', 'Mantenimiento del grass', '2026-11-09T15:33', NULL, NULL FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-10T09:00'), (2, '2026-11-10T09:00'), (3, '2026-11-10T09:00'), (4, '2026-11-10T09:00'), (1, '2026-11-10T09:30'), (2, '2026-11-10T09:30'), (3, '2026-11-10T09:30'), (4, '2026-11-10T09:30'), (1, '2026-11-10T10:00'), (2, '2026-11-10T10:00'), (3, '2026-11-10T10:00'), (4, '2026-11-10T10:00'), (1, '2026-11-10T10:30'), (2, '2026-11-10T10:30'), (3, '2026-11-10T10:30'), (4, '2026-11-10T10:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-XE6RX7', 'confirmada', true, 'Los Halcones', '961175656', '2026-11-10T18:00', '2026-11-10T19:00', 10000, 5000, 10000, b.n, '73474733', 'web', NULL, '2026-11-09T12:05', '2026-11-09T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-10T18:00'), (4, '2026-11-10T18:00'), (3, '2026-11-10T18:30'), (4, '2026-11-10T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-EC9S8E', 'confirmada', false, 'Promo 2015', NULL, '2026-11-10T18:00', '2026-11-10T19:00', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-11-08T09:12', '2026-11-08T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-11-10T18:00'), (2, '2026-11-10T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-LA3LZ4', 'confirmada', false, 'Equipo Los Andes', '949431607', '2026-11-11T14:00', '2026-11-11T15:30', 6000, 3000, 6000, b.n, '54734492', 'web', NULL, '2026-11-07T18:21', '2026-11-07T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-11T14:00'), (1, '2026-11-11T14:30'), (1, '2026-11-11T15:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-AM567N', 'confirmada', false, 'Deportivo Santiago', NULL, '2026-11-11T20:00', '2026-11-11T22:00', 10000, 5000, 10000, b.n, NULL, 'admin', NULL, '2026-11-08T21:47', '2026-11-08T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-11-11T20:00'), (4, '2026-11-11T20:30'), (4, '2026-11-11T21:00'), (4, '2026-11-11T21:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-SQ3BLD', 'confirmada', false, 'Sporting Magisterio', '974141097', '2026-11-11T19:00', '2026-11-11T20:30', 7500, 3750, 7500, b.n, '96788279', 'web', NULL, '2026-11-09T21:47', '2026-11-09T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-11T19:00'), (1, '2026-11-11T19:30'), (1, '2026-11-11T20:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-S6A8TC', 'confirmada', false, 'Familia Quispe', '920750474', '2026-11-11T18:00', '2026-11-11T19:00', 5000, 2500, 5000, b.n, '33432166', 'web', NULL, '2026-11-07T09:12', '2026-11-07T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-11-11T18:00'), (4, '2026-11-11T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-4A6BGW', 'confirmada', false, 'Juventud Tica Tica', '921138334', '2026-11-12T18:00', '2026-11-12T19:00', 5000, 2500, 5000, b.n, '33029019', 'web', NULL, '2026-11-10T18:21', '2026-11-10T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-11-12T18:00'), (2, '2026-11-12T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-V6LHUY', 'confirmada', true, 'Oficina Contable Sur', '945040369', '2026-11-12T10:00', '2026-11-12T11:00', 6000, 3000, 6000, b.n, '72315696', 'web', NULL, '2026-11-09T21:47', '2026-11-09T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-12T10:00'), (4, '2026-11-12T10:00'), (3, '2026-11-12T10:30'), (4, '2026-11-12T10:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-VH66UN', 'confirmada', true, 'Los Pumas FC', '974393704', '2026-11-12T18:00', '2026-11-12T19:30', 15000, 7500, 15000, b.n, '86345527', 'web', NULL, '2026-11-11T09:12', '2026-11-11T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-12T18:00'), (4, '2026-11-12T18:00'), (3, '2026-11-12T18:30'), (4, '2026-11-12T18:30'), (3, '2026-11-12T19:00'), (4, '2026-11-12T19:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-SGFZW6', 'confirmada', false, 'Los Pumas FC', '957148018', '2026-11-12T18:00', '2026-11-12T19:00', 5000, 2500, 5000, b.n, '22151758', 'web', NULL, '2026-11-09T10:40', '2026-11-09T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-12T18:00'), (1, '2026-11-12T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-7F7VBV', 'confirmada', false, 'Juventud Tica Tica', NULL, '2026-11-12T20:00', '2026-11-12T21:30', 7500, 3750, 7500, b.n, NULL, 'admin', NULL, '2026-11-11T09:12', '2026-11-11T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-11-12T20:00'), (4, '2026-11-12T20:30'), (4, '2026-11-12T21:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-XUXLCR', 'confirmada', false, 'Selección Ingeniería', '945298314', '2026-11-12T11:30', '2026-11-12T12:30', 3000, 1500, 3000, b.n, '78514882', 'web', NULL, '2026-11-11T12:05', '2026-11-11T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-12T11:30'), (1, '2026-11-12T12:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-X4SNL3', 'confirmada', false, 'Taller Mecánico Ccollana', '964383220', '2026-11-12T14:00', '2026-11-12T15:00', 4000, 2000, 4000, b.n, NULL, 'admin', NULL, '2026-11-10T18:21', '2026-11-10T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-12T14:00'), (3, '2026-11-12T14:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-43MYAW', 'confirmada', false, 'Juventud Tica Tica', NULL, '2026-11-13T18:30', '2026-11-13T19:30', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-11-12T15:33', '2026-11-12T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-13T18:30'), (3, '2026-11-13T19:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-Y78VHX', 'confirmada', false, 'Inti Raymi FC', '981054854', '2026-11-13T18:00', '2026-11-13T19:00', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-11-12T10:40', '2026-11-12T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-11-13T18:00'), (4, '2026-11-13T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-CZ3MHD', 'confirmada', false, 'Selección Ingeniería', '903844058', '2026-11-13T09:00', '2026-11-13T10:30', 4500, 2250, 4500, b.n, '75228267', 'web', NULL, '2026-11-12T09:12', '2026-11-12T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-13T09:00'), (3, '2026-11-13T09:30'), (3, '2026-11-13T10:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-NLKV7K', 'confirmada', false, 'Oficina Contable Sur', '915810978', '2026-11-13T20:30', '2026-11-13T22:00', 7500, 3750, 7500, b.n, '25031498', 'web', NULL, '2026-11-12T09:12', '2026-11-12T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-13T20:30'), (3, '2026-11-13T21:00'), (3, '2026-11-13T21:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-JE9D8N', 'confirmada', false, 'Los de Larapa', '904911351', '2026-11-13T11:30', '2026-11-13T12:30', 3000, 1500, 3000, b.n, '34366326', 'web', NULL, '2026-11-10T10:40', '2026-11-10T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-11-13T11:30'), (4, '2026-11-13T12:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-QLYPX6', 'confirmada', false, 'Inti Raymi FC', '916654813', '2026-11-13T18:30', '2026-11-13T20:00', 7500, 3750, 7500, b.n, '70974541', 'web', NULL, '2026-11-11T21:47', '2026-11-11T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-13T18:30'), (1, '2026-11-13T19:00'), (1, '2026-11-13T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-GNEBHY', 'confirmada', false, 'Deportivo Santiago', NULL, '2026-11-14T20:00', '2026-11-14T21:00', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-11-13T15:33', '2026-11-13T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-14T20:00'), (1, '2026-11-14T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-925QKP', 'confirmada', false, 'Taller Mecánico Ccollana', '928299582', '2026-11-14T18:30', '2026-11-14T19:30', 5000, 2500, 5000, b.n, '72231379', 'web', NULL, '2026-11-10T12:05', '2026-11-10T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-11-14T18:30'), (4, '2026-11-14T19:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-FYZTMQ', 'confirmada', false, 'Familia Quispe', NULL, '2026-11-14T17:00', '2026-11-14T18:00', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-11-10T09:12', '2026-11-10T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-11-14T17:00'), (2, '2026-11-14T17:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-5W9BXX', 'confirmada', false, 'Amigos del Viernes', '912048578', '2026-11-14T11:30', '2026-11-14T13:30', 8000, 4000, 8000, b.n, NULL, 'admin', NULL, '2026-11-10T10:40', '2026-11-10T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-14T11:30'), (3, '2026-11-14T12:00'), (3, '2026-11-14T12:30'), (3, '2026-11-14T13:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-QJT9UK', 'confirmada', false, 'Atlético Huancaro', '954401099', '2026-11-14T10:00', '2026-11-14T11:00', 4000, 2000, 4000, b.n, '49322245', 'web', NULL, '2026-11-10T09:12', '2026-11-10T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-11-14T10:00'), (2, '2026-11-14T10:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-CA7X5J', 'confirmada', false, 'Inti Raymi FC', '997678351', '2026-11-14T19:00', '2026-11-14T21:00', 10000, 5000, 10000, b.n, '80998007', 'web', NULL, '2026-11-13T10:40', '2026-11-13T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-14T19:00'), (3, '2026-11-14T19:30'), (3, '2026-11-14T20:00'), (3, '2026-11-14T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-K22MND', 'confirmada', false, 'Barrio Wanchaq', NULL, '2026-11-14T14:00', '2026-11-14T15:00', 4000, 2000, 4000, b.n, NULL, 'admin', NULL, '2026-11-11T21:47', '2026-11-11T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-14T14:00'), (1, '2026-11-14T14:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-63G2VC', 'confirmada', false, 'Atlético Huancaro', '934057235', '2026-11-15T09:00', '2026-11-15T10:00', 4000, 2000, 4000, b.n, '25409869', 'web', NULL, '2026-11-13T18:21', '2026-11-13T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-15T09:00'), (3, '2026-11-15T09:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-RRSLM9', 'confirmada', false, 'Selección Ingeniería', '933562576', '2026-11-15T14:00', '2026-11-15T16:00', 8000, 4000, 8000, b.n, '35237709', 'web', NULL, '2026-11-12T12:05', '2026-11-12T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-11-15T14:00'), (4, '2026-11-15T14:30'), (4, '2026-11-15T15:00'), (4, '2026-11-15T15:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-3AHVFC', 'confirmada', false, 'Los de Larapa', '907555580', '2026-11-15T20:00', '2026-11-15T21:30', 7500, 3750, 7500, b.n, '71544725', 'web', NULL, '2026-11-14T21:47', '2026-11-14T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-11-15T20:00'), (4, '2026-11-15T20:30'), (4, '2026-11-15T21:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-RDD2RY', 'confirmada', false, 'Los de Larapa', NULL, '2026-11-15T11:30', '2026-11-15T13:00', 6000, 3000, 6000, b.n, NULL, 'admin', NULL, '2026-11-11T21:47', '2026-11-11T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-11-15T11:30'), (2, '2026-11-15T12:00'), (2, '2026-11-15T12:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-JBE8Q5', 'confirmada', true, 'Oficina Contable Sur', '932494282', '2026-11-15T19:00', '2026-11-15T20:00', 10000, 5000, 10000, b.n, '63630811', 'web', NULL, '2026-11-13T15:33', '2026-11-13T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-15T19:00'), (4, '2026-11-15T19:00'), (3, '2026-11-15T19:30'), (4, '2026-11-15T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-C6NAQQ', 'confirmada', false, 'Los Pumas FC', '934463313', '2026-11-15T17:00', '2026-11-15T18:00', 5000, 2500, 5000, b.n, '40250800', 'web', NULL, '2026-11-12T15:33', '2026-11-12T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-11-15T17:00'), (2, '2026-11-15T17:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-J8LSB9', 'confirmada', false, 'Familia Quispe', '953725588', '2026-11-15T17:00', '2026-11-15T19:00', 10000, 5000, 10000, b.n, '63617325', 'web', NULL, '2026-11-14T18:21', '2026-11-14T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-15T17:00'), (1, '2026-11-15T17:30'), (1, '2026-11-15T18:00'), (1, '2026-11-15T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (SELECT NULL::int AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-L5JZTH', 'bloqueo', false, NULL, NULL, '2026-11-16T09:00', '2026-11-16T11:00', 0, 0, 0, NULL, NULL, 'admin', 'Mantenimiento del grass', '2026-11-12T09:12', NULL, NULL FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-16T09:00'), (3, '2026-11-16T09:30'), (3, '2026-11-16T10:00'), (3, '2026-11-16T10:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-PKTGCZ', 'confirmada', false, 'Deportivo Santiago', '969145068', '2026-11-16T20:30', '2026-11-16T21:30', 5000, 2500, 5000, b.n, '41776301', 'web', NULL, '2026-11-14T21:47', '2026-11-14T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-16T20:30'), (3, '2026-11-16T21:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-YEFHCS', 'confirmada', false, 'Los Cóndores', '979215800', '2026-11-16T18:30', '2026-11-16T20:00', 7500, 3750, 7500, b.n, '87350476', 'web', NULL, '2026-11-15T09:12', '2026-11-15T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-11-16T18:30'), (4, '2026-11-16T19:00'), (4, '2026-11-16T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-HGMYA8', 'confirmada', false, 'Promo 2015', '974673044', '2026-11-16T09:00', '2026-11-16T10:00', 3000, 1500, 3000, b.n, '96990528', 'web', NULL, '2026-11-13T21:47', '2026-11-13T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-11-16T09:00'), (2, '2026-11-16T09:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-AK9E9Z', 'confirmada', false, 'Real San Blas', '926679661', '2026-11-16T16:00', '2026-11-16T17:30', 6500, 3250, 6500, b.n, '14494427', 'web', NULL, '2026-11-13T12:05', '2026-11-13T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-11-16T16:00'), (4, '2026-11-16T16:30'), (4, '2026-11-16T17:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-2DTDFB', 'confirmada', false, 'Familia Quispe', NULL, '2026-11-17T15:00', '2026-11-17T17:00', 8000, 4000, 8000, b.n, NULL, 'admin', NULL, '2026-11-14T10:40', '2026-11-14T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-11-17T15:00'), (4, '2026-11-17T15:30'), (4, '2026-11-17T16:00'), (4, '2026-11-17T16:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-5GD8P2', 'confirmada', false, 'Equipo Los Andes', '910698678', '2026-11-17T20:00', '2026-11-17T21:30', 7500, 3750, 7500, b.n, '69027460', 'web', NULL, '2026-11-16T12:05', '2026-11-16T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-11-17T20:00'), (4, '2026-11-17T20:30'), (4, '2026-11-17T21:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-8B3LMW', 'confirmada', false, 'Oficina Contable Sur', '903888368', '2026-11-17T20:00', '2026-11-17T21:00', 5000, 2500, 5000, b.n, '41974379', 'web', NULL, '2026-11-13T12:05', '2026-11-13T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-11-17T20:00'), (2, '2026-11-17T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-76JLVC', 'confirmada', false, 'Deportivo Santiago', '945446312', '2026-11-17T16:00', '2026-11-17T17:00', 4000, 2000, 4000, b.n, NULL, 'admin', NULL, '2026-11-13T12:05', '2026-11-13T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-17T16:00'), (1, '2026-11-17T16:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-H223HL', 'confirmada', false, 'Inti Raymi FC', '998394989', '2026-11-17T14:00', '2026-11-17T15:30', 6000, 3000, 6000, b.n, '64530231', 'web', NULL, '2026-11-14T15:33', '2026-11-14T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-17T14:00'), (1, '2026-11-17T14:30'), (1, '2026-11-17T15:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-RRRVQV', 'confirmada', false, 'Los de Larapa', '948043680', '2026-11-18T18:30', '2026-11-18T19:30', 5000, 2500, 5000, b.n, '25045990', 'web', NULL, '2026-11-16T21:47', '2026-11-16T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-18T18:30'), (3, '2026-11-18T19:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-HBXVZU', 'confirmada', true, 'Los Cóndores', '995106589', '2026-11-18T20:00', '2026-11-18T22:00', 20000, 10000, 20000, b.n, NULL, 'admin', NULL, '2026-11-16T21:47', '2026-11-16T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-18T20:00'), (4, '2026-11-18T20:00'), (3, '2026-11-18T20:30'), (4, '2026-11-18T20:30'), (3, '2026-11-18T21:00'), (4, '2026-11-18T21:00'), (3, '2026-11-18T21:30'), (4, '2026-11-18T21:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-VZU9DH', 'confirmada', false, 'Equipo Los Andes', NULL, '2026-11-18T18:00', '2026-11-18T19:00', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-11-17T15:33', '2026-11-17T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-11-18T18:00'), (2, '2026-11-18T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-ST2RT5', 'confirmada', false, 'Equipo Los Andes', '986977001', '2026-11-18T18:00', '2026-11-18T19:00', 5000, 2500, 5000, b.n, '88756189', 'web', NULL, '2026-11-16T10:40', '2026-11-16T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-18T18:00'), (1, '2026-11-18T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (SELECT NULL::int AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-ALLTYC', 'bloqueo', false, NULL, NULL, '2026-11-19T09:00', '2026-11-19T11:00', 0, 0, 0, NULL, NULL, 'admin', 'Mantenimiento del grass', '2026-11-15T12:05', NULL, NULL FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-11-19T09:00'), (2, '2026-11-19T09:30'), (2, '2026-11-19T10:00'), (2, '2026-11-19T10:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-APFMAQ', 'confirmada', false, 'Familia Quispe', '988575208', '2026-11-19T10:00', '2026-11-19T11:00', 3000, 1500, 3000, b.n, '67166059', 'web', NULL, '2026-11-17T10:40', '2026-11-17T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-19T10:00'), (1, '2026-11-19T10:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-3CVE4B', 'confirmada', false, 'Los Pumas FC', '919238379', '2026-11-19T20:30', '2026-11-19T21:30', 5000, 2500, 5000, b.n, '77607668', 'web', NULL, '2026-11-17T12:05', '2026-11-17T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-11-19T20:30'), (4, '2026-11-19T21:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-4KQWJQ', 'confirmada', true, 'Los Veteranos', '921626889', '2026-11-19T18:00', '2026-11-19T19:30', 15000, 7500, 15000, b.n, '92914925', 'web', NULL, '2026-11-16T10:40', '2026-11-16T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-19T18:00'), (4, '2026-11-19T18:00'), (3, '2026-11-19T18:30'), (4, '2026-11-19T18:30'), (3, '2026-11-19T19:00'), (4, '2026-11-19T19:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-6TMRF9', 'confirmada', false, 'Selección Ingeniería', '982832539', '2026-11-19T20:00', '2026-11-19T21:30', 7500, 3750, 7500, b.n, '62717691', 'web', NULL, '2026-11-15T15:33', '2026-11-15T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-19T20:00'), (3, '2026-11-19T20:30'), (3, '2026-11-19T21:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-875NUQ', 'confirmada', false, 'Los Pumas FC', NULL, '2026-11-20T16:00', '2026-11-20T17:00', 4000, 2000, 4000, b.n, NULL, 'admin', NULL, '2026-11-19T21:47', '2026-11-19T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-20T16:00'), (1, '2026-11-20T16:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-86LY4L', 'confirmada', false, 'Los Cóndores', '995380806', '2026-11-20T20:00', '2026-11-20T21:00', 5000, 2500, 5000, b.n, '27852546', 'web', NULL, '2026-11-18T12:05', '2026-11-18T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-20T20:00'), (1, '2026-11-20T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-KR3RPY', 'confirmada', false, 'Inti Raymi FC', NULL, '2026-11-20T20:00', '2026-11-20T21:00', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-11-16T21:47', '2026-11-16T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-20T20:00'), (3, '2026-11-20T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-UHCDGD', 'confirmada', false, 'Selección Ingeniería', '916307449', '2026-11-20T19:00', '2026-11-20T21:00', 10000, 5000, 10000, b.n, '59194891', 'web', NULL, '2026-11-16T21:47', '2026-11-16T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-11-20T19:00'), (4, '2026-11-20T19:30'), (4, '2026-11-20T20:00'), (4, '2026-11-20T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-9YW6SJ', 'confirmada', false, 'Atlético Huancaro', NULL, '2026-11-20T19:00', '2026-11-20T20:00', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-11-16T18:21', '2026-11-16T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-20T19:00'), (3, '2026-11-20T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-TNWGT9', 'confirmada', false, 'Los Veteranos', '905644726', '2026-11-20T09:00', '2026-11-20T10:00', 3000, 1500, 3000, b.n, '33449139', 'web', NULL, '2026-11-17T18:21', '2026-11-17T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-20T09:00'), (3, '2026-11-20T09:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-AJ6GQ3', 'confirmada', false, 'Selección Ingeniería', '965278482', '2026-11-21T15:00', '2026-11-21T16:00', 4000, 2000, 4000, b.n, NULL, 'admin', NULL, '2026-11-19T09:12', '2026-11-19T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-21T15:00'), (1, '2026-11-21T15:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-3TSEW8', 'confirmada', false, 'Oficina Contable Sur', '990081894', '2026-11-21T17:00', '2026-11-21T18:00', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-11-18T10:40', '2026-11-18T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-21T17:00'), (1, '2026-11-21T17:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-NVTYHP', 'confirmada', true, 'Atlético Huancaro', '916873240', '2026-11-21T17:00', '2026-11-21T18:00', 10000, 5000, 10000, b.n, '92957057', 'web', NULL, '2026-11-18T21:47', '2026-11-18T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-21T17:00'), (4, '2026-11-21T17:00'), (3, '2026-11-21T17:30'), (4, '2026-11-21T17:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-5GNLAZ', 'confirmada', false, 'Colegio Ciencias Ex', '936203527', '2026-11-21T16:00', '2026-11-21T17:00', 4000, 2000, 4000, b.n, NULL, 'admin', NULL, '2026-11-18T21:47', '2026-11-18T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-11-21T16:00'), (4, '2026-11-21T16:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-97484L', 'confirmada', false, 'Los Halcones', '946196782', '2026-11-21T18:30', '2026-11-21T19:30', 5000, 2500, 5000, b.n, '61180399', 'web', NULL, '2026-11-19T21:47', '2026-11-19T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-11-21T18:30'), (2, '2026-11-21T19:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-2NHRFM', 'confirmada', true, 'Taller Mecánico Ccollana', '937061166', '2026-11-21T15:00', '2026-11-21T16:00', 8000, 4000, 8000, b.n, '28716110', 'web', NULL, '2026-11-20T21:47', '2026-11-20T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-21T15:00'), (4, '2026-11-21T15:00'), (3, '2026-11-21T15:30'), (4, '2026-11-21T15:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-NCGJL3', 'confirmada', false, 'Oficina Contable Sur', '951306438', '2026-11-21T20:30', '2026-11-21T21:30', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-11-17T15:33', '2026-11-17T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-11-21T20:30'), (4, '2026-11-21T21:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-57MJZZ', 'confirmada', false, 'Familia Quispe', '933665907', '2026-11-21T15:00', '2026-11-21T17:00', 8000, 4000, 8000, b.n, '40474539', 'web', NULL, '2026-11-17T09:12', '2026-11-17T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-11-21T15:00'), (2, '2026-11-21T15:30'), (2, '2026-11-21T16:00'), (2, '2026-11-21T16:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-KEY8VB', 'confirmada', false, 'Atlético Huancaro', '912565028', '2026-11-22T15:00', '2026-11-22T16:00', 4000, 2000, 4000, b.n, '89554267', 'web', NULL, '2026-11-21T21:47', '2026-11-21T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-22T15:00'), (3, '2026-11-22T15:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-BCS2F8', 'confirmada', false, 'Taller Mecánico Ccollana', '973613679', '2026-11-22T19:00', '2026-11-22T20:30', 7500, 3750, 7500, b.n, '71564109', 'web', NULL, '2026-11-18T21:47', '2026-11-18T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-22T19:00'), (1, '2026-11-22T19:30'), (1, '2026-11-22T20:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-64Q7QA', 'confirmada', true, 'Oficina Contable Sur', '958550167', '2026-11-22T18:30', '2026-11-22T19:30', 10000, 5000, 10000, b.n, '76784600', 'web', NULL, '2026-11-19T09:12', '2026-11-19T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-22T18:30'), (4, '2026-11-22T18:30'), (3, '2026-11-22T19:00'), (4, '2026-11-22T19:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-ABUQ55', 'confirmada', false, 'Equipo Los Andes', '944320013', '2026-11-22T20:30', '2026-11-22T21:30', 5000, 2500, 5000, b.n, '35204009', 'web', NULL, '2026-11-20T10:40', '2026-11-20T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-22T20:30'), (1, '2026-11-22T21:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-HAFWW2', 'confirmada', false, 'Barrio Wanchaq', '986606767', '2026-11-22T17:00', '2026-11-22T18:00', 5000, 2500, 5000, b.n, '62536631', 'web', NULL, '2026-11-20T10:40', '2026-11-20T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-11-22T17:00'), (4, '2026-11-22T17:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-YTA7G7', 'confirmada', false, 'Oficina Contable Sur', '987989103', '2026-11-22T10:00', '2026-11-22T11:00', 4000, 2000, 4000, b.n, '37607451', 'web', NULL, '2026-11-18T12:05', '2026-11-18T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-22T10:00'), (1, '2026-11-22T10:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-A47C8B', 'confirmada', false, 'Los Pumas FC', '975183680', '2026-11-22T10:00', '2026-11-22T11:00', 4000, 2000, 4000, b.n, '78786032', 'web', NULL, '2026-11-18T15:33', '2026-11-18T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-22T10:00'), (3, '2026-11-22T10:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-FAHDCH', 'confirmada', false, 'Juventud Tica Tica', '994040250', '2026-11-22T20:00', '2026-11-22T21:00', 5000, 2500, 5000, b.n, '79628900', 'web', NULL, '2026-11-18T15:33', '2026-11-18T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-11-22T20:00'), (2, '2026-11-22T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-7HCDHY', 'confirmada', false, 'Deportivo Santiago', '993760830', '2026-11-22T17:00', '2026-11-22T18:00', 5000, 2500, 5000, b.n, '72803365', 'web', NULL, '2026-11-21T18:21', '2026-11-21T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-11-22T17:00'), (2, '2026-11-22T17:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (SELECT NULL::int AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-S5JBKF', 'bloqueo', false, NULL, NULL, '2026-11-23T09:00', '2026-11-23T11:00', 0, 0, 0, NULL, NULL, 'admin', 'Mantenimiento del grass', '2026-11-19T09:12', NULL, NULL FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-11-23T09:00'), (4, '2026-11-23T09:30'), (4, '2026-11-23T10:00'), (4, '2026-11-23T10:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-A5RAGK', 'confirmada', false, 'Sporting Magisterio', '929364550', '2026-11-23T10:00', '2026-11-23T12:00', 6000, 3000, 6000, b.n, '21709633', 'web', NULL, '2026-11-19T21:47', '2026-11-19T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-11-23T10:00'), (2, '2026-11-23T10:30'), (2, '2026-11-23T11:00'), (2, '2026-11-23T11:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-A8GZF9', 'confirmada', false, 'Juventud Tica Tica', NULL, '2026-11-23T10:00', '2026-11-23T11:00', 3000, 1500, 3000, b.n, NULL, 'admin', NULL, '2026-11-22T12:05', '2026-11-22T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-23T10:00'), (1, '2026-11-23T10:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-7B8E9S', 'confirmada', false, 'Real San Blas', '972868660', '2026-11-23T18:30', '2026-11-23T19:30', 5000, 2500, 5000, b.n, '95172505', 'web', NULL, '2026-11-19T18:21', '2026-11-19T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-11-23T18:30'), (2, '2026-11-23T19:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-H3FVHM', 'confirmada', false, 'Real San Blas', NULL, '2026-11-23T20:00', '2026-11-23T22:00', 10000, 5000, 10000, b.n, NULL, 'admin', NULL, '2026-11-21T12:05', '2026-11-21T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-11-23T20:00'), (2, '2026-11-23T20:30'), (2, '2026-11-23T21:00'), (2, '2026-11-23T21:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-NF3ZSC', 'confirmada', true, 'Deportivo Santiago', '928285983', '2026-11-23T17:00', '2026-11-23T18:00', 10000, 5000, 10000, b.n, '87721522', 'web', NULL, '2026-11-19T12:05', '2026-11-19T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-23T17:00'), (4, '2026-11-23T17:00'), (3, '2026-11-23T17:30'), (4, '2026-11-23T17:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-V2ZEGJ', 'confirmada', false, 'Promo 2015', NULL, '2026-11-23T18:00', '2026-11-23T19:00', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-11-20T10:40', '2026-11-20T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-11-23T18:00'), (4, '2026-11-23T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-DA2YDG', 'confirmada', true, 'Equipo Los Andes', '991240265', '2026-11-23T19:00', '2026-11-23T20:00', 10000, 5000, 10000, b.n, '55668009', 'web', NULL, '2026-11-20T21:47', '2026-11-20T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-23T19:00'), (4, '2026-11-23T19:00'), (3, '2026-11-23T19:30'), (4, '2026-11-23T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-JMGSZJ', 'confirmada', false, 'Los Halcones', '969158530', '2026-11-24T15:00', '2026-11-24T16:00', 4000, 2000, 4000, b.n, '42793395', 'web', NULL, '2026-11-23T21:47', '2026-11-23T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-24T15:00'), (3, '2026-11-24T15:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-FTYNDX', 'confirmada', false, 'Deportivo Santiago', '901266956', '2026-11-24T10:00', '2026-11-24T11:30', 4500, 2250, 4500, b.n, NULL, 'admin', NULL, '2026-11-23T15:33', '2026-11-23T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-11-24T10:00'), (2, '2026-11-24T10:30'), (2, '2026-11-24T11:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-ADLVD5', 'confirmada', false, 'Taller Mecánico Ccollana', '994291567', '2026-11-24T15:00', '2026-11-24T17:00', 8000, 4000, 8000, b.n, '50439106', 'web', NULL, '2026-11-23T21:47', '2026-11-23T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-11-24T15:00'), (2, '2026-11-24T15:30'), (2, '2026-11-24T16:00'), (2, '2026-11-24T16:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-KJLZHX', 'confirmada', false, 'Barrio Wanchaq', '942397576', '2026-11-24T10:00', '2026-11-24T11:30', 4500, 2250, 4500, b.n, '96952714', 'web', NULL, '2026-11-23T21:47', '2026-11-23T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-24T10:00'), (3, '2026-11-24T10:30'), (3, '2026-11-24T11:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-U748EC', 'confirmada', false, 'Selección Ingeniería', '964296019', '2026-11-24T19:00', '2026-11-24T20:00', 5000, 2500, 5000, b.n, '50151778', 'web', NULL, '2026-11-22T21:47', '2026-11-22T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-24T19:00'), (1, '2026-11-24T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-345GD7', 'confirmada', false, 'Los Cóndores', '944134736', '2026-11-24T15:00', '2026-11-24T16:00', 4000, 2000, 4000, b.n, '79724322', 'web', NULL, '2026-11-23T21:47', '2026-11-23T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-24T15:00'), (1, '2026-11-24T15:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (SELECT NULL::int AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-NCPY59', 'bloqueo', false, NULL, NULL, '2026-11-25T09:00', '2026-11-25T11:00', 0, 0, 0, NULL, NULL, 'admin', 'Mantenimiento del grass', '2026-11-21T18:21', NULL, NULL FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-25T09:00'), (2, '2026-11-25T09:00'), (3, '2026-11-25T09:00'), (4, '2026-11-25T09:00'), (1, '2026-11-25T09:30'), (2, '2026-11-25T09:30'), (3, '2026-11-25T09:30'), (4, '2026-11-25T09:30'), (1, '2026-11-25T10:00'), (2, '2026-11-25T10:00'), (3, '2026-11-25T10:00'), (4, '2026-11-25T10:00'), (1, '2026-11-25T10:30'), (2, '2026-11-25T10:30'), (3, '2026-11-25T10:30'), (4, '2026-11-25T10:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-7X2A7A', 'confirmada', false, 'Oficina Contable Sur', '965280723', '2026-11-25T19:00', '2026-11-25T21:00', 10000, 5000, 10000, b.n, '69478949', 'web', NULL, '2026-11-21T18:21', '2026-11-21T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-11-25T19:00'), (4, '2026-11-25T19:30'), (4, '2026-11-25T20:00'), (4, '2026-11-25T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-XBUKY4', 'confirmada', false, 'Colegio Ciencias Ex', '914665031', '2026-11-25T19:00', '2026-11-25T20:00', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-11-22T21:47', '2026-11-22T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-25T19:00'), (1, '2026-11-25T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-5V2JLB', 'confirmada', true, 'Oficina Contable Sur', '959730255', '2026-11-25T15:00', '2026-11-25T16:00', 8000, 4000, 8000, b.n, '51876846', 'web', NULL, '2026-11-24T21:47', '2026-11-24T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-25T15:00'), (4, '2026-11-25T15:00'), (3, '2026-11-25T15:30'), (4, '2026-11-25T15:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-WFCYRW', 'confirmada', false, 'Barrio Wanchaq', '978088381', '2026-11-26T18:00', '2026-11-26T19:00', 5000, 2500, 5000, b.n, '72204020', 'web', NULL, '2026-11-24T21:47', '2026-11-24T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-26T18:00'), (1, '2026-11-26T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-M4V7R9', 'confirmada', false, 'Inti Raymi FC', '959039092', '2026-11-26T11:30', '2026-11-26T12:30', 3000, 1500, 3000, b.n, '49129244', 'web', NULL, '2026-11-25T21:47', '2026-11-25T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-11-26T11:30'), (4, '2026-11-26T12:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-T7SBQT', 'confirmada', true, 'Familia Quispe', NULL, '2026-11-26T19:00', '2026-11-26T20:30', 15000, 7500, 15000, b.n, NULL, 'admin', NULL, '2026-11-24T12:05', '2026-11-24T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-26T19:00'), (4, '2026-11-26T19:00'), (3, '2026-11-26T19:30'), (4, '2026-11-26T19:30'), (3, '2026-11-26T20:00'), (4, '2026-11-26T20:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-KGYEQZ', 'confirmada', true, 'Barrio Wanchaq', '995649757', '2026-11-26T17:00', '2026-11-26T18:30', 15000, 7500, 15000, b.n, '21633341', 'web', NULL, '2026-11-22T15:33', '2026-11-22T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-26T17:00'), (4, '2026-11-26T17:00'), (3, '2026-11-26T17:30'), (4, '2026-11-26T17:30'), (3, '2026-11-26T18:00'), (4, '2026-11-26T18:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-AW89GT', 'confirmada', true, 'Sporting Magisterio', '923162031', '2026-11-27T17:00', '2026-11-27T18:00', 10000, 5000, 10000, b.n, '14815404', 'web', NULL, '2026-11-23T12:05', '2026-11-23T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-27T17:00'), (4, '2026-11-27T17:00'), (3, '2026-11-27T17:30'), (4, '2026-11-27T17:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-9DEFT3', 'confirmada', false, 'Deportivo Santiago', '993037611', '2026-11-27T17:00', '2026-11-27T18:00', 5000, 2500, 5000, b.n, '71618773', 'web', NULL, '2026-11-25T12:05', '2026-11-25T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-11-27T17:00'), (2, '2026-11-27T17:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-44L8EG', 'confirmada', false, 'Familia Quispe', '931640148', '2026-11-27T18:30', '2026-11-27T19:30', 5000, 2500, 5000, b.n, '56579713', 'web', NULL, '2026-11-23T10:40', '2026-11-23T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-27T18:30'), (1, '2026-11-27T19:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-GECDLP', 'confirmada', false, 'Real San Blas', '971560281', '2026-11-27T14:00', '2026-11-27T15:00', 4000, 2000, 4000, b.n, '89585925', 'web', NULL, '2026-11-26T10:40', '2026-11-26T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-11-27T14:00'), (4, '2026-11-27T14:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-LUAAUH', 'confirmada', false, 'Sporting Magisterio', '934854888', '2026-11-28T20:00', '2026-11-28T22:00', 10000, 5000, 10000, b.n, '83444804', 'web', NULL, '2026-11-27T21:47', '2026-11-27T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-28T20:00'), (1, '2026-11-28T20:30'), (1, '2026-11-28T21:00'), (1, '2026-11-28T21:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-JJZTR7', 'confirmada', false, 'Amigos del Viernes', NULL, '2026-11-28T20:30', '2026-11-28T21:30', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-11-26T12:05', '2026-11-26T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-11-28T20:30'), (2, '2026-11-28T21:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-SQMWTS', 'confirmada', false, 'Los Halcones', '982675266', '2026-11-28T15:00', '2026-11-28T16:30', 6000, 3000, 6000, b.n, '17939252', 'web', NULL, '2026-11-27T15:33', '2026-11-27T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-11-28T15:00'), (4, '2026-11-28T15:30'), (4, '2026-11-28T16:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-492PPH', 'confirmada', false, 'Atlético Huancaro', '989044928', '2026-11-28T14:00', '2026-11-28T15:30', 6000, 3000, 6000, b.n, '51090476', 'web', NULL, '2026-11-26T15:33', '2026-11-26T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-28T14:00'), (3, '2026-11-28T14:30'), (3, '2026-11-28T15:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-Q29N6B', 'confirmada', false, 'Selección Ingeniería', '925108683', '2026-11-28T20:30', '2026-11-28T21:30', 5000, 2500, 5000, b.n, '93671970', 'web', NULL, '2026-11-26T12:05', '2026-11-26T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-28T20:30'), (3, '2026-11-28T21:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-J3B6AY', 'confirmada', false, 'Real San Blas', NULL, '2026-11-28T14:00', '2026-11-28T15:30', 6000, 3000, 6000, b.n, NULL, 'admin', NULL, '2026-11-24T15:33', '2026-11-24T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-28T14:00'), (1, '2026-11-28T14:30'), (1, '2026-11-28T15:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-4WLJ85', 'confirmada', false, 'Colegio Ciencias Ex', '975526273', '2026-11-28T17:00', '2026-11-28T18:00', 5000, 2500, 5000, b.n, '37046011', 'web', NULL, '2026-11-25T15:33', '2026-11-25T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-11-28T17:00'), (2, '2026-11-28T17:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-BC3D5W', 'confirmada', false, 'Real San Blas', '914150276', '2026-11-28T11:30', '2026-11-28T12:30', 4000, 2000, 4000, b.n, '53057677', 'web', NULL, '2026-11-24T10:40', '2026-11-24T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-28T11:30'), (1, '2026-11-28T12:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-ZUWNLT', 'confirmada', false, 'Sporting Magisterio', '991456174', '2026-11-28T19:00', '2026-11-28T20:00', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-11-24T15:33', '2026-11-24T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-28T19:00'), (3, '2026-11-28T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-MRT4KW', 'confirmada', true, 'Promo 2015', NULL, '2026-11-29T17:00', '2026-11-29T18:00', 10000, 5000, 10000, b.n, NULL, 'admin', NULL, '2026-11-28T15:33', '2026-11-28T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-29T17:00'), (4, '2026-11-29T17:00'), (3, '2026-11-29T17:30'), (4, '2026-11-29T17:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-FHU52C', 'confirmada', true, 'Taller Mecánico Ccollana', '940323972', '2026-11-29T20:00', '2026-11-29T21:00', 10000, 5000, 10000, b.n, NULL, 'admin', NULL, '2026-11-28T12:05', '2026-11-28T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-29T20:00'), (4, '2026-11-29T20:00'), (3, '2026-11-29T20:30'), (4, '2026-11-29T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-3UZ3C3', 'confirmada', false, 'Taller Mecánico Ccollana', '910375869', '2026-11-29T19:00', '2026-11-29T20:00', 5000, 2500, 5000, b.n, '31726442', 'web', NULL, '2026-11-27T10:40', '2026-11-27T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-11-29T19:00'), (2, '2026-11-29T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-H49ZM2', 'confirmada', false, 'Sporting Magisterio', '932549846', '2026-11-29T15:00', '2026-11-29T16:30', 6000, 3000, 6000, b.n, NULL, 'admin', NULL, '2026-11-26T12:05', '2026-11-26T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-11-29T15:00'), (4, '2026-11-29T15:30'), (4, '2026-11-29T16:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-BU5F9Y', 'confirmada', false, 'Colegio Ciencias Ex', '911929357', '2026-11-29T14:00', '2026-11-29T15:00', 4000, 2000, 4000, b.n, '72788143', 'web', NULL, '2026-11-26T15:33', '2026-11-26T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-29T14:00'), (3, '2026-11-29T14:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-ADHJFU', 'confirmada', false, 'Amigos del Viernes', '972751808', '2026-11-29T20:30', '2026-11-29T21:30', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-11-28T18:21', '2026-11-28T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-29T20:30'), (1, '2026-11-29T21:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-7KZE45', 'confirmada', false, 'Promo 2015', '955948376', '2026-11-29T19:00', '2026-11-29T20:00', 5000, 2500, 5000, b.n, '75190316', 'web', NULL, '2026-11-27T12:05', '2026-11-27T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-29T19:00'), (1, '2026-11-29T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-RNL99W', 'confirmada', false, 'Los Veteranos', '976292383', '2026-11-29T20:30', '2026-11-29T21:30', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-11-26T10:40', '2026-11-26T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-11-29T20:30'), (2, '2026-11-29T21:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-2KLE5Z', 'confirmada', true, 'Familia Quispe', '903283536', '2026-11-30T19:00', '2026-11-30T20:00', 10000, 5000, 10000, b.n, '21361657', 'web', NULL, '2026-11-27T09:12', '2026-11-27T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-30T19:00'), (4, '2026-11-30T19:00'), (3, '2026-11-30T19:30'), (4, '2026-11-30T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-7GFLJC', 'confirmada', false, 'Los de Larapa', '953915941', '2026-11-30T19:00', '2026-11-30T20:00', 5000, 2500, 5000, b.n, '38169899', 'web', NULL, '2026-11-26T15:33', '2026-11-26T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-11-30T19:00'), (1, '2026-11-30T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-MTF4XX', 'confirmada', false, 'Los Pumas FC', '913454058', '2026-11-30T09:00', '2026-11-30T10:00', 3000, 1500, 3000, b.n, '60229271', 'web', NULL, '2026-11-28T12:05', '2026-11-28T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-30T09:00'), (3, '2026-11-30T09:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-6QRZGR', 'confirmada', false, 'Selección Ingeniería', '965669453', '2026-11-30T20:00', '2026-11-30T22:00', 10000, 5000, 10000, b.n, '77768960', 'web', NULL, '2026-11-28T10:40', '2026-11-28T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-11-30T20:00'), (2, '2026-11-30T20:30'), (2, '2026-11-30T21:00'), (2, '2026-11-30T21:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-WYAVDN', 'confirmada', true, 'Equipo Los Andes', '931592121', '2026-11-30T18:00', '2026-11-30T19:00', 10000, 5000, 10000, b.n, '36254137', 'web', NULL, '2026-11-28T15:33', '2026-11-28T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-30T18:00'), (4, '2026-11-30T18:00'), (3, '2026-11-30T18:30'), (4, '2026-11-30T18:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-CDBPCM', 'confirmada', false, 'Selección Ingeniería', '944493436', '2026-11-30T20:30', '2026-11-30T22:00', 7500, 3750, 7500, b.n, '33383326', 'web', NULL, '2026-11-27T09:12', '2026-11-27T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-30T20:30'), (3, '2026-11-30T21:00'), (3, '2026-11-30T21:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-JPADER', 'confirmada', true, 'Barrio Wanchaq', NULL, '2026-11-30T14:00', '2026-11-30T15:30', 12000, 6000, 12000, b.n, NULL, 'admin', NULL, '2026-11-28T09:12', '2026-11-28T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-11-30T14:00'), (4, '2026-11-30T14:00'), (3, '2026-11-30T14:30'), (4, '2026-11-30T14:30'), (3, '2026-11-30T15:00'), (4, '2026-11-30T15:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-DWVHQV', 'confirmada', false, 'Los Cóndores', '947434663', '2026-12-01T17:00', '2026-12-01T18:00', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-11-30T12:05', '2026-11-30T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-12-01T17:00'), (1, '2026-12-01T17:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-2JBG9C', 'confirmada', false, 'Selección Ingeniería', '923455667', '2026-12-01T14:00', '2026-12-01T15:00', 4000, 2000, 4000, b.n, '66868197', 'web', NULL, '2026-11-27T10:40', '2026-11-27T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-12-01T14:00'), (2, '2026-12-01T14:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-HQGMZX', 'confirmada', false, 'Los Cóndores', NULL, '2026-12-01T19:00', '2026-12-01T20:30', 7500, 3750, 7500, b.n, NULL, 'admin', NULL, '2026-11-29T09:12', '2026-11-29T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-12-01T19:00'), (1, '2026-12-01T19:30'), (1, '2026-12-01T20:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-QCPKWD', 'confirmada', false, 'Inti Raymi FC', '976211488', '2026-12-01T19:00', '2026-12-01T20:00', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-11-30T18:21', '2026-11-30T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-12-01T19:00'), (2, '2026-12-01T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-KAJRBP', 'confirmada', false, 'Familia Quispe', NULL, '2026-12-01T20:30', '2026-12-01T21:30', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-11-29T10:40', '2026-11-29T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-12-01T20:30'), (4, '2026-12-01T21:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-RN5BM6', 'confirmada', false, 'Taller Mecánico Ccollana', '963099741', '2026-12-01T19:00', '2026-12-01T20:00', 5000, 2500, 5000, b.n, '83479973', 'web', NULL, '2026-11-28T09:12', '2026-11-28T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-12-01T19:00'), (4, '2026-12-01T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-FKGAG6', 'confirmada', false, 'Selección Ingeniería', '974694871', '2026-12-02T20:00', '2026-12-02T22:00', 10000, 5000, 10000, b.n, '70924381', 'web', NULL, '2026-11-29T15:33', '2026-11-29T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-12-02T20:00'), (3, '2026-12-02T20:30'), (3, '2026-12-02T21:00'), (3, '2026-12-02T21:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-AHP6NB', 'confirmada', false, 'Colegio Ciencias Ex', '980575609', '2026-12-02T20:00', '2026-12-02T21:00', 5000, 2500, 5000, b.n, '41730961', 'web', NULL, '2026-12-01T15:33', '2026-12-01T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-12-02T20:00'), (2, '2026-12-02T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-NP64R3', 'confirmada', false, 'Taller Mecánico Ccollana', '922157621', '2026-12-02T18:00', '2026-12-02T19:30', 7500, 3750, 7500, b.n, '90833584', 'web', NULL, '2026-11-30T10:40', '2026-11-30T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-12-02T18:00'), (4, '2026-12-02T18:30'), (4, '2026-12-02T19:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-V8EWVE', 'confirmada', false, 'Familia Quispe', '902218794', '2026-12-02T17:00', '2026-12-02T18:30', 7500, 3750, 7500, b.n, NULL, 'admin', NULL, '2026-12-01T21:47', '2026-12-01T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-12-02T17:00'), (2, '2026-12-02T17:30'), (2, '2026-12-02T18:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-7895C4', 'confirmada', false, 'Juventud Tica Tica', '963436222', '2026-12-02T10:00', '2026-12-02T11:00', 3000, 1500, 3000, b.n, '51878079', 'web', NULL, '2026-12-01T09:12', '2026-12-01T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-12-02T10:00'), (3, '2026-12-02T10:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-YW537F', 'confirmada', false, 'Barrio Wanchaq', '929351247', '2026-12-03T09:00', '2026-12-03T10:00', 3000, 1500, 3000, b.n, '63124330', 'web', NULL, '2026-12-01T12:05', '2026-12-01T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-12-03T09:00'), (2, '2026-12-03T09:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-YCXXAR', 'confirmada', false, 'Inti Raymi FC', '970291459', '2026-12-03T18:30', '2026-12-03T20:00', 7500, 3750, 7500, b.n, NULL, 'admin', NULL, '2026-12-02T09:12', '2026-12-02T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-12-03T18:30'), (2, '2026-12-03T19:00'), (2, '2026-12-03T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-SA4MHS', 'confirmada', false, 'Los Cóndores', '990053689', '2026-12-03T20:00', '2026-12-03T21:00', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-12-02T15:33', '2026-12-02T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-12-03T20:00'), (4, '2026-12-03T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-ZHLYFB', 'confirmada', false, 'Sporting Magisterio', '969549083', '2026-12-03T15:00', '2026-12-03T17:00', 8000, 4000, 8000, b.n, NULL, 'admin', NULL, '2026-12-01T18:21', '2026-12-01T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-12-03T15:00'), (4, '2026-12-03T15:30'), (4, '2026-12-03T16:00'), (4, '2026-12-03T16:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-SGSJGB', 'confirmada', false, 'Inti Raymi FC', '907660007', '2026-12-03T20:00', '2026-12-03T21:30', 7500, 3750, 7500, b.n, '34723618', 'web', NULL, '2026-12-01T09:12', '2026-12-01T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-12-03T20:00'), (3, '2026-12-03T20:30'), (3, '2026-12-03T21:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-BHT7NP', 'confirmada', false, 'Sporting Magisterio', '972164821', '2026-12-03T17:00', '2026-12-03T18:30', 7500, 3750, 7500, b.n, '24061899', 'web', NULL, '2026-12-01T15:33', '2026-12-01T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-12-03T17:00'), (3, '2026-12-03T17:30'), (3, '2026-12-03T18:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-B9D5GZ', 'confirmada', false, 'Los Halcones', '990291500', '2026-12-04T17:00', '2026-12-04T18:30', 7500, 3750, 7500, b.n, '50453118', 'web', NULL, '2026-12-01T21:47', '2026-12-01T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-12-04T17:00'), (3, '2026-12-04T17:30'), (3, '2026-12-04T18:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-EGLRXE', 'confirmada', false, 'Deportivo Santiago', '934526279', '2026-12-04T11:30', '2026-12-04T13:30', 6000, 3000, 6000, b.n, '61446109', 'web', NULL, '2026-12-02T09:12', '2026-12-02T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-12-04T11:30'), (3, '2026-12-04T12:00'), (3, '2026-12-04T12:30'), (3, '2026-12-04T13:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-HP9BXD', 'confirmada', false, 'Colegio Ciencias Ex', '948934817', '2026-12-04T19:00', '2026-12-04T20:30', 7500, 3750, 7500, b.n, '25707509', 'web', NULL, '2026-12-03T12:05', '2026-12-03T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-12-04T19:00'), (1, '2026-12-04T19:30'), (1, '2026-12-04T20:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-4V6ZGJ', 'confirmada', false, 'Amigos del Viernes', '928460097', '2026-12-04T19:00', '2026-12-04T20:00', 5000, 2500, 5000, b.n, '63099390', 'web', NULL, '2026-12-03T10:40', '2026-12-03T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-12-04T19:00'), (3, '2026-12-04T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-CAGTP3', 'confirmada', false, 'Familia Quispe', '982823896', '2026-12-04T09:00', '2026-12-04T11:00', 6000, 3000, 6000, b.n, '42956881', 'web', NULL, '2026-11-30T10:40', '2026-11-30T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-12-04T09:00'), (1, '2026-12-04T09:30'), (1, '2026-12-04T10:00'), (1, '2026-12-04T10:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-3W34TC', 'confirmada', false, 'Amigos del Viernes', '933742856', '2026-12-04T14:00', '2026-12-04T15:30', 6000, 3000, 6000, b.n, '87931131', 'web', NULL, '2026-12-03T09:12', '2026-12-03T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-12-04T14:00'), (4, '2026-12-04T14:30'), (4, '2026-12-04T15:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-JW5WM4', 'confirmada', false, 'Los de Larapa', '949690961', '2026-12-05T14:00', '2026-12-05T16:00', 8000, 4000, 8000, b.n, '34022249', 'web', NULL, '2026-12-02T09:12', '2026-12-02T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-12-05T14:00'), (3, '2026-12-05T14:30'), (3, '2026-12-05T15:00'), (3, '2026-12-05T15:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-CNREPL', 'confirmada', false, 'Amigos del Viernes', NULL, '2026-12-05T18:00', '2026-12-05T20:00', 10000, 5000, 10000, b.n, NULL, 'admin', NULL, '2026-12-02T09:12', '2026-12-02T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-12-05T18:00'), (3, '2026-12-05T18:30'), (3, '2026-12-05T19:00'), (3, '2026-12-05T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-KLYJK2', 'confirmada', false, 'Taller Mecánico Ccollana', '915028595', '2026-12-05T20:00', '2026-12-05T21:00', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-12-04T18:21', '2026-12-04T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-12-05T20:00'), (2, '2026-12-05T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-NGEN4H', 'confirmada', false, 'Barrio Wanchaq', NULL, '2026-12-05T19:00', '2026-12-05T20:00', 5000, 2500, 5000, b.n, NULL, 'admin', NULL, '2026-12-02T15:33', '2026-12-02T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-12-05T19:00'), (2, '2026-12-05T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-BBWNKH', 'confirmada', false, 'Los Veteranos', '965875005', '2026-12-05T20:00', '2026-12-05T21:00', 5000, 2500, 5000, b.n, '80866407', 'web', NULL, '2026-12-01T12:05', '2026-12-01T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-12-05T20:00'), (1, '2026-12-05T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-CKKPUH', 'confirmada', false, 'Atlético Huancaro', '927034866', '2026-12-05T14:00', '2026-12-05T15:00', 4000, 2000, 4000, b.n, '74088111', 'web', NULL, '2026-12-03T21:47', '2026-12-03T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-12-05T14:00'), (2, '2026-12-05T14:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-8PX6VY', 'confirmada', false, 'Amigos del Viernes', '912637269', '2026-12-05T18:30', '2026-12-05T19:30', 5000, 2500, 5000, b.n, '50520487', 'web', NULL, '2026-12-03T18:21', '2026-12-03T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-12-05T18:30'), (1, '2026-12-05T19:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-ZSBTW6', 'confirmada', true, 'Inti Raymi FC', '957906317', '2026-12-05T20:00', '2026-12-05T21:30', 15000, 7500, 15000, b.n, '78189627', 'web', NULL, '2026-12-02T21:47', '2026-12-02T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-12-05T20:00'), (4, '2026-12-05T20:00'), (3, '2026-12-05T20:30'), (4, '2026-12-05T20:30'), (3, '2026-12-05T21:00'), (4, '2026-12-05T21:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-EW3QES', 'confirmada', false, 'Los Halcones', '905271637', '2026-12-06T20:30', '2026-12-06T21:30', 5000, 2500, 5000, b.n, '82767656', 'web', NULL, '2026-12-02T21:47', '2026-12-02T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-12-06T20:30'), (1, '2026-12-06T21:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-67EVB8', 'confirmada', false, 'Promo 2015', '931094765', '2026-12-06T17:00', '2026-12-06T18:00', 5000, 2500, 5000, b.n, '54087211', 'web', NULL, '2026-12-02T09:12', '2026-12-02T10:12', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-12-06T17:00'), (2, '2026-12-06T17:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-TG88G3', 'confirmada', false, 'Barrio Wanchaq', '941248026', '2026-12-06T09:00', '2026-12-06T10:00', 4000, 2000, 4000, b.n, '62301508', 'web', NULL, '2026-12-05T21:47', '2026-12-05T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-12-06T09:00'), (1, '2026-12-06T09:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-PJNPHQ', 'confirmada', false, 'Los Halcones', '966807544', '2026-12-06T18:30', '2026-12-06T20:30', 10000, 5000, 10000, b.n, NULL, 'admin', NULL, '2026-12-04T12:05', '2026-12-04T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-12-06T18:30'), (1, '2026-12-06T19:00'), (1, '2026-12-06T19:30'), (1, '2026-12-06T20:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-BQ3DTF', 'confirmada', false, 'Los Cóndores', '961958479', '2026-12-06T14:00', '2026-12-06T15:30', 6000, 3000, 6000, b.n, '15423533', 'web', NULL, '2026-12-03T12:05', '2026-12-03T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-12-06T14:00'), (3, '2026-12-06T14:30'), (3, '2026-12-06T15:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-K79NBV', 'confirmada', false, 'Sporting Magisterio', '925345945', '2026-12-06T09:00', '2026-12-06T10:00', 4000, 2000, 4000, b.n, '11615977', 'web', NULL, '2026-12-02T12:05', '2026-12-02T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-12-06T09:00'), (3, '2026-12-06T09:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-P6XRBQ', 'confirmada', true, 'Equipo Los Andes', '976211443', '2026-12-06T18:00', '2026-12-06T19:30', 15000, 7500, 15000, b.n, '94273268', 'web', NULL, '2026-12-05T12:05', '2026-12-05T13:05', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-12-06T18:00'), (4, '2026-12-06T18:00'), (3, '2026-12-06T18:30'), (4, '2026-12-06T18:30'), (3, '2026-12-06T19:00'), (4, '2026-12-06T19:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-Q3JXM6', 'confirmada', false, 'Los Halcones', '981864082', '2026-12-06T09:00', '2026-12-06T10:30', 6000, 3000, 6000, b.n, '12140842', 'web', NULL, '2026-12-03T15:33', '2026-12-03T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-12-06T09:00'), (4, '2026-12-06T09:30'), (4, '2026-12-06T10:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-X7YETE', 'confirmada', true, 'Real San Blas', '907758045', '2026-12-07T20:30', '2026-12-07T21:30', 10000, 5000, 10000, b.n, NULL, 'admin', NULL, '2026-12-05T15:33', '2026-12-05T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-12-07T20:30'), (4, '2026-12-07T20:30'), (3, '2026-12-07T21:00'), (4, '2026-12-07T21:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-88A9QM', 'confirmada', false, 'Deportivo Santiago', '955947157', '2026-12-07T18:00', '2026-12-07T20:00', 10000, 5000, 10000, b.n, '83048191', 'web', NULL, '2026-12-05T10:40', '2026-12-05T11:40', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-12-07T18:00'), (1, '2026-12-07T18:30'), (1, '2026-12-07T19:00'), (1, '2026-12-07T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-93NQS5', 'confirmada', false, 'Selección Ingeniería', '962008857', '2026-12-07T09:00', '2026-12-07T10:00', 3000, 1500, 3000, b.n, '34153442', 'web', NULL, '2026-12-06T18:21', '2026-12-06T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-12-07T09:00'), (4, '2026-12-07T09:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-QZ872H', 'confirmada', false, 'Selección Ingeniería', '941160333', '2026-12-07T18:30', '2026-12-07T19:30', 5000, 2500, 5000, b.n, '34814671', 'web', NULL, '2026-12-06T21:47', '2026-12-06T22:47', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-12-07T18:30'), (3, '2026-12-07T19:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-U5JTAG', 'confirmada', false, 'Los Halcones', '928302645', '2026-12-07T11:30', '2026-12-07T13:30', 6000, 3000, 6000, b.n, '86808659', 'web', NULL, '2026-12-05T18:21', '2026-12-05T19:21', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-12-07T11:30'), (3, '2026-12-07T12:00'), (3, '2026-12-07T12:30'), (3, '2026-12-07T13:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (SELECT NULL::int AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-3Q4MR9', 'bloqueo', false, NULL, NULL, '2026-12-08T09:00', '2026-12-08T11:00', 0, 0, 0, NULL, NULL, 'admin', 'Mantenimiento del grass', '2026-12-07T15:33', NULL, NULL FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-12-08T09:00'), (2, '2026-12-08T09:30'), (2, '2026-12-08T10:00'), (2, '2026-12-08T10:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (SELECT NULL::int AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-HHSCPC', 'pendiente', false, 'Real San Blas', '910304644', '2026-12-08T20:00', '2026-12-08T21:00', 5000, 2500, 0, NULL, NULL, 'web', NULL, to_char(now() AT TIME ZONE 'America/Lima', 'YYYY-MM-DD"T"HH24:MI'), NULL, NULL FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-12-08T20:00'), (1, '2026-12-08T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (SELECT NULL::int AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-447TEE', 'por_verificar', false, 'Los de Larapa', '993964779', '2026-12-08T20:00', '2026-12-08T21:00', 5000, 2500, 0, NULL, '42007261', 'web', NULL, to_char(now() AT TIME ZONE 'America/Lima', 'YYYY-MM-DD"T"HH24:MI'), NULL, NULL FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-12-08T20:00'), (2, '2026-12-08T20:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (SELECT NULL::int AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-PLR2SF', 'pendiente', false, 'Familia Quispe', '931009602', '2026-12-08T21:00', '2026-12-08T22:00', 5000, 2500, 0, NULL, NULL, 'web', NULL, to_char(now() AT TIME ZONE 'America/Lima', 'YYYY-MM-DD"T"HH24:MI'), NULL, NULL FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (3, '2026-12-08T21:00'), (3, '2026-12-08T21:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (SELECT NULL::int AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-LDHAXA', 'por_verificar', false, 'Los Cóndores', '921755278', '2026-12-08T19:00', '2026-12-08T20:00', 5000, 2500, 0, NULL, '58741029', 'web', NULL, to_char(now() AT TIME ZONE 'America/Lima', 'YYYY-MM-DD"T"HH24:MI'), NULL, NULL FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-12-08T19:00'), (4, '2026-12-08T19:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-L6PMF3', 'confirmada', false, 'Los Pumas FC', '948029482', '2026-12-08T09:00', '2026-12-08T10:00', 3000, 1500, 1500, b.n, '98969955', 'web', NULL, '2026-12-06T15:33', '2026-12-06T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (4, '2026-12-08T09:00'), (4, '2026-12-08T09:30')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-CZMG9F', 'confirmada', false, 'Los de Larapa', '942814731', '2026-12-08T11:30', '2026-12-08T12:30', 3000, 1500, 1500, b.n, '35980176', 'web', NULL, '2026-12-05T15:33', '2026-12-05T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (1, '2026-12-08T11:30'), (1, '2026-12-08T12:00')) AS v(n, b) ON k.numero = v.n;

WITH a AS (SELECT id FROM complejos WHERE slug = 'arena11'),
b AS (UPDATE complejos SET siguiente_boleta = siguiente_boleta + 1 WHERE slug = 'arena11' RETURNING siguiente_boleta - 1 AS n),
r AS (INSERT INTO reservas (complejo_id, codigo, estado, es_grande, cliente_nombre, cliente_telefono, inicio, fin, total, adelanto, pagado, numero_boleta, numero_operacion, origen, nota, creada_en, confirmada_en, confirmada_por)
  SELECT a.id, 'AR-EMRVFE', 'confirmada', false, 'Atlético Huancaro', '975696194', '2026-12-08T11:30', '2026-12-08T12:30', 3000, 1500, 1500, b.n, '61460614', 'web', NULL, '2026-12-07T15:33', '2026-12-07T16:33', 'toko' FROM a, b RETURNING id, complejo_id)
INSERT INTO reserva_bloques (reserva_id, cancha_id, inicio, activa)
  SELECT r.id, k.id, v.b, true FROM r JOIN canchas k ON k.complejo_id = r.complejo_id
  JOIN (VALUES (2, '2026-12-08T11:30'), (2, '2026-12-08T12:00')) AS v(n, b) ON k.numero = v.n;

COMMIT;
