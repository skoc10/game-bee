# Arı Oyunu: Tasarım ve Geliştirme Planı

![Kahraman bir kum tepesinde duruyor. Solda, mor-yeşil gökyüzünün altında dev arı kovanı yükseliyor](gorsel/kovan.jpg)

Minik bir insan, kendisini sevmeyen arılarla mor-yeşil bir gökyüzünün altındaki çölde savaşır. Prenses olan ablası, sol tarafta yükselen dev kovanda tutulur. Oyuncu altı bölüm boyunca silah, pet ve özel güç toplar; son bölümde kovana girip ablasını kurtarır.

**Durum (1 Ocak 2027): sekiz aşamanın hepsi uygulandı, oyun baştan sona oynanıyor; tarayıcıda da çalışıyor.** Şimdiye dek onu testler ve kendi kendine oynayan bir bot bitirdi. İlk gerçek oyuncu Karakol uçuşuna kadar geldi; Kömür Arısı, tekme ve uçuş onun sözleriyle değişti. Plandan ayrılan yerler:

| Planda | Oyunda |
|---|---|
| Bedenler MPFB'den, hareketler Quaternius ve KayKit'ten | Bedenler Blender'da üretildi, hareketler kodla yazıldı; bu paketler indirilmedi |
| Görüntü FSR 2 ile ölçeklenir | Mac'te MetalFX, öteki bilgisayarlarda FSR 2 |
| Ayak Bıçağı 8 iğne, 8 balmumu | 6 iğne, 6 balmumu; Bölüm 1'de toplanan malzeme yetsin diye |
| Para Arısı ilk dövüşte 3000 can, 20 hasar | 2500 can, 17 hasar; ilk boss yeni oyuncuya fazla sertti |
| Kömür Arısı 1600 can, 25 hasar | 1250 can, 20 hasar; ilk oyuncuya çok güçlü geldi |
| Tekme yalnızca kalkanı açar | Bopçudan sonraki en sert vuruş: 30 hasar, iki saniyede bir |
| Uçarken dümen hep oyuncuda, akıncı kuyruğa yapışır | E otomatik pilotu açar, oyuncuya ok atmak kalır. Akıncılar havada daha zayıf ve çabuk bırakır |
| Demir Arı 3200 can, 38 hasar | 3900 can, 33 hasar; dövüş daha uzun, her vuruşu daha hafif |
| Kraliçe Arı 7500 can, 48 hasar | 7000 can, 45 hasar |
| Boss'lar her denemede aynı | Her yenilgiden sonra biraz zayıflar |
| Tarayıcı sürümü yok, çünkü Forward+ orada çalışmıyor | Var. Tarayıcının çizicisinde olmayan sis, ışıma ve uzak bulanıklığı ayrıca yazıldı |

## 1. Kararlar

| Konu | Karar |
|---|---|
| Görüntü örneği | It Takes Two |
| Motor | Godot 4.7.2, bu Mac'te |
| Oyuncu | Tek kişilik |
| Modeller | Yalnızca ücretsiz kaynaklar ve Blender'da kendi ürettiklerimiz |
| Sıra | Önce Kum Meydanı tam kalitede, sonra onun üstüne oyunun tamamı |

İstek listesindeki her madde korunuyor; hangisinin nerede olduğu 16. kısımda. Gündelik eşya karşılıkları, hikâye ayrıntıları ve *öneri* diye işaretlenen arı, boss ve mekânlar bu plana ait fikirler. Beğenmediğiniz her biri değişebilir.

## 2. Görüntü hedefi

**It Takes Two'dan aldıklarımız**

- Minik bir kahraman ve onun gözünden dev görünen gündelik eşyalar.
- Çizgi film oranlarında karakterler, gerçekçi yüzeyler: tüy, kumaş, çizik metal, cam.
- Dövüşün içine yerleşen kısa sinematik anlar.
- Her bölümde yeni bir araç ve o aracı sınayan bir boss.

**Almadıklarımız:** ikinci oyuncu, bölünmüş ekran ve o oyunun karakterleri, sahneleri, müziği.

It Takes Two'yu [60 kişilik bir ekip](https://en.wikipedia.org/wiki/It_Takes_Two_%28video_game%29) yaptı. Bu yüzden hedefimiz onun uzunluğu değil, görüntüsüne ve sahne hissine yaklaşmak.

### Bu Mac bunu kaldırıyor mu?

Evet. Tablo, en yüksek ayarda 1080p görüntüyle ve bot oynarken bir M3 Pro'da ölçüldü. Saniyede 60 kare için bir karenin 16,7 milisaniyede bitmesi gerekir.

| Yer | Saniyede kare | En yavaş yüzde 1 |
|---|---|---|
| Kum Meydanı: pusu dövüşü | 83 | 18 ms |
| Kum Meydanı: Para Arısı | 104 | 14 ms |
| Kuru Vaha | 82 | 14 ms |
| Mağara | 107 | 12 ms |
| Yarık'ta uçuş | 103 | 12 ms |
| Karakol | 100 | 12 ms |
| Maden | 83 | 16 ms |
| Fırtına Vadisi | 93 | 13 ms |
| Kovan Kapısı savaşı | 90 | 15 ms |
| Dev Kovan | 96 | 13 ms |
| Kraliçe Arı | 89 | 15 ms |
| Finaldeki yeşil bahçe | 87 | 13 ms |

