# ORCMASTER
## Oyun tasarım belgesi · v0.15 · İlk oynanabilir bölüm

**Tasarım önerisi** · Mobil, yatay ekran, üçüncü şahıs 3B aksiyon RPG. İlk sürüm tek oyunculu ve çevrimdışı. Prototip motoru Godot 4, dil GDScript. Buradaki süreler, hasarlar ve ödüller ilk oyun testi için başlangıç değerleridir.

**Kesinleşen karar** · İlk sürümde oyuncu orklara karşı savaşan erkek bir insan Warrior (Savaşçı) yönetir. Kahraman tek kılıç kullanır. Kalkan ve ikinci silah yuvası yoktur. Karakter oluşturma, görünüm ve sınıf seçimi sonraki sürümlere bırakıldı.

**İlk sefer** · Orklar sınır kasabasının dökümhanesini ele geçirdi. Son Ocak’ta işçileri kurtar, ardından kaleye ilerleyip ork komutanı Közhan’ı yen.

**Bir savaş anı** · İki ork atıcısı köprüde mevzileniyor. Bir ork akıncısı ileri atılıyor. Yana yuvarlanınca akıncı duvara çarpıyor. İki saniyelik fırsatı akıncıya ağır kombo vurmak için mi kullanacaksın, yoksa Yarma ile atıcılara yaklaşıp Geniş Kesik ile ikisine birden mi vuracaksın?

## 1. İlk oturum

1. Hazır erkek Warrior ile doğrudan Kırık Kapı’da başla. Başlangıç kılıcı kuşanılmıştır.
2. Kırık Kapı’da hareket et, saldır ve ilk hücumdan kaç. Her ipucu ilgili hareket ilk kez yapılınca kaybolur.
3. İlk zaferde Yetenekler ekranını aç. Yarma’nın yanına Geniş Kesik ve Delici Hamle yerleşir. Bitirici de açılır.
4. Kazandığın demirle kılıcı veya zırhı geliştir. Donanım ekranında önceki ve yeni değeri birlikte gör.
5. İkinci bölümde bir bitirici dene. Zaferden sonra beş yetenekten üçünü seç ve Son Ocak’ta Ultimate kullan.
6. Ustabaşı düşünce kapı açılır. Kampın arka planında kurtarılan işçiler ateş başında toplanır. Eksik hedefleri tamamlamak için bölgelere dönebilirsin.

İlk oturum hedefi 8–12 dakika. İlk saldırıya kadar en fazla 30 saniye. İlk oynanışta hesap oluşturma, günlük ödül penceresi veya enerji maliyeti yok.

## 2. Warrior yetenekleri

**Karar** · Beş aktif kılıç yeteneğinden üçü kuşanılır. Ultimate ve bitirici ayrı kontrollere sahiptir. Normal kombo ve kaçış yuva tüketmez.

**Önerilen açılış ve denge** · Geniş Kesik ile Delici Hamle aktif yeteneklere taşınır. Sancak artık Ultimate için dolar. Ayrı bir Emirler menüsü gerekmez.

| Aktif yetenek | Etki | Bekleme | Açılış | Animasyon adayı |
|---|---|---|---|---|
| Yarma | 4 m ileri atılır, çizgideki hedeflere %160 hasar verir. | 6 sn | Başlangıç | Sword_Dash |
| Geniş Kesik | Öndeki 150 derecelik yayda 2,5 m içindeki düşmanlara %210 hasar verir. | 8 sn | Kırık Kapı zaferi | Sword_Attack |
| Delici Hamle | 6 m ilerler, %140 hasar verir. Normal düşmanı 1,5 sn sersemletir ve Ustabaşı’nın hücum hazırlığını keser. | 12 sn | Kırık Kapı zaferi | Sword_Dash |
| Demir Fırtına | Öndeki 120 derecelik yayda 3 m içinde toplam %320 hasar verir. | 10 sn | Kül Köprüsü zaferi | Sword_Heavy_Combo |
| Karşı Kesik | 0,6 sn içinde gelen ilk yakın dövüş darbesini kılıçla savuşturur ve saldırana %260 hasar verir. Mermi ve yer halkalarını durdurmaz. | 9 sn | Kül Köprüsü zaferi | Sword_Block ve Sword_Attack |

Her yetenek kendi bekleme süresini kullanım anında başlatır. Karşı Kesik boşa giderse de bekleme başlar. Örnek seçimler köprüde Yarma, Geniş Kesik ve Demir Fırtına, Ustabaşı karşısında Delici Hamle, Karşı Kesik ve Demir Fırtına.

**Ultimate · Sancak Kıran** · Kül Köprüsü zaferiyle açılır. Savaş başında gösterge 0/100’dür. İlk öğretimde bir kez dolu başlar. İsabet eden normal vuruş +10, üçlü kombonun son isabeti ek +10, zamanında kaçış +25 kazandırır. Bir vuruş birden fazla hedefe değse de bir kez sayılır. 100 puanda düğme parlar. Kullanıldığında 4 m içindeki tüm düşmanlara üç kılıç darbesiyle toplam %500 hasar verir. Hedef yoksa puan harcanmaz.

**Bitirici · Son Kesik** · Canı %20 veya altına inmiş normal bir düşman 2 m içindeyse ayrı bir düğme görünür. Dokunulduğunda en yakın uygun düşman tek darbede yenilir. Hedef uzaklaşır veya ölürse işlem iptal olur. Ustabaşı bitiriciye bağışıktır. Başarılı kullanımda 8 sn bekleme başlar. Sancak puanı tüketmez veya üretmez.
## 3. Kontroller ve savaş kuralları

Kamera kahramanın gerisinde, hafif yukarıda. Sağdaki boş alanda sürükleme kamerayı döndürür. Soldaki sanal çubuk hareketi yönetir. Sağ başparmak altında saldırı ve kaçış, üst yayda üç beceri ve ayrı Ultimate düğmesi yer alır. Kamera dışındaki hücumlar kenar oku ve sesle bildirilir.

| Girdi | İlk deneme değerleri | Hareket kaynağı |
|---|---|---|
| Saldırıya art arda dokun | %100, %110, %150 saldırı. Sonraki giriş için 0,8 sn. Süre aşılırsa başa dön. | Sword_Regular_A, Sword_Regular_B, Sword_Regular_C |
| Kaçış | 3 m hareket, ilk 0,25 sn hasarsız, 1,2 sn bekleme. Darbeden önceki son 0,2 sn içinde başlarsa zamanında kaçış sayılır. | Roll |
| Üç yetenek yuvası | Seçili becerileri kullan. Ultimate ayrı, bitirici koşula bağlıdır. | Bölüm 2’deki klipler. Ultimate ve bitirici için sırasıyla Sword_Heavy_Combo ve Sword_Attack denenecek. |

Başlangıç canı 500, saldırı 30. Hasar, saldırı ile katsayının çarpımının en yakın tam sayıya yuvarlanmasıyla hesaplanır. İlk testte kritik vuruş ve rastgele hasar yok. Hareket yönündeki en yakın hedefe hafif yön desteği verilir. Girdi yoksa son bakış yönü kullanılır. Kaçış normal saldırının toparlanmasını kesebilir. Ağır komboda ilk isabetten sonra son vuruşa kadar oyuncu hareketi iptal edemez.

### 3.1. Savaş kamerası ve hedefleme

Aşağıdaki ölçüler ilk mobil oyun testi için öneridir. 2.5D lobinin sabit kamerası değişmez.

- **Kamera** · Warrior’ın göğsüne odaklanır. Başlangıç mesafesi 5 m, aşağı bakış açısı 25°, dikey görüş açısı 55°. Yatay sürükleme kahramanın çevresinde döndürür. Dikey açı 15°–40° arasında ayarlanır. Duvar kamerayı kapatırsa kamera yaklaşır. Engel kalkınca 0,3 sn içinde eski mesafesine döner.
- **Yön desteği** · Normal saldırı başlarken hareket yönünün iki yanında 35° içinde ve en fazla 2,5 m uzaktaki görünür düşmanlardan en yakını seçilir. Çubuk bırakılmışsa son bakış yönü esas alınır. Seçilen düşmanın ayaklarında ince bir halka görünür. Hedef yoksa kılıç mevcut yönde savrulur.
- **Kontrol** · Her yeni kombo darbesinde hedef yeniden seçilebilir. Savuruş başladıktan sonra yön sabit kalır. Kaçış hareket yönünü izler. Yarma ve Delici Hamle kendi menzillerini kullanır, duvarı geçmez. Bitirici yalnızca kendi uygunluk koşullarına göre hedef seçer.

### 3.2. Vuruş hissi ve hasar sayıları

Kılıcın etkin vuruş aralığı animasyon üzerinde işaretlenir. İki güncelleme arasında kılıcın katettiği alan taranır. Her darbe aynı düşmana bir kez hasar verir. Üçlü komboda başlangıç saldırısı 30 iken savunmasız hedef sırasıyla 30, 33 ve 45 hasar alır. Birden çok vuruşlu becerilerde belirtilen toplam hasar darbelere bölünür.

