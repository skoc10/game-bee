// Motorun WebGL çağrılarına üç küçük düzeltme. Sayfa, motoru başlatmadan önce çalıştırır.
//
// 1. Motor 3B görüntüyü kanal başına 10 bitlik bir dokuya çizer: 1'den çok parlak yerler (ateş, kıvılcım, güneş) sığmaz,
//    ışıma da çizgi çizgi görünür. Yerine yarım duyarlıklı kayan noktalı doku verilir; tarayıcı buna çizemiyorsa
//    arac/web/yama.py'nin eklediği GENIS bölümleri kapatılır.
// 2. Işımanın küçültülmüş basamakları birbirinin üstüne yazılıyor, yalnızca en kabası kalıyordu; masaüstündeki gibi toplanır.
// 3. Motor her karede ekran kartına, cevabını bildiği üç şey soruyor; her soru, biriken bütün çizimlerin bitmesini bekletip
//    kare hızını yarıya indiriyordu. Bunlar sorulmadan yanıtlanır.
(() => {
	const gl = WebGL2RenderingContext.prototype;
	const DAR = gl.RGB10_A2, GENIS = gl.RGBA16F;
	const doku = gl.texImage2D, katli = gl.renderbufferStorageMultisample, duz = gl.renderbufferStorage;
	const kaynak = gl.shaderSource, bagla = gl.attachShader, kullan = gl.useProgram;
	let genis = null;
	const genisMi = (g) => genis ??= !/[?&]dar\b/.test(location.search) && !!(g.getExtension("EXT_color_buffer_float") || g.getExtension("EXT_color_buffer_half_float"));

	gl.texImage2D = function (...a) {
		if (a[2] === DAR && a.length >= 9 && genisMi(this)) {
			a[2] = GENIS;
			a[7] = gl.HALF_FLOAT;
		}
		return doku.apply(this, a);
	};
	gl.renderbufferStorageMultisample = function (hedef, ornek, bicim, en, boy) {
		katli.call(this, hedef, ornek, bicim === DAR && genisMi(this) ? GENIS : bicim, en, boy);
	};
	gl.renderbufferStorage = function (hedef, bicim, en, boy) {
		duz.call(this, hedef, bicim === DAR && genisMi(this) ? GENIS : bicim, en, boy);
	};

	let buyuten = null, parcasi = null, topluyor = false;
	gl.shaderSource = function (golgelendirici, metin) {
		if (metin.includes("#define MODE_UPSAMPLE")) parcasi = golgelendirici;
		kaynak.call(this, golgelendirici, genisMi(this) ? metin : metin.replace("#define GENIS\n", ""));
	};
	gl.attachShader = function (program, golgelendirici) {
		if (golgelendirici === parcasi) buyuten = program;
		bagla.call(this, program, golgelendirici);
	};
	gl.useProgram = function (program) {
		const topla = program === buyuten && program !== null;
		if (topla !== topluyor) {
			topluyor = topla;
			if (topla) {
				this.enable(gl.BLEND);
				this.blendFunc(gl.ONE, gl.ONE);
			} else {
				this.disable(gl.BLEND);
			}
		}
		kullan.call(this, program);
	};

	const sor = gl.getParameter, hedefle = gl.bindFramebuffer, denetle = gl.checkFramebufferStatus, ac = gl.enable, kapa = gl.disable;
	const tamam = new WeakSet();
	let cizilen = null, okunan = null, makas = false;
	gl.bindFramebuffer = function (hedef, yer) {
		if (hedef !== gl.READ_FRAMEBUFFER) cizilen = yer;
		if (hedef !== gl.DRAW_FRAMEBUFFER) okunan = yer;
		hedefle.call(this, hedef, yer);
	};
	gl.enable = function (ne) {
		if (ne === gl.SCISSOR_TEST) makas = true;
		ac.call(this, ne);
	};
	gl.disable = function (ne) {
		if (ne === gl.SCISSOR_TEST) makas = false;
		kapa.call(this, ne);
	};
	gl.getParameter = function (ne) {
		return ne === gl.DRAW_FRAMEBUFFER_BINDING ? cizilen : ne === gl.READ_FRAMEBUFFER_BINDING ? okunan : ne === gl.SCISSOR_TEST ? makas : sor.call(this, ne);
	};
	gl.checkFramebufferStatus = function (hedef) {
		const yer = hedef === gl.READ_FRAMEBUFFER ? okunan : cizilen;
		if (yer && tamam.has(yer)) return gl.FRAMEBUFFER_COMPLETE;
		const durum = denetle.call(this, hedef);
		if (yer && durum === gl.FRAMEBUFFER_COMPLETE) tamam.add(yer);
		return durum;
	};
})();
