ALTER TABLE `canchas` ADD `formato` text DEFAULT '5v5' NOT NULL;--> statement-breakpoint
ALTER TABLE `canchas` ADD `formato_grande` text;--> statement-breakpoint
ALTER TABLE `reservas` ADD `origen` text DEFAULT 'admin' NOT NULL;