| Olay | Görsel ve işitsel tepki |
|---|---|
| Normal isabet | Temas noktasında kıvılcım, kısa metal sesi ve beyaz hasar sayısı |
| Ağır darbe | 50 ms boyunca yalnızca vuran ve vurulan modellerin pozunda duraklama, düşük kamera sarsıntısı ve kısa titreşim |
| Zamanında kaçış | Mavi iz ve “Sıyrıldın” yazısı. Tek kaçış birden fazla saldırıyı önlese de sancak puanı bir kez verilir. |
| Oyuncu hasarı | Eksi işaretli kırmızı sayı ve saldırı yönü oku |
| Kritik isabet | Özler açıldığında altın renkli, ünlem işaretli sayı |

Sayılar 0,7 sn içinde yükselip kaybolur. Aynı hedefte en fazla üç satır gösterilir. Eski satır önce silinir. Düşmanların zemin uyarıları, nişan halkası ve boss can çubuğu okunabilir kalır. Görsel duraklama bölüm süresini, hasar hesaplarını veya kaçış penceresini değiştirmez. Sarsıntı ve titreşim ayarları uygulanır.

### 3.3. Düşman davranışları

Her dalgada düşmanlar hedefi bulur, konum alır, saldırıyı belli eder, vurur ve toparlanır. Canı sıfırlanan düşmanın bekleyen saldırısı iptal olur. Sersemletme süresince yeni saldırı başlamaz. Boss kuralları bölüm 4’te tanımlanır.

- **Akıncı** · Oyuncuya 5 m yaklaşır. Hücum yönü hazırlığın başında sabitlenir ve yerde uzanan bir okla gösterilir. Duvara çarptığında oyuncuya karşı saldırı fırsatı verir.
- **Atıcı** · Oyuncudan 4–7 m uzakta ve görüş hattı açık bir konum arar. Yakına sıkıştırılırsa hazırlık dışında yana çekilir. Sütunun arkasından yeni bir atış başlatamaz.
- **Grup** · İlk üç bölümde en fazla iki normal düşman aynı anda saldırı hazırlayabilir. Diğerleri konum alır. Normal düşmanların hazırlıkları en az 0,4 sn arayla başlar. Ekran dışındaki saldırının yönü ses kapalıyken de görülebilir.

### 3.4. Ölüm ve yeniden başlama

İlk prototipte yeniden canlanma bölüm başında gerçekleşir. Savaş ortasında ücretli dirilme yoktur. Son dalgada aynı anda iki taraf da düşerse önce zafer kontrol edilir. Diğer durumlarda Warrior’ın canı sıfıra indiğinde girişler kapatılır, seri durur ve Death01 oynatılır.

Yenilgi ekranında son darbenin kaynağı, hasarı ve tek bir öneri gösterilir. Örneğin “Ork akıncısı · 55 hasar. Yerdeki ok belirdiğinde yana yuvarlan.”

- **Tekrar dene** · Tam canla ilk dalgadan başla. Düşmanları, süreyi ve beceri beklemelerini sıfırla. Sancak normal başlangıç değerine döner. Yeniden başlama için ücret alınmaz.
- **Hazırlığa dön** · Aynı bölümde ekipman ve becerileri gözden geçir.
- **Kampa dön** · Önceki zaferleri, yıldızları ve kalıcı eşyaları koru. Kaybedilen tur için ödül verme.

**Kabul testleri** · 30 ve 60 FPS’de üçlü kombo toplam 108 hasar vermeli. İki düşman arasındaki yön değişimi yalnızca sonraki savuruşta uygulanmalı. Sütun arkasındaki atıcı saldırı başlatmamalı. Yenilgi ve tekrar deneme sırasında önceki yıldızlar korunmalı, kaybedilen turdan ganimet gelmemeli.

## 4. Dökümhane seferi

Her bölgede 10 bölüm bulunur. 1-1’den 1-10’a kadar ilerleyen oyuncu büyük boss’u yenerek bölgeyi tamamlar. Sonraki bölge 2-1 ile başlar. İlk prototip 1-1 ile 1-3 arasını kapsar. 1-4 ve sonrası haritada kilitli gösterilir. Aşağıdaki karşılaşmalar ve ödül miktarları ilk tasarım önerisidir.

| Bölüm | Karşılaşma | İkinci ve üçüncü yıldız hedefleri | İlk zaferde açılır |
|---|---|---|---|
| 1-1 · Kırık Kapı | Tek ork akıncısı, ardından bir ork atıcısı ve bir ork akıncısı. Yarma baştan açık. | Bir zamanında kaçış yap. 75 sn altında bitir. | Yetenekler, bitirici, demirci ve 1-2 |
| 1-2 · Kül Köprüsü | İki ork atıcısı, ardından iki ork atıcısı ve bir ork akıncısı. Siper olarak iki sütun. | Tek yetenekle iki düşmana vur. En az %50 canla bitir. | Demir Fırtına, Karşı Kesik, Ultimate ve 1-3 |
| 1-3 · Son Ocak | Ara boss Ustabaşı. İlk kez yarı cana düştüğünde iki ork atıcısı gelir. | Hücumu iki kez duvara yönlendir. 150 sn altında bitir. | İşçilerin kampa dönüşü ve 1-4 |
| 1-4 · Cüruf Yolu | Dar geçitte iki akıncı, ardından üç atıcı. | İki zamanında kaçış yap. 90 sn altında bitir. | 1-5 |
| 1-5 · Zincir Avlusu | İki dalgada ikişer akıncı ve birer atıcı. | Bir bitirici kullan. En az %50 canla bitir. | 1-6 |
| 1-6 · Körükler | Üç atıcıyı iki akıncı korur. | Önce bir atıcıyı yen. Tek yetenekle üç hedefe vur. | 1-7 |
| 1-7 · Demir Geçit | Karşılıklı iki kapıdan toplam dört akıncı çıkar. | İki hücumu duvara yönlendir. 100 sn altında bitir. | 1-8 |
| 1-8 · Kül Sarnıcı | İki dalgada üçer atıcı ve birer akıncı. | Üç zamanında kaçış yap. En az %40 canla bitir. | 1-9 |
| 1-9 · İç Sur | Üç dalgada ikişer akıncı ve birer atıcı. | Ultimate ile iki hedefe vur. 150 sn altında bitir. | 1-10 |
| 1-10 · Köz Tahtı | Büyük boss Közhan. | 180 sn altında bitir. En az %30 canla bitir. | Bölge özeti ve yayımlandığında 2-1 |

**Közhan** · 2.400 can. Önce kılıcını kaldırıp 1 sn sonra önünde 90 hasarlı bir yay çizer. Ardından zeminde belirginleşen üç şeritten ikisine 1,5 sn sonra 100 hasarlık ateş salar. Güvenli şerit her seferinde değişir. Yarı cana ilk kez indiğinde iki atıcı çağırır. Son evrede ateşten sonra ikinci bir kılıç darbesi gelir. Dizinin ardından 2 sn dinlenir. Bitiriciye bağışıktır.

### 4.1. Yıldızlar ve bölge ödülleri

İlk yıldız zaferle kazanılır ve yayımlanmış sıradaki bölümü açar. Diğer iki hedef ayrı ayrı değerlendirilir. Yalnızca zaferle biten denemelerde tamamlanan hedefler kalıcı olur. Önceki yıldızlar silinmez. Aynı hedef iki kez sayılmaz. Örneğin 1-1’de önce zamanında kaçıp sonra başka bir galibiyette 75 saniyenin altında bitiren oyuncu 3/3’e ulaşır.

Harita her bölümün üç yıldızını ve bölge toplamını gösterir. Eşiklere ulaşınca ödüller haritadan birer kez alınır. Genel Ödüller menüsünün kilidi bu işlemi engellemez.

| Yıldız | Ek ödül |
|---|---|
| 5 | 40 altın ve 2 demir |
| 10 | 80 altın ve 4 demir |
| 20 | 120 altın ve 6 demir |
| 30 | 200 altın, 10 demir ve bakır renkli sancak |

Üç bölümlük prototipte en fazla 9 yıldız kazanılır. Yalnızca ilk ödül alınabilir. Tam bölgede 30 yıldız ve dört ödül toplam 440 ek altın ve 22 ek demir sağlar. Ödül teslimi ve alındı işareti aynı işlemde kaydedilir. Yeni bölge kendi sayacıyla başlar.

### 4.2. Düşman davranışları

- **ork atıcısı** · 90 can. Üç saniyede bir zeminde işaretlediği noktaya 0,9 sn sonra 35 hasar verir. İşaret bırakıldığında hedef konumu sabitlenir.
- **ork akıncısı** · 180 can. 1 sn hazırlıktan sonra düz çizgide 5 m koşar. Temas 55 hasar verir. Duvara çarparsa 2 sn savunmasız kalır. Hücumlar arasında en az 4 sn vardır.
- **Ustabaşı** · Halkalı omuzluk ve kızgın demir rengiyle ayrılan iri bir ork komutanı. 1.200 can. 80 hasarlı hücum ile 1,2 sn uyarılı, 3 m yarıçaplı 65 hasarlı yer darbesini sırayla kullanır. Duvara çarpınca 2 sn boyunca %50 fazla hasar alır. Son yarıda her yer darbesinden 1 sn sonra ikinci bir halka oluşur. İki halka da önceden gösterilir.

