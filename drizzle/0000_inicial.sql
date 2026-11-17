CREATE TABLE `admins` (
	`id` integer PRIMARY KEY AUTOINCREMENT NOT NULL,
	`complejo_id` integer NOT NULL,
	`email` text NOT NULL,
	`password_hash` text NOT NULL,
	FOREIGN KEY (`complejo_id`) REFERENCES `complejos`(`id`) ON UPDATE no action ON DELETE no action
);
--> statement-breakpoint
CREATE UNIQUE INDEX `admins_email_unique` ON `admins` (`email`);--> statement-breakpoint
CREATE TABLE `canchas` (
	`id` integer PRIMARY KEY AUTOINCREMENT NOT NULL,
	`complejo_id` integer NOT NULL,
	`numero` integer NOT NULL,
	`nombre` text NOT NULL,
	`grupo_grande` text,
	`orden` integer NOT NULL,
	FOREIGN KEY (`complejo_id`) REFERENCES `complejos`(`id`) ON UPDATE no action ON DELETE no action
);
--> statement-breakpoint
CREATE TABLE `complejos` (
	`id` integer PRIMARY KEY AUTOINCREMENT NOT NULL,
	`slug` text NOT NULL,
	`nombre` text NOT NULL,
	`whatsapp` text NOT NULL,
	`direccion` text NOT NULL,
	`hora_apertura` text NOT NULL,
	`hora_cierre` text NOT NULL,
	`minutos_retencion` integer DEFAULT 30 NOT NULL,
	`minutos_tolerancia` integer DEFAULT 15 NOT NULL,
	`porcentaje_adelanto` integer DEFAULT 50 NOT NULL,
	`siguiente_boleta` integer DEFAULT 1 NOT NULL
);
--> statement-breakpoint
CREATE UNIQUE INDEX `complejos_slug_unique` ON `complejos` (`slug`);--> statement-breakpoint
CREATE TABLE `reserva_bloques` (
	`id` integer PRIMARY KEY AUTOINCREMENT NOT NULL,
	`reserva_id` integer NOT NULL,
	`cancha_id` integer NOT NULL,
	`inicio` text NOT NULL,
	`activa` integer DEFAULT true NOT NULL,
	FOREIGN KEY (`reserva_id`) REFERENCES `reservas`(`id`) ON UPDATE no action ON DELETE no action,
	FOREIGN KEY (`cancha_id`) REFERENCES `canchas`(`id`) ON UPDATE no action ON DELETE no action
);
--> statement-breakpoint
CREATE UNIQUE INDEX `ux_bloque_activo` ON `reserva_bloques` (`cancha_id`,`inicio`) WHERE activa = 1;--> statement-breakpoint
CREATE INDEX `ix_bloques_reserva` ON `reserva_bloques` (`reserva_id`);--> statement-breakpoint
CREATE TABLE `reservas` (
	`id` integer PRIMARY KEY AUTOINCREMENT NOT NULL,
	`complejo_id` integer NOT NULL,
	`codigo` text NOT NULL,
	`estado` text NOT NULL,
	`es_grande` integer DEFAULT false NOT NULL,
	`cliente_nombre` text,
	`cliente_telefono` text,
	`inicio` text NOT NULL,
	`fin` text NOT NULL,
	`total` integer DEFAULT 0 NOT NULL,
	`adelanto` integer DEFAULT 0 NOT NULL,
	`pagado` integer DEFAULT 0 NOT NULL,
	`numero_boleta` integer,
	`numero_operacion` text,
	`nota` text,
	`creada_en` text NOT NULL,
	`confirmada_en` text,
	FOREIGN KEY (`complejo_id`) REFERENCES `complejos`(`id`) ON UPDATE no action ON DELETE no action,
	CONSTRAINT "ck_reservas_estado" CHECK("reservas"."estado" IN ('pendiente', 'confirmada', 'expirada', 'rechazada', 'cancelada', 'no_show', 'bloqueo'))
);
--> statement-breakpoint
CREATE UNIQUE INDEX `reservas_codigo_unique` ON `reservas` (`codigo`);--> statement-breakpoint
CREATE INDEX `ix_reservas_complejo_inicio` ON `reservas` (`complejo_id`,`inicio`);--> statement-breakpoint
CREATE TABLE `tarifas` (
	`id` integer PRIMARY KEY AUTOINCREMENT NOT NULL,
	`complejo_id` integer NOT NULL,
	`tipo_dia` text NOT NULL,
	`hora_inicio` text NOT NULL,
	`hora_fin` text NOT NULL,
	`precio_media` integer NOT NULL,
	`precio_grande` integer NOT NULL,
	FOREIGN KEY (`complejo_id`) REFERENCES `complejos`(`id`) ON UPDATE no action ON DELETE no action
);
