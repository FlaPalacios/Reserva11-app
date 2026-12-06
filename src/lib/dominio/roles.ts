// Cómo se le dice a cada rol en pantalla. Vive acá para que la barra del panel y el perfil de la
// cuenta digan lo mismo.
export const ROL_TEXTO: Record<string, string> = {
	duenio: 'Dueño de la cancha',
	encargado: 'Encargado',
	super: 'Cuenta de Reserva11'
};

// Lo que el encargado no ve: el negocio de la cancha, su configuración pública y las cuentas. La
// barra las esconde con esto y el servidor las cierra con `soloDuenio`; esconder el enlace solo
// ordena la pantalla, no es la seguridad.
export const esDelDuenio = (href: string) =>
	['/admin/clientes', '/admin/analisis', '/admin/canchas', '/admin/mi-pagina', '/admin/encargados', '/admin/registro'].includes(
		href
	);
