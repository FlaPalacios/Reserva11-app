import { self as sw } from '$app/service-worker';
import { assets, immutable } from '$app/manifest';
import { version } from '$app/environment';

// Solo guarda los archivos estáticos de esta versión. Las páginas nunca se cachean:
// la disponibilidad cambia a cada rato y una cuadrícula vieja haría reservar un horario ya ocupado.
const CACHE = `reserva11-${version}`;
// Las rutas de $app/manifest vienen sin barra inicial; resolverlas contra este archivo las deja como url.pathname.
const ruta = (relativa) => new URL(relativa, sw.location.href).pathname;
const ESTATICOS = [...immutable, ...assets].map((a) => ruta(a.path));
const OFFLINE = ruta('offline.html');

sw.addEventListener('install', (evento) => {
	evento.waitUntil(
		caches
			.open(CACHE)
			.then((c) => c.addAll(ESTATICOS))
			.then(() => sw.skipWaiting())
	);
});

sw.addEventListener('activate', (evento) => {
	evento.waitUntil(
		caches
			.keys()
			.then((claves) => Promise.all(claves.filter((k) => k !== CACHE).map((k) => caches.delete(k))))
			.then(() => sw.clients.claim())
	);
});

sw.addEventListener('fetch', (evento) => {
	const url = new URL(evento.request.url);
	if (evento.request.method !== 'GET' || url.origin !== location.origin) return;

	if (ESTATICOS.includes(url.pathname)) {
		evento.respondWith(caches.match(evento.request).then((r) => r ?? fetch(evento.request)));
	} else if (evento.request.mode === 'navigate') {
		// Sin internet, una página honesta en vez de un error del navegador.
		evento.respondWith(fetch(evento.request).catch(() => caches.match(OFFLINE)));
	}
});
