# Arı Oyunu

![Kahraman bir kum tepesinde duruyor. Solda, mor-yeşil gökyüzünün altında dev arı kovanı yükseliyor](docs/gorsel/kovan.jpg)

Minik bir insan, ablasını kaçıran arıların peşine düşer. Bir kum havuzu onun için uçsuz bucaksız bir çöldür: kibritler ağaç gövdesi, düğmeler tekerlek, madeni paralar siper olur. Altı bölüm boyunca silah, pet ve özel güç toplar, sonunda Dev Kovan'a girip Kraliçe Arı'yla dövüşür.

Tek kişilik, üç boyutlu bir macera ve dövüş oyunu. Metinlerin tamamı Türkçe.

**[Tarayıcıda hemen oyna](https://skoc10.github.io/game-bee/)** (bilgisayarda, klavye ve fareyle)

| | |
|---|---|
| ![Kahraman, yüksük miğferli ve gazoz kapağı kalkanlı şövalye arıyla dövüşüyor](docs/gorsel/pusu.jpg) | ![Kahraman yusufçuğun sırtında bir yarıkta uçuyor, iki akıncı arı üstüne geliyor](docs/gorsel/ucus.jpg) |
| ![Gözlüklü dev bir köstebek, oyuncak tren vagonundaki kahramanı kovalıyor](docs/gorsel/vagon.jpg) | ![Kahraman, petek duvarlı taht odasında Kraliçe Arı'nın karşısında](docs/gorsel/kralice.jpg) |

## Oynamak

Oyun tarayıcıda, paket olarak ya da doğrudan Godot'yla açılır.

**[Tarayıcıda](https://skoc10.github.io/game-bee/).** Kurulum gerekmez; Chrome, Edge, Firefox ya da Safari'nin güncel sürümü, klavye ve fare yeter. İlk açılışta yaklaşık 200 MB iner ve tarayıcıda saklanır, sonraki açılışlar birkaç saniyedir. İlerleme de o tarayıcıda durur; site verilerini silerseniz kayıt da gider. Siteyi kendiniz çıkarmak için [Tarayıcıda yayınlamak](#tarayıcıda-yayınlamak) bölümüne bakın.

**Godot'yla.** [Godot 4.7.2](https://godotengine.org/download/archive/4.7.2-stable/) ve [Git LFS](https://git-lfs.com) kurulu olmalı. İlk satır modelleri ve sesleri indirir, ikincisi projeyi hazırlar (ilk seferde birkaç dakika sürer), üçüncüsü oyunu açar.

```bash
git lfs pull
```

```bash
godot --headless --path . --import
```

```bash
godot --path .
```

**Paketle.** Mac ve Windows paketleri depoda durmaz, [tek komutla](#paket-almak) üretilir. Sonra Mac'te `cikti/mac/Arı Oyunu.app`, Windows'ta `cikti/windows/Ari Oyunu.exe` çift tıklanarak açılır. Mac'te macOS 14 ya da üstü gerekir.

İlk açılışta oyun, görüntüleri o bilgisayara göre hazırlar ve ilerlemeyi gösterir. M3 Pro'da paketle bir buçuk dakika sürüyor; Godot'yla ya da daha yavaş bir bilgisayarda birkaç dakikayı bulabilir. Sonraki açılışlar birkaç saniyedir. Mac'te uygulamayı başka klasöre taşırsanız ya da yeniden paketlerseniz hazırlık bir kez daha çalışır; bu yüzden önce yerine koyup sonra açın.

Oyun bir M3 Pro'da 1080p'de, en ağır mekânda bile saniyede ortalama 80 karenin üstünde çalışıyor. Daha yavaş bir bilgisayarda Ayarlar'dan görüntü kalitesini düşürün.

## Tuşlar

| Tuş | İş | Tuş | İş |
|---|---|---|---|
| W A S D, fare | Yürüme, kamera | Q | Özel güç (basılı tut: seç) |
| Sol tık | Vuruş | G | Bopçu at |
| Sağ tık | Nişan | F | Ayak bıçağıyla tekme: çok sert vurur, kalkanı açar |
| Boşluk | Zıplama; havada basılı tut: süzül | T | Meşale |
| Shift | Sıyrılma; uçarken takla | R | Pet çağır, değiştir |
| E | Topla, aç, konuş, bin; uçarken otomatik pilot | H | Nektar iç |
| 1-4 | Silah seç | P | Pusula: gideceğin yeri yaz |
| Tab | Çanta ve lisans | Esc | Duraklat |

Bütün tuşlar Ayarlar'dan değiştirilebilir. Oyun, eski fotoğraf makinelerinin içinde yaşayan Kameraman adamlara fotoğraf çektirince kaydedilir; boss yenince ve yeni bir yere varınca da kendiliğinden kaydeder.

### Zorlanırsanız

- **Kolay mod** (Ayarlar): yarı hasar alır, daha çok verirsiniz. İstediğiniz an açıp kapatın.
- Aynı boss'a her yenilişinizde boss biraz zayıflar.
- Uçarken **E**'ye basın: otomatik pilot yolu uçar, paraları toplar, engellerden kaçar. Size arılara ok atmak kalır.
- Ayak bıçağınız varsa tekmeyi (**F**) sık kullanın; iki saniyede bir, kılıçtan çok daha sert vurur.
- Bir yere sıkışırsanız duraklatıp **Takıldım**'ı seçin.
- Dövüşte parlayan dev düğmeye vurun, arıların üstüne yuvarlansın. Dev kibritin başına vurun, tutuşsun.

## Geliştirmek

| İş | Komut |
|---|---|
| Bütün testler | `arac/test.sh` |
| Tek test dosyası | `arac/test.sh test_dovus.gd` |
| Oyunu bota baştan sona oynatmak | `godot --headless --fixed-fps 60 --path . res://arac/bot.tscn -- bas=tepe bit=kralice sinir=7200 gorev_siniri=1500` |
| Bir mekânı rastgele gezdirip sıkışılan yer aramak | `godot --headless --fixed-fps 60 --path . res://arac/gezgin.tscn -- mekan=magara sure=900` |
| Modelleri yeniden üretmek (Blender 5.3) | `blender/uret.sh` |
| Sesleri yeniden üretmek | `arac/ses/uret.sh` |

Bot, oyunun baştan sona bitirilebildiğini birkaç dakikada denetler. `acemi=1` eklenince ilk kez oynayan biri gibi oynar, `kolay=1` kolay modu açar. Bütün seçenekleri [arac/bot.gd](arac/bot.gd) dosyasının başında yazıyor.

### Paket almak

Godot'nun 4.7.2 dışa aktarma şablonları kurulu olmalı (Editör > Dışa Aktarma Şablonlarını Yönet).

```bash
arac/paket.sh
```

Mac, Windows ve tarayıcı paketlerini çıkarır. Yalnızca biri için sonuna `mac`, `windows` ya da `web` yazın. Mac ve Windows paketinde Godot penceresi kısa süre açılır; çizim programları ancak öyle pakete girer ve ilk açılış kısalır.

Başkasına göndermek için `cikti/mac/Ari Oyunu.zip` hazırdır. Mac paketi bir Apple geliştirici sertifikasıyla imzalı değildir. Başka bir Mac'e gönderirseniz ilk açılışta macOS engeller; oradan Sistem Ayarları > Gizlilik ve Güvenlik > Yine de Aç denmesi gerekir.

### Tarayıcıda yayınlamak

`arac/paket.sh web` siteyi `cikti/web` klasörüne koyar. Aşağıdaki komut onu GitHub Pages'te herkese açar; [GitHub'ın `gh` aracı](https://cli.github.com) kurulu ve hesabınıza giriş yapılmış olmalı.

```bash
arac/yayinla.sh
```

İlk yayında 215 MB yüklenir; yavaş bir bağlantıda uzun sürebilir. Komut yarıda kalırsa yeniden çalıştırın, kaldığı yerden sürer. Sonraki yayınlarda yalnızca değişen dosyalar gider. Site `gh-pages` dalına tek commit olarak konur ve her yayında dal baştan yazılır, böylece eski sürümler depoda yer tutmaz. GitHub Pages ayda yaklaşık 100 GB trafiğe izin verir; bu, kabaca 490 yeni oyuncu demektir. Daha önce oynamış birine yalnızca değişen parçalar yeniden iner.

## Belgeler

- [Oyun planı](docs/oyun-plani.md): hikâye, bölümler, silahlar, arılar, boss'lar ve sayılar
- [Kodun yapısı](docs/yapi.md): neyin nerede durduğu, yeni arı, boss, mekân eklemek
- [Kaynaklar ve lisanslar](docs/kaynaklar.md): dışarıdan alınan modeller ve yazı tipi