Tüm düşmanlar düşünce zafer kazanılır. Süre hedefi kaçırılırsa savaş devam eder. Oyuncu ve son düşman aynı anda düşerse zafer önceliklidir. Yenilgide ödül verilmez. Son hasar kaynağı, ilgili bir ipucu ve ücretsiz tekrar seçeneği gösterilir.

## 5. Menüler ve dönüş yolları

| Ekran | İçerik ve geçiş |
|---|---|
| Açılış | Yeni kayıt → hazır erkek Warrior ile Kırık Kapı eğitimi. Mevcut kayıt → kamp. |
| Ana lobi | Warrior ve sancak merkezde. Sefer son açık kapıyı seçer. Kamp düğmesi ileride açılacak kamp yönetimine ayrılır. |
| Sefer haritası | On bölüm, tamamlanan hedefler, kilidin açılma koşulu. Kapıya dokununca hazırlık açılır. |
| Hazırlık | Düşman tipleri, kazanılacak kaynaklar, seçili yetenek dizilimi, hedefler ve Başlat. Dizilim değiştirildikten sonra aynı kapıya dönülür. |
| Donanım → Demirci | Kılıç ve zırh seviyesi, maliyet ve kazanç. Eksik demire dokununca kaynak veren açık bölgeler listelenir. Buradan girilen savaşın sonuç ekranında Demirciye Dön görünür. |
| Yetenekler | Beş kart ve üç yuva. Kartı seçip hedef yuvaya dokun. Aynı beceri iki kez atanamaz. Kilitli kartlar açılma koşulunu gösterir. Değişim savaş dışında ücretsizdir. |
| Hedefler | Bölüm başına üç yıldız, eksik koşullar ve bölge ödüllerine kısayol. |
| Duraklat | Devam, ayarlar, yeniden başlat, kampa dön. İlerleme kaybı çıkıştan önce açıklanır. |
| Zafer | Kazanılan kaynaklar, yeni hedefler ve açılan özellik. Sonraki Kapı, Tekrar, Kamp. Son oynanabilir kapıda Sefer Özeti. |
| Ayarlar | Görüntü, ses ve titreşim, kamera, kontroller, dil ve hesap. Ayrıntılar bölüm 5.6’da. Uyarılar renk yanında biçimle ayrılır. |

### 5.1. Ana lobi · 2.5D kamp

Lobi 2.5D, savaşlar üçüncü şahıs kamerasıyla 3D kalır. Önerilen sahne düzeni şöyledir.

- **Merkez** · Sabit kameranın önünde tek kılıçlı erkek Warrior tam boy görünür. 3D model Sword_Idle animasyonunda bekler. Ayaklarının altındaki temas gölgesi karakteri zemine bağlar.
- **Kamp** · Uzakta dökümhane silüeti, orta planda çadırlar ve sancak, ön planda ateş ve közler ayrı 2D katmanlardır. Lobiye girişte katmanlar farklı hızlarda hafifçe kayarak derinlik hissi verir. Oyuncu kampta serbestçe dolaşmaz.
- **İlerleme** · Son Ocak zaferinden sonra ateşin çevresine kurtarılan işçilerin silüetleri eklenir. Bu değişim kayıt yeniden açıldığında korunur.
- **Arayüz** · Alt köşeler gezinme düğmelerine ayrılır. Sefer sağ altta vurgulanır. Arka plan hareketi düğmeleri etkilemez.
- **Kontrol** · 16:9 ve 20:9 yatay ekranlarda kahramanın yüzü ve kılıcı görünür kalmalı. Menüden kampa dönüldüğünde Sefer düğmesi giriş animasyonunu beklemeden çalışmalı.

### 5.2. İlk sürümde menüler ve kilitler

Planlanan tüm menüler ilk lobi ziyaretinde görünür. Ana menü ve savaş kategorileri açılıp incelenebilir. Kilit, ilgili özelliğin kullanılmasını engeller. Böylece oyuncu henüz kullanamadığı alt seçenekleri de görebilir.

| Konum | Kullanılabilir | Kilitli |
|---|---|---|
| Sol üst | Warrior portresi, adı, seviyesi ve savaş gücü | Profil ayrıntıları |
| Üst orta | Altın ve demir bakiyesi | Enerji, elmas |
| Sağ üst | Ayarlar | Bildirimler, posta, sohbet |
| Sol kenar | Ana görev ve bölüm hedefleri | Günlük görevler, haftalık görevler |
| Sağ kenar | — | Etkinlikler, kampanyalar, giriş ödülleri |
| Sol alt | Ana menü | Arkadaşlar, lonca |
| Sağ alt | Sefer kısayolu, PvE | PvP, Co-op ve kamp yönetimi |

**Ana menü** · Hedefler baştan açıktır. Ekipman (Donanım), Demirci ve Yetenekler ilk Kırık Kapı zaferiyle açılır. Karakter, Envanter, Kostümler, Rünler, Mücevherler, Evcil hayvanlar, Başarımlar, Mağaza, Sandıklar, Sıralama ve Ödüller kilitlidir. Yetenekler ekranının kilidi savaşta kazanılmış becerileri engellemez.

| Kategori | İlk sürümde oynanabilir | Kilitli seçenekler |
|---|---|---|
| PvE | Macera → Dökümhane seferi | Hikâye, Günlük zindan, Sonsuz kule |
| PvP | — | 1v1 Düello, 3v3 Arena, Dereceli savaş, Lonca savaşı |
| Co-op | — | İkili zindan, Boss Raid, Lonca baskını, Ortak görevler |

**Kilit davranışı**

- Bölümle açılacak özelliklerde gerçek koşulu göster. Örneğin Demirci için “Kırık Kapı’yı tamamla” yaz. Koşul sağlandığında kilidi kaldır ve kayıt yeniden açıldığında durumu koru.
- Sonraki sürümlere ayrılan özelliklerde asma kilit ve okunaklı bir ad kullan. Dokunulduğunda “Bu özellik ileride eklenecek” açıklamasını göster. Bu seçeneklere bildirim noktası, ücret veya uydurma seviye koşulu ekleme.
- Kilitli kaynakların değerini çizgiyle göster. İlk sürümde savaşa giriş enerji tüketmez.
- Kontrol için ilk zaferden önce ve sonra menüleri karşılaştır. PvP ve Co-op önizlemelerinden geri dönüldüğünde oyuncu aynı lobide kalmalı. Kilitli işlemler bakiyeyi veya ilerlemeyi değiştirmemeli.

### 5.3. Ekipman dereceleri ve karakter görünümü

**Kesinleşen karar** · N → D → C → B → A → S. S en yüksek derecedir. Eşya kartlarında derece hem harfle hem renkle gösterilir. Önerilen renkler sırasıyla gri, yeşil, mavi, mor, turuncu ve kırmızıdır.

**Kuşanma** · Kırık Kapı zaferinden sonra Ekipman ekranında bir yuva seçilir. Uygun parçalar burada listelenir. Genel Envanter kilitliyken de kuşanma çalışır. Önizleme değişikliği geçicidir. Kuşan düğmesi seçimi kaydeder ve eski parçayı listeye döndürür.

| İlk sürümdeki yuva | Warrior üzerinde değişen bölüm |
|---|---|
| Kılıç | Eldeki kılıcın modeli, kabzası ve namlusu |
| Miğfer | Başlık ve yüz çevresindeki zırh |
| Göğüs zırhı | Gövde ve omuzlar |
| Eldiven | Eller ve bilekler |
| Pantolon | Bacaklar |
| Bot | Ayaklar ve alt bacaklar |

Her parça kendi modelini veya malzemesini taşır. Kuşanıldığında ilgili bölge anında değişir. 2.5D lobideki 3D Warrior ve savaştaki karakter aynı kayıtlı parçaları kullanır. Temel erkek modeli sabittir. Pelerin, kolye, küpe, yüzük, kemer ve kanat yuvaları başlangıçta kilitlidir.

**Demirci** · Sayısal geliştirme seviyesi ile harf derecesi ayrı tutulur. İlk prototipte kılıç ve göğüs zırhı geliştirilebilir. Derece yükseltme +30’da açılır. Birleştirme için aynı yuvaya ait aynı derecede iki +30 parça gerekir. Arıtma, özellik değiştirme, mücevher takma ve sökme kilitlidir.

**Kabul testi** · İki farklı kılıcı ve iki farklı göğüs zırhını sırayla kuşan. Önizlemeyi iptal edince eski görünüm geri gelmeli. Kuşanılan parçalar lobiye dönüşte, savaşta ve kayıt yeniden açıldığında aynı görünmeli. Takla ve kombo sırasında kılıç elden ayrılmamalı. S derecesinde üst derece önerilmemeli.

### 5.4. Bölüm giriş ekranı

