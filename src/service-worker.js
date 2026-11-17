import { self as sw } from '$app/service-worker';
import { assets, immutable } from '$app/manifest';
import { version } from '$app/environment';

// Solo guarda los archivos estáticos de esta versión. Las páginas nunca se cachean:
// la disponibilidad cambia a cada rato y una cuadrícula vieja haría reservar un horario ya ocupado.
const CACHE = `intigol-${version}`;
const OFFLINE = '/offline.html';
const ESTATICOS = [...immutable, ...assets].map((a) => a.path);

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
