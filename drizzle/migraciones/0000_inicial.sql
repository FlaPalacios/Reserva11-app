CREATE TABLE "admins" (
	"id" serial PRIMARY KEY NOT NULL,
	"complejo_id" integer NOT NULL,
	"email" text NOT NULL,
	"password_hash" text NOT NULL,
	CONSTRAINT "admins_email_unique" UNIQUE("email")
);
--> statement-breakpoint
ALTER TABLE "admins" ENABLE ROW LEVEL SECURITY;--> statement-breakpoint
CREATE TABLE "canchas" (
	"id" serial PRIMARY KEY NOT NULL,
	"complejo_id" integer NOT NULL,
	"numero" integer NOT NULL,
	"nombre" text NOT NULL,
	"tamano" text DEFAULT 'mediana' NOT NULL,
	"grupo_grande" text,
	"tamano_grande" text,
	"orden" integer NOT NULL
);
--> statement-breakpoint
ALTER TABLE "canchas" ENABLE ROW LEVEL SECURITY;--> statement-breakpoint
CREATE TABLE "complejos" (
	"id" serial PRIMARY KEY NOT NULL,
	"slug" text NOT NULL,
	"nombre" text NOT NULL,
	"whatsapp" text NOT NULL,
	"direccion" text NOT NULL,
	"descripcion" text,
	"mapa_url" text,
	"hora_apertura" text NOT NULL,
	"hora_cierre" text NOT NULL,
	"minutos_retencion" integer DEFAULT 15 NOT NULL,
	"minutos_tolerancia" integer DEFAULT 15 NOT NULL,
	"porcentaje_adelanto" integer DEFAULT 50 NOT NULL,
	"siguiente_boleta" integer DEFAULT 1 NOT NULL,
	CONSTRAINT "complejos_slug_unique" UNIQUE("slug")
);
--> statement-breakpoint
ALTER TABLE "complejos" ENABLE ROW LEVEL SECURITY;--> statement-breakpoint
CREATE TABLE "reserva_bloques" (
	"id" serial PRIMARY KEY NOT NULL,
	"reserva_id" integer NOT NULL,
	"cancha_id" integer NOT NULL,
	"inicio" text NOT NULL,
	"activa" boolean DEFAULT true NOT NULL
);
--> statement-breakpoint
ALTER TABLE "reserva_bloques" ENABLE ROW LEVEL SECURITY;--> statement-breakpoint
CREATE TABLE "reservas" (
	"id" serial PRIMARY KEY NOT NULL,
	"complejo_id" integer NOT NULL,
	"codigo" text NOT NULL,
	"estado" text NOT NULL,
	"es_grande" boolean DEFAULT false NOT NULL,
	"cliente_nombre" text,
	"cliente_telefono" text,
	"inicio" text NOT NULL,
	"fin" text NOT NULL,
	"total" integer DEFAULT 0 NOT NULL,
	"adelanto" integer DEFAULT 0 NOT NULL,
	"pagado" integer DEFAULT 0 NOT NULL,
	"numero_boleta" integer,
	"numero_operacion" text,
	"origen" text DEFAULT 'admin' NOT NULL,
	"nota" text,
	"creada_en" text NOT NULL,
	"confirmada_en" text,
	CONSTRAINT "reservas_codigo_unique" UNIQUE("codigo"),
	CONSTRAINT "ck_reservas_estado" CHECK ("reservas"."estado" IN ('pendiente', 'por_verificar', 'confirmada', 'expirada', 'rechazada', 'cancelada', 'no_show', 'bloqueo'))
);
--> statement-breakpoint
ALTER TABLE "reservas" ENABLE ROW LEVEL SECURITY;--> statement-breakpoint
CREATE TABLE "tarifas" (
	"id" serial PRIMARY KEY NOT NULL,
	"complejo_id" integer NOT NULL,
	"tipo_dia" text NOT NULL,
	"hora_inicio" text NOT NULL,
	"hora_fin" text NOT NULL,
	"precio_media" integer NOT NULL,
	"precio_grande" integer NOT NULL
);
--> statement-breakpoint
ALTER TABLE "tarifas" ENABLE ROW LEVEL SECURITY;--> statement-breakpoint
ALTER TABLE "admins" ADD CONSTRAINT "admins_complejo_id_complejos_id_fk" FOREIGN KEY ("complejo_id") REFERENCES "public"."complejos"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "canchas" ADD CONSTRAINT "canchas_complejo_id_complejos_id_fk" FOREIGN KEY ("complejo_id") REFERENCES "public"."complejos"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "reserva_bloques" ADD CONSTRAINT "reserva_bloques_reserva_id_reservas_id_fk" FOREIGN KEY ("reserva_id") REFERENCES "public"."reservas"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "reserva_bloques" ADD CONSTRAINT "reserva_bloques_cancha_id_canchas_id_fk" FOREIGN KEY ("cancha_id") REFERENCES "public"."canchas"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "reservas" ADD CONSTRAINT "reservas_complejo_id_complejos_id_fk" FOREIGN KEY ("complejo_id") REFERENCES "public"."complejos"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "tarifas" ADD CONSTRAINT "tarifas_complejo_id_complejos_id_fk" FOREIGN KEY ("complejo_id") REFERENCES "public"."complejos"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
CREATE UNIQUE INDEX "ux_bloque_activo" ON "reserva_bloques" USING btree ("cancha_id","inicio") WHERE activa;--> statement-breakpoint
CREATE INDEX "ix_bloques_reserva" ON "reserva_bloques" USING btree ("reserva_id");--> statement-breakpoint
CREATE INDEX "ix_reservas_complejo_inicio" ON "reservas" USING btree ("complejo_id","inicio");--> statement-breakpoint
CREATE UNIQUE INDEX "ux_boleta" ON "reservas" USING btree ("complejo_id","numero_boleta");