**Akış** · Kamp → PvE → Macera → bölüm → Hazırlık. Sefer kısayolu son açık bölümün hazırlığını açar. İlk eğitim doğrudan başlar. Kilitli bölümlerde önizleme ve açılma koşulu görünür, savaş başlatılamaz.

| Alan | İçerik ve etkileşim |
|---|---|
| Üst şerit | Geri, bölüm kodu ve adı, mevcut CP, önerilen CP. Güç düşükse Donanım kısayolu önerilir. Başlat açık kalır. |
| Sol panel | Üç yıldızın ayrı koşulları ve kazanılma durumu. Kazanılmış hedefler işaretlidir. |
| Orta | Düşmanlar, boss uyarısı ve seçili üç yetenek yuvası. Donanım veya yetenek değişiminden sonra aynı bölüme dönülür ve CP yenilenir. |
| Sağ panel | Garantili altın ve demir, ilk zafer ödülleri ve olası ekipmanlar ayrı gösterilir. Eşyaya dokununca derece, özellik, set ve düşme olasılığı açılır. |
| Alt şerit | Otomatik savaş anahtarı, Tekrar Savaşı, Hızlı Tamamla ve Başlat. Kilitli işlemlere dokununca eksik koşul görünür. |

**Örnek · 1-2 Kül Köprüsü** · İlk kez gelen, ekipmanını geliştirmemiş Warrior için mevcut ve önerilen güç 860 CP’dir. Yıldız koşulları bölümü kazanmak, tek yetenekle iki düşmana vurmak ve en az %50 canla bitirmektir. İlk zafer 60 altın ve 3 demir, sonraki her zafer 20 altın ve 1 demir verir.

**İlk test için ganimet önerisi** · 1-1’de N +0 kılıç, 1-2’de N +0 göğüs zırhı, 1-3’te D +0 kılıç düşebilir. Her zaferde ilgili eşya için tek bir %20 şans vardır. Eşya çıkmazsa garantili kaynaklar yine verilir. Eşya otomatik kuşanılmaz. Kalan bölümlerin ödül tabloları henüz belirlenmedi.

### 5.5. Savaş seçenekleri

Aşağıdaki açılma koşulları ve sınırlar ilk oyun testi için öneridir. Enerji harcanmaz.

| Seçenek | Koşul | Davranış |
|---|---|---|
| Başlat | Bölüm açık | Varsayılan olarak elle oynanır. Eksik yıldızlar kazanılabilir. |
| Otomatik savaş | Bu bölümde en az bir zafer | Kahraman en yakın hedefe yaklaşır, kombo ve hazır aktif becerileri kullanır. Kaçış, Ultimate ve bitirici oyuncuya kalır. Anahtar savaşta kapatılabilir. |
| Tekrar Savaşı | Bu bölümde 3/3 yıldız | Oyuncu 1–10 tur seçer. Aynı bölüm otomatik oynanır. Yenilgide seri durur. “Bu turdan sonra dur” seçeneği vardır. Sadece kazanılan turlar ödül verir. |
| Hızlı Tamamla | Bu bölümde 3/3 yıldız ve en az 1 bilet | Onayla 1 bilet tüketilir. Savaş açılmadan tek tekrar zaferinin kaynakları ve aynı ekipman şansı uygulanır. |

**Bilet ve kayıt** · Her bölüm ilk kez üç yıldıza ulaştığında 1 bilet verir. Hazırlık ekranı mevcut sayıyı ve işlem sonrası kalanı gösterir. Tekrarlar ve hızlı tamamlama yeni bilet, ilk zafer ödülü veya karakter seviyesi vermez. Bilet tüketimi ve ganimet kaydı tek işlemde tamamlanır. Seri yarıda kapanırsa tamamlanan turlar korunur, seri kendiliğinden devam etmez.

**Kabul testi** · 1-2’de iki yıldızla otomatik savaş açılır. Üçüncü yıldız kazanılınca bir bilet gelir. Hızlı Tamamla ile bakiye 1’den 0’a iner, 20 altın ve 1 demir eklenir. İkinci dokunuş ödül üretmez. Üç turluk seride son tur kaybedilirse toplam 40 altın ve 2 demir ile iki bağımsız ekipman denemesi kaydedilir.

### 5.6. Ayarlar

Lobide sağ üstteki dişli simgesi ve savaşta Duraklat → Ayarlar aynı ekranı açar. Çevrimdışı savaşta süre, düşmanlar ve beceri sayaçları durur. Geri dönüldüğünde oyun yalnızca Devam seçilince sürer.

**İlk prototip için önerilen seçenekler**

| Sekme | Oyuncunun değiştirebildiği ayarlar | Varsayılan |
|---|---|---|
| Görüntü | Düşük, orta, yüksek kalite. Hedef kare hızı 30 veya 60 FPS. | Orta, 30 FPS |
| Ses ve titreşim | Ana ses, müzik ve efektler ayrı ayrı %0–100. Titreşim açık veya kapalı. | Ana ses %80, müzik %50, efektler %80, titreşim açık |
| Kamera | Savaş kamerası hassasiyeti %1–100. Sarsıntı kapalı, düşük veya normal. | %50, düşük |
| Kontroller | Sağ veya sol el düzeni. Savaş düğmesi boyutu %90, %100 veya %110. | Sağ el, %100 |
| Dil | Türkçe etkin. İngilizce çeviri tamamlanana kadar kilitli. | Türkçe |
| Hesap | Yerel kayıt durumu ve son başarılı kayıt zamanı. Hesap bağlama ve bulut kaydı kilitli. | Çevrimdışı |

Düşük kalitede gölge ayrıntısı ve dekoratif parçacık sayısı azalır. Orta kalitede karakter gölgeleri, yüksekte çevre gölgeleri ve daha yoğun kamp efektleri açılır. Düşman saldırı uyarıları her kalitede korunur. Desteklenmeyen kare hızı ve titreşim seçenekleri açıklamayla pasif gösterilir. FPS hedefi savaşın hızını değiştirmez.

Sol el düzeninde hareket çubuğu sağa, saldırı ve yetenekler sola geçer. Kamera sürükleme alanı düğmelerle çakışmaz. 2.5D lobinin kamerası sabit kalır. Ses kapalıyken de saldırı yönü ve yetenek hazırlığı görsel olarak anlaşılır.

**Kaydetme** · Değişiklikler önizlenir. Uygula tercihleri cihazda saklar. İptal önceki ayarlara döner. “Varsayılana dön” yalnızca açık sekmenin tercihlerini sıfırlar ve Uygula ile kaydedilir. Karakter ilerlemesi, envanter ve para bakiyesi bu işlemlerden etkilenmez.

**Kabul testi** · 16:9 ve 20:9 ekranlarda sol el düzenini %110 düğme boyutuyla dene. Bitirici göründüğünde kaçış düğmesi kullanılabilir kalmalı. 30 ve 60 FPS’de Yarma’nın temel bekleme süresi 6 saniye olmalı. Ayarları kaydedip uygulamayı yeniden açınca tercihler korunmalı. Çevrimdışı ilk açılışta hesap istenmemeli.

## 6. Ekonomi ve kayıt

İlk zafer başına 60 altın ve 3 demir, tekrar zaferinde 20 altın ve 1 demir verilir. İlk zafer ödemesi tekrar ödülünü içerir. Her savaş tam canla başlar.

#### Kaynakların kullanımı · İlk üç bölüm

Yeni kayıt sıfır altın, demir ve biletle başlar. Başlangıç kılıcı ve zırhı ücretsizdir. Yenilgide ödül verilmez ve eldeki kaynaklar korunur.

| Kaynak | Nasıl kazanılır? | Nerede harcanır? |
|---|---|---|
| Altın | İlk zafer, tekrar zaferi, yıldız sandığı | Demircide geliştirme ve derece yükseltme |
| Demir | Aynı üç kaynaktan altınla birlikte | Kılıç ve göğüs zırhı için ortak geliştirme malzemesi |
| Hızlı tamamlama bileti | Bir bölüm ilk kez 3/3 yıldıza ulaştığında 1 adet | Üç yıldızlı herhangi bir bölümü savaşmadan bir kez tamamlamak için 1 adet |

Kuşanma, yetenek değişimi ve birleştirme için altın veya demir harcanmaz. Birleştirmede iki ekipman tüketilir. Altın ve demir bu aşamada sabit 20’ye 1 oranıyla kazanılıp harcandığı için birlikte tükenir. İkinci bir geliştirme malzemesi eklemeden önce bu iki kaynağın farklı kullanım alanlarına ihtiyaç duyup duymadığı test edilecek.

#### İlk oturum hesabı

Aşağıdaki birikimler her bölümü ilk denemede üç yıldızla tamamlayan, açılan sandıkları alan ve henüz harcama yapmayan oyuncu içindir.

| Aşama | Altın | Demir | Bilet |
|---|---:|---:|---:|
| 1-1 sonrası | 60 | 3 | 1 |
| 1-2 sonrası, 5 yıldız sandığı dahil | 160 | 8 | 2 |
| 1-3 sonrası | 220 | 11 | 3 |
| Üç bilet de kullanıldığında | 280 | 14 | 0 |

