/* The V Book service worker.
 *
 * A book is read offline — on a train, on a plane — so the shell is precached,
 * pages are served from the cache and refreshed in the background, and the
 * search index each page loads is cached the first time it is asked for.
 *
 * Nothing here needs a build step: the scope the worker is registered under is
 * the book's base path, so the same file serves every language.
 */
/* build: __VBOOK_VERSION__ */
var CACHE = 'vbook-v1';
var BASE = new URL(self.registration.scope).pathname;

function shellUrls() {
	return [
		BASE,
		'app.css',
		'fonts.css',
		'book.css',
		'app.js',
		'install.js',
		'landing.js',
		'theme.js',
		'logo.svg',
		'manifest.webmanifest',
		'icon-192.png',
		'icon-512.png',
		'og-image.png',
		'codemirror/lib/codemirror.css',
		'codemirror/lib/codemirror.js',
		'codemirror/mode/vlang/vlang.js'
	].map(function (p) {
		return BASE + p;
	});
}

self.addEventListener('install', function (event) {
	event.waitUntil(
		caches.open(CACHE).then(function (cache) {
			// Fetch everything first, then write it: a failed install (offline,
			// say) leaves the cache the reader already has untouched.
			return Promise.all(shellUrls().map(function (url) {
				return fetch(new Request(url, { cache: 'reload' }))
					.then(function (response) {
						return response && response.ok ? [url, response] : null;
					})
					.catch(function () { return null; });
			})).then(function (entries) {
				return Promise.all(entries.map(function (entry) {
					return entry ? cache.put(entry[0], entry[1]) : null;
				}));
			});
		})
	);
});

self.addEventListener('activate', function (event) {
	event.waitUntil(
		caches.keys()
			.then(function (names) {
				return names.filter(function (name) {
					return name !== CACHE;
				}).map(function (name) {
					return caches.delete(name);
				});
			})
			.then(function () {
				return self.clients.claim();
			})
	);
});

// stale-while-revalidate: the reader gets the page they have, and the next read
// of it is one commit newer.
function fromCache(request) {
	return caches.open(CACHE).then(function (cache) {
		return cache.match(request).then(function (hit) {
			var fresh = fetch(request).then(function (response) {
				if (response && response.ok) {
					cache.put(request, response.clone());
				}
				return response;
			}).catch(function () {
				return hit;
			});
			return hit || fresh;
		});
	});
}

self.addEventListener('fetch', function (event) {
	var request = event.request;
	if (request.method !== 'GET' || new URL(request.url).origin !== self.location.origin) {
		return;
	}
	if (request.mode === 'navigate') {
		event.respondWith(
			fetch(request)
				.then(function (response) {
					var copy = response.clone();
					caches.open(CACHE).then(function (cache) {
						cache.put(request, copy);
					});
					return response;
				})
				.catch(function () {
					// Offline, and the page was never read. The book's cover is
					// better than the browser's error page.
					return caches.match(request).then(function (hit) {
						return hit || caches.match(BASE);
					});
				})
		);
		return;
	}
	event.respondWith(
		fromCache(request).catch(function () {
			return fetch(request);
		})
	);
});

// The page drives the last two steps: the update button asks a waiting worker
// to take over, and after activation the page asks for its language to be
// cached for offline reading.
self.addEventListener('message', function (event) {
	var data = event.data;
	if (data === 'skipWaiting') {
		self.skipWaiting();
		return;
	}
	if (data && data.type === 'cache-offline' && data.manifest) {
		event.waitUntil(cacheLanguage(data.manifest));
	}
});

// cacheLanguage stores every URL one language lists, a few at a time. A page
// that is already cached is left alone, and one failed fetch never stops the
// rest: the reader keeps whatever was cached before.
function cacheLanguage(manifestUrl) {
	return fetch(new Request(manifestUrl, { cache: 'reload' }))
		.then(function (response) {
			return response && response.ok ? response.json() : null;
		})
		.then(function (manifest) {
			var urls = manifest && manifest.urls ? manifest.urls : [];
			return caches.open(CACHE).then(function (cache) {
				var next = 0;
				function worker() {
					if (next >= urls.length) return Promise.resolve();
					var url = urls[next++];
					return cache.match(url).then(function (hit) {
						if (hit) return worker();
						return fetch(new Request(url, { cache: 'reload' }))
							.then(function (res) {
								return res && res.ok ? cache.put(url, res) : null;
							})
							.catch(function () { return null; })
							.then(worker);
					});
				}
				var workers = [];
				for (var i = 0; i < 4; i++) workers.push(worker());
				return Promise.all(workers);
			});
		})
		.catch(function () { return null; });
}
