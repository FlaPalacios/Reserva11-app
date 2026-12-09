// El aviso que flota abajo unos segundos ("Adelanto confirmado"). Uno solo para todo el panel:
// cualquier página lo dispara con `avisar` y lo muestra Toast.svelte, que vive en el layout.
export const toast = $state({ texto: '', vez: 0 });

export function avisar(texto: string) {
	toast.texto = texto;
	toast.vez++;
}
