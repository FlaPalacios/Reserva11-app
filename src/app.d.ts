declare global {
	namespace App {
		interface Locals {
			admin?: import('#lib/server/sesion.ts').Sesion | null;
		}
	}
}

export {};