3B görüntü 1280×720 çizilir, Mac'te MetalFX, öteki bilgisayarlarda FSR 2 ile büyütülür. Mac'in Retina ekranında da böyledir; tam Retina çözünürlüğünde hız 45 kareye düşüyor. Gerçek zamanlı küresel ışık (SDFGI) denendi ve bırakıldı: kahraman yürüdükçe kareler 37 milisaniyeye uzuyordu. Kumdan yansıyan ışığı artık gökyüzü gölgelendiricisi veriyor.

**Tarayıcıda** aynı Mac'te, Chrome'da, 1080p görüntüyle ve kahraman dururken saniyede çizilen kare: Kum Meydanı 102, Mağara 150, Yarık 138, Karakol 123, Maden 140, Fırtına Vadisi 92, Kovan Kapısı 87, Dev Kovan 65, Kraliçe'nin tahtı 59. Kare hızı 50'nin altında kalırsa oyun çözünürlüğü kendisi düşürür, yeni mekânda yeniden yükseltmeyi dener.

### Görüntünün tarifi

- **Işık:** Alçaktan gelen sıcak güneş, arkadan vurunca tüyleri parlatır. Gölgeler mor-yeşil gökyüzünün rengini alır.
- **Kum:** Sarı değil, soluk şeftali. Sarı kumda sarı arı kaybolur.
- **Tüy:** Arının gövdesi üst üste 34 ince katmanla çizilir. Uzaktaki arıda katman sayısı düşer.
- **Kullanılmışlık:** Her eşyada çizik, pas ya da dökülmüş boya vardır.
- **Netlik:** Kahraman net, uzak yumuşaktır. Minik ölçek hissini en çok bu verir.

## 3. Dünya: dev eşyalar, minik kahraman

Çöl, terk edilmiş bir bahçenin **kum havuzudur**. Oyuncu bunu başta bilmez, kuma gömülü eşyalardan yavaş yavaş anlar. Son sahnede kamera yükselir ve bütün bahçe görünür.

Bu fikir ücretsiz çalışmayı da mümkün kılar: Poly Haven'daki serbest lisanslı eşya modelleri, minik bir kahramanın yanında binaya ve anıta dönüşür.

| İstek listesindeki öge | Oyunda ne olarak görünür | Model |
|---|---|---|
| Dev arı kovanı | Gerçek bir kovan, kahramana göre gökdelen | Özel |
| Mağara ve kömür yığını | Devrilmiş mangalın kömürleri, altından aşağı inen oyuk | Hazır kaya, özel mangal ve kömür |
| Baldan karakol | İçine bal dökülmüş buz kalıbının üç kare gözü | Özel |
| Maden | Oyuncak tren raylı köstebek tünelleri; bahçede kaybolan her şey burada birikmiştir | Hazır kök, kaya, teneke; özel ray |
| Meşale | Kibrit çöpü; yandıkça kısalır, kalan süreyi gösterir | Özel |
| Demirci masası | Somundan örs, çay mumundan ocak | Özel |
| Çiçek Adam | Kırık saksıda yaşayan bir çiçek | Özel |
| Kameraman adamlar | Kuma gömülü eski bir fotoğraf makinesinin içinde yaşayan minik adamlar | Hazır makine, özel karakter |
| Pusula | Eski bir denizci pusulası | Hazır |
| İki kılıç | Dikiş makasının iki yarısı | Özel |
| Bopçu | Kızgın mısır tanesi: "bop" diye patlar | Özel |
| Şövalyenin takımı | Gazoz kapağı kalkan, toplu iğne mızrak, maket bıçağı kılıç, yüksük miğfer | Özel |

**Ölçek** (kahramanın boyu 1 sayılırsa): gazoz kapağı 0,9, arı 1,1, şövalye arı 1,4, madeni para 1,7, kibrit 5, kovan 30. Bunlar göze iyi gelen ölçüler, gerçek eşyaların birebir oranı değil. Kovan hep en büyük şeydir. Buradaki metreler oyun içi ölçüdür, kahramanın boyu 1,4 metre sayılır.

**Yerleşim:** Oyun Kum Meydanı'nda, kahramanın evi olan dikiş kutusunun önünde başlar. Burası kamptır; Demirci ve Çiçek Adam Bölüm 1'in sonunda buraya yerleşir. Solda Dev Kovan, önde Mağara görünür. Sağda Yarık adlı derin bir boşluk vardır; Karakol ve Maden onun karşı yakasındadır. Kovana Fırtına Vadisi'nden geçilir.

## 4. Hikâye ve bölümler

Kahraman ve ablası, kuma yarı gömülü eski bir dikiş kutusunda yaşar. Ablası, bahçenin çiçeklerini koruyan prensestir. Kraliçe Arı son çiçekleri tek başına ister. Ordusu kutuyu yağmalar, iğneleri mızrak, yüksükleri miğfer yapar ve prensesi kovana götürür. Kahramana yalnızca makasın iki yarısı kalır.

