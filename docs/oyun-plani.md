# Arı Oyunu: Tasarım ve Geliştirme Planı

![Kahraman, dev kovanın önünde yüksük miğferli ve gazoz kapağı kalkanlı şövalye arıyla dövüşüyor](gorsel/ilk-deneme.jpg)

*Bu kare elle çizilmedi. Modeller bu plan için Blender'da üretildi, görüntüyü bu Mac'te Godot gerçek zamanlı çizdi. Son kalite değil, başlangıç noktası.*

Minik bir insan, kendisini sevmeyen arılarla mor-yeşil bir gökyüzünün altındaki çölde savaşır. Prenses olan ablası, sol tarafta yükselen dev kovanda tutulur. Oyuncu altı bölüm boyunca silah, pet ve özel güç toplar; son bölümde kovana girip ablasını kurtarır.

Önce oyunun tamamı değil, **5-10 dakikalık tek bir parça** son görüntü kalitesinde yapılır. Oyun bu parçanın üzerine büyür.

## 1. Kararlar

| Konu | Karar |
|---|---|
| Görüntü örneği | It Takes Two |
| Motor | Godot 4.7.2, bu Mac'te |
| Oyuncu | Tek kişilik |
| Modeller | Yalnızca ücretsiz kaynaklar ve Blender'da kendi ürettiklerimiz |
| İlk hedef | Kum Meydanı: 5-10 dakika, tam kalite |

İstek listesindeki her madde korunuyor; hangisinin nerede olduğu 16. kısımda. Gündelik eşya karşılıkları, hikâye ayrıntıları ve *öneri* diye işaretlenen arı, boss ve mekânlar bu plana ait fikirler. Beğenmediğiniz her biri değişebilir.

## 2. Görüntü hedefi

**It Takes Two'dan aldıklarımız**

- Minik bir kahraman ve onun gözünden dev görünen gündelik eşyalar.
- Çizgi film oranlarında karakterler, gerçekçi yüzeyler: tüy, kumaş, çizik metal, cam.
- Dövüşün içine yerleşen kısa sinematik anlar.
- Her bölümde yeni bir araç ve o aracı sınayan bir boss.

**Almadıklarımız:** ikinci oyuncu, bölünmüş ekran ve o oyunun karakterleri, sahneleri, müziği.

It Takes Two'yu [60 kişilik bir ekip](https://en.wikipedia.org/wiki/It_Takes_Two_%28video_game%29) yaptı. Bu yüzden hedefimiz onun uzunluğu değil, kısa bir parçada onun görüntüsüne ve sahne hissine yaklaşmak.

### Bu Mac bunu kaldırıyor mu?

Yukarıdaki sahne en yüksek ayarlarda, 1080p'de ölçüldü (M3 Pro). Her satır, en az üç ölçümün en düşüğüdür:

| Ayar | Tüylü arı | Saniyede kare |
|---|---|---|
| Tam çözünürlük | 5 | 49 |
| Tam çözünürlük | 12 | 42 |
| FSR 2 ölçekleme (%67) | 12 | 61 |

Hedef 60 kare; FSR 2 ile ucu ucuna tutuyor. Sahnede henüz animasyon, yapay zekâ ve fizik yok; bunlar yük getirecek. Öte yandan hiçbir hızlandırma da yapılmadı. Denemenin kaynağı [deneme](deneme/README.md) klasöründe.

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
| Dev arı kovanı | Gerçek bir kovan, kahramana göre gökdelen | Özel (denemede var) |
| Mağara ve kömür yığını | Devrilmiş mangalın kömürleri, altından aşağı inen oyuk | Hazır ateş çukuru ve kaya, özel kömür |
| Baldan karakol | İçine bal dökülmüş buz kalıbının üç kare gözü | Özel |
| Maden | Oyuncak tren raylı köstebek tünelleri; bahçede kaybolan her şey burada birikmiştir | Hazır kök, kaya, teneke; özel ray |
| Meşale | Kibrit çöpü; yandıkça kısalır, kalan süreyi gösterir | Özel (denemede var) |
| Demirci masası | Somundan örs, çay mumundan ocak | Özel |
| Çiçek Adam | Kırık saksıda yaşayan bir çiçek | Hazır çiçek, özel yüz |
| Kameraman adamlar | Kuma gömülü eski bir fotoğraf makinesinin içinde yaşayan minik adamlar | Hazır makine, özel karakter |
| Pusula | Eski bir denizci pusulası | Hazır |
| İki kılıç | Dikiş makasının iki yarısı | Özel (denemede var) |
| Bopçu | Kızgın mısır tanesi: "bop" diye patlar | Özel |
| Şövalyenin takımı | Gazoz kapağı kalkan, toplu iğne mızrak, maket bıçağı kılıç, yüksük miğfer | Özel (kılıç dışında denemede var) |