220 altın ve 11 demirle N +0 kılıç +10’a ve göğüs zırhı +1’e çıkarılabilir. Tek parçaya odaklanan oyuncu üç bileti de kullanırsa kılıcı +12’ye çıkarabilir. Tüm ilk zaferler ve yıldız ödülleri tek seferliktir.

#### Sonraki sürüm için enerji ve elmas önerisi

İlk üç bölümlük prototipte bu iki gösterge kilitlidir. Aşağıdaki değerler 1-10 dahil tüm bölge oynanabilir hale geldiğinde denenecek.

- **Enerji** · Başlangıç ve üst sınır 60. Çevrimdışı süre dahil her 6 dakikada 1 yenilenir. Sıfırdan tam dolum 6 saat sürer. İlk zafer kazanılana kadar denemeler ücretsizdir. Sonraki her başarılı tekrar 3 enerji harcar. Hızlı tamamlama ayrıca 1 bilet tüketir. Enerji yetersizse tekrar başlamaz. Seri sırasında her tur ayrı kontrol edilir. Yenilgide enerji kesilmez.
- **Elmas** · Başlangıç bakiyesi 0. Her bölümün ilk zaferi 5, bölgenin 30 yıldız sandığı ayrıca 50 elmas verir. İlk tam bölge toplam 100 elmas kazandırır. Sandık daha önce açılmışsa güncellemede eksik ödül bir kez teslim edilir. 10 elmasla 3 hızlı tamamlama bileti veya 100 elmasla kalıcı bir sancak deseni alınabilir. Desen CP vermez. Satın almadan önce maliyet ve kalan bakiye gösterilir.
- **Kayıt** · Elmas bakiyesi, enerji, son yenilenme zamanı, sahip olunan desenler ve alınan ödül kimlikleri saklanır. Aynı işlemin tekrar gönderilmesi çift ödeme veya kesinti yaratmaz.
- **Denge kontrolü** · On ilk zafer ve dört yıldız sandığı 1.040 altın, 52 demir ve 10 bilet sağlar. Tüm kaynaklar tek N +0 parçaya ayrılırsa D +0 için 260 altın ve 13 demir eksik kalır. On hızlı tamamlama ve üç normal tekrar bu açığı 39 enerjiyle kapatır. Elmas harcamak gerekmez.

### 6.1. Ekipman geliştirme

**Onaylanan ilerleme** · Her parça kendi derecesinde +0’dan +30’a kadar gelişir. +30’da bir sonraki dereceye yükseltilebilir. Son sınır S +30’dur.

N +0 → N +30 → D +0 → D +30 → C +0 → C +30 → B +0 → B +30 → A +0 → A +30 → S +0 → S +30

**Demirci ekranı** · Seçili parçanın adı, derecesi, seviyesi, mevcut ve sonraki özellikleri, gereken kaynaklar ve oyuncunun bakiyesi birlikte gösterilir.

| Parçanın durumu | Düğme | Sonuç |
|---|---|---|
| Her derecede +0 ile +29 arası | Geliştir | Seviye bir artar. Derece korunur. |
| N, D, C, B veya A derecesinde +30 | Derece Yükselt | Onayla birlikte bir üst dereceye geçilir. Sayaç +0 olur ve güç artar. |
| S +30 | Maksimum | Harcama ve yükseltme kapalıdır. |

Parça kuşanılmışsa işlemden sonra da kuşanılı kalır. Her parçanın gelişimi bağımsızdır. Kaynak eksikse işlem yapılmaz ve eksik miktar gösterilir. İptal veya yetersiz bakiye parçada değişiklik yaratmaz. Harcama ve eşya güncellemesi birlikte kaydedilir.

### 6.2. İlk denge testi için öneri

Geliştirme ve derece geçişi garantilidir. Aşağıdaki rakamlar oyun testinden sonra ayarlanabilir. Derece katsayısı N için 1, D için 2, C için 3, B için 4, A için 5 ve S için 6’dır. Tablodaki iki maliyet de mevcut derecenin katsayısıyla çarpılır.

| Hedef seviye veya işlem | Temel altın | Temel demir |
|---|---:|---:|
| +1 ile +10 | 20 | 1 |
| +11 ile +20 | 40 | 2 |
| +21 ile +30 | 60 | 3 |
| Derece geçişi | 100 | 5 |

Başlangıç kılıcı ve göğüs zırhı N +0’dır. İlk testte her geliştirme ve her derece geçişi kılıçta +1 saldırı veya göğüs zırhında +10 azami can verir. Örneğin 1. seviyede set bonusu olmadan N +29 kılıç 59, N +30 kılıç 60, D +0 kılıç 61 saldırı sağlar.

İlk iki zaferden elde edilen 120 altın ve 6 demir ile kılıç +6 yapılabilir veya iki parça da +3 yapılabilir. İlk sefer derece geçişi gerektirmez. N +0’dan D +0’a geçmek toplam 1.300 altın ve 65 demir ister. İlk üç zaferden sonra yalnızca tekrar ödülleriyle bu hedef yıldız ödülleri hariç 56 ek savaş gerektirir. Bu nedenle prototipte sınır testleri hazır +29 ve +30 kayıtlarıyla yapılır. İleri bölümlerin ödülleri ayrıca dengelenecek.

**Sınır testleri** · N +29’dan +30’a geçince düğme değişmeli. N +30’dan D +0’a geçince saldırı artmalı. A +30’dan S +0’a geçilebilmeli. S +29’dan S +30’a ulaşıldığında tekrar dokunmak kaynak tüketmemeli. Kaydı açınca derece, seviye ve bakiye korunmalı.

### 6.3. Demirci → Birleştirme (Fusion)

**Onaylanan örnek** · İki A +30 kılıç tüketilir ve rastgele bir S +0 kılıç elde edilir. Derece ve eşya türü garantilidir. Rastgele seçilen, yeni kılıcın modelidir.

**İlk prototip önerisi** · Aynı kuralı kılıç ve göğüs zırhına N’den A’ya kadar uygula. İki ayrı eşya aynı yuvaya ve dereceye ait olmalı, ikisi de +30 olmalı. S parçalar giriş olarak seçilemez. Her üst derecede en az iki farklı model hazır olmalı. İlk testte her model eşit olasılıkla çıkar ve ek altın veya demir alınmaz. Normal derece yükseltme, mevcut modeli korumak isteyen oyuncular için açık kalır.

1. İlk parçayı seç. İkinci listede yalnızca uygun diğer parçaları göster. Uygun eşya yoksa eksik koşulu belirt.
2. Tüketilecek iki parçayı, kuşanma durumlarını, olası sonuçları ve yüzdeleri göster. Onay metni örneği “İki A +30 kılıç kalıcı olarak tüketilecek. Bir S +0 kılıç kazanacaksın.”
3. İptalde hiçbir eşyayı değiştirme. Onayda girdileri yeniden doğrula. İki parçanın silinmesini ve tek sonucun verilmesini aynı kayıt işleminde tamamla.
4. Girdilerden biri kuşanılmışsa sonucu otomatik kuşan ve lobideki görünümü güncelle. Aksi halde yeni parçayı ekipman listesine ekle.

**Kabul testi** · Aynı eşyanın iki kez seçilmesi, karışık yuvalar, farklı dereceler, +29 ve S +30 reddedilir. Hazır iki A +30 kılıçla denemede çift dokunuş tek S +0 kılıç üretir. Yeniden yükleme sonucu değiştirmez. Sonuç havuzu hazır değilse işlem başlamaz.

### 6.4. Ekipman setleri

**Onaylanan kural** · Aynı setten 2, 4 ve 6 parça kuşanıldığında yeni bir bonus açılır. Önceki eşikler aktif kalır. Kılıç, miğfer, göğüs zırhı, eldiven, pantolon ve bot birer parça sayılır. Envanterde bekleyen parçalar sayılmaz.

**İlk denge önerisi · Kül Muhafızı seti**

| Kuşanılan parça | Yeni bonus | Toplam etki |
|---|---|---|
| 2–3 | +%5 azami can | +%5 azami can |
| 4–5 | +%5 saldırı | +%5 azami can ve +%5 saldırı |
| 6 | Yarma bekleme süresi 1 sn kısalır | Önceki iki bonus ve 5 sn bekleme süreli Yarma |

Set kimliği eşyanın modeline bağlıdır. Aynı setin farklı dereceleri birlikte sayılır. Her set ayrı hesaplanır. Örneğin 4+2 diziliminde ilk setin 2 ve 4 parça bonuslarıyla ikinci setin 2 parça bonusu çalışır. Aynı özelliğe ait yüzdeler toplanıp ekipmanlı temel değere bir kez uygulanır. Sonuç en yakın tam sayıya yuvarlanır.

**Ekipman ekranı** · Set adı, parça sayısı, eksik yuvalar ve üç eşik birlikte gösterilir. Önizlemede kazanılacak ve kaybedilecek bonuslar belirtilir. Kuşanma onaylanınca bonuslar yeniden hesaplanır. Sayısal geliştirme ve normal derece yükseltme seti korur. Birleştirme sonucunun seti çıkan modele bağlıdır. Olası setler işlemden önce listelenir.

