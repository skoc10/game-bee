// Çizim programlarını oyunu durdurmadan derler. Sayfa, tampon.js'ten sonra, motoru başlatmadan önce çalıştırır.
//
// Motor her malzemeyi, üstüne düşen ışık türlerine göre ayrı programlara böler ve her birinin derlenmesini bekler. Bir mekânda
// birkaç yüz program birikir: ilk açılışta sayfa 20-30 saniye donar, oyunda da her yeni malzemede takılırdı. Burada:
//
// 1. Yalnızca ışık türleriyle ayrılan programlar tek programda birleşir; olmayan ışığın sayısı sıfır verilir.
// 2. Program ilk kez çizileceği anda sıraya girer, arka planda birkaçı birden derlenir. O bitene kadar aynı malzemenin hazır
//    olan sade hâli çizilir; o da yoksa cisim o karede atlanır. Yükleme perdesi, atlanan çizim kalmayınca (programlar.kalan)
//    açılır. Derinlik ve gölge programları küçüktür, beklenir: duran lambanın gölgesi yalnızca bir kez çizilir.
// 3. Programda zaten duran değer yeniden gönderilmez; tarayıcıda her gönderme ayrı bir iş olduğundan kare hızı artar.
//
// Programların azlığı hız için de gerekir: Mac'te tarayıcı, bir karede 96'dan çok ayrı hazırlık (program, köşe düzeni ve
// karıştırma birlikte) görürse hepsini her karede baştan kurar ve kare süresi iki katına çıkar. Güneşsiz mekânlarda gölgeli
// küresel, gölgeli konik ve gölgesiz lambalar bu yüzden tek programdadır; hangisinin yanacağını ek_isik söyler.
window.programlar = (() => {
	const gl = WebGL2RenderingContext.prototype;
	const BITTI_MI = 0x91b1;           // COMPLETION_STATUS_KHR
	const asil = {};
	for (const ad of ["createShader", "shaderSource", "compileShader", "getShaderParameter", "getShaderInfoLog", "createProgram", "attachShader", "detachShader",
		"linkProgram", "getProgramParameter", "getProgramInfoLog", "useProgram", "getActiveUniform", "getUniformLocation", "getUniformBlockIndex",
		"uniformBlockBinding", "uniform1i", "uniform1iv", "uniform1ui", "uniform3f"]) asil[ad] = gl[ad];

	const SECENEK = /^(DISABLE_(LIGHTMAP|LIGHT_\w+|REFLECTION_PROBE|FOG)|USE_(RADIANCE_MAP|SUN_SCATTER|DEPTH_FOG|LIGHTMAP\w*|SH_LIGHTMAP|MULTIVIEW|ADDITIVE_LIGHTING)|ADDITIVE_\w+|SHADOW_MODE_\w+|LIGHT_USE_\w+|BASE_PASS|RENDER_\w+|SECOND_REFLECTION_PROBE|LIGHTMAP_\w+|APPLY_TONEMAPPING)$/;
	const GOLGELI = /^(USE_ADDITIVE_LIGHTING|ADDITIVE_|SHADOW_MODE_|LIGHT_USE_)/;
	const ISIKSIZ = /^(USE_ADDITIVE_LIGHTING|ADDITIVE_|SHADOW_MODE_|LIGHT_USE_|DISABLE_(LIGHT|REFLECTION)|USE_RADIANCE_MAP|SECOND_REFLECTION_PROBE)/;
	const YUVARLAK = 1, KONIK = 2, SONDA = 4;      // programda olup çizimde kullanılmayanlar
	const LAMBALI = "LAMBALI", LAMBA = { ADDITIVE_OMNI: 1, ADDITIVE_SPOT: 2 };
	const DUZ_GOLGE = 30, KUP_GOLGE = 31;          // lambalı programların gölge dokuları: motorun kullanmadığı iki birim
	const GOLGE_YERI = { spot_shadow_texture: DUZ_GOLGE, omni_shadow_texture: KUP_GOLGE };
	const KOLTUK = Math.min(16, Math.max(4, navigator.hardwareConcurrency || 4));      // aynı anda derlenen en çok program

	const aileler = new Map(), sira = [], derlenen = [];
	let baglam = null, paralel = false, kare = 0, toplam = 0, bozuk = 0;
	let istenen = null, bagli = null, gercek = null;       // motorun seçtiği, yerine bağlanan, ekran kartındaki
	let atlanan = 0, yedekli = 0, kupte = 0, durum = [0, 0, 0, 0];
	let birim = 0, golgeBirimi = -1, bosGolge = null;      // motorun seçtiği doku birimi; lamba gölgelerini bağladığı birim
	const golge = { [gl.TEXTURE_2D]: null, [gl.TEXTURE_CUBE_MAP]: null };

	// Programdaki bir değişkenin yeri ve orada en son duran değer.
	class Yer {
		constructor(cesit, ad) {
			this.cesit = cesit;
			this.ad = ad;
			this.yer = null;
			this.sayi = NaN;
			this.dizi = null;
			this.birim = cesit.lambali ? GOLGE_YERI[ad] : undefined;
		}
	}

	// Bir malzemenin bütün çeşitlerinde ortak olanlar: kaynağın seçenek dışındaki bölümü, doku sıraları, veri blokları.
	class Aile {
		constructor(metinler) {
			this.metinler = metinler;
			this.cesitler = new Map();
			this.sabit = new Map();
			this.bloklar = new Map();
			this.blokAdlari = [];
			const sayilar = {}, gorulen = new Set();
			this.degiskenler = [];
			for (const m of metinler) {
				for (const [, ad, n] of m.matchAll(/^#define (\w+) (\d+)u?$/gm)) sayilar[ad] = +n;
				for (const [, ad, n] of m.matchAll(/^\s*uniform\s+(?:(?:lowp|mediump|highp)\s+)?\w+\s+(\w+)\s*(?:\[\s*(\w+)\s*\])?\s*;/gm)) {
					if (gorulen.has(ad)) continue;
					gorulen.add(ad);
					this.degiskenler.push({ name: n ? ad + "[0]" : ad, size: n ? sayilar[n] || parseInt(n) || 1 : 1, type: gl.FLOAT });
				}
			}
		}

		cesit(secenekler) {
			const ad = [...secenekler].sort().join(" ");
			let c = this.cesitler.get(ad);
			if (!c) this.cesitler.set(ad, c = new Cesit(this, secenekler));
			return c;
		}
	}

	class Cesit {
		constructor(aile, secenekler) {
			this.aile = aile;
			this.secenekler = secenekler;
			this.program = null;
			this.derinlik = false;
			this.sirada = false;
			this.hazir = false;
			this.yerler = new Map();
			// gölgeli lambası henüz derlenmemiş cisim, lambasız hâliyle çizilebilir
			this.lambali = secenekler.has(LAMBALI);
			const golgeli = !this.lambali && secenekler.has("BASE_PASS") && (secenekler.has("ADDITIVE_OMNI") || secenekler.has("ADDITIVE_SPOT"));
			this.sade = golgeli ? aile.cesit(new Set([...secenekler].filter((s) => !GOLGELI.test(s)))) : null;
		}

		iste() {
			if (this.sirada) return;
			if (this.sade) this.sade.iste();
			this.sirada = true;
			sira.push(this);
		}

		derle() {
			const g = baglam, bas = "#version 300 es\n" + [...this.secenekler].map((s) => "#define " + s + "\n").join("");
			this.program = asil.createProgram.call(g);
			this.parcalar = [gl.VERTEX_SHADER, gl.FRAGMENT_SHADER].map((tur, i) => {
				const p = asil.createShader.call(g, tur);
				asil.shaderSource.call(g, p, bas + duzlestir(i && this.lambali ? lambala(this.aile.metinler[i]) : this.aile.metinler[i]));
				asil.compileShader.call(g, p);
				asil.attachShader.call(g, this.program, p);
				return p;
			});
			asil.linkProgram.call(g, this.program);
			derlenen.push(this);
			toplam++;
		}

		// Derlenmişse kullanıma açar. Bitip bitmediği sorulurken, istenmedikçe beklenmez.
		ac(bekle = false) {
			const g = baglam;
			if (paralel && !bekle && !asil.getProgramParameter.call(g, this.program, BITTI_MI)) return false;
			if (!asil.getProgramParameter.call(g, this.program, gl.LINK_STATUS)) {
				if (g.isContextLost()) return false;
				bozuk++;
				console.error("Program derlenemedi: " + [asil.getProgramInfoLog.call(g, this.program), ...this.parcalar.map((p) => asil.getShaderInfoLog.call(g, p))].join(" ").slice(0, 600));
				return true;
			}
			this.hazir = true;
			asil.useProgram.call(g, this.program);
			for (const y of this.yerler.values()) y.yer = asil.getUniformLocation.call(g, this.program, y.ad);
			for (const [ad, n] of this.aile.sabit) this.sabitle(ad, n);
			for (const [ad, n] of this.aile.bloklar) this.blokla(ad, n);
			asil.useProgram.call(g, gercek);
			for (const p of this.parcalar) g.deleteShader(p);
			this.parcalar = null;
			return true;
		}

		yer(ad) {
			let y = this.yerler.get(ad);
			if (!y) {
				this.yerler.set(ad, y = new Yer(this, ad));
				if (this.hazir) y.yer = asil.getUniformLocation.call(baglam, this.program, ad);
			}
			return y;
		}

		sabitle(ad, n) {
			const y = this.yer(ad);
			if (ad in GOLGE_YERI) golgeBirimi = n;
			if (y.birim !== undefined) n = y.birim;
			if (y.yer === null) return;
			if (typeof n === "number") {
				if (y.sayi !== n) asil.uniform1i.call(baglam, y.yer, n);
				y.sayi = n;
			} else {
				asil.uniform1iv.call(baglam, y.yer, n);
			}
		}

		blokla(ad, n) {
			const i = asil.getUniformBlockIndex.call(baglam, this.program, ad);
			if (i !== gl.INVALID_INDEX) asil.uniformBlockBinding.call(baglam, this.program, i, n);
		}

		kapat(eksik) {
			if (eksik & YUVARLAK) this.sifirla("omni_light_count");
			if (eksik & KONIK) this.sifirla("spot_light_count");
			if (eksik & SONDA) {                                     // kutusu olmayan sondanın içinde hiçbir nokta kalmaz
				const y = this.yer("refprobe1_box_extents");
				if (y.yer !== null && (y.dizi === null || y.dizi[0] !== -1)) {
					(y.dizi ??= new Float64Array(16)).fill(-1, 0, 3);
					asil.uniform3f.call(baglam, y.yer, -1, -1, -1);
				}
			}
		}

		sifirla(ad) {
			this.say(ad, 0);
		}

		say(ad, n) {
			const y = this.yer(ad);
			if (y.yer === null || y.sayi === n) return;
			y.sayi = n;
			asil.uniform1ui.call(baglam, y.yer, n);
		}
	}

	// Lambalı programın metni: iki ek ışık bölümü de içindedir, yalnızca ek_isik'in gösterdiği çalışır.
	function lambala(metin) {
		const degis = (eski, yeni) => {
			if (metin.split(eski).length !== 2) throw new Error("Gölgelendirici beklenenden farklı: " + eski);
			metin = metin.replace(eski, () => yeni);
		};
		degis("uniform lowp uint positional_shadow_index;", "uniform lowp uint positional_shadow_index;\nuniform lowp uint ek_isik;");
		degis("#if !defined(ADDITIVE_OMNI)\nfloat sample_shadow(", "#if 1\nfloat sample_shadow(");
		degis("	float omni_shadow = 1.0f;", "	if (ek_isik == 1u) {\n	float omni_shadow = 1.0f;");
		degis("#endif\n#ifdef ADDITIVE_SPOT\n	float spot_shadow = 1.0f;", "	}\n#endif\n#ifdef ADDITIVE_SPOT\n	if (ek_isik == 2u) {\n	float spot_shadow = 1.0f;");
		degis("#endif\n	diffuse_light *= albedo;\n	diffuse_light *= 1.0 - metallic;\n	vec3 additive_light_color", "	}\n#endif\n	diffuse_light *= albedo;\n	diffuse_light *= 1.0 - metallic;\n	vec3 additive_light_color");
		degis("shadow_atlas_pixel_size, shadow_coord);\n	spot_shadow", "shadow_atlas_pixel_size, positional_shadows[positional_shadow_index].shadow_matrix * vec4(shadow_coord.xyz, 1.0));\n	spot_shadow");
		return metin;
	}

	// Motor lambaları 128 gözlü yapı tablolarında tutar; program bağlanırken her gözün her alanı ayrı ayrı kaydedilir, binlerce
	// ad eder. Tablolar düz sayı dizisine çevrilir, göz okunacağı yerde yapıya dönüşür: programlar daha çabuk hazır olur.
	const TABLO = {
		LightData: ["position = A.xyz", "inv_radius = A.w", "direction = B.xyz", "size = B.w", "color = C.xyz", "attenuation = C.w", "cone_attenuation = D.x",
			"cone_angle = D.y", "specular_amount = D.z", "shadow_opacity = D.w", "pad = vec3(0.0)", "bake_mode = floatBitsToUint(E.w)", "area_width = F", "area_height = G"],
		PositionalShadowData: ["shadow_matrix = mat4(A, B, C, D)", "light_position = E.xyz", "shadow_normal_bias = E.w", "pad = vec3(0.0)", "shadow_atlas_pixel_size = F.w"],
	};
	const GOZ = { LightData: 7, PositionalShadowData: 6 };
	function duzlestir(metin) {
		const adlar = [];
		metin = metin.replace(/(LightData|PositionalShadowData) (\w+)\[MAX_LIGHT_DATA_STRUCTS\];\s*\};/g, (_, tur, ad) => {
			adlar.push(ad);
			const alanlar = TABLO[tur].map((a) => "	l." + a.replace(/\b[A-G]\b/g, (h) => `${ad}_duz[i + ${h.charCodeAt(0) - 65}u]`) + ";\n").join("");
			return `highp vec4 ${ad}_duz[MAX_LIGHT_DATA_STRUCTS * ${GOZ[tur]}];\n};\n${tur} ${ad}_al(highp uint i) {\n	${tur} l;\n	i *= ${GOZ[tur]}u;\n${alanlar}	return l;\n}`;
		});
		for (const ad of adlar) {
			for (let i = 0; (i = metin.indexOf(ad + "[", i)) >= 0;) {
				let j = i + ad.length + 1;
				for (let ic = 1; ic; j++) ic += metin[j] === "[" ? 1 : metin[j] === "]" ? -1 : 0;
				metin = metin.slice(0, i) + ad + "_al(" + metin.slice(i + ad.length + 1, j - 1) + ")" + metin.slice(j);
				i += ad.length;
			}
		}
		return metin;
	}

	// Lambalı program iki gölge dokusunu da ister. Lambası olmayan yerde birine boş bir gölge dokusu konur.
	function golgeleriBagla(g) {
		let sonra = false;
		for (const [hedef, yeri] of [[gl.TEXTURE_2D, DUZ_GOLGE], [gl.TEXTURE_CUBE_MAP, KUP_GOLGE]]) {
			const t = golge[hedef] ?? (bosGolge ??= bosGolgeler(g))[hedef];
			if (bagliGolge[hedef] === t) continue;
			bagliGolge[hedef] = t;
			etkinlestir.call(g, gl.TEXTURE0 + yeri);
			dokuBagla.call(g, hedef, t);
			sonra = true;
		}
		if (sonra) etkinlestir.call(g, gl.TEXTURE0 + birim);
	}

	function bosGolgeler(g) {
		const hepsi = {};
		etkinlestir.call(g, gl.TEXTURE0 + DUZ_GOLGE);
		for (const hedef of [gl.TEXTURE_2D, gl.TEXTURE_CUBE_MAP]) {
			dokuBagla.call(g, hedef, hepsi[hedef] = g.createTexture());
			g.texStorage2D(hedef, 1, gl.DEPTH_COMPONENT16, 1, 1);
			g.texParameteri(hedef, gl.TEXTURE_COMPARE_MODE, gl.COMPARE_REF_TO_TEXTURE);
			dokuBagla.call(g, hedef, null);
		}
		etkinlestir.call(g, gl.TEXTURE0 + birim);
		return hepsi;
	}

	function ayir(metin) {
		const son = metin.indexOf("\n\n"), secenekler = new Set();
		let kalan = "";
		for (const s of metin.slice(0, son).split("\n").slice(1)) {
			const ad = s.slice(8);
			if (SECENEK.test(ad)) secenekler.add(ad);
			else kalan += s + "\n";
		}
		return [secenekler, kalan + metin.slice(son)];
	}

	// Motorun istediği seçenekleri, aynı görüntüyü veren en az sayıda çeşide indirir.
	function sadelestir(secenekler, metin) {
		if (/^#define MODE_RENDER_DEPTH\s*$/m.test(metin)) return [new Set([...secenekler].filter((s) => s.startsWith("RENDER_"))), 0];
		if (/^#define MODE_UNSHADED\s*$/m.test(metin)) return [new Set([...secenekler].filter((s) => !ISIKSIZ.test(s))), 0];
		const s = new Set(secenekler);
		let eksik = 0;
		s.delete("DISABLE_FOG");
		if (s.has("BASE_PASS")) {
			if (s.delete("DISABLE_LIGHT_OMNI")) eksik |= YUVARLAK;
			if (s.delete("DISABLE_LIGHT_SPOT")) eksik |= KONIK;
			if (s.delete("DISABLE_REFLECTION_PROBE")) eksik |= SONDA;
			s.add("USE_RADIANCE_MAP");
		} else {
			for (const ad of ["DISABLE_LIGHT_OMNI", "DISABLE_LIGHT_SPOT", "DISABLE_REFLECTION_PROBE"]) s.add(ad);
			s.delete("USE_RADIANCE_MAP");
			s.delete("SECOND_REFLECTION_PROBE");
		}
		const ek = [...s].reduce((n, ad) => n || LAMBA[ad] || 0, 0);
		if (s.has("BASE_PASS") && s.has("DISABLE_LIGHT_DIRECTIONAL") && (ek !== 0 || !s.has("USE_ADDITIVE_LIGHTING"))) {      // gölgeli güneş de ek ışıktır
			s.delete("SHADOW_MODE_PCF_5");
			for (const ad of ["USE_ADDITIVE_LIGHTING", "ADDITIVE_OMNI", "ADDITIVE_SPOT", "SHADOW_MODE_PCF_13", LAMBALI]) s.add(ad);
			return [s, eksik, ek];
		}
		return [s, eksik, 0];
	}

	gl.createShader = function (tur) {
		const p = asil.createShader.call(this, tur);
		p.parca = tur === gl.FRAGMENT_SHADER ? 1 : 0;
		return p;
	};
	gl.shaderSource = function (p, metin) {
		if (metin.includes("scene_data_block")) {
			if (baglam !== this) {
				baglam = this;
				paralel = !!this.getExtension("KHR_parallel_shader_compile");
			}
			p.metin = metin;
		} else {
			asil.shaderSource.call(this, p, metin);
		}
	};
	gl.compileShader = function (p) {
		if (!p.metin) asil.compileShader.call(this, p);
	};
	gl.getShaderParameter = function (p, ne) {
		return p.metin ? true : asil.getShaderParameter.call(this, p, ne);
	};
	gl.attachShader = function (program, p) {
		if (p.metin) (program.metinler ??= [])[p.parca] = p.metin;
		else asil.attachShader.call(this, program, p);
	};
	gl.detachShader = function (program, p) {
		if (!p.metin) asil.detachShader.call(this, program, p);
	};
	gl.linkProgram = function (program) {
		if (!program.metinler) return asil.linkProgram.call(this, program);
		const [[kose, a], [parca, b]] = program.metinler.map(ayir);
		const ad = a + "\0" + b;
		let aile = aileler.get(ad);
		if (!aile) aileler.set(ad, aile = new Aile([a, b]));
		const [secenekler, eksik, ek] = sadelestir(new Set([...kose, ...parca]), a);
		program.cesit = aile.cesit(secenekler);
		program.cesit.derinlik = /^#define MODE_RENDER_DEPTH\s*$/m.test(a);
		program.eksik = eksik;
		program.ek = ek;
		program.yeni = true;
		program.metinler = null;
	};
	gl.getProgramParameter = function (program, ne) {
		if (!program.cesit) return asil.getProgramParameter.call(this, program, ne);
		return ne === gl.ACTIVE_UNIFORMS ? program.cesit.aile.degiskenler.length : true;
	};
	gl.getActiveUniform = function (program, i) {
		return program.cesit ? program.cesit.aile.degiskenler[i] : asil.getActiveUniform.call(this, program, i);
	};
	gl.getUniformLocation = function (program, ad) {
		return program.cesit ? program.cesit.yer(ad) : asil.getUniformLocation.call(this, program, ad);
	};
	gl.getUniformBlockIndex = function (program, ad) {
		if (!program.cesit) return asil.getUniformBlockIndex.call(this, program, ad);
		const adlar = program.cesit.aile.blokAdlari;
		return adlar.includes(ad) ? adlar.indexOf(ad) : adlar.push(ad) - 1;
	};
	gl.uniformBlockBinding = function (program, i, n) {
		if (!program.cesit) return asil.uniformBlockBinding.call(this, program, i, n);
		const { aile } = program.cesit, ad = aile.blokAdlari[i];
		if (aile.bloklar.get(ad) === n) return;
		aile.bloklar.set(ad, n);
		for (const c of aile.cesitler.values()) if (c.hazir) c.blokla(ad, n);
	};

	gl.useProgram = function (program) {
		const c = program === null ? undefined : program.cesit;
		if (c === undefined) {
			istenen = bagli = null;
			gercek = program;
			asil.useProgram.call(this, program);
			return;
		}
		if (c.derinlik && !c.hazir && !program.yeni) {
			c.sirada = true;
			c.derle();
			derlenen.pop();
			c.ac(true);
		}
		program.yeni = false;              // ilk bağlanış, motorun yerleri öğrenmesi içindir
		istenen = c;
		bagli = c.hazir ? c : c.sade !== null && c.sade.hazir ? c.sade : null;
		if (bagli === null) return;
		if (gercek !== bagli.program) asil.useProgram.call(this, gercek = bagli.program);
		if (program.eksik !== 0) bagli.kapat(program.eksik);
		if (bagli.lambali) bagli.say("ek_isik", program.ek);
	};

	const etkinlestir = gl.activeTexture, dokuBagla = gl.bindTexture, dokuSil = gl.deleteTexture, dokuAyari = gl.texParameteri;
	const sonDoku = {}, bagliGolge = {};
	gl.activeTexture = function (n) {
		birim = n - gl.TEXTURE0;
		etkinlestir.call(this, n);
	};
	gl.bindTexture = function (hedef, t) {
		sonDoku[hedef] = t;
		if (birim === golgeBirimi && hedef in golge) golge[hedef] = t?.golge ? t : null;
		dokuBagla.call(this, hedef, t);
	};
	gl.texParameteri = function (hedef, ne, deger) {
		if (ne === gl.TEXTURE_COMPARE_MODE && sonDoku[hedef]) sonDoku[hedef].golge = deger === gl.COMPARE_REF_TO_TEXTURE;
		dokuAyari.call(this, hedef, ne, deger);
	};
	gl.deleteTexture = function (t) {
		for (const hedef in golge) {
			if (golge[hedef] === t) golge[hedef] = null;
			if (bagliGolge[hedef] === t) bagliGolge[hedef] = null;
		}
		dokuSil.call(this, t);
	};

	const coz = (y) => y.cesit === bagli ? y : bagli === null ? null : bagli.yer(y.ad);
	for (const ad of ["uniform1i", "uniform1ui", "uniform1f"]) {
		const ver = gl[ad], sabit = ad === "uniform1i";
		gl[ad] = function (y, n) {
			if (!y) return;
			if (y.cesit === undefined) return ver.call(this, y, n);
			if (sabit && y.cesit !== bagli) y.cesit.aile.sabit.set(y.ad, n);
			y = coz(y);
			if (y === null || y.yer === null) return;
			if (y.birim !== undefined) n = y.birim;
			if (y.sayi === n) return;
			y.sayi = n;
			ver.call(this, y.yer, n);
		};
	}
	for (const ad of ["uniform2f", "uniform3f", "uniform4f", "uniform2i", "uniform3i", "uniform4i", "uniform2ui", "uniform3ui", "uniform4ui"]) {
		const ver = gl[ad];
		gl[ad] = function (y, ...n) {
			if (!y) return;
			if (y.cesit === undefined) return ver.call(this, y, ...n);
			y = coz(y);
			if (y === null || y.yer === null) return;
			if (y.dizi) y.dizi[0] = NaN;
			ver.call(this, y.yer, ...n);
		};
	}
	for (const tur of ["1f", "2f", "3f", "4f", "1i", "2i", "3i", "4i", "1ui", "2ui", "3ui", "4ui"]) {
		const ad = "uniform" + tur + "v", ver = gl[ad], sabit = tur === "1i";
		gl[ad] = function (y, d, bas = 0, n = d.length - bas) {
			if (!y) return;
			if (y.cesit === undefined) return ver.call(this, y, d, bas, n);
			if (sabit && y.cesit !== bagli) y.cesit.aile.sabit.set(y.ad, d.slice(bas, bas + n));
			y = coz(y);
			if (y === null || y.yer === null || ayni(y, d, bas, n)) return;
			ver.call(this, y.yer, d, bas, n);
		};
	}
	for (const tur of ["2", "3", "4", "2x3", "3x2", "2x4", "4x2", "3x4", "4x3"]) {
		const ad = "uniformMatrix" + tur + "fv", ver = gl[ad];
		gl[ad] = function (y, ters, d, bas = 0, n = d.length - bas) {
			if (!y) return;
			if (y.cesit === undefined) return ver.call(this, y, ters, d, bas, n);
			y = coz(y);
			if (y === null || y.yer === null || ayni(y, d, bas, n)) return;
			ver.call(this, y.yer, ters, d, bas, n);
		};
	}

	function ayni(y, d, bas, n) {
		if (n > 16) return false;
		const e = y.dizi ??= new Float64Array(16).fill(NaN);
		let fark = false;
		for (let i = 0; i < n; i++) {
			const x = d[bas + i];
			if (e[i] !== x) {
				e[i] = x;
				fark = true;
			}
		}
		return !fark;
	}

	for (const ad of ["drawElements", "drawArrays", "drawElementsInstanced", "drawArraysInstanced"]) {
		const ciz = gl[ad];
		gl[ad] = function (a, b, c, d, e) {
			if (istenen !== bagli) {
				istenen.iste();
				if (bagli === null) {
					atlanan++;
					if (this.getParameter(gl.DRAW_FRAMEBUFFER_BINDING)?.kup) kupte++;
					return;
				}
				yedekli++;
			}
			if (bagli !== null && bagli.lambali) golgeleriBagla(this);
			ciz.call(this, a, b, c, d, e);
		};
	}

	const dokula = gl.framebufferTexture2D;
	gl.framebufferTexture2D = function (hedef, yer, doku, ...a) {
		if (yer === gl.COLOR_ATTACHMENT0) {
			const cerceve = this.getParameter(gl.DRAW_FRAMEBUFFER_BINDING);
			if (cerceve) cerceve.kup = doku !== gl.TEXTURE_2D;
		}
		dokula.call(this, hedef, yer, doku, ...a);
	};

	requestAnimationFrame(function her() {
		requestAnimationFrame(her);
		kare++;
		for (let i = derlenen.length - 1; i >= 0; i--) if (derlenen[i].ac()) derlenen.splice(i, 1);
		while (sira.length && derlenen.length < KOLTUK) sira.shift().derle();
		durum = [atlanan, yedekli, sira.length + derlenen.length, kupte];
		atlanan = yedekli = 0;
	});

	return {
		// son karede atlanan çizim, sade hâliyle çizilen, derlenmekte olan program, yansıma sondalarında toplam atlanan
		durum: () => durum,
		// oyunun sorduğu: görüntü tamamlanana kadar kaç iş kaldı
		kalan: () => durum[0] + durum[1] + durum[2],
		sayim: () => ({ toplam, bozuk, aile: aileler.size, paralel }),
		dokum: () => [...aileler.values()].flatMap((a) => [...a.cesitler.values()].filter((c) => c.program).map((c) => [...c.secenekler].sort().join(" ") + (a.metinler[0].match(/^#define (MODE_\w+|USE_INSTANCING)\s*$/gm) ?? []).join(" ").replaceAll("#define", ""))),
	};
})();
