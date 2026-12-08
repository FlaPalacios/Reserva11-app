-- El registro pasa a guardar el usuario de la cuenta; las líneas viejas lo toman de su admin.
ALTER TABLE "registros" ADD COLUMN "usuario" text;--> statement-breakpoint
UPDATE "registros" SET "usuario" = a."usuario" FROM "admins" a WHERE a."id" = "registros"."admin_id";--> statement-breakpoint
ALTER TABLE "registros" ALTER COLUMN "usuario" SET NOT NULL;--> statement-breakpoint
ALTER TABLE "reservas" ADD COLUMN "confirmada_por" text;--> statement-breakpoint
-- Las confirmadas de antes: quien figura en el registro como el último que confirmó su pago, o
-- quien la anotó a mano. Las que no tienen línea en el registro quedan sin dato.
UPDATE "reservas" SET "confirmada_por" = (
	SELECT g."usuario" FROM "registros" g
	-- La de "anotó a mano" no guarda el id de la reserva, solo su código en el detalle.
	WHERE (g."reserva_id" = "reservas"."id" AND g."accion" = 'confirmar')
		OR (g."complejo_id" = "reservas"."complejo_id" AND g."accion" = 'reserva_mano'
			AND g."detalle" LIKE 'Anotó a mano la reserva ' || "reservas"."codigo" || ' %')
	ORDER BY g."creado_en" DESC LIMIT 1
) WHERE "estado" = 'confirmada';--> statement-breakpoint
-- Tres tamaños: la media grande (7 por lado) cae en mediana, y como tamaño de dos canchas juntas
-- pasa a grande, que es como el jugador ya la llamaba.
UPDATE "canchas" SET "tamano" = 'mediana' WHERE "tamano" = 'media_grande';--> statement-breakpoint
UPDATE "canchas" SET "tamano_grande" = 'grande' WHERE "tamano_grande" = 'media_grande';