**Kabul testi** · Hazır altı parçalı sette Yarma 5 sn sürer. Başka setten kılıç kuşanınca sayaç 5/6 olur, Yarma 6 sn’ye döner ve iki alt bonus korunur. Eski kılıcı geri takıp kaydı yeniden açınca üç bonus da yalnızca bir kez uygulanır. İlk test için altı uyumlu parçanın bulunduğu hazır kayıt kullanılır.

### 6.5. Karakter özellikleri ve savaş gücü (CP)

CP, oyuncunun ekipman, karakter ve yetenek gelişimini tek sayıda özetler. Hasar hesabına tekrar çarpan olarak girmez. Önerilen bölüm gücü bilgilendirme amaçlıdır. Düşük CP savaşa girişi engellemez.

**İlk denge önerisi** · Warrior 1. seviyede, setsiz N +0 kılıç ve göğüs zırhıyla 30 saldırı ve 500 azami canla başlar. Her kapının ilk zaferi bir karakter seviyesi, +2 saldırı ve +20 azami can kazandırır. Üç bölümlük prototipte en yüksek seviye 4, tam bölgede 11’dir. Tekrar zaferleri kaynak verir ve seviye kazandırmaz.

**CP = 10 × saldırı + azami can + teknik bonusları + diğer öz katkıları**

1. Karakter, kuşanılmış ekipman ve özlerden gelen saldırı ve can değerlerini topla. Diğer öz katkıları için 6.9’a bak. İlk prototipte tüm öz katkıları sıfırdır. Set yüzdelerini uygula. Her özelliği en yakın tam sayıya yuvarla, yarım değerleri yukarı tamamla.
2. Kırık Kapı’nın teknikleri toplam +20 CP, Kül Köprüsü’nün teknikleri toplam +30 CP verir. Her grup bir kez sayılır. Sıralama ve seçim bu puanı değiştirmez.
3. Kül Muhafızı’nın altıncı parçasıyla Yarma kuşanılıysa ve bekleme süresi kısaldığında +15 CP ekle. İki ve dört parça bonusları zaten can ve saldırıya yansır.
4. Geçici etkiler, savaşta kalan can ve çantadaki eşyalar puanı değiştirmez. Kayıt yüklenirken CP tekrar hesaplanır.

| Örnek durum | Saldırı | Azami can | Teknik bonusları | CP |
|---|---:|---:|---:|---:|
| Başlangıç | 30 | 500 | 0 | 800 |
| İlk zafer ve teknik açılışı | 32 | 520 | 20 | 860 |
| Aynı karakter, kılıç +3 | 35 | 520 | 20 | 890 |
| Aynı değerlerle iki parçalık set | 35 | 546 | 20 | 916 |
| Aynı değerlerle dört parçalık set | 37 | 546 | 20 | 936 |
| Aynı değerlerle altı parçalık set | 37 | 546 | 35 | 951 |

Set örneklerinde Yarma kuşanılıdır. Bu örneklerde yalnızca set etkisini ölçmek için parçaların temel değerleri sabit tutulur.

**Arayüz** · Lobide CP’ye dokununca saldırı, azami can ve teknik katkısı açılır. Ekipman önizlemesi değişimi “890 → 916 (+26)” biçiminde gösterir. Hazırlık ekranında mevcut CP ile önerilen CP yan yana yer alır. İlk test hedefleri Kırık Kapı için 800, Kül Köprüsü için 860 ve Son Ocak için 930 CP’dir.

**Kontrol** · İlk iki kapıyı geliştirme yapmadan bitiren oyuncu 34 saldırı, 540 can ve 50 teknik puanıyla 930 CP’ye ulaşır. Seti bozup yeniden kuşanmak, kaydı açmak veya aynı kapıyı tekrarlamak fazladan CP vermemelidir.

### 6.6. Kayıt

Kayıtta karakter seviyesi, açılan teknikler, sınıf kimliği (warrior), sabit erkek görünümü, açık kapılar, bölüm başına kazanılan yıldızlar, alınan bölge ödülleri, tamamlanan hedefler, seçili yetenek dizilimi, hızlı tamamlama bileti sayısı, bakiye, kuşanılan parça kimlikleri, her parçanın set kimliği, eşya dereceleri ve seviyeleri ve ayarlar tutulur. Sonuç ekranı açılmadan önce zafer ve ödeme tek işlemde kaydedilir. Aynı savaş kimliği ikinci ödeme üretemez. Savaş ortasında kapanırsa son hazırlık ekranına dönülür.

### 6.7. Sandıklar ve mağaza

**Kapsam** · İlk üç bölümlük prototipte Mağaza ve Sandıklar lobide kilitli görünür. Haritadaki yıldız sandıkları açık kalır. Aşağıdaki fiyatlar ve oranlar, 1-10 ve elmas ekonomisi etkinleştiğinde test edilecek önerilerdir. Kostüm sandığı için ayrıca giyilebilir görünümlerin hazır olması gerekir.

| Sandık | Bir açılışta garanti edilen içerik | Ücretsiz açılış | Ek açılış |
|---|---|---|---|
| Silah | Warrior için bir kılıç, +0 | 24 saatte bir | 20 elmas |
| Zırh | Bir miğfer, göğüs zırhı, eldiven, pantolon veya bot, +0 | 24 saatte bir | 20 elmas |
| Kostüm | Bir kalıcı görünüm | 7 günde bir | 40 elmas |
| Altın | 40 altın | 24 saatte bir | Yalnızca ücretsiz |

**Silah ve zırh oranları** · N %50, D %30, C %15, B %5. A ve S sandıktan çıkmaz. Üst dereceler için geliştirme ve birleştirme kullanılır. Ücretsiz ve elmaslı açılışların oranları aynıdır. Zırhta beş yuvanın her biri %20 olasılıkla seçilir. Derece ve yuva seçimi bağımsızdır. Seçilen gruptaki modeller eşit olasılıklıdır. Açmadan önce “İçerik ve oranlar” ekranında nihai olasılıklar gösterilir.

**Sonuç** · Ekipman ayrı bir eşya olarak listeye eklenir. Yinelenen modeller korunur. Oyuncu karşılaştırıp kuşanabilir. Kostüm sandığı yalnızca sahip olunmayan görünümlerden eşit olasılıkla seçim yapar. Koleksiyon tamamlanınca ücretsiz ve elmaslı açılışlar durur. Kostüm görünümü lobide ve savaşta uygulanır, özellikleri veya set bonuslarını değiştirmez.

**Ücretsiz haklar** · Her sandık ilk açıldığında bir ücretsiz hak hazırdır. Sayaç ücretsiz kullanım anında başlar. Haklar birikmez. Ücretsiz hak varsa önce o kullanılır. Elmaslı açılış sayacı değiştirmez. Hazır sandıkta bildirim noktası, bekleyen sandıkta kalan süre gösterilir.

**Mağaza** · Sandıklar sekmesi ana menüyle aynı sayaçları kullanır. Malzemeler sekmesinde 10 elmasa 3 hızlı tamamlama bileti, Görünümler sekmesinde 100 elmasa kalıcı sancak deseni sunulur. Satın alınmış desen ikinci kez satılmaz. Gerçek para işlemi planlanmadı.

**Onay ve kayıt** · Özet penceresi fiyatı ve kalan bakiyeyi gösterir. Bakiyesi yetersiz oyuncudan elmas kesilmez. Harcama veya ücretsiz hak, sonuç ve işlem kimliği tek kayıtla saklanır. Açılış animasyonunu atlamak, çift dokunmak veya uygulamayı yeniden açmak ikinci ödül üretmez.

**Denge testi** · İlk bölgedeki 100 elmasla bir kostüm, iki silah ve bir zırh sandığı açılabilir. Günlük 40 altın iki tekrar zaferinin altınına eşittir. Demir vermediği için demirci ilerlemesi savaşlara bağlı kalır. Testte harcanmadan biriken altın ve demir eksikliği takip edilir.

### 6.8. Görevler, başarımlar ve posta

**İlk prototip** · Ana görev ve yıldız hedefleri açıktır. Ana görev kartına dokunmak ilgili bölümün hazırlığını açar. Kartta bölüm adı, yapılacak iş ve kazanılacak ödül görünür. İlk zaferle görev otomatik tamamlanır. Bölüm ödülü bir kez verilir. Görev kartı ayrıca altın veya demir vermez.

| Ana görev | Hedef | Kalıcı sonuç |
|---|---|---|
| Kapıyı geri al | 1-1 Kırık Kapı’yı kazan | Demirci, Yetenekler ve bitirici açılır. |
| Köprüyü geç | 1-2 Kül Köprüsü’nü kazan | İki yeni beceri ve Ultimate açılır. |
| İşçileri kurtar | 1-3 Son Ocak’ta Ustabaşı’nı yen | Kampın görünümü değişir. |

