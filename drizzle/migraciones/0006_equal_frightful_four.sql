CREATE TABLE "registros" (
	"id" serial PRIMARY KEY NOT NULL,
	"complejo_id" integer NOT NULL,
	"admin_id" integer NOT NULL,
	"quien" text NOT NULL,
	"rol" text NOT NULL,
	"accion" text NOT NULL,
	"detalle" text NOT NULL,
	"reserva_id" integer,
	"creado_en" text NOT NULL
);
--> statement-breakpoint
ALTER TABLE "registros" ENABLE ROW LEVEL SECURITY;--> statement-breakpoint
ALTER TABLE "admins" DROP CONSTRAINT "ck_admins_rol";--> statement-breakpoint
ALTER TABLE "admins" ALTER COLUMN "email" DROP NOT NULL;--> statement-breakpoint
-- Las cuentas que ya existen estrenan usuario con lo que va antes del arroba de su correo. Dos
-- correos distintos pueden dar el mismo ("ana@a.com" y "ana@b.com"), y el usuario es único: a los
-- repetidos se les pega su id para desempatar.
ALTER TABLE "admins" ADD COLUMN "usuario" text;--> statement-breakpoint
UPDATE "admins" a SET "usuario" = split_part(a."email", '@', 1) || CASE
	WHEN EXISTS (
		SELECT 1 FROM "admins" b
		WHERE b."id" <> a."id" AND split_part(b."email", '@', 1) = split_part(a."email", '@', 1)
	) THEN '-' || a."id" ELSE '' END
WHERE a."usuario" IS NULL;--> statement-breakpoint
ALTER TABLE "admins" ALTER COLUMN "usuario" SET NOT NULL;--> statement-breakpoint
ALTER TABLE "admins" ADD COLUMN "telefono" text;--> statement-breakpoint
ALTER TABLE "admins" ADD COLUMN "activo" boolean DEFAULT true NOT NULL;--> statement-breakpoint
ALTER TABLE "admins" ADD COLUMN "debe_cambiar" boolean DEFAULT false NOT NULL;--> statement-breakpoint
ALTER TABLE "admins" ADD COLUMN "intentos" integer DEFAULT 0 NOT NULL;--> statement-breakpoint
ALTER TABLE "admins" ADD COLUMN "bloqueado_hasta" text;--> statement-breakpoint
ALTER TABLE "registros" ADD CONSTRAINT "registros_complejo_id_complejos_id_fk" FOREIGN KEY ("complejo_id") REFERENCES "public"."complejos"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "registros" ADD CONSTRAINT "registros_admin_id_admins_id_fk" FOREIGN KEY ("admin_id") REFERENCES "public"."admins"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "registros" ADD CONSTRAINT "registros_reserva_id_reservas_id_fk" FOREIGN KEY ("reserva_id") REFERENCES "public"."reservas"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
CREATE INDEX "ix_registros_complejo" ON "registros" USING btree ("complejo_id","creado_en");--> statement-breakpoint
ALTER TABLE "admins" ADD CONSTRAINT "admins_usuario_unique" UNIQUE("usuario");--> statement-breakpoint
ALTER TABLE "admins" ADD CONSTRAINT "ck_admins_rol" CHECK ("admins"."rol" IN ('duenio', 'super', 'encargado'));