**Ölçek** (kahramanın boyu 1 sayılırsa): gazoz kapağı 0,9, arı 1,1, şövalye arı 1,4, madeni para 1,7, kibrit 5, kovan 30. Bunlar denemede iyi duran ölçüler, gerçek eşyaların birebir oranı değil. Fotoğraf makinesi 8, bahçe cücesi 20 olacak; kovan hep en büyük şey kalmalı. Plandaki metreler oyun içi ölçüdür, kahramanın boyu 1,4 metre sayılır.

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
3. **Yarık üstünde hava savaşı:** Kahraman uçan petin sırtındadır. Bir akıncı kuyruğa konar ve dövüş petin üstünde sürer.
4. **Vagon kovalamacası:** Oyuncak tren vagonu raylarda hızlanır, şövalyeler yan raydan saldırır.
5. **Fişi çek:** Fırtınayı unutulmuş bir vantilatör estirir. Kum Arısı o rüzgârdan güç alır; kahraman fişi çekince boss dağılır.
6. **Kovan kapısı savaşı:** Kameraman adamlar flaşlarıyla, çiçek halkı dikenleriyle gelir. İnsanlar ve arılar kovanın önünde karşı karşıya kalır.

**Final:** Kraliçe Arı üç evrede dövüşür. Önce şövalyelerini gönderir, sonra yenilen boss'ların malzemelerini zırh olarak giyer, sonunda zırhsız kalıp hızlanır. Bu sırada prensesin bal kafesi çatlar ve abla dövüşe katılır. Kraliçe yenilince Kameraman iki kardeşin fotoğrafını çeker, kamera yükselir ve bahçe görünür.

## 6. İlk parça: Kum Meydanı

Bölüm 1'in çekirdeği, son kalitede. Diğer her şey bunun onayından sonra yapılır.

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

**Gerekenler:** kahraman ve yaklaşık 25 animasyonu, normal arı, şövalye arı, Para Arısı, iki Kameraman adam, dikiş kutusu, on kadar hazır eşya, ses ve iki müzik.

## 7. Karakterin donanımı

### Tuşlar

E istek listesinden geliyor, diğerleri öneri. Hepsi ayarlardan değiştirilebilir.

| Tuş | İş | Tuş | İş |
|---|---|---|---|
| W A S D, fare | Yürüme, kamera | Q | Özel güç (basılı tut: seç) |
| Sol tık | Vuruş | G | Bopçu |
| Sağ tık | Nişan | F | Ayak bıçağıyla tekme |
| Boşluk | Zıplama; havada kanat | T | Meşale |
| Shift | Sıyrılma | R | Pet çağırma, değiştirme |
| E | Toplama, açma, konuşma, binme | P | Pusula |
| 1-4 | Silah seçme | Tab | Çanta ve lisans |

### Silahlar

