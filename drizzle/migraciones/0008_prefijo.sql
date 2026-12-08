ALTER TABLE "complejos" ADD COLUMN "prefijo" text;--> statement-breakpoint
-- Las canchas que ya existían: la de muestra (id 1) es AR. Cualquier otra recibe Z más una letra
-- por su id; hoy no hay otras, y el super puede corregirlo en la base antes de que tenga reservas.
UPDATE "complejos" SET "prefijo" = CASE WHEN "id" = 1 THEN 'AR' ELSE 'Z' || chr(65 + ("id" % 26)) END;--> statement-breakpoint
ALTER TABLE "complejos" ALTER COLUMN "prefijo" SET NOT NULL;--> statement-breakpoint
ALTER TABLE "complejos" ADD CONSTRAINT "complejos_prefijo_unique" UNIQUE("prefijo");--> statement-breakpoint
ALTER TABLE "complejos" ADD CONSTRAINT "ck_complejos_prefijo" CHECK ("complejos"."prefijo" ~ '^[A-Z]{2,3}$');