Üçüncü zaferden sonra kartta “İlk sefer tamamlandı” yazısı ve eksik yıldızlara götüren Hedefler düğmesi görünür. Tam bölgede 1-4’ten 1-10’a kadar kart sıradaki bölümü gösterir. Közhan düşünce bölge özeti açılır.

**Sonraki sürüm önerisi** · Günlük ve haftalık görevler, başarımlar, giriş takvimi ve posta ilk prototipte görünür ve kilitlidir. Bu sistemler açıldığında görevler otomatik izlenir. Her satırda ilerleme, ödül ve duruma göre “Git”, “Al” veya “Alındı” görünür. Kırmızı nokta yalnızca alınabilir ödül varsa gösterilir.

#### Günlük ve haftalık görevler

| Dönem | Hedef | Ödül |
|---|---|---|
| Günlük | Bir bölüm kazan | 20 altın |
| Günlük | Beş ork yen | 1 demir |
| Günlük | İki zamanında kaçış yap | 1 hızlı tamamlama bileti |
| Haftalık | 10 bölüm kazan | 60 altın ve 3 demir |
| Haftalık | 3 farklı günde giriş yap | 2 bilet |
| Haftalık | 12 günlük görev tamamla | 10 elmas |

Günlük görevler Türkiye saatiyle 04.00’te, haftalık görevler pazartesi aynı saatte yenilenir. Dönemi savaşın sonuç zamanı belirler. Tekrar serisinde tamamlanan her zafer ayrı sayılır. Hızlı tamamlama yalnızca bölüm zaferine sayılır. Ork yenme ve kaçış hedefleri gerçek savaşta kaydedilir. Haftalık sayacı günlük görevin tamamlanması artırır. Ödülü almak ikinci kez ilerleme sağlamaz.

#### Başarımlar ve giriş takvimi

Başarımlar bir kez kazanılır ve sıfırlanmaz. 100 ork yenildiğinde “Ork Avcısı” unvanı, ilk +30 ekipman için örs simgeli profil çerçevesi, ilk 30 yıldızlı bölge için “Kusursuz Sefer” unvanı verilir. Bunlar CP kazandırmaz. Önceden tamamlanmış koşullar kayıt verisiyle doğrulanabildiğinde geriye dönük tanınır.

| Giriş günü | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---|---|---|---|---|---|---|
| Ödül | 20 altın | 1 demir | 1 bilet | 40 altın | 2 demir | 2 bilet | 10 elmas |

İlk girişte o günün ödülü otomatik verilir. Aynı oyun günündeki diğer girişler sayılmaz. Gün atlamak ilerlemeyi silmez. Yedinci girişten sonraki ilk yeni oyun gününde döngü yeniden başlar.

#### Posta kutusu ve kayıt

Posta kutusu duyuruları, telafi hediyelerini ve süresi dolmadan tamamlanıp alınmamış görev ödüllerini taşır. Dönem kapanırken hak edilmiş ödüller bir kez postaya aktarılır. Ekler 7 gün saklanır. Mesajda gönderen, açıklama, ekler ve kalan süre görünür. “Tümünü Al” yalnızca geçerli ve alınmamış ekleri işler. Okumak ödülü tüketmez. Çevrimdışı kayıt yerel görev postalarını destekler. Uzaktan duyuru ve telafi gönderimi çevrimiçi altyapı gerektirir.

Görev kimliği ve dönem, giriş günü, takvim sırası, başarım durumu ve posta eki kimliği kaydedilir. Ödülün teslimi ile alındı kaydı birlikte tamamlanır. Kabul testinde aynı ödülün görev ekranından ve postadan iki kez alınamadığı, pazartesi sıfırlamasında eski hakların korunduğu ve kaçırılan giriş gününün diziyi bozmadığı doğrulanır.

**Yedi günlük denge kontrolü** · Günlük görevlerin tamamı 140 altın, 7 demir ve 7 bilet verir. Haftalık görevler ve yedi giriş de tamamlanırsa toplam ek gelir 260 altın, 13 demir, 12 bilet ve 20 elmastır. Savaş, sandık ve tek seferlik ödüller bu hesaba dahil değildir. Bu gelir mevcut fiyatlarla bir silah sandığına veya iki bilet paketine yeter.

### 6.9. Karakter özleri (Essence)

**Karar** · Saldırı, savunma, azami can, kritik şansı, savunma delme ve hasar azaltma ayrı ayrı geliştirilebilir. Gelişim Warrior’a aittir. Ekipman değiştiğinde korunur.

**Açılış önerisi** · İlk üç bölümlük prototipte Karakter menüsü kilitli kalır. Tam bölgede 1-4 zaferiyle Karakter → Özler açılır. Altı özellik de 0. seviyeden başlar. İlk denge testinde her biri 10. seviyeye kadar geliştirilebilir.

| Öz | Her seviyede kazanım | Özü veren bölüm |
|---|---|---|
| Saldırı | +1 saldırı | 1-4 |
| Savunma | +1 savunma | 1-5 |
| Azami can | +10 can | 1-6 |
| Kritik şansı | +1 yüzde puanı | 1-7 |
| Savunma delme | +1 delme | 1-8 |
| Hasar azaltma | +0,5 yüzde puanı | 1-9 |

**Kaynaklar ve maliyet** · Tablodaki her bölüm, ilk zafer dahil her galibiyette ilgili türden 2 öz ve 1 ortak öz verir. 1-10 her galibiyette 3 ortak öz ve oyuncunun seçtiği türden 2 öz verir. Tekrar ve hızlı tamamlama aynı ödülü sağlar. Bu ödüller mevcut ganimete eklenir.

| Hedef seviye | Altın | Ortak öz | İlgili türden öz |
|---|---:|---:|---:|
| 1–5 | 10 | 1 | 2 |
| 6–10 | 20 | 2 | 4 |

**Ortak eşikler** · Altı özellik de 5. seviyeye geldiğinde +2 saldırı ve +20 can, hepsi 10 olduğunda ayrıca +3 saldırı ve +30 can kazanılır. Bonuslar otomatik uygulanır. İlk eşik toplam 300 altın, 30 ortak öz ve her türden 10 öz ister. Bir türü erken yükseltmek diğerlerini kilitlemez.

**Ekran akışı** · Bir öz seçildiğinde mevcut değer, sonraki değer, CP farkı ve maliyet görünür. Eksik malzemeye dokunmak kaynak bölümlerini listeler. “Git” ilgili hazırlık ekranını açar. Sonuç ekranındaki “Özlere Dön” aynı özelliği seçili tutar. Seviye sınırında harcama kapatılır. Altı seviye, malzeme bakiyeleri ve harcama tek işlemde kaydedilir. Eşikler seviyelerden yeniden hesaplanır.

**Savaş hesabı** · Bu kurallar özler açıldıktan sonra uygulanır. 1-5’ten itibaren normal düşmanların savunması 5, Közhan’ın 10’dur. Önceki bölümlerde düşman savunması sıfırdır. Etkin savunma, hedef savunmasından saldıranın delme değeri çıkarılarak bulunur ve sıfırın altına inmez. Kritik vuruş hasarı 1,5 ile çarpar. Gelen hasar, etkin savunma için 100 / (100 + etkin savunma) ve ardından hedefin kalan hasar oranı ile çarpılır. Örneğin %5 azaltmada bu oran 0,95’tir. Sonuç en sonda en yakın tam sayıya yuvarlanır. Kaçışla önlenen darbeler sıfır hasarda kalır. Bitiricinin koşulu değişmez.

**CP kontrolü** · Saldırı ve can katkıları, ortak eşikler dahil, set yüzdelerinden önce eklenir. Kalan dört özün her seviyesi +5 CP verir. Örneğin altısı da 5. seviyedeyken setsiz Warrior toplam +7 saldırı, +70 can ve diğer özlerden +100 CP kazanır. Toplam fark +240 CP’dir. Kaydı tekrar açmak bu farkı artırmamalıdır.

**Ekonomi testi** · İlk eşik için 1-4 ile 1-9 arasındaki altı bölümü beşer kez kazanmak yeterli öz sağlar. Tüm altını özlere ayırmak demircide kullanılabilecek bakiyeyi azaltır. İki sistemin maliyetini karşılaştırırken bu ortak harcamayı hesaba kat.

## 7. Görsel yön · Gotik mimari ve tekinsiz masal

**Ana fikir** · Orcmaster, gotik mimarinin görkemini Tim Burton’ın masallarındaki tekinsiz mizahla birleştirir. Dökümhanenin sivri kemerleri ve yüksek vitrayları uzaktan bir katedrali andırır. Yaklaştıkça bacaların birbirine doğru eğildiği, yamuk pencerelerin şaşkın bir yüz oluşturduğu fark edilir.

**Biçim ve renk** · Eğri bacalar, sivri kemerler ve rüzgârda yana yatmış çan kuleleri ufku belirler. İnsan yapılarındaki dövme demir kıvrımları, orkların köşeli perçinli levhalarıyla kesilir. Kasabanın simgesi çatlak bir çandır. Aynı şekil kapıda, muhafız armasında ve bölüm haritasının işaretlerinde tekrarlanır.