| Silah | Neyden yapılmış | Nereden | Savaştaki işi | Hasar/sn |
|---|---|---|---|---|
| **İkiz Kılıç** | Makasın iki yarısı | Başlangıçta | Üç vuruşluk kombo; +5'te birleşip dev makas olur | 25 |
| **Ayak Bıçağı** | Kalemtıraş bıçağı | Demirci | Kalkanı 2 saniye açar, her silahla birlikte kullanılır | +5 |
| **Mızrak** | Yorgan iğnesi | Demirci | Uzun menzil, uçarken de kullanılır | 24 |
| **Yay ve ok** | Saç tokası, ip, toplu iğne | Çiçek Adam | Uzaktan ve havada dövüş | 18 |
| **Kor Kılıcı** *(öneri)* | Köz tutmuş jilet | Demirci | Vurduğunu 3 saniye yakar | 29 |
| **Altın Kılıç** *(öneri)* | Bilenmiş madeni para | Demirci | Yenilen arı iki kat para bırakır | 20 |
| **Demir Kılıç** *(öneri)* | Yassı dövülmüş çivi | Demirci | Yavaş ve ağır, kalkan kırar | 24 |
| **Bal Kılıcı** *(öneri)* | Donmuş bal | Demirci | Vurduğunu yavaşlatır | 22 |
| **Cam Kılıç** *(öneri)* | Eritilmiş kum | Demirci | Her üçüncü vuruş bir dalga fırlatır | 32 |

Yay ve ok demirci listesinde geçmediği için Çiçek Adam'da satılıyor. Bütün kılıçlar aynı animasyonları ve ortak bir geliştirme seviyesini kullanır; yeni kılıca geçen oyuncu sıfırdan başlamaz.

### Demirci ve Çiçek Adam

| Üretim | Malzeme | Para | Bölüm |
|---|---|---|---|
| Ayak Bıçağı | 8 iğne, 8 balmumu | 20 | 1 |
| Mızrak | 12 iğne, 6 kömür | 40 | 2 |
| Kor Kılıcı | 10 kömür, 8 balmumu, Kömür Özü | 80 | 2 |
| Altın Kılıç | 5 bal kristali, 6 iğne, Para Özü | 80 | 3 |
| Demir Kılıç | 10 demir, 5 kömür, Demir Özü | 80 | 4 |
| Bal Kılıcı | 6 bal kristali, Bal Özü | 80 | 4 |
| Cam Kılıç | 4 demir, 10 balmumu, Kum Özü | 80 | 5 |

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
| Akıncı Arı | 25 | 10 | Uçan petin üstündeki oyuncuya saldırır | Yarık |
| Şövalye, kılıçlı | 80 | 16 | Aynı kalkan, yakından hızlı vuruş | Karakol |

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

**Yolda:** Karakol'a her uçuşta, rastgele aralıklarla iki ya da üç akıncı saldırısı olur. Pet üç kez vurulursa yere iner ve dövüş kumda sürer.

## 9. Sandık, ödül, pusula ve kayıt

### Sandık açma

| Süre | Ekranda |
|---|---|
| 0,0 sn | Kapak titrer, aralığından ışık sızar |
| 0,6 sn | Kahraman sandığa dalar, yalnızca sallanan bacakları görünür. İçini karıştırır, dışarı düğme ve ip uçar |
| 2,2 sn | Bir an durur. Işık eşyanın değerine göre beyaz, mavi ya da altın olur |
| 2,8 sn | Eşyayı çıkarır, kameraya dönüp başının üstüne kaldırır. Adı ve özelliği yazar |
| 4,5 sn | Oyun sürer |