| Bölüm | Mekân | Yeni araç | Boss |
|---|---|---|---|
| 1 | Kum Meydanı | İkiz kılıç, bopçu, ayak bıçağı | Para Arısı, yarı canında kaçar |
| 2 | Mağara | Meşale, mızrak | Kömür Arısı |
| 3 | Karakol | Uçan pet, yay, pusula | Para Arısı, son dövüş |
| 4 | Maden | Oyuncak tren vagonu *(öneri)* | Demir Arı |
| 5 | Fırtına Vadisi *(öneri)* | Kanatla rüzgâr kullanma | Kum Arısı |
| 6 | Dev Kovan | Hepsi birlikte | Kraliçe Arı |

**Kuru Vaha** *(öneri)* bir yan mekândır: devrilmiş bir sulama kabının çevresindeki solmuş çiçekler. Arılardan temizlenince su akar, çiçekler açar ve Çiçek Adam yüzde 20 indirim yapar.

Yeni bir mekân eklemek için altı şey yeter: pusulada aranacak adı, öne çıkan aracı, bir yeni arı ya da bilinen arının değişik hâli, kendi malzemesinden bir boss, sandıkları ve girişte bir fotoğraf makinesi.

## 5. Dövüş sahneleri

### Kurallar

1. **Kontrol oyuncuda kalır.** Dövüş içindeki sinematik an en çok 1 saniye sürer. Uzun sahneler yalnızca boss'un başında ve sonundadır.
2. **Her saldırı önceden görünür.** Arı vurmadan en az 0,6 saniye önce duruşunu, sesini ve parıltısını değiştirir.
3. **Vuruş hissedilir.** Görüntü 0,07 saniye donar, tüyler dalgalanır, polen saçılır, arı geri savrulur.
4. **Aynı anda en çok iki arı saldırır.** Diğerleri çevrede döner, kalkan duvarı kurar ya da yukarıdan eşya bırakır.
5. **Çevre silahtır.** Para siper olur, düğme yuvarlanır, kibrit tutuşur.
6. **Kan yoktur.** Yenilen arı polen bulutuna dönüşür, takımı yere düşer.

### Örnek sahne: şövalye pususu

| Süre | Ekranda | Oyuncu |
|---|---|---|
| 0 sn | Kahraman kum tepesini aşar. Vızıltı birden kesilir, kamera alçalır; karşıda beş arı vardır | Yürür |
| 3 sn | Arılar iki yana açılır. Şövalye kalkanını kuma vurur, kum sıçrar | Kılıçlarını çeker |
| 6 sn | İki arı sırayla dalar, diğerleri dev düğmenin üstünden döner | Sıyrılır, kombo yapar |
| 20 sn | Şövalye iğnesini uzatıp ilerler. Önden gelen her vuruş kalkanda kıvılcım çıkarır | Arkasına geçmeyi dener |
| 30 sn | Mısır tanesi "bop" diye patlar, kalkan havada döner | Bopçu atar |
| 33 sn | Ağır çekim: kahraman dönen kalkana basıp sıçrar, makasın iki yarısı miğferi uçurur | Bitiriş vuruşu |
| 36 sn | Şövalye polene dağılır, yüksük kuma saplanır, eşyalar saçılır | E ile toplar |

### Her bölümün büyük sahnesi

1. **Para Arısı'nın doğuşu:** Kuma gömülü dev paralar titrer, yuvarlanır, üst üste dizilir ve arı olur.
2. **Son kibrit:** Kömür Arısı ışığı söndürür. Karanlıkta yalnızca korları görünür; kahraman kömür yokuşundan kayarak kaçar.
3. **Yarık üstünde hava savaşı:** Kahraman uçan petin sırtından akıncılara ok atar. Biri kuyruğa konunca pet takla atıp onu silkeler.
4. **Vagon kovalamacası:** Oyuncak tren vagonu raylarda hızlanır, şövalyeler yan raydan saldırır.
5. **Fişi çek:** Fırtınayı unutulmuş bir vantilatör estirir. Kum Arısı o rüzgârdan güç alır; kahraman fişi çekince boss dağılır.
6. **Kovan kapısı savaşı:** Kameraman adamlar flaşlarıyla, çiçek halkı dikenleriyle gelir. İnsanlar ve arılar kovanın önünde karşı karşıya kalır.

**Final:** Kraliçe Arı üç evrede dövüşür. Önce şövalyelerini gönderir, sonra yenilen boss'ların malzemelerini zırh olarak giyer, sonunda zırhsız kalıp hızlanır. Bu sırada prensesin bal kafesi çatlar ve abla dövüşe katılır. Kraliçe yenilince Kameraman iki kardeşin fotoğrafını çeker, kamera yükselir ve bahçe görünür.

## 6. İlk parça: Kum Meydanı

Bölüm 1'in çekirdeği. Önce bu parça son kalitede yapıldı, oyunun kalanı onun üstüne kuruldu.

| Dakika | Sahne |
|---|---|
| 0:00 | Kamera mor-yeşil gökyüzünden kovana, oradan kuma gömülü dikiş kutusuna iner. Kahraman makasın iki yarısını çeker |
| 0:30 | Kum tepelerinde koşma, zıplama, kanatla süzülme. Tepe aşılınca solda kovan bütün boyuyla görünür |
| 1:30 | İlk arı. Vurma ve sıyrılma öğrenilir, düşen eşya E ile toplanır |
| 2:30 | Eski fotoğraf makinesi. Flaş patlar, lisans çıkar, oyun kaydedilir |
| 3:15 | Sandık. Kahraman içini karıştırır, bopçuyu bulup gösterir |
| 4:00 | Şövalye pususu, ardından seviye atlama ânı |
| 6:00 | Para Arısı kumdan doğar, iki evre dövüşür |
| 8:30 | Yarı canı kalınca Yarık'ın üstünden Karakol'a kaçar. Oyunun adı görünür |

