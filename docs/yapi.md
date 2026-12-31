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
| `arayuz/` | Ana menü, göstergeler, pencereler |
| `golgelendirici/`, `malzeme/`, `doku/` | Görünüş |
| `model/`, `ses/` | Üretilmiş modeller ve sesler; elle düzenlenmez |
| `blender/`, `arac/ses/` | O modelleri ve sesleri üreten betikler |
| `arac/` | Kendi kendine oynayan bot, kare çekme, test komutu |
| `test/` | GUT testleri |

## Nasıl bir araya geliyor

- **İlerleme tek yerde.** `Oyun` seviye, can, para, çanta, silah, görev ve olayları tutar. Kayıt dosyasına yalnızca bu yazılır. Bir şeyin bir kez olması gerekiyorsa `Oyun.isaretle("ad")` ile işaretlenir, `Oyun.oldu("ad")` ile sorulur.
- **Görevler sırayladır.** `veri/gorevler.json` sırayı verir. Mekân bir görevi `Oyun.gorev_bitir("kimlik")` ile bitirir. Sırası gelmeden biten görev unutulmaz, sırası gelince kendiliğinden geçilir.
- **Mekân kendini kurar.** Her mekân `Mekan`'dan türer: `_kur()` eşyaları, girişleri, sandıkları ve karşılaşmaları koyar, `_basla()` kahraman geldikten sonra çalışır. Sahne dosyaları neredeyse boştur.
- **Vuruş tek yoldan geçer.** Vuran `Hasar.yeni(...)` kurar, `Dovus` kimin vurulduğuna bakar, düşman `hasar_al` ile YOK, VURDU ya da KESTI döner.
- **Aynı anda en çok iki arı saldırır.** Arı saldırmadan önce `Dovus.sira_al` ile sıra ister.
- **Ara sahne `await` ile yazılır.** `Sinema.basla()`, `Sinema.kamera(...)`, `await Sinema.konus(...)`, `await Sinema.bitir()`. E basılı tutulunca beklemeler anında biter; bu yüzden sahnenin sonucu hiçbir zaman beklemenin içine konmaz.

## Yeni bir şey eklemek

**Arı:** `veri/arilar.json`'a bir satır ve `arilar/` içinde `Dusman`'dan türeyen bir betik (`_kur`, `_davran`). Satırdaki `betik` ve `model` alanları ikisini bağlar; var olan bir betikle yalnızca sayıları ve görünüşü değişen bir arı da eklenebilir. Mekânda `bulusma(...)` ile karşılaşmaya konur.

**Boss:** `veri/bosslar.json`'a bir satır ve `Boss`'tan türeyen bir betik. `_hazirla()` saldırıları listeler; her saldırının `_basla_<ad>()` ve `_saldir_<ad>(dt)` işlevi vardır. Uyarı süresi 0,6 saniyenin altına inmez; bunu test denetler.

**Silah:** `veri/silahlar.json` ve `veri/tarifler.json`'a birer satır, `model/<ad>.glb`.

**Mekân:** `veri/mekanlar.json`'a bir satır (pusula, lisans ve kayıt buradan okur), `Mekan`'dan türeyen bir betik ve boş bir sahne. Altı şey gerekir: aranacak ad, öne çıkan araç, yeni bir arı, kendi malzemesinden bir boss, sandıklar ve girişte bir fotoğraf makinesi. `test/test_yerler.gd` listesine ekleyin; sandığın ve fotoğraf yerinin oyuncuyu sıkıştırmadığına bakar.

**Model:** `blender/` içindeki betiğe ekleyip `blender/uret.sh <betik>` çalıştırın. Malzemeler adlarıyla eşleşir: Blender'daki `ahsap_acik`, Godot'ta `malzeme/ahsap_acik.tres` olur. Blender'da −Y'ye bakan yüz, Godot'ta +Z'ye bakar.

**Ses:** `arac/ses/efekt.py` ya da `muzik.py` içine bir işlev, sonra `arac/ses/uret.sh <ad>`.

## Bilinmesi iyi olanlar

- `WorkerThreadPool` ile çalışan işlevlerde (arazi, çimen örtüsü) bütün değişkenler türlü olmalı; türsüz işlem arada bir çökertiyor.
- `AriBedeni` kendi ölçeğini her karede yazar. Arıyı büyütmek için bedenin ilk çocuğunu ölçekleyin.
- Godot `IŞIK` sözcüğünü küçültünce `işik` yapıyor. Pusuladaki arama kendi Türkçe harf eşlemesini kullanır (`dunya/pusula_izi.gd`, `sade`).
- Bot (`arac/bot.gd`) pakette de durur, çünkü mekânlar ona yol gösteren `bot_yap` işlevini taşır.