| Renk | Kullanım |
|---|---|
| Gece laciverti #161B2C | Gökyüzü ve menü zemini |
| Kurşun mavisi #53647B | Taş cepheler ve sisli arka plan |
| Ay beyazı #D8E5ED | Vitray yansımaları, kılıç kenarı ve ana metin |
| Köz turuncusu #F59648 | Fenerler, kamp ateşi ve fırınlar |
| Koyu kızıl #832D40 | Warrior’ın yıpranmış kumaşları ve sancak |

### 7.1. Kamp ve ilk üç sahne

- **2.5D kamp** · Uzakta ayın önüne eğilmiş çan kulesi, orta planda eğri direkli çadırlar, önde titreyen kamp ateşi. Merkezdeki 3D Warrior’ın omuzlarına soğuk ay ışığı, yüzüne sıcak ateş ışığı düşer. İşçiler kurtarıldığında boş çadırların içindeki fenerler yanar.
- **1-1 Kırık Kapı** · Taş döşeli meydanın ortası açık tutulur. İlk akıncının hücum çizgisi aşınmış taşlarda belirir. Kapının üzerindeki çatlak çan rüzgârla hafifçe sallanır.
- **1-2 Kül Köprüsü** · Köprünün iki siper sütunu, sırt sırta durmuş kambur taş muhafızlar şeklindedir. Alttaki fırınların ışığı parmaklıklardan sızar. Kül bulutları köprünün altında kıvrılır.
- **1-3 Son Ocak** · Katedral yüksekliğindeki dökümhanenin zemininde mat siyah taş, çevresinde kızgın kanallar bulunur. Ustabaşı’nın çarpabileceği duvarlar iri demir payandalarla işaretlenir. Tehlike halkaları dekoratif ışıklardan çift çizgi ve daralan tarama deseniyle ayrılır.

### 7.2. Mobil okunabilirlik

Gotik harfler bölüm başlıklarında, sade Türkçe karakter destekli yazı tipi görevlerde ve sayılarda kullanılır. Hasar sayıları koyu kontur taşır. Düşük kalite modunda kül ve köz yoğunluğu azalır. 16:9 ve 20:9 ekranlarda kılıç, düşman silüetleri ve saldırı işaretleri hem aydınlık zeminde hem karanlık taşta ayırt edilebilmelidir.

## 8. Eldeki dosyalar ve üretim işleri

[GitHub arşivleri](https://github.com/survyayla/Orcmaster/tree/main/Assets/Archives) · İlk sürüm dört ZIP ile planlandı.

| Kaynak | Kullanım | İlk teknik kontrol |
|---|---|---|
| Universal Base Characters | Erkek insan modeli (Male.glb veya Male.fbx) | Başlangıç kılıcının eldeki konumunu ve saldırı animasyonlarını kontrol et. Basit tunik ve muhafız arması ayrıca hazırlanacak. |
| Universal Animation Library | Koşu, kaçış, darbe, ölüm, bitirici | Sprint_Loop, Roll, Hit_Chest, Death01 ve Sword_Attack kliplerini dene. |
| Universal Animation Library 2 | Kılıç dizisi ve beceriler | Kılıç uç izini, el bağlantısını ve isabet anını doğrula. İlk denemede yer değiştirmeyi oyun kodu yönetsin. |
| Bestiary | Imp geçici ork atıcısı, Puglin geçici ork akıncısı, büyütülmüş Puglin geçici Ustabaşı modeli | Pakette ork modeli yok. Nihai ork modelleri ayrıca hazırlanacak. Geçici modellerin GLB dosyalarında gömülü hareket yok. Önce yürüyüş ve darbe aktarımını test et. |

Değiştirilebilir kılıç ve zırh modelleri, sancak, üç arena, arayüz simgeleri, sesler ve saldırı uyarıları ayrıca üretilecek. İlk denemede basit geometriler ve düz renkli malzemeler yeterli. Kıyafet ZIP’i bu kapsamın dışında. Bestiary kaynakları bağımsız paket olarak dağıtılmayacak.

## 9. Uygulama sırası ve kabul testi

1. **Savaş denemesi** · Yeni kayıtta seçim ekranı açılmadan erkek Warrior ile başla. Tek odada bir kahraman ve bir ork akıncısı. Oyuncu hücumu okuyup kaçabiliyor ve üçlü komboyu tamamlayabiliyor. Bir vuruş aynı hedefe yanlışlıkla iki kere işlemiyor.
2. **Yetenek testi** · Beş yetenekten üç farklı seçim kaydet. Yeniden açınca sıra korunmalı. Hedef yokken Ultimate dolu kalmalı. %20 canlı normal düşmanda bitirici görünmeli, aynı oranda Ustabaşı için görünmemeli.
3. **Prototip seferi** · Üç kapı, demirci ve sonuç akışını bağla. Temiz kayıtla ilk iki zaferin ardından yıldız ödülü alınmadan 120 altın ve 6 demir beklenir. Sonuç ekranını yeniden açmak bakiyeyi değiştirmiyor.
4. **İlk kullanıcı testi** · Beş yeni oyuncudan en az dördü yardım almadan bir yetenek değiştirsin ve ilk yükseltmeyi yapsın. Yenilen oyuncuya hangi saldırının onu düşürdüğünü sor. Özellikle kamera dışında kalan tehdidi ve kaçış zamanını kaydet.

**Sonraki tasarım kararı** · Temel savaş testinden sonra yeni sınıflar, iki kişilik sefer ve rekabetçi arena ayrı ayrı değerlendirilecek. Çevrimiçi hesap, lonca ve mağaza bu prototipin kapsamı dışında.


## 10. Motor seçimi ve geliştirme yol haritası

**Karar** · Godot 4 ve GDScript kullanılacak. İlk cihaz testi için Android öneriliyor. GLB dosyalarını doğrudan kullanabiliyoruz. Kampın arka planı için katmanlı 2D çizimler, Warrior için saydam arka planlı bir SubViewport ve arayüz için Control düğümleri aynı sahnede çalışabilir. Savaşta CharacterBody3D, Camera3D ve AnimationPlayer kullanılır. İlk cihaz denemesinde Mobile görüntüleyicisini ölçelim. iOS için ayrıca macOS ve Xcode üzerinde derleme ve gerçek cihaz testi gerekir.

### 10.1. Model ve animasyon denemesi

Godot 4.7.2 ile görüntüsüz testte Male.glb, Imp.glb, Puglin.glb ve iki standart animasyon kütüphanesi yüklendi. İki kütüphanenin de 65 kemik adı erkek modeliyle eşleşti. Her kütüphanede T pozu dahil 43 klip vardı. AnimationPlayer modelin köküne bağlandığında Armature/Skeleton3D yolları çözüldü.

Roll, Sword_Idle, Sword_Dash ve Sword_Regular_A/B/C kliplerinde başlangıç pozu ile sürenin %42’sindeki poz karşılaştırıldı. Her klipte en az 30 kemiğin pozu değişti. Bu kontrol hareket verisinin modele ulaştığını gösterir. Kılıç kavrayışı, ayak kayması, malzemeler ve cihaz performansı henüz değerlendirilmedi. İki geçici düşman modelinde 55 kemik ve sıfır gömülü klip var. Hareket aktarımı ayrı denenmeli.

### 10.2. Teslim sırası

| Aşama | Yapılacak iş | Geçiş ölçütü |
|---|---|---|
| 1 · Hareket odası | Warrior, geçici kılıç, düz zemin, takip kamerası, sanal çubuk, üçlü kombo ve takla | Kılıç eli takip eder. Bir harekette iki kez yer değiştirme veya belirgin ayak kayması görülmez. |
| 2 · Kırık Kapı | Akıncı ve atıcı, saldırı uyarıları, hasar, zafer ve tekrar | Aynı çarpışma iki kez hasar vermez. İlk yenilgi sonrası ücretsiz tekrar çalışır. |
| 3 · Kamp ve kayıt | 2.5D kamp, kilitli menüler, hazırlık ekranı, ekipman ve demirci | Oyuncu ilk ödülle bir kılıç geliştirir. Yeniden açılışta değişim ve bakiye korunur. |
| 4 · Üç bölümlük sefer | Kül Köprüsü, Son Ocak, Ustabaşı, yetenek seçimi, yıldızlar ve tekrar seçenekleri | Yeni kayıtla 1-3 tamamlanır. Dokuz yıldız toplanabilir. 1-4 kilitli kalır. |
| 5 · Mobil doğrulama | Android cihazda 10 dakikalık sefer, arka plana alma ve geri dönüş, 16:9 ve 20:9 ekran kontrolleri | Orta kalitede 30 FPS hedefi için kare süresi 33,3 ms civarında tutulur. Dokunma çakışmaları, bellek kullanımı ve takılmalar cihaz modeliyle kaydedilir. |

**İlk oynanabilir hedef** · Oyuncu Kırık Kapı’da saldırıyı okuyup yana kaçabilmeli, akıncı duvara çarptığında üç vuruşunu tamamlayabilmeli ve zaferden sonra kazandığı malzemeyle kılıcını güçlendirebilmelidir. İlk üç aşama bu akışı birlikte sınar.
