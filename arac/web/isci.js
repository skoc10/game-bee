// Oyunun iş parçacıklarının çalışması için sayfanın iki başlıkla gönderilmesi gerekir; GitHub Pages başlık ekletmez. Bu küçük
// görevli, tarayıcının içinde araya girip sayfaya ve betiklere başlıkları ekler. Oyunun verisine dokunmaz.
self.addEventListener("install", () => self.skipWaiting());
self.addEventListener("activate", (olay) => olay.waitUntil(self.clients.claim()));
self.addEventListener("fetch", (olay) => {
	const istek = olay.request;
	if (istek.method !== "GET" || !(istek.mode === "navigate" || ["worker", "script", "audioworklet"].includes(istek.destination))) return;
	olay.respondWith(fetch(istek).then((yanit) => {
		if (yanit.status === 0 || yanit.redirected) return yanit;
		const basliklar = new Headers(yanit.headers);
		basliklar.set("Cross-Origin-Opener-Policy", "same-origin");
		basliklar.set("Cross-Origin-Embedder-Policy", "require-corp");
		return new Response(yanit.body, { status: yanit.status, statusText: yanit.statusText, headers: basliklar });
	}));
});