## 7. Karakterin donanımı

### Tuşlar

E istek listesinden geldi. Hepsi ayarlardan değiştirilebilir.

| Tuş | İş | Tuş | İş |
|---|---|---|---|
| W A S D, fare | Yürüme, kamera | Q | Özel güç (basılı tut: seç) |
| Sol tık | Vuruş | G | Bopçu |
| Sağ tık | Nişan | F | Ayak bıçağıyla tekme |
| Boşluk | Zıplama; havada kanat | T | Meşale |
| Shift | Sıyrılma; uçarken takla | R | Pet çağırma, değiştirme |
| E | Toplama, açma, konuşma, binme; uçarken otomatik pilot | P | Pusula |
| 1-4 | Silah seçme | Tab | Çanta ve lisans |
| H | Nektar içme | Esc | Duraklatma, ayarlar, "Takıldım" |

### Silahlar

| Silah | Neyden yapılmış | Nereden | Savaştaki işi | Hasar/sn |
|---|---|---|---|---|
| **İkiz Kılıç** | Makasın iki yarısı | Başlangıçta | Üç vuruşluk kombo; +5'te birleşip dev makas olur | 25 |
| **Ayak Bıçağı** | Kalemtıraş bıçağı | Demirci | Çok sert vurur, kalkanı 2 saniye açar; iki saniyede bir, her silahla birlikte | +10 |
| **Mızrak** | Yorgan iğnesi | Demirci | Uzun menzil, uçarken de kullanılır | 24 |
| **Yay ve ok** | Saç tokası, ip, toplu iğne | Çiçek Adam | Uzaktan ve havada dövüş; uçarken ok harcanmaz | 18 |
| **Kor Kılıcı** *(öneri)* | Köz tutmuş jilet | Demirci | Vurduğunu 3 saniye yakar | 29 |
| **Altın Kılıç** *(öneri)* | Bilenmiş madeni para | Demirci | Yenilen arı iki kat para bırakır | 20 |
| **Demir Kılıç** *(öneri)* | Yassı dövülmüş çivi | Demirci | Yavaş ve ağır, kalkan kırar | 24 |
| **Bal Kılıcı** *(öneri)* | Donmuş bal | Demirci | Vurduğunu yavaşlatır | 22 |
| **Cam Kılıç** *(öneri)* | Eritilmiş kum | Demirci | Her üçüncü vuruş bir dalga fırlatır | 32 |

Yay ve ok demirci listesinde geçmediği için Çiçek Adam'da satılıyor. Bütün kılıçlar aynı animasyonları ve ortak bir geliştirme seviyesini kullanır; yeni kılıca geçen oyuncu sıfırdan başlamaz.

### Demirci ve Çiçek Adam

| Üretim | Malzeme | Para | Bölüm |
|---|---|---|---|
| Ayak Bıçağı | 6 iğne, 6 balmumu | 20 | 1 |
| Mızrak | 12 iğne, 6 kömür | 40 | 2 |
| Kor Kılıcı | 10 kömür, 8 balmumu, Kömür Özü | 80 | 2 |
| Altın Kılıç | 5 bal kristali, 6 iğne, Para Özü | 80 | 3 |
| Demir Kılıç | 10 demir, 5 kömür, Demir Özü | 80 | 4 |
| Bal Kılıcı | 6 bal kristali, Bal Özü | 80 | 4 |
| Cam Kılıç | 4 demir, 10 balmumu, Kum Özü | 80 | 5 |

Demirci ile Çiçek Adam'ın asıl yeri kamptır. Demirci Maden'in durağına da gelir; Kovan Kapısı'nda ikisi birden bekler.

- **Kılıç geliştirme:** +1'den +5'e, her adım hasarı yüzde 15 artırır. Fiyatlar 40, 80, 140, 220 ve 340 para.
- **Çiçek Adam satar:** bopçu 15, on ok 10, yay 90, 50 can veren nektar 12 para.
- **Bopçu:** 3 metrelik alana 80 hasar verir, kalkanı düşürür, çatlak duvarı açar. Sandıktan da çıkar.

### Meşale, kanatlar ve petler

Bu üçü birbirinin yerine geçmemeli, yoksa biri gereksiz kalır.

- **Meşale** sol elde taşınır, bu yüzden tek kılıçla dövüşülür. Bir kibrit 90 saniye yanar. Kömür yığınındaki közden yeniden yakılır.
- **Kanatlar** kısa mesafe içindir: havada bir kez daha zıplama ve 3 saniye süzülme.
- **Petlerden** aynı anda yalnızca biri yanınızda olur.

| Pet | Hayvan *(öneri)* | Ne yapar | Ne zaman gelir |
|---|---|---|---|
| Uçan | Yusufçuk | Binek: Yarık'ın karşısındaki Karakol ve Maden'e götürür | Bölüm 3'ün ilk görevi |
| Isıran | Geyik böceği | Vurduğunuz arıyı ısırıp 1,5 saniye tutar | Bölüm 1'in sonu |
| Aydınlatan | Ateş böceği | 10 metreyi aydınlatır, gizli sandıkları parlatır | Bölüm 2'nin sonu |

