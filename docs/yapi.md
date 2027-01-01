# Kodun yapısı

Oyunun ne olduğu [oyun planında](oyun-plani.md), nasıl çalıştırıldığı [README](../README.md)'de. Burada kodun nerede durduğu ve yeni bir şeyin nasıl eklendiği var. Her betiğin ilk satırı ne işe yaradığını söyler.

## Klasörler

| Klasör | İçinde ne var |
|---|---|
| `cekirdek/` | Her sahnede açık duran ortak parçalar: ilerleme, kayıt, dövüş hakemi, ses, efekt, ara sahne, geçiş, ödül |
| `veri/` | Oyunun bütün sayıları ve metinleri: arılar, boss'lar, silahlar, tarifler, görevler, mekânlar, denge |
| `kahraman/` | Oyuncunun yönettiği karakter, bedeni, hareketleri, kamerası, özel güçleri |
| `arilar/`, `bosslar/` | Düşmanlar. Ortak davranış `arilar/dusman.gd` ve `bosslar/boss.gd` içinde |
| `petler/`, `karakterler/`, `esya/` | Dostlar, konuşulan kişiler, atılan ve toplanan şeyler |
| `dunya/` | Mekânlar ve içlerine konan her şey. Ortak yan `dunya/mekan.gd` |
| `arayuz/` | İlk açılış hazırlığı, ana menü, göstergeler, pencereler |
| `golgelendirici/`, `malzeme/`, `doku/` | Görünüş |
| `model/`, `ses/` | Üretilmiş modeller ve sesler; elle düzenlenmez |
| `blender/`, `arac/ses/` | O modelleri ve sesleri üreten betikler |
| `arac/` | Kendi kendine oynayan bot, rastgele gezen gezgin, kare çekme, test, paket ve yayın komutları |
| `arac/web/` | Tarayıcı sürümünün sayfası ve onu kuran betikler ([aşağıda](#tarayıcı-sürümü)) |
| `test/` | GUT testleri |

## Nasıl bir araya geliyor

- **İlerleme tek yerde.** `Oyun` seviye, can, para, çanta, silah, görev ve olayları tutar. Kayıt dosyasına yalnızca bu yazılır. Bir şeyin bir kez olması gerekiyorsa `Oyun.isaretle("ad")` ile işaretlenir, `Oyun.oldu("ad")` ile sorulur.
- **Görevler sırayladır.** `veri/gorevler.json` sırayı verir. Mekân bir görevi `Oyun.gorev_bitir("kimlik")` ile bitirir. Sırası gelmeden biten görev unutulmaz, sırası gelince kendiliğinden geçilir.
- **Mekân kendini kurar.** Her mekân `Mekan`'dan türer: `_kur()` eşyaları, girişleri, sandıkları ve karşılaşmaları koyar, `_basla()` kahraman geldikten sonra çalışır. Sahne dosyaları neredeyse boştur.
- **Vuruş tek yoldan geçer.** Vuran `Hasar.yeni(...)` kurar, `Dovus` kimin vurulduğuna bakar, düşman `hasar_al` ile YOK, VURDU ya da KESTI döner.
- **Aynı anda en çok iki arı saldırır.** Arı saldırmadan önce `Dovus.sira_al` ile sıra ister.
- **Çevre silahtır.** `VurulanEsya`'dan türeyen eşyalar (dev düğme, dev kibrit) kahramanın vuruşuna, okuna ve bopçusuna tepki verir. Vuran taraf `Dovus.esyalara_vur` çağırır, eşya `vuruldu(yon)` ile ne yapacağını bilir.
- **Zorluk kendini ayarlar.** `Oyun.yenilgi` hangi boss'a kaç kez yenildiğinizi tutar; `veri/denge.json` içindeki `yenildikce` boss'un canını ve hasarını buna göre düşürür.
- **Ara sahne `await` ile yazılır.** `Sinema.basla()`, `Sinema.kamera(...)`, `await Sinema.konus(...)`, `await Sinema.bitir()`. E basılı tutulunca beklemeler anında biter; bu yüzden sahnenin sonucu hiçbir zaman beklemenin içine konmaz.

- **Oyun `arayuz/hazirlik.tscn` ile açılır.** İlk açılışta bütün malzemeleri ve modelleri perdenin arkasında birer kez çizdirir, çünkü ekran kartının çizim programları ilk çizimde derlenir. Bitince `user://hazir.txt` yazar; sonraki açılışlarda doğrudan ana menüye geçer. Yeni bir paket açılınca, Godot'nun ya da işletim sisteminin sürümü değişince ve uygulama başka klasöre taşınınca yeniden yapılır; Mac'te o zaman da bir bölümü yeniden derlenebiliyor. Her şey hazırken bütün hazırlık iki saniyeden kısa sürer.

## Yeni bir şey eklemek

**Arı:** `veri/arilar.json`'a bir satır ve `arilar/` içinde `Dusman`'dan türeyen bir betik (`_kur`, `_davran`). Satırdaki `betik` ve `model` alanları ikisini bağlar; var olan bir betikle yalnızca sayıları ve görünüşü değişen bir arı da eklenebilir. Mekânda `bulusma(...)` ile karşılaşmaya konur.

**Boss:** `veri/bosslar.json`'a bir satır ve `Boss`'tan türeyen bir betik. `_hazirla()` saldırıları listeler; her saldırının `_basla_<ad>()` ve `_saldir_<ad>(dt)` işlevi vardır. Uyarı süresi 0,6 saniyenin altına inmez; bunu test denetler.

**Vurulunca işe yarayan eşya:** `VurulanEsya`'dan türeyen bir betik; `hazir()`, `vurus_yeri()` ve `vuruldu(yon)` yeter. Örnekleri `dunya/dev_dugme.gd` ve `dunya/dev_kibrit.gd`.

**Silah:** `veri/silahlar.json` ve `veri/tarifler.json`'a birer satır, `model/<ad>.glb`.

**Mekân:** `veri/mekanlar.json`'a bir satır (pusula, lisans ve kayıt buradan okur), `Mekan`'dan türeyen bir betik ve boş bir sahne. Altı şey gerekir: aranacak ad, öne çıkan araç, yeni bir arı, kendi malzemesinden bir boss, sandıklar ve girişte bir fotoğraf makinesi. `test/test_yerler.gd` listesine ekleyin: sandığın ve fotoğraf yerinin oyuncuyu sıkıştırmadığına, sandığın açılış sahnesinin göründüğüne (kapağı duvara girmez, kameranın önü açıktır), her kapıya yürünebildiğine bakar. Sonra gezgini orada gezdirin (`arac/gezgin.gd`): içinden çıkılamayan köşeleri, haritanın dışına düşülen yerleri ve kameranın kahramanı göremediği noktaları yazar. Bot hep doğru yoldan gittiği için bunları görmez.

**Model:** `blender/` içindeki betiğe ekleyip `blender/uret.sh <betik>` çalıştırın. Malzemeler adlarıyla eşleşir: Blender'daki `ahsap_acik`, Godot'ta `malzeme/ahsap_acik.tres` olur. Blender'da −Y'ye bakan yüz, Godot'ta +Z'ye bakar.

**Ses:** `arac/ses/efekt.py` ya da `muzik.py` içine bir işlev, sonra `arac/ses/uret.sh <ad>`.

## Tarayıcı sürümü

Masaüstündeki Forward+ çizicisi tarayıcıda yok; oyun orada Compatibility (WebGL 2) ile çizilir. O çizicide hacimli sis, lamba halesi, uzak bulanıklığı, yere düşen işaretler ve doğru çalışan bir ışıma bulunmaz. Görüntü masaüstüne benzesin diye bunlar üç yerde tamamlanır:

| Nerede | Ne yapar |
|---|---|
| `cekirdek/cizici.gd`, `pus.gd`, `damga.gd`, `sacinti.gd` | Eksik özelliklerin karşılıkları. Hangi çizicide olunduğunu `Cizici.sade` söyler; masaüstünde hiçbiri çalışmaz |
| `golgelendirici/renk.gdshaderinc` | İki çizicinin renk farkı |
| `arac/web/yama.py` | Motorun içindeki çizim programlarının birkaç satırını değiştirir: renkler, ışıma, sis, uzak bulanıklığı. Motor yeniden derlenmez. Aradığı satırı bulamazsa (Godot sürümü değişmişse) hata verir |
| `arac/web/tampon.js`, `durum.js`, `programlar.js` | Motorun WebGL çağrılarını sarar: 1'den parlak renkler için geniş görüntü tamponu, değişmeyen durumu yeniden göndermemek, çizim programlarını oyunu durdurmadan derlemek |
| `arac/web/sayfa.html`, `sayfa.js`, `isci.js` | Yükleme ekranı, parça parça indirme, fare kilidi, tam ekran, hata pencereleri. Oyun sayfayla `cekirdek/sayfa.gd` üzerinden konuşur |
| `arac/web/paketle.py` | Oyunu ve motoru 16 MB'lık sıkışmış parçalara böler, siteyi kurar |
| `cekirdek/akicilik.gd` | Kare hızı 50'nin altında kalırsa çözünürlüğü basamak basamak düşürür |

Yeni bir şey eklerken tarayıcıyı bozmamak için:

- Özel gölgelendiricide renk okurken `dog()`, yazarken `cik()` kullanın (`#include "renk.gdshaderinc"`). Masaüstünde ikisi de rengi olduğu gibi bırakır.
- Nesneye özel değer `instance uniform` ile değil `ORNEK` ile tanımlanır, `Cizici.deger_ver` ile verilir. Saydamlaştırmak için `Cizici.saydamlik`, yere işaret için `Decal` yerine `Damga` var.
- Bir mekânda aynı anda görünen ayrı hazırlık (program, köşe düzeni, karıştırma) sayısı 96'yı geçmemeli. Geçince Mac'te tarayıcı hepsini her karede yeniden kurar, kare hızı yarıya iner. En kalabalık mekân şimdi 77'de. Yeni eşyaya önce var olan malzemeleri verin.
- Tarayıcıda hızı çoğunlukla çizilen parça sayısı belirler. Küçük ve durağan parçaları tek modelde ya da `MultiMesh`'te toplayın.
- Bir malzemenin çizim programı ilk kez göründüğünde derlenir ve o bitene kadar nesne görünmez. Perde açılmadan önce `Cizici.hazirla` kamerayı altı yöne çevirip çevredekileri derletir. Oyunun ortasında beliren yeni bir etkiyi `Efekt.hazirla` içinde bir kez görünmeden çizdirin.
- `MultiMesh`'i oyun sırasında dolan nesneye `custom_aabb` verin. Yoksa `pus.gd` onu o anki boş hâline bakıp küçük sanar ve hiç göstermez.
- Fare kilidi, tam ekran ve ses ancak oyuncunun tıkından sonra açılır. Fareyi `Input.mouse_mode` ile değil `Ekran.fare(true)` ve `Ekran.fare(false)` ile alıp bırakın.
- Kameranın uzak sınırını değiştirmeyin; uzak bulanıklığı motorun varsayılan değerleriyle hesaplanır. Uzağı kesmek için `visibility_range_end` kullanın.

Denemek için `arac/paket.sh web`, sonra `python3 -m http.server -d cikti/web` yazıp tarayıcıda `localhost:8000` adresini açın.

## Bilinmesi iyi olanlar

- `WorkerThreadPool` ile çalışan işlevlerde (arazi, çimen örtüsü) bütün değişkenler türlü olmalı; türsüz işlem arada bir çökertiyor.
- `AriBedeni` kendi ölçeğini her karede yazar. Arıyı büyütmek için bedenin ilk çocuğunu ölçekleyin.
- Çarpışma katmanları: 1 dünya, 2 kahraman, 4 düşman, 8 yere saçılan parçalar, 16 yalnızca kameranın çarptığı kabuklar (`Mekan.KAMERA_KATMANI`), 32 yalnızca kahramanı ve ara sahne kameralarını durduran ince parçalar (`Mekan.SUS_KATMANI`: maden direkleri, tabelalar). Oyun kamerası 32'yi görmez, yoksa her direkte öne zıplar.
- Görünmez duvar (`Mekan.duvar`) kamerayı da durdurur. İçinden bir araç geçecekse önce kaldırın (`dunya/maden.gd`, `_durak_duvarlari`).
- Kahraman denediği her yönde takılıp kalırsa oyun onu kendiliğinden en son sağlam yerine koyar (`Kahraman._her_yon_kapali`). Tek duvara yaslanmak bunu başlatmaz.
- Ağzı açık bir eşyanın içine girilebiliyorsa adını `Mekan.AGZI_ACIK` listesine ekleyin; çarpışması dolu bir kabuk olur.
- Kameranın kolu, başladığı noktada değdiği cismi görmez. Bu yüzden kahraman bir eşyaya yaslanınca kol önce yana kaydırılır (`KameraKolu._yana`). Ara sahne kamerası için boş yer `Sinema.acik_yer` ile aranır.
- Küresel ışığı (SDFGI) açmayın: kahraman yürüdükçe ışık hacmi yeniden hesaplanır, kareler 37 milisaniyeye uzar. Yerden yansıyan ışık `golgelendirici/gok.gdshader` içindeki `yer` rengidir; zemini kum olmayan bir açık mekânda onu değiştirin. İçi loş görünmesi gereken bir kap için `golgelendirici/pas.gdshader`'ın `kap` ayarı var (mangal onu kullanır).
- Otomatik pilotun yolu elle çizilmez; `Ucus._duraklari_koy` onu paralardan ve engellerden çıkarır. Yarık'a para ya da engel ekleyince `test/test_ucus.gd` pilotun paraları topladığını ve çarpmadığını denetler.
- Binekten atılan ok bineğin hızını taşır (`Ok.tasiyan`) ve hedefine kıvrılır (`Ok.hedef`); bunlar olmadan ok, yan yana uçan arının arkasından geçer.
- Özel gölgelendiricide `ALPHA = …` değil `ALPHA *= …` yazın; yoksa kameraya yaklaşan arı silikleşmez.
- Uçurumu olan bir mekânda arılar `Dusman._karada` ile kahramanın yetişebileceği yerde tutulur.
- Godot `IŞIK` sözcüğünü küçültünce `işik` yapıyor. Pusuladaki arama kendi Türkçe harf eşlemesini kullanır (`dunya/pusula_izi.gd`, `sade`).
- Bot (`arac/bot.gd`) pakette de durur, çünkü mekânlar ona yol gösteren `bot_yap` işlevini taşır. `acemi=1` ile ilk kez oynayan biri gibi oynar: saldırıların çoğundan kaçamaz, duraksar, boss'a bopçu atmaz. Zorluğu değiştirince bununla ölçün.
- Paketteki oyun komut satırında sahne adı kabul etmez. Botu ya da kare çekmeyi paketin içinden çalıştırmak için `-- arac=bot bas=tepe …` yazın (`arac=kare` de olur).
- `arac/paket.sh` her paketten önce `.godot/exported` klasörünü siler. Öteki paketin çıktısı orada kalırsa çizim programlarının çoğu yeni pakete girmez; yarım kalmış bir çıktı varsa oyun açılışta çöker.
- Mac'te ilk açılış uzun sürüyorsa `arac/kare.gd`'yi `derleme=1` ile çalıştırın; hangi anda kaç işlem hattı derlendiğini yazar. Paket, Metal'in her şeyi baştan derlemesini `GODOT_MTL_SHADER_LOAD_STRATEGY=lazy` ortam değişkeniyle önler (`export_presets.cfg`); Godot'yla açarken kendiniz verebilirsiniz.