Sandıktan para ve bir eşya çıkar: bopçu (%40), malzeme (%25), ok (%20) ya da nektar (%15). Her bölümde 2-6 sandık bulunur, en çoğu Maden'dedir. Her mekânda bir de altın sandık vardır; içinden kalıcı bir gelişme çıkar.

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
| [Poly Haven](https://polyhaven.com/license) | CC0 | Eşya, kaya, bitki, kum dokusu (bugün 522 model, 879 doku) |
| [ambientCG](https://ambientcg.com/) | CC0 | Metal, kumaş ve deri dokuları |
| [MPFB](https://static.makehumancommunity.org/about/license.html) | Temel gövde CC0 | Prenses ve Kameraman adamların bedeni |
| [Quaternius](https://quaternius.com/packs/universalanimationlibrary2.html) [animasyonları](https://quaternius.com/packs/universalanimationlibrary.html) | CC0 | Koşma ve 3-4 vuruşluk kombolar (120+ ve 130+ animasyon) |
| [KayKit animasyonları](https://kaylousberg.itch.io/kaykit-character-animations) | CC0 | Çift silah, yay, etkileşim, sevinme (ücretsiz sürümde 150+) |
| Blender | Bizim | Kahraman, arılar, boss'lar, silahlar, kovan |

CC0 lisansı ticari kullanıma izin verir ve isim yazma zorunluluğu getirmez.

**En zor yer karakter animasyonu olacak.** Ücretsiz paketler hareketi verir, oyunculuğu vermez. Bunu tasarımla azaltıyoruz:

- Kahramanın ağzı atkının altındadır. Duyguyu gözleri, kaşları ve bedeni anlatır, dudak animasyonu gerekmez.
- Karakterler uydurma bir dille mırıldanır, anlam Türkçe alt yazıdadır. Seslendirme kadrosu gerekmez.
- Atkı, saç ve tüyler fizikle hareket eder.
- Arıların kanat, bacak ve gövde hareketi kodla yapılır.

**İlk parça için indirilecekler:** fotoğraf makinesi, sandık, bahçe cücesi, cep saati, paslı teneke, mala, tahta kaşık, kaya ve iki çiçek. Toplam yaklaşık 80 MB, hepsi Poly Haven'dan. İndirmeden önce onayınız istenir. Ses kaynakları Aşama 3'te aynı lisans ölçüsüyle seçilir.

**İş bölümü:** Kod, sahneler, gölgelendiriciler ve Blender modelleri Claude'da. Oynayıp his ve görüntü onayı vermek, indirmelere izin vermek ve hikâyeye son sözü söylemek sizde.

## 11. Teknik yapı

| Konu | Karar | Neden |
|---|---|---|
| Dil | GDScript | Kurulu Godot sürümünde C# desteği yok |
| Çizim yöntemi | Forward+ | Hacimli sis ve gelişmiş ışık yalnızca burada. Tarayıcı sürümü bu yüzden yok; [web yalnızca daha sade yöntemi destekliyor](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_web.html) |
| Hedef | Mac, sonra Windows | Godot iki paketi de bu Mac'ten alabilir. Mac paketini başkalarına uyarısız dağıtmak için ileride Apple geliştirici sertifikası gerekir |
| Hız | 1080p, FSR 2, saniyede 60 kare | 2. kısımdaki ölçüm |
| Model aktarımı | Blender'dan glTF | Denemede sorunsuz çalıştı |
| Testler | [GUT 9.7](https://gut.readthedocs.io/en/v9.7.0/) | Godot 4.7 için çıkan sürüm |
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

Boyutlar birbirine göredir. Takvim yok, çünkü hız sizin ne sıklıkta oynayıp yorum yapacağınıza da bağlı.

### İlk parça

**Aşama 0: Zemin** (küçük)

- Godot projesi, Git LFS, testler, tuş tanımları. Görüntü denemesi asıl projeye alınır.
- *Bitti sayılır:* Deneme sahnesi asıl projeden açılır, içinde dolaşılabilir. Testler komut satırından geçer.

**Aşama 1: Dövüşün iskeleti** (orta)

- Gri şekillerle koşma, kanatla süzülme, sıyrılma, kombo, kamera, iki arının davranışı, eşya toplama ve vuruş hissi.
- *Bitti sayılır:* Şövalye pususu gri şekillerle baştan sona oynanır.
- **Karar noktası:** 3-5 kişi dener. Çoğu hemen yeniden oynamak istemiyorsa görüntüye geçilmez, önce dövüş düzeltilir.

**Aşama 2: Karakterler ve görüntü** (büyük)

- Kahramanın ve iki arının son hâli, animasyonlar, kıvılcım, polen, kum izi, uzaktaki arılar için hafif tüy.
- *Bitti sayılır:* Pusu, son görüntüsüyle saniyede 60 kare çalışır ve görüntüyü siz onaylarsınız.

**Aşama 3: İlk parçanın tamamı** (büyük)

- Açılış, Kameraman ve lisans, sandık, bopçu, seviye atlama, Para Arısı, ses.
- *Bitti sayılır:* 6. kısımdaki akış baştan sona oynanır. Oyun kapatılıp açılınca kaldığı yerden sürer.
- **Karar noktası:** Oyunun kalanı bu kaliteyle sürsün mü?

### Oyunun kalanı

| Aşama | İçerik | Bitti sayılır |
|---|---|---|
| 4. Mağara ve kamp (büyük) | Meşale, Kömür Arısı, Demirci, Çiçek Adam, ayak bıçağı, mızrak, yay, ilk özel kılıç ve güç, ısıran ve aydınlatan pet | Bir test, her tarifin malzemesinin o bölümde bulunduğunu doğrular |
| 5. Gökyüzü ve Karakol (büyük) | Uçan pet, akıncılar, pusula, üç bal odası, Para Arısı'nın sonu, nöbet değişimi | Pusulaya "karakol" yazan oyuncu uçarak varır, yolda saldırıya uğrar |
| 6. Genişleyen dünya (büyük) | Maden, Fırtına Vadisi, Kuru Vaha, üç boss, kalan kılıçlar ve güçler | Son mekân, var olan dövüş ve pusula koduna dokunmadan eklenir |
| 7. Final (orta) | Kovan kapısı savaşı, Kraliçe Arı, prenses, kapanış | Oyun baştan sona bitirilir |
| 8. Cila ve yayın (orta) | Denge, kolay mod, tuş değiştirme, Mac ve Windows paketi | İlk kez oynayan biri yardımsız 2. bölüme ulaşır |

## 13. Riskler

| Risk | Önlem |
|---|---|
| Karakter animasyonu ucuz görünür | Aşama 2 yalnızca buna ayrıldı. Yetmezse animasyonu azaltır, duruş ve kamerayla anlatırız |
| Oyun fazla büyür | İlk parça onaylanmadan yeni mekân yapılmaz. Kesme sırası: Kuru Vaha, Bal Arısı ve kılıcı, Cam Kılıç, Altın Kılıç. Hepsi öneridir, istek listesinden bir şey kesilmez |
| Karakol'un minik odalarında kamera duvara girer | Odalar dışarıdan minik görünür, içleri en az 12 × 12 metredir. Kahramanla kamera arasındaki bal duvar saydamlaşır |
| Animasyon ve yapay zekâ kareyi düşürür | Her aşamanın sonunda aynı sahne yeniden ölçülür. İlk kısılacak ayar uzak arıların tüyüdür |
| Başka bir oyuna fazla benzer | It Takes Two yalnızca kalite örneğidir. Kafası kamera olan karakter de yapılmaz: o tip Skibidi Toilet'ten bilinir ve [hak sahibi şirket haklarını mahkemede savunuyor](https://www.cartoonbrew.com/law/skibidi-toilet-ip-battle-invisible-narratives-dafuqboom-263954.html) |

## 14. Başlangıç sayıları

| Bölüm | Seviye | Arı | Boss canı / hasarı | Boss süresi | Kazanılan para | Önerilen harcama |
|---|---|---|---|---|---|---|
| 1 | 1 → 5 | 34 | 1500 / 20 | 113 sn | 150 | 84 |
| 2 | 5 → 8 | 29 | 1600 / 25 | 91 sn | 226 | 236 |
| 3 | 8 → 11 | 36 | 2400 / 32 | 107 sn | 421 | 354 |
| 4 | 11 → 14 | 36 | 3200 / 38 | 110 sn | 519 | 476 |
| 5 | 14 → 18 | 43 | 4200 / 42 | 119 sn | 565 | 506 |
| 6 | 18 → 20 | 46 | 7500 / 48 | 178 sn | 546 | 128 |

- Sıradaki seviye için gereken puan: 50 + 35 × (Lv − 1). İlk seviye beş normal arıda gelir.
- Can: 100 + 10 × (Lv − 1). Hasar her seviyede yüzde 6 artar.
- Normal arı her bölümde 2-3 vuruşta düşer.
- Bölüm 1'deki 1500, Para Arısı kaçana kadar verilecek hasardır.

Bunlar hesapla sınandı, oynanarak değil. Hesap, oyuncunun bölümdeki bütün arıları yendiğini ve boss dövüşünün yüzde 45'inde vurduğunu varsayar. Bu koşulda para hiçbir bölümde eksiye düşmez ve üretim malzemeleri denemelerin en az yüzde 99'unda fazladan arı kesmeden yetişir. Gerçek ayar Aşama 1'de oynayarak yapılır.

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