**Özel güçler** boss'lardan gelir, Q ile kullanılır ve 30 saniyede dolar. Listesi aşağıdaki boss tablosunda.

## 8. Arılar ve boss'lar

| Arı | Can | Hasar | Nasıl dövüşür | İlk görüldüğü yer |
|---|---|---|---|---|
| Normal Arı | 30 | 8 | Dalar, sokar, geri çekilir | Kum Meydanı |
| İğneci Arı *(öneri)* | 22 | 9 | Uzaktan iğne atar | Kum Meydanı |
| Şövalye, mızraklı | 70 | 20 | Kalkan önden gelen vuruşu keser, mızrak uzağa yetişir | Kum Meydanı |
| Tombul Arı *(öneri)* | 90 | 18 | Yere çakılıp sersemletir | Mağara |
| Akıncı Arı | 25, havada 14 | 10, havada 6 | Uçan petin üstündeki oyuncuya en çok iki kez dalar, sonra bırakır | Yarık |
| Şövalye, kılıçlı | 80 | 16 | Aynı kalkan, yakından hızlı vuruş | Karakol |
| Madenci Arı *(öneri)* | 55 | 14 | Matkabıyla dümdüz dalar; yana çekilince duvara saplanır | Maden |
| Paraşütçü Arı *(öneri)* | 36 | 11 | Karahindiba tohumuyla süzülür, yukarıdan pıtrak bırakır | Fırtına Vadisi |
| Saray Muhafızı *(öneri)* | 120 | 22 | Altın miğferli, iri şövalye | Dev Kovan |

Can ve hasar her bölümde, buradaki değerin yüzde 25'i kadar artar.

"Paradan yapılmış arı" fikri bütün boss'ların kuralı oldu: **her boss kendi mekânının malzemesinden yapılmıştır.** Yenilince o malzemenin özünü bırakır. Özden bir kılıç yapılır, boss'tan bir de güç kazanılır.

| Boss | Nerede | Nasıl yenilir | Verdiği güç |
|---|---|---|---|
| **Para Arısı** | Kum Meydanı, sonra Karakol | Vuruldukça para döker, 8 saniye içinde geri emip iyileşir. Paraları E ile ondan önce toplamak gerekir | Para Mıknatısı: 15 metredeki eşyaları çeker |
| **Kömür Arısı** *(öneri)* | Mağara'nın dibi | Kibriti söndürür, saldırmadan önce korları parlar. Kibrit o korlardan yeniden yakılır | Kor Dalgası: çevreyi yakar ve aydınlatır |
| **Demir Arı** *(öneri)* | Maden | Hurdadan zırhına kılıç işlemez. Bopçu ya da hızla gelen vagon zırhı çatlatır, hasar çatlaktan verilir | Demir Deri: 4 saniye hasar almaz |
| **Kum Arısı** *(öneri)* | Fırtına Vadisi | Kumun altına girer, izinden takip edilir. Fiş çekilince dağılır | Kum Perdesi: 5 saniye görünmezlik |
| **Bal Arısı** *(öneri)* | Karakol, ikinci nöbet | Gerçekten baldandır; vurulunca küçük parçalara bölünür | Bal Tuzağı: arıları yere yapıştırır |
| **Kraliçe Arı** *(öneri)* | Dev Kovan | Üç evre, 5. kısımda | Oyun biter |

**Karakol** üç odadır: nöbetçiler, sandıklı depo ve boss odası. Bal duvarlar yarı saydamdır; boss'un gölgesi içeri girmeden görünür. Boss savaşları burada düzenli sürer: her bölüm bitince nöbet değişir, odalar dolar ve yeni bir boss gelir. Sıra Para Arısı, Bal Arısı ve ardından güçlenmiş eski boss'lardır.

**Yolda:** Karakol'a her uçuşta akıncılar üç kez saldırır; her seferinde iki ya da üç arı gelir, yerleri her uçuşta biraz değişir. İki dalıştan ya da on bir saniyeden sonra peşinizi bırakırlar. Pet üç kez vurulursa yere iner ve dövüş kumda sürer.

**Otomatik pilot:** Uçarken E'ye basınca pet yolu kendi uçar, paraları toplar, engellerden kaçar; oyuncu bakınır ve ok atar. Yön tuşuna basan oyuncu dümeni hemen geri alır, bırakınca pilot sürdürür. E ile kapanır.

## 9. Sandık, ödül, pusula ve kayıt

### Sandık açma

| Süre | Ekranda |
|---|---|
| 0,0 sn | Kapak titrer, aralığından ışık sızar |
| 0,6 sn | Kahraman sandığa dalar, yalnızca sallanan bacakları görünür. İçini karıştırır, dışarı düğme ve ip uçar |
| 2,2 sn | Bir an durur. Işık eşyanın değerine göre beyaz, mavi ya da altın olur |
| 2,8 sn | Eşyayı çıkarır, kameraya dönüp başının üstüne kaldırır. Adı ve özelliği yazar |
| 4,5 sn | Oyun sürer |

Sandıktan para ve bir eşya çıkar: bopçu (%40), malzeme (%25), ok (%20) ya da nektar (%15). Her bölümde 3 ile 10 arasında sandık bulunur. Yedisi altındır ve içinden kalıcı bir gelişme çıkar: ikisi Maden'de, birer tanesi Vaha, Mağara, Karakol, Fırtına Vadisi ve Dev Kovan'da.

