ALTER TABLE "admins" ALTER COLUMN "complejo_id" DROP NOT NULL;--> statement-breakpoint
ALTER TABLE "admins" ADD COLUMN "rol" text DEFAULT 'duenio' NOT NULL;--> statement-breakpoint
ALTER TABLE "admins" ADD CONSTRAINT "ck_admins_rol" CHECK ("admins"."rol" IN ('duenio', 'super'));--> statement-breakpoint
ALTER TABLE "admins" ADD CONSTRAINT "ck_admins_complejo" CHECK (("admins"."rol" = 'super') = ("admins"."complejo_id" IS NULL));