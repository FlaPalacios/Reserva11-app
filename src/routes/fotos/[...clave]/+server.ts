import { env } from 'cloudflare:workers';
import { error } from '@sveltejs/kit';
import { tipoDeClave } from '#lib/dominio/perfil.ts';
import type { RequestHandler } from './$types';

// Las fotos del local salen del bucket de Cloudflare. La clave viene de la base, nunca de lo que
// el visitante escriba: aun así se comprueba la extensión y se manda el tipo que le corresponde,
// con nosniff, para que un archivo subido no se interprete como otra cosa.
export const GET: RequestHandler = async ({ params }) => {
	const tipo = tipoDeClave(params.clave);
	if (!tipo) error(404, 'No encontramos esta foto.');

	const objeto = await env.FOTOS.get(params.clave);
	if (!objeto) error(404, 'No encontramos esta foto.');

	return new Response(objeto.body, {
		headers: {
			'content-type': tipo,
			'content-length': String(objeto.size),
			'x-content-type-options': 'nosniff',
			// La clave lleva un identificador único: si la foto cambia, cambia la clave.
			'cache-control': 'public, max-age=31536000, immutable',
			etag: objeto.httpEtag
		}
	});
};
