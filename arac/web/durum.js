// Ekran kartında zaten öyle duran durumu yeniden göndermez. Sayfa, tampon.js ile programlar.js arasında çalıştırır.
//
// Tarayıcıda her WebGL çağrısı denetlenip başka bir sürece taşınır. Motor ise her parça için köşe düzenini, tamponları ve
// ortak dokuları baştan bağlar, çizimden sonra da çözer: bir karede on binden çok çağrı, çoğu hiçbir şey değiştirmeden.
// Burada bağlamalar yalnızca not edilir; çizim anında ekran kartındakinden farklı olanlar gönderilir.
//
// Aynı ağı paylaşan çoklu çizimler (kürk, çakıl, çimen) tek köşe düzenini sırayla kullanır ve her çizimde yeniden kurdururdu;
// bu, çizimin kendisinden pahalıdır. Her kopya dizisine kendi düzeni verilir, bir kez kurulur.
(() => {
	const gl = WebGL2RenderingContext.prototype;
	const KOSE = gl.ARRAY_BUFFER, SIRA = gl.ELEMENT_ARRAY_BUFFER, BLOK = gl.UNIFORM_BUFFER;
	const asil = {};
	for (const ad of ["bindBuffer", "bindBufferBase", "bindVertexArray", "enableVertexAttribArray", "disableVertexAttribArray", "vertexAttribPointer",
		"vertexAttribIPointer", "vertexAttribDivisor", "vertexAttrib4f", "vertexAttribI4ui", "activeTexture", "bindTexture"]) asil[ad] = gl[ad];

	const KOPYA = 12;                  // motorun, kopyaların yerlerini verdiği sıra

	// Köşe düzeni. Motorun istediği hâli Duzen'de, ekran kartındaki hâli Kurulu'dadır.
	const siralar = () => Array.from({ length: 16 }, () => ({ tampon: undefined, boy: 0, tur: 0, norm: false, adim: 0, yer: 0, tam: false, bolen: 0 }));
	class Kurulu {
		constructor(dizi) {
			this.dizi = dizi;
			this.sira = null;
			this.acik = 0;
			this.siralar = siralar();
		}
	}
	class Duzen {
		constructor(dizi) {
			this.ana = this.son = new Kurulu(dizi);
			this.kopyalar = new Map();
			this.sira = null;
			this.acik = 0;
			this.degisti = true;
			this.siralar = siralar();
		}
	}
	const bos = new Duzen(null);
	let duzen = bos, bagli = bos.ana;
	let kose = null, gercekKose = null, blok = null, gercekBlok = null;
	const bloklar = [];

	function bagla(g, k) {
		if (bagli !== k) asil.bindVertexArray.call(g, (bagli = k).dizi);
	}
	function sirala(g, k, t) {
		if (k.sira !== t) asil.bindBuffer.call(g, SIRA, k.sira = t);
	}
	function koseyi(g, t) {
		if (gercekKose !== t) asil.bindBuffer.call(g, KOSE, gercekKose = t);
	}
	function blogu(g, t) {
		if (gercekBlok !== t) asil.bindBuffer.call(g, BLOK, gercekBlok = t);
	}
	function tamponu(g, hedef) {
		if (hedef === KOSE) koseyi(g, kose);
		else if (hedef === BLOK) blogu(g, blok);
		else if (hedef === SIRA) {
			bagla(g, duzen.ana);
			sirala(g, duzen.ana, duzen.sira);
		}
	}

	function kopyasi(g, d, t) {
		let k = d.kopyalar.get(t);
		if (k === undefined) {
			d.kopyalar.set(t, k = new Kurulu(g.createVertexArray()));
			(t.duzenler ??= []).push(d);
		}
		return k;
	}

	function esitle(g) {
		const d = duzen, t = d.acik & 1 << KOPYA ? d.siralar[KOPYA].tampon : null, k = t ? kopyasi(g, d, t) : d.ana;
		bagla(g, k);
		sirala(g, k, d.sira);
		if (!d.degisti && d.son === k) return;
		d.degisti = false;
		d.son = k;
		let kalan = d.acik | k.acik;
		while (kalan !== 0) {
			const i = 31 - Math.clz32(kalan), bit = 1 << i;
			kalan ^= bit;
			if ((d.acik ^ k.acik) & bit) {
				k.acik ^= bit;
				(d.acik & bit ? asil.enableVertexAttribArray : asil.disableVertexAttribArray).call(g, i);
			}
			if (!(d.acik & bit)) continue;
			const x = d.siralar[i], y = k.siralar[i];
			if (x.tampon !== y.tampon || x.yer !== y.yer || x.adim !== y.adim || x.boy !== y.boy || x.tur !== y.tur || x.norm !== y.norm || x.tam !== y.tam) {
				koseyi(g, x.tampon);
				if (x.tam) asil.vertexAttribIPointer.call(g, i, x.boy, x.tur, x.adim, x.yer);
				else asil.vertexAttribPointer.call(g, i, x.boy, x.tur, x.norm, x.adim, x.yer);
				y.tampon = x.tampon;
				y.yer = x.yer;
				y.adim = x.adim;
				y.boy = x.boy;
				y.tur = x.tur;
				y.norm = x.norm;
				y.tam = x.tam;
			}
			if (x.bolen !== y.bolen) asil.vertexAttribDivisor.call(g, i, y.bolen = x.bolen);
		}
	}

	gl.bindVertexArray = function (dizi) {
		duzen = dizi === null ? bos : dizi.duzen ??= new Duzen(dizi);
	};
	gl.enableVertexAttribArray = function (i) {
		duzen.acik |= 1 << i;
		duzen.degisti = true;
	};
	gl.disableVertexAttribArray = function (i) {
		duzen.acik &= ~(1 << i);
		duzen.degisti = true;
	};
	const not = (i, boy, tur, norm, adim, yer, tam) => {
		const x = duzen.siralar[i];
		x.tampon = kose;
		x.boy = boy;
		x.tur = tur;
		x.norm = norm;
		x.adim = adim;
		x.yer = yer;
		x.tam = tam;
		duzen.degisti = true;
	};
	gl.vertexAttribPointer = function (i, boy, tur, norm, adim, yer) {
		not(i, boy, tur, norm, adim, yer, false);
	};
	gl.vertexAttribIPointer = function (i, boy, tur, adim, yer) {
		not(i, boy, tur, false, adim, yer, true);
	};
	gl.vertexAttribDivisor = function (i, n) {
		duzen.siralar[i].bolen = n;
		duzen.degisti = true;
	};
	for (const ad of ["vertexAttrib4f", "vertexAttribI4ui"]) {
		const son = [], oteki = ad === "vertexAttrib4f" ? "vertexAttribI4ui" : "vertexAttrib4f";
		asil[ad + " son"] = son;
		gl[ad] = function (i, x, y, z, w) {
			const s = son[i];
			if (s && s[0] === x && s[1] === y && s[2] === z && s[3] === w) return;
			son[i] = [x, y, z, w];
			asil[oteki + " son"][i] = undefined;
			asil[ad].call(this, i, x, y, z, w);
		};
	}

	gl.bindBuffer = function (hedef, t) {
		if (hedef === KOSE) {
			kose = t;
		} else if (hedef === BLOK) {
			blok = t;
		} else if (hedef === SIRA) {
			duzen.sira = t;
		} else {
			if (hedef === gl.TRANSFORM_FEEDBACK_BUFFER) coz(this);
			asil.bindBuffer.call(this, hedef, t);
		}
	};
	gl.bindBufferBase = function (hedef, i, t) {
		if (hedef === BLOK) {
			blok = t;
			if (bloklar[i] === t) return;
			bloklar[i] = gercekBlok = t;
		} else {
			coz(this);
		}
		asil.bindBufferBase.call(this, hedef, i, t);
	};
	const aralik = gl.bindBufferRange;
	gl.bindBufferRange = function (hedef, i, t, bas, boy) {
		if (hedef === BLOK) {
			blok = gercekBlok = t;
			bloklar[i] = undefined;
		} else {
			coz(this);
		}
		aralik.call(this, hedef, i, t, bas, boy);
	};
	// Çizimin yazacağı tampon, başka bir yere bağlı kalamaz.
	function coz(g) {
		koseyi(g, kose);
		blogu(g, blok);
	}
	for (const ad of ["bufferData", "bufferSubData", "getBufferSubData", "getBufferParameter"]) {
		const yap = gl[ad];
		gl[ad] = function (hedef, ...a) {
			tamponu(this, hedef);
			return yap.call(this, hedef, ...a);
		};
	}
	const kopyala = gl.copyBufferSubData;
	gl.copyBufferSubData = function (oku, yaz, ...a) {
		tamponu(this, oku);
		tamponu(this, yaz);
		kopyala.call(this, oku, yaz, ...a);
	};
	const tamponSil = gl.deleteBuffer, diziSil = gl.deleteVertexArray, dokuSil = gl.deleteTexture;
	gl.deleteBuffer = function (t) {
		if (t) {
			if (kose === t) kose = null;
			if (gercekKose === t) gercekKose = null;
			if (blok === t) blok = null;
			if (gercekBlok === t) gercekBlok = null;
			if (bagli.sira === t) bagli.sira = null;
			for (let i = 0; i < bloklar.length; i++) if (bloklar[i] === t) bloklar[i] = null;
			for (const y of bagli.siralar) if (y.tampon === t) y.tampon = undefined;
			for (const d of t.duzenler ?? []) {
				kaldir(this, d.kopyalar.get(t));
				d.kopyalar.delete(t);
			}
		}
		tamponSil.call(this, t);
	};
	gl.deleteVertexArray = function (dizi) {
		if (!dizi) return;
		const d = dizi.duzen;
		if (!d) return diziSil.call(this, dizi);
		if (duzen === d) duzen = bos;
		kaldir(this, d.ana);
		for (const k of d.kopyalar.values()) kaldir(this, k);
		d.kopyalar.clear();
	};
	function kaldir(g, k) {
		if (!k) return;
		if (bagli === k) bagli = bos.ana;
		diziSil.call(g, k.dizi);
	}

	// Açık duran özellikler, karıştırma, derinlik
	const acik = [];
	for (const [ad, deger] of [["enable", true], ["disable", false]]) {
		const yap = gl[ad];
		gl[ad] = function (ne) {
			if (acik[ne] === deger) return;
			acik[ne] = deger;
			yap.call(this, ne);
		};
	}
	for (const [ad, ayri] of [["blendFunc", "blendFuncSeparate"], ["blendEquation", "blendEquationSeparate"], ["depthMask"], ["depthFunc"], ["cullFace"], ["frontFace"]]) {
		const yap = gl[ad], ayriYap = gl[ayri];
		let w, x, y, z;
		gl[ad] = function (a, b) {
			if (w === a && x === b && y === a && z === b) return;
			[w, x, y, z] = [a, b, a, b];
			yap.call(this, a, b);
		};
		if (ayri) gl[ayri] = function (a, b, c, d) {
			if (ayri === "blendEquationSeparate") [a, b, c, d] = [a, undefined, b, undefined];
			if (w === a && x === b && y === c && z === d) return;
			[w, x, y, z] = [a, b, c, d];
			if (b === undefined) ayriYap.call(this, a, c);
			else ayriYap.call(this, a, b, c, d);
		};
	}

	// Dokular
	const TUR = { [gl.TEXTURE_2D]: 0, [gl.TEXTURE_CUBE_MAP]: 1, [gl.TEXTURE_2D_ARRAY]: 2, [gl.TEXTURE_3D]: 3 };
	const dokular = new Array(128).fill(null);
	let birim = 0, gercekBirim = 0;
	const birimi = (g) => {
		if (gercekBirim !== birim) asil.activeTexture.call(g, gl.TEXTURE0 + (gercekBirim = birim));
	};
	gl.activeTexture = function (n) {
		birim = n - gl.TEXTURE0;
	};
	gl.bindTexture = function (hedef, t) {
		const i = birim * 4 + TUR[hedef];
		if (dokular[i] === t) return;
		dokular[i] = t;
		birimi(this);
		asil.bindTexture.call(this, hedef, t);
	};
	gl.deleteTexture = function (t) {
		if (t) for (let i = 0; i < 128; i++) if (dokular[i] === t) dokular[i] = null;
		dokuSil.call(this, t);
	};
	for (const ad of ["texImage2D", "texImage3D", "texSubImage2D", "texSubImage3D", "compressedTexImage2D", "compressedTexImage3D", "compressedTexSubImage2D",
		"compressedTexSubImage3D", "copyTexImage2D", "copyTexSubImage2D", "copyTexSubImage3D", "generateMipmap", "texParameteri", "texParameterf", "texStorage2D",
		"texStorage3D", "getTexParameter"]) {
		const yap = gl[ad];
		gl[ad] = function (...a) {
			birimi(this);
			return yap.apply(this, a);
		};
	}

	for (const ad of ["drawElements", "drawArrays", "drawElementsInstanced", "drawArraysInstanced"]) {
		const ciz = gl[ad];
		gl[ad] = function (a, b, c, d, e) {
			esitle(this);
			ciz.call(this, a, b, c, d, e);
		};
	}
})();
