// Lo que Reserva11 le cobra a la cancha. Vive aquí porque lo muestran la landing y la página de
// planes, y dos precios distintos en la misma web es lo que hace desconfiar a un dueño.
export const PRUEBA_DIAS = 14;

export const PLANES = [
	{
		nombre: 'Monto fijo',
		precio: 'S/ 70',
		cada: 'al mes',
		que: 'Todas las reservas que entren por la web, sin comisión por ninguna.',
		nota: 'Conviene desde unas quince reservas al mes.',
		sello: 'Sin comisión',
		destacado: true
	},
	{
		nombre: 'Comisión',
		precio: '10%',
		cada: 'por reserva',
		que: 'Solo sobre las reservas de la web que llegaron a jugarse. Las que anotas tú no se cobran.',
		nota: 'Para canchas que recién empiezan.',
		sello: '',
		destacado: false
	}
] as const;

// Lo mismo en los dos planes: se cobra por usar la plataforma, no por cada cancha ni por jugador.
export const INCLUIDO = [
	'Tu página con tu nombre, tus canchas y tus precios por franja',
	'Horarios que se actualizan solos, sin reservas dobles',
	'Adelanto por Yape a tu propia cuenta, que Reserva11 nunca toca',
	'Boleta numerada para mandar por WhatsApp',
	'Panel para ti y para quien atiende, con el registro de lo que hace cada uno',
	'Cambios de precios y horarios cuando los necesites'
];
