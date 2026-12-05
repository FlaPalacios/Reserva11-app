// El celular es la identidad del cliente: no hay tabla de clientes, se agrupan sus reservas por
// este número. Lo que se guarda siempre son los nueve dígitos que empiezan con 9, que es lo que
// valida el servidor al crear la reserva; esto limpia lo que alguien escribe en el buscador.
export function normalizarTelefono(valor: string): string {
	const digitos = valor.replace(/\D/g, '');
	// "+51 960 651 744" y "0960651744" son el mismo celular que "960651744".
	const sinPais = digitos.startsWith('51') ? digitos.slice(2) : digitos.replace(/^0/, '');
	return /^9\d{8}$/.test(sinPais) ? sinPais : '';
}

// 960651744 se lee mejor como 960 651 744, y así se marca en el teléfono.
export const telefonoBonito = (valor: string) => valor.replace(/^(\d{3})(\d{3})(\d{3})$/, '$1 $2 $3');