**Diğer ödül anları:** yeni silah (2,5 sn), yeni pet (4 sn), boss yenilgisi (4 sn), lisans damgası (2,5 sn) ve oyunu durdurmayan seviye atlama (1,5 sn). Aynı tür sahne üçüncü seferden sonra 2 saniyeye iner. E basılı tutulunca atlanır.

### Aramalı pusula

P'ye basınca kahraman pusulayı kuma koyar ve yazdığınız harfler kuma kazınır. "karakol" yazınca iğne döner, yolu uçuşan polen gösterir, ekranın üstünde ok ve mesafe kalır. Demirci, Çiçek Adam ve en yakın Kameraman da aranabilir.

### Kameraman, lisans ve kayıt

- Kampta ve her mekânın girişinde kuma gömülü bir fotoğraf makinesi vardır. İçindeki Kameraman adamlar fotoğrafınızı çeker ve lisansınızı basar. **Fotoğraf çektirmek oyunu kaydetmektir.**
- Lisansta fotoğraf, ad, Lv ve Sv. yazar. Lv karakterin gücüdür. Sv. serüvendeki yeridir: her bölüm sonunda bir damga eklenir ve sıradaki mekân açılır.
- Çekim canı doldurur, sıradaki hedef için ipucu verir. Flaş yakındaki arıları 3 saniye kör eder.
- Boss yenilince Kameraman kendiliğinden gelir. Canı biten oyuncu son fotoğrafın yanında uyanır, topladıkları kaybolmaz.

## 10. Modeller, animasyon ve ses

