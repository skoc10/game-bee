// Oyunu indirir, açar ve tarayıcıyla arasındaki işleri görür: fare kilidi, tam ekran, ses, hata iletileri.
// BILDIRIM'i arac/web/paketle.py yazar. Oyun ve motor sıkıştırılmış parçalar hâlindedir: [ad, sıkışmış boy], sırayla.
(() => {
	const $ = (ad) => document.getElementById(ad);
	const tuval = $("tuval"), perde = $("perde");
	const bekle = (ms) => new Promise((tamam) => setTimeout(tamam, ms));
	const EN_COK_NOKTA = 2560 * 1440;
	const AYNI_ANDA = 6;
	let hazir = false, acik = false;             // oyun menüsü hazır; sayfanın perdesi kalktı

	// --- görünüm ---------------------------------------------------------------

	const GOZ = 20, petekler = $("petekler");
	petekler.innerHTML = '<div class="goz"><span><i></i></span></div>'.repeat(GOZ);
	// petekler soldan sağa dolar: üst sıra ile alt sıra sırayla
	const gozler = [...petekler.children].map((g, i) => [i < GOZ / 2 ? i * 2 : (i - GOZ / 2) * 2 + 1, g]).sort((a, b) => a[0] - b[0]).map(([i, g]) => {
		g.style.setProperty("--s", i);
		return g.querySelector("i");
	});

	function ilerle(pay) {
		gozler.forEach((g, i) => { g.style.transform = `translateY(${Math.round(101 * (1 - Math.min(1, Math.max(0, pay * GOZ - i))))}%)`; });
		petekler.setAttribute("aria-valuenow", Math.round(pay * 100));
	}

	// Oyunun sürmesini engelleyen bir durum; düğmeye basılınca sonuçlanır.
	function sorun(bas, yazi, dugme = "Yeniden dene", is = () => location.reload()) {
		$("sorunBasi").textContent = bas;
		$("sorunYazi").textContent = yazi;
		$("sorunTamam").textContent = dugme;
		$("sorun").hidden = false;
		$("sorunTamam").focus();
		if (document.pointerLockElement) document.exitPointerLock();
		return new Promise((tamam) => {
			$("sorunTamam").onclick = () => {
				$("sorun").hidden = true;
				tamam(is());
			};
		});
	}

	// --- indirme ---------------------------------------------------------------

	let depo = null, toplam = 0, gelen = 0, cizilecek = false;

	function geldi(n) {
		gelen += n;
		if (cizilecek) return;
		cizilecek = true;
		setTimeout(() => {
			cizilecek = false;
			if (hazir) return;
			const pay = gelen / toplam;
			ilerle(pay);
			$("sayac").textContent = pay < 1 ? `${Math.floor(gelen / 1048576)} / ${Math.ceil(toplam / 1048576)} MB` : "";
			document.title = pay < 1 ? `%${Math.floor(pay * 100)} · Arı Oyunu` : "Arı Oyunu";
		}, 100);
	}

	const coz = (ham) => new Response(new Blob([ham]).stream().pipeThrough(new DecompressionStream("gzip"))).arrayBuffer();

	// Parça önce tarayıcının deposunda aranır. Sunucudan gelen, sıkışmış hâliyle depoya konur: oyun bir kez iner.
	async function parcayiAl([ad, boy]) {
		const adres = "veri/" + ad, sakli = await depo?.match(adres);
		if (sakli) {
			try {
				const veri = await coz(await sakli.arrayBuffer());
				geldi(boy);
				return veri;
			} catch {
				await depo.delete(adres);
			}
		}
		for (let deneme = 0; ; deneme++) {
			let n = 0;
			try {
				const yanit = await fetch(adres, { cache: "no-store" });
				if (!yanit.ok) throw Object.assign(new Error(`${adres}: ${yanit.status}`), { eski: yanit.status === 404 });
				const ham = new Uint8Array(boy);
				for (const okur = yanit.body.getReader(); ;) {
					const { done, value } = await okur.read();
					if (done) break;
					ham.set(value, n);
					n += value.length;
					geldi(value.length);
				}
				const veri = await coz(ham);
				depo?.put(adres, new Response(ham)).catch(() => {});
				return veri;
			} catch (hata) {
				geldi(-n);
				if (deneme === 4 || hata.eski) throw hata;
				await bekle(800 * 2 ** deneme);
			}
		}
	}

	async function depoyuAc(adlar) {
		try {
			depo = await caches.open("ari-oyunu");
			for (const istek of await depo.keys()) if (!adlar.has(istek.url.split("/").pop())) await depo.delete(istek);      // eski sürümün parçaları
		} catch {
			depo = null;                         // gizli pencerede depo olmayabilir; oyun yine iner
		}
	}

	// Motoru ve oyunu birlikte indirir. Motor, parçaları sırayla geldikçe bir yandan derlenir.
	async function indir(motor, oyun) {
		let akitan;
		const akis = new ReadableStream({ start: (a) => { akitan = a; } });
		const asilFetch = window.fetch;
		window.fetch = function (adres, ...a) {
			if (adres !== motor.yol + ".wasm") return asilFetch.call(this, adres, ...a);
			window.fetch = asilFetch;
			return Promise.resolve(new Response(akis, { headers: { "Content-Type": "application/wasm" } }));
		};
		const acilis = oyun.init(motor.yol);

		const bekleyen = [], veri = new Uint8Array(BILDIRIM.oyun.boy);
		let verilen = 0, no = 0;
		const isler = [
			...motor.parcalar.map((p, i) => async () => {
				bekleyen[i] = await parcayiAl(p);
				for (; bekleyen[verilen]; verilen++) {
					akitan.enqueue(new Uint8Array(bekleyen[verilen]));
					bekleyen[verilen] = null;
				}
				if (verilen === motor.parcalar.length) akitan.close();
			}),
			...BILDIRIM.oyun.parcalar.map((p, i) => async () => veri.set(new Uint8Array(await parcayiAl(p)), i * BILDIRIM.blok)),
		];
		await Promise.all(Array.from({ length: AYNI_ANDA }, async () => {
			while (no < isler.length) await isler[no++]();
		}));
		$("ne").textContent = "Hazırlanıyor";
		$("not").textContent = "";
		perde.classList.add("hazirlik");
		await acilis;
		return veri.buffer;
	}

	// --- açılış ----------------------------------------------------------------

	// İş parçacıklı motor, sayfa belli iki başlıkla gelince çalışır; onları isci.js ekler. Sayfa bunun için bir kez yenilenir.
	// Görevli kurulamazsa (gizli pencere) tek iş parçacıklı motor kullanılır.
	async function yalit() {
		if (window.crossOriginIsolated) return true;
		if (!navigator.serviceWorker || !window.isSecureContext) return false;
		try {
			await navigator.serviceWorker.register("isci.js");
			if (Date.now() - Number(sessionStorage.getItem("yenilendi")) < 15000) return false;
			await Promise.race([navigator.serviceWorker.ready, bekle(4000)]);
			sessionStorage.setItem("yenilendi", Date.now());
			// Chrome bu yarım sayfayı belleğinde tutup oyuncu F5'e basınca geri getirebiliyor; o zaman bir daha yenilenir
			addEventListener("pageshow", (olay) => { if (olay.persisted) location.reload(); });
			location.reload();
			return new Promise(() => {});
		} catch {
			return false;
		}
	}

	async function denetle() {
		const g = window.WebAssembly && window.DecompressionStream && document.createElement("canvas").getContext("webgl2");
		if (!g) {
			await sorun("Tarayıcın bu oyunu açamıyor", "Chrome, Edge, Firefox ya da Safari'nin güncel sürümüyle dene. Sürüm güncelse tarayıcı ayarlarından donanım hızlandırmanın açık olduğuna bak.");
		}
		const kart = g.getExtension("WEBGL_debug_renderer_info"), ad = kart ? g.getParameter(kart.UNMASKED_RENDERER_WEBGL) : "";
		g.getExtension("WEBGL_lose_context")?.loseContext();
		if (!matchMedia("(any-pointer: fine)").matches) {
			await sorun("Bu oyun klavye ve fare ister", "Telefonda ya da tablette kahramanı yönetemezsin. En iyisi bilgisayardan açmak.", "Yine de aç", () => {});
		} else if (/SwiftShader|llvmpipe|Basic Render|Software/i.test(ad)) {
			await sorun("Ekran kartı kullanılmıyor", "Tarayıcın görüntüyü işlemciyle çiziyor; oyun çok yavaş çalışır. Tarayıcı ayarlarından donanım hızlandırmayı açıp yeniden dene.", "Yine de aç", () => {});
		}
	}

	async function basla() {
		await denetle();
		const motor = BILDIRIM.motor[await yalit() ? "cok" : "tek"];
		const parcalar = [...motor.parcalar, ...BILDIRIM.oyun.parcalar];
		toplam = parcalar.reduce((n, [, boy]) => n + boy, 0);
		await depoyuAc(new Set([...BILDIRIM.motor.cok.parcalar, ...BILDIRIM.motor.tek.parcalar, ...BILDIRIM.oyun.parcalar].map(([ad]) => ad)));
		const sakli = depo ? (await depo.keys()).length : 0;
		$("ne").textContent = sakli < parcalar.length ? "İndiriliyor" : "Açılıyor";
		if (sakli < parcalar.length) $("not").textContent = "Oyun bir kez iner; sonraki açılışlarda beklemezsin.";
		await new Promise((tamam, olmadi) => {
			const betik = document.createElement("script");
			betik.src = motor.yol + ".js";
			betik.onload = tamam;
			betik.onerror = () => olmadi(new Error(betik.src));
			document.head.append(betik);
		});
		const oyun = new Engine({
			canvas: tuval, canvasResizePolicy: 2, executable: motor.yol, locale: "tr", focusCanvas: false, emscriptenPoolSize: 8, godotPoolSize: 4,
			onExit: () => sorun("Oyun kapandı", "Yeniden açmak için düğmeye bas. Son fotoğrafa kadarki ilerlemen kayıtlı.", "Yeniden aç"),
		});
		await oyun.preloadFile(await indir(motor, oyun), "oyun.pck");
		await oyun.start({ args: ["--main-pack", "oyun.pck"] });
	}

	// --- oyunun çağırdıkları (cekirdek/sayfa.gd) -------------------------------

	let farede = false, tamda = false, yuklemede = false, hak = 0;
	const kilitli = () => document.pointerLockElement === tuval;

	const ari = window.ari = {
		fareGidince: null,                   // oyunun verdiği işlev

		acildi(tam) {
			hazir = true;
			tamda = tam;
			$("kutu").hidden = true;
			$("oyna").hidden = false;
			$("oyna").focus();
			document.title = "Arı Oyunu";
		},

		tamEkran(iste) {
			tamda = iste;
			if (!iste) {
				if (document.fullscreenElement) document.exitFullscreen();
			} else if (!document.fullscreenElement) {
				// tam ekranda Esc oyuna gelir: duraklatma penceresi açılır, tam ekrandan çıkılmaz (Chrome ve Edge)
				document.documentElement.requestFullscreen?.({ navigationUI: "hide" }).then(() => navigator.keyboard?.lock?.(["Escape"])).catch(() => {});
			}
		},

		fare(oyunda) {
			farede = oyunda;
			if (oyunda) kilitle(8);
			else if (kilitli()) document.exitPointerLock();
			ipucunuAyarla();
		},

		yukleniyor(acikMi) {
			yuklemede = acikMi;
			$("gecis").classList.toggle("acik", acikMi);
			ipucunuAyarla();
		},
	};

	// Tarayıcı fareyi ancak bir tık ya da tuştan sonra, Esc'den sonra da bir süre bekleyerek verir.
	function kilitle(deneme) {
		if (!farede || kilitli()) return;
		hak = deneme;
		try {
			tuval.requestPointerLock()?.catch?.(() => {});
		} catch { /* pointerlockerror da gelir */ }
	}
	document.addEventListener("pointerlockerror", () => {
		if (hak > 0) setTimeout(() => kilitle(hak - 1), 250);
	});
	document.addEventListener("pointerlockchange", () => {
		if (farede && !kilitli()) ari.fareGidince?.();
		// Esc fareyle birlikte tam ekranı da kapatır. İkisi sırayla geri istenir: tam ekran isteği tıkla gelen izni harcar.
		if (kilitli() && tamda) ari.tamEkran(true);
		ipucunuAyarla();
	});
	for (const ad of ["pointerdown", "keydown"]) addEventListener(ad, (olay) => { if (acik && olay.key !== "Escape") kilitle(8); }, true);

	let ipucu = 0;
	function ipucunuAyarla() {
		clearTimeout(ipucu);
		$("tikla").hidden = true;
		ipucu = setTimeout(() => { $("tikla").hidden = !farede || kilitli() || yuklemede || !acik; }, 700);
	}

	$("oyna").onclick = () => {
		acik = true;
		for (const s of sesler) s.resume();
		if (!/Firefox/.test(navigator.userAgent)) navigator.storage?.persist?.().catch(() => {});      // disk dolunca kayıt silinmesin; Firefox bunun için soru sorar
		if (tamda) ari.tamEkran(true);
		perde.classList.add("acik");
		tuval.focus();
		setTimeout(() => perde.remove(), 1000);
	};
	addEventListener("keydown", (olay) => { if (!acik) olay.stopImmediatePropagation(); }, true);      // perde açılmadan menüye tuş gitmez
	addEventListener("keyup", (olay) => { if (!acik) olay.stopImmediatePropagation(); }, true);

	// --- ses, ekran, hatalar ---------------------------------------------------

	// Oyun başlamadan ve sekme gizliyken ses çalmaz.
	const sesler = [];
	for (const ad of ["AudioContext", "webkitAudioContext"]) {
		if (window[ad]) window[ad] = class extends window[ad] {
			constructor(...a) {
				super(...a);
				sesler.push(this);
				if (!acik) this.suspend();
			}
		};
	}
	document.addEventListener("visibilitychange", () => { if (acik) for (const s of sesler) document.hidden ? s.suspend() : s.resume(); });

	// Retina ekranda yazılar ve görüntü ekranın kendi inceliğinde çizilir, yalnızca çok büyük ekranlarda kısılır.
	const oran = Object.getOwnPropertyDescriptor(window, "devicePixelRatio");
	if (oran?.get) Object.defineProperty(window, "devicePixelRatio", { configurable: true, get: () => Math.min(oran.get.call(window), Math.sqrt(EN_COK_NOKTA / (innerWidth * innerHeight))) });

	document.addEventListener("webglcontextlost", (olay) => {
		if (olay.target !== tuval) return;
		olay.stopImmediatePropagation();         // motorun İngilizce uyarısı çıkmasın
		olay.preventDefault();
		sorun("Ekran kartı bağlantısı koptu", "Bilgisayar uykudan uyanınca ya da ekran kartı yorulunca olur. Oyun yeniden açılacak; son fotoğrafa kadarki ilerlemen kayıtlı.", "Yeniden aç");
	}, true);

	// Yeni sürüm yayınlanmış, tarayıcının sakladığı eski sayfa artık var olmayan parçaları istiyor: sayfa bir kez tazelenir.
	function tazele() {
		try {
			if (Date.now() - Number(sessionStorage.getItem("tazelendi")) < 60000) return false;
			sessionStorage.setItem("tazelendi", Date.now());
			location.reload();
			return true;
		} catch {
			return false;
		}
	}

	basla().catch((hata) => {
		console.error(hata);
		if (hata.eski && tazele()) return;
		sorun("Oyun açılamadı", navigator.onLine ? "İndirme yarıda kaldı. İnenler saklandı; yeniden denersen kaldığı yerden sürer." : "İnternet bağlantın yok gibi görünüyor. Bağlanınca yeniden dene, kaldığı yerden sürer.");
	});
})();