| Kaynak | Lisans | Ne için |
|---|---|---|
| [Poly Haven](https://polyhaven.com/license) | CC0 | 28 hazır eşya (kaya, çiçek, teneke, fotoğraf makinesi, saat, sandık…) ile mağara ve maden duvarlarının dokusu |
| [Baloo 2](https://github.com/EkType/Baloo2) | SIL OFL 1.1 | Bütün yazılar |
| Blender | Bizim | Kahraman, arılar, boss'lar, petler, silahlar, mekânlar |
| Kod | Bizim | Bütün hareketler, bütün sesler ve müzikler |

CC0 lisansı ticari kullanıma izin verir ve isim yazma zorunluluğu getirmez. Tam liste [kaynaklar](kaynaklar.md) sayfasında.

**En zor yer karakter animasyonuydu.** Tasarımla kolaylaştırıldı:

- Kahramanın ağzı atkının altındadır. Duyguyu gözleri, kaşları ve bedeni anlatır, dudak animasyonu gerekmez.
- Karakterler uydurma bir dille mırıldanır, anlam Türkçe alt yazıdadır. Seslendirme kadrosu gerekmez.
- Atkı, saç ve tüyler fizikle hareket eder.
- Hareketler hazır kayıt değil, koddur: ayak bastığı yere oturur, kılıç gerçekten hedefe gider.

## 11. Teknik yapı

| Konu | Karar | Neden |
|---|---|---|
| Dil | GDScript | Kurulu Godot sürümünde C# desteği yok |
| Çizim yöntemi | Forward+; tarayıcıda Compatibility | Hacimli sis ve gelişmiş ışık yalnızca Forward+'ta. [Tarayıcı daha sade yöntemi destekliyor](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_web.html), eksikleri oyunun kendisi tamamlıyor ([nasıl yaptığı](yapi.md#tarayıcı-sürümü)) |
| Hedef | Mac, Windows ve tarayıcı | Üç paket de bu Mac'ten çıkıyor. Mac paketini başkalarına uyarısız dağıtmak için ileride Apple geliştirici sertifikası gerekir |
| Hız | 1080p, saniyede en az 60 kare; 720p çizilip Mac'te MetalFX, ötekilerde FSR 2 ile büyütülür | 2. kısımdaki ölçüm |
| Model aktarımı | Blender'dan glTF | Malzemeler adlarıyla eşleşir |
| Testler | [GUT 9.7.1](https://github.com/bitwes/Gut) ve oyunu kendi oynayan bir bot | Godot 4.7 için çıkan sürüm |
| Büyük dosyalar | Git LFS | Model ve dokular depoyu şişirmesin |

**Yapı kuralları**

1. Silah, arı, boss, tarif, mekân ve sandık değerleri kodda değil veri dosyalarında durur. Yeni içerik çoğunlukla yeni bir veri dosyası, model ve sahnedir.
2. Bütün ödül anları tek bir ödül sahnesi sistemini kullanır.
3. Her mekân adını ve konumunu ortak bir listeye yazar. Pusula, lisans ve kayıt aynı listeyi okur.
4. Mağara, Karakol, Maden ve kovanın içi ayrı sahnelerdir, girince yüklenir.
5. Arıların tüylü parçaları kemiksiz katı parçalardır. Tüy katmanları ancak böyle hızlı çizilir. Yakında en çok 12 tüylü arı olur.
6. Kayıt, sürüm numaralı bir JSON dosyasıdır. Önce geçici dosyaya yazılır, önceki kayıt yedek kalır.

**Pusula için üç not**

- Godot `IŞIK` sözcüğünü küçültünce `işik` yapıyor. Arama kendi Türkçe harf eşlemesini kullanmalı.
- Yazım hatası benzerlik puanıyla (eşik 0,45) düzeltilir. 30 sözcüklük denemede 26 yer adı doğru yeri buldu ("karkol", "MAĞARA", "cicek" gibi), 4 ilgisiz sözcük elendi.
- Yazı yazılırken oyun tuşları kapanmalı. Yoksa "maden" yazan oyuncu E ile yerden eşya toplar.

## 12. Aşamalar

| Aşama | İçerik | Bitti sayılma ölçüsü | Durum |
|---|---|---|---|
| 0. Zemin | Proje, Git LFS, testler, tuş tanımları | Deneme sahnesi asıl projeden açılır, testler komut satırından geçer | Tamam |
| 1. Dövüşün iskeleti | Koşma, süzülme, sıyrılma, kombo, kamera, iki arı, eşya toplama | Şövalye pususu baştan sona oynanır | Tamam. 3-5 kişilik deneme yapılmadı |
| 2. Karakterler ve görüntü | Kahraman ve arıların son hâli, animasyonlar, efektler | Pusu son görüntüsüyle saniyede 60 kare çalışır | Tamam. Görüntü onayı sizde |
| 3. İlk parçanın tamamı | Açılış, Kameraman ve lisans, sandık, bopçu, seviye, Para Arısı, ses | 6. kısımdaki akış oynanır, oyun kapatılıp açılınca kaldığı yerden sürer | Tamam |
| 4. Mağara ve kamp | Meşale, Kömür Arısı, Demirci, Çiçek Adam, yeni silahlar, ilk güç, iki pet | Bir test, her tarifin malzemesinin o bölümde bulunduğunu doğrular | Tamam |
| 5. Gökyüzü ve Karakol | Uçan pet, akıncılar, otomatik pilot, pusula, bal odaları, nöbet değişimi | Pusulaya "karakol" yazan oyuncu uçarak varır, yolda saldırıya uğrar | Tamam |
| 6. Genişleyen dünya | Maden, Fırtına Vadisi, Kuru Vaha, üç boss, kalan kılıçlar ve güçler | Son mekân, var olan dövüş ve pusula koduna dokunmadan eklenir | Tamam |
| 7. Final | Kovan kapısı savaşı, Dev Kovan, Kraliçe Arı, prenses, kapanış | Oyun baştan sona bitirilir | Tamam, botla |
| 8. Cila ve yayın | Denge, kolay mod, tuş değiştirme, Mac, Windows ve tarayıcı paketi | İlk kez oynayan biri yardımsız 2. bölüme ulaşır | Ölçüyü acemi gibi oynayan bot geçti; insanla denenmedi |

## 13. Riskler ve ne oldu

| Risk | Sonuç |
|---|---|
| Karakter animasyonu ucuz görünür | Hazır hareket yerine kodla yazıldı: ayak basar, atkı savrulur, kılıç hedefe döner. Son sözü oynayınca siz söylersiniz |
| Oyun fazla büyür | Kesilen bir şey olmadı; öneri diye işaretlenen boss, kılıç ve mekânlar da yapıldı |
| Karakol'un odalarında kamera duvara girer | Odalar içeriden 18 metre. Kahramanla kamera arasındaki bal duvar saydamlaşır |
| Animasyon ve yapay zekâ kareyi düşürür | Uzak arıların tüyü azaltılır. Son ölçüm 2. kısımda |
| İlk açılış uzun sürer (planda yoktu, paketi denerken çıktı) | Ekran kartının çizim programları ilk açılışta derlenir. Bir hazırlık ekranı ilerlemeyi gösterir: M3 Pro'da bir buçuk dakika. Sonraki açılışlar 4 saniyenin altında |
| Tarayıcı sürümü sönük ya da yavaş kalır (planda yoktu) | Eksik etkiler yazıldı, mekânlar iki sürümde yan yana karşılaştırıldı. Bot oyunu Chrome'da baştan sona bitirdi; Firefox ve Safari'nin motorunda açılışla ilk mekâna bakıldı. Windows'ta ve daha zayıf bir bilgisayarda denenmedi |
| Başka bir oyuna fazla benzer | It Takes Two yalnızca kalite örneğidir. Kafası kamera olan karakter de yapılmadı: o tip Skibidi Toilet'ten bilinir ve [hak sahibi şirket haklarını mahkemede savunuyor](https://www.cartoonbrew.com/law/skibidi-toilet-ip-battle-invisible-narratives-dafuqboom-263954.html) |

## 14. Sayılar ve denemeler

Sayılar, oyunu kendi kendine oynayan bir botla ayarlandı. **Usta** bot saldırıların çoğundan kaçar. **Acemi** bot ilk kez oynayan birini taklit eder: çoğu saldırıya yakalanır, duraksar, kalkana vurur. Tabloda normal kipte altı usta ve dört acemi oyununun ortalaması var; hepsi baştan sona bitti.

| Bölüm | Seviye | Boss: can / hasar | Ustanın süresi | Aceminin süresi | Aceminin yenilgisi | Sonda kalan para |
|---|---|---|---|---|---|---|
| 1 | 1 → 4 | Para Arısı: 2500 / 17 | 2 dk | 6 dk | 3-4 | 100-140 |
| 2 | 4 → 8 | Kömür Arısı: 1250 / 20 | 5 dk | 7 dk | 1 | 30-50 |
| 3 | 8 → 11 | Para Arısı: 2400 / 32 | 4 dk | 7 dk | 3 | 150-190 |
| 4 | 11 → 15 | Demir Arı: 3900 / 33, Bal Arısı: 2800 / 34 | 9 dk | 20 dk | 7-8 | 630-740 |
| 5 | 15 → 18 | Kum Arısı: 4200 / 42 | 7 dk | 12 dk | 3 | 280 |
| 6 | 18 → 20 | Kraliçe Arı: 7000 / 45 | 9 dk | 14 dk | 5 | 850-860 |

- **Bütün oyun:** Usta 36 dakikada bitirir, bu altı oyunda hiç yenilmedi. Acemi 65 dakikada bitirir, 22-25 kez yenilir. Kolay kipte acemi 40 dakikada bitirir, en çok bir kez yenilir (dört oyun, Kömür Arısı ve tekme değişmeden önce).
- Kömür Arısı zayıflayınca acemi onu sekiz oyunun altısında ilk denemede yendi. Öteki boss'lar daha sert: Karakol'daki Para Arısı'nı ve Demir Arı'yı ilk denemede hiç yenemedi (16 ve 6 deneme).
- Bot metinleri okumaz, etrafa bakınmaz ve yolu bilir. Gerçek bir oyuncunun süresi bunlardan uzun olur.
- Para Arısı ilk dövüşte canının yarısı gidince kaçar.
- Aynı boss'a her yenilişte boss'un canı yüzde 10, hasarı yüzde 12 azalır; altı yenilgiden sonra daha fazla azalmaz.
- Sıradaki seviye için gereken puan: 50 + 35 × (Lv − 1). İlk seviye beş normal arıda gelir.
- Can: 100 + 10 × (Lv − 1). Hasar her seviyede yüzde 6 artar.
- Normal arı her bölümde 2-3 vuruşta düşer.

Bot, ayarın kaba yanını gösterir: bir yerde takılma var mı, boss çok mu sert, para yetiyor mu. Dövüşün keyfini ve korkutucu gelen yerleri yalnızca oynayan bir insan söyleyebilir.

## 15. Netleşmesi gerekenler

| Soru | Plandaki varsayım |
|---|---|
| "Sv." ne demek? | Serüven: biten bölüm sayısı. Aşama 3'teki lisans kartından önce gerekli |
| Oyuncu kaç yaşında? | 8 yaş ve üstü. Zorluğu ve sahnelerin sertliğini belirler |
| Karakol'da kaç oda olsun? | 2-3 denmişti, 3 alındı |

## 16. Her isteğin plandaki yeri

| İstek | Kısım | Aşama |
|---|---|---|
| Minik insan ana karakter | 3, 4 | 0-2 |
| Karakteri sevmeyen arılarla mücadele | 4, 5 | 1 |
| Abla prensesi son bölümde kurtarma | 4, 5 | 7 |
| Çöl kumunda savaş | 3, 6 | 0-3 |
| Mor-yeşil gökyüzü | 2 | 0 |
| Solda aşırı büyük kovan | 3, 6 | 0 |
| Mağara: kömür yığını, aşağı iniş, meşale | 3, 4 | 4 |
| Karakol: baldan minik kare odalar, birinde boss | 3, 8 | 5 |
| Maden ve içinden eşya çıkan sandıklar | 3, 9 | 3, 6 |
| Mağara ve karakol benzeri yeni mekânlar | 4 | 6 |
| İki kılıç ve kılıç geliştirme | 7 | 1, 4 |
| Farklı kılıçlar, ayak bıçağı, mızrak | 7 | 4, 6 |
| Yay ve ok | 7 | 4 |
| Demirci masasında üretim | 7 | 4 |
| Bopçu: satın alınır ve sandıktan çıkar | 7, 9 | 3, 4 |
| Çiçek Adam satıcı | 3, 7 | 4 |
| Elde taşınan meşale | 7 | 4 |
| Karakterin kendi kanatları | 7 | 1 |
| Uçan pet: binek | 7 | 5 |
| Isıran pet: savaş desteği | 7 | 4 |
| Aydınlatan pet | 7 | 4 |
| Tuşla kullanılan özel güçler | 7, 8 | 4, 6 |
| Arılardan düşen eşyayı E ile toplama | 5, 7 | 1 |
| Aramalı pusula | 9, 11 | 5 |
| Normalden şövalyeye arı çeşitleri | 8 | 1, 4, 5 |
| Kılıç ya da mızrak ile kalkan taşıyan şövalyeler | 3, 8 | 1, 5 |
| Uçarken ara sıra saldıran arılar | 5, 8 | 5 |
| Karakol'da düzenli boss savaşları | 8 | 5 |
| Paradan yapılmış arı | 5, 8 | 3, 5 |
| Benzer başka boss'lar | 8 | 4, 6, 7 |
| Heyecanlı sandık açma: karıştırma, gösterme | 9 | 3 |
| Yeni eşya ve seviye atlama animasyonları | 9 | 3 |
| Yardımcı Kameraman adamlar | 3, 9 | 3 |
| Lisans, Lv ve Sv. kaydı | 9 | 3 |
| 3B, It Takes Two kalitesinde görüntü | 2, 10 | 2 |
| Arıların ve insanların dövüş sahneleri | 5 | 1-7 |
