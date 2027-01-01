# Orcmaster

[Önceki tasarım belgesi v0.15](docs/Orcmaster-GDD-v0.15.md) · [Bölüm sahnesi](game/arena.tscn) · [Sekiz dalganın videosu · 2×](docs/video/Sefer.mp4)

## Envanter ve ekipman

![Ayaz Kanadı setinin oyun içi önizlemesi](docs/screenshots/inventory.png)

[Kılıç karşılaştırması](docs/screenshots/equipment.png) · [Envanter videosu](docs/video/Envanter.mp4) · [Üç setle kılıç kombosu](docs/video/Setler.mp4)

**Kamp → Menü → Envanter** altında üç setin 18 parçası ilk deneme için hazır. Bir parçaya dokunarak savaşçının üzerinde dene. **Seti dene** ile altı parçayı birlikte görebilirsin. Karakteri yatay sürükleyerek çevir. Yeşil işaretler kayıtlı parçaları gösterir.

**Ekipman** sekmesinde kafalık, göğüslük, kolluk, pantolon, ayaklık veya kılıç yuvasına dokun. Üç seçeneği karşılaştırıp **Kuşan** ile kaydet. Parçaları farklı setlerden seçmek için her değişikliği ayrı ayrı onayla. **Vazgeç** veya **Geri** son önizlemeyi iptal eder. Bir parçayı çıkardığında o yuvanın başlangıç modeli geri gelir.

| Tam set | Saldırı | Can | CP | 2 parça | 4 parça | 6 parça |
|---|---:|---:|---:|---|---|---|
| Kül Muhafızı | 37 | 575 | 960 | Can +%5 | Saldırı +%5 | Yarma 5 sn |
| Ayaz Kanadı | 33 | 653 | 998 | Can +%8 | Can +%6 | Geniş Kesik 6 sn |
| Gece Hükümdarı | 43 | 525 | 970 | Saldırı +%6 | Saldırı +%7 | Delici Hamle 10 sn |

Her setin eşikleri birikir. Örneğin dört Kül ve iki Ayaz parçası, eşiklerden toplam +%13 can ve +%5 saldırı verir. Başlangıç değerleri 30 saldırı, 500 can ve 800 CP’dir. Kuşanılan parçalar `user://equipment.cfg` dosyasına kaydedilir. İki bölümde de normal vuruş ve hasar veren yetenekler saldırı değeriyle ölçeklenir. CP yalnızca karşılaştırma içindir.

Bu sürümde bölüm ganimetleri ayrı sayaçlarda birikir. Set parçaları düşürme, geliştirme ve birleştirme işlemleri henüz yok. İkonları modellerden yeniden üretmek için grafik ekranında `game` dizininden `godot -s bake_gear.gd` çalıştırıp projeyi yeniden içe aktar.

## Köz Muhafızı’nın kampı

![Kamp ve Köz Muhafızı](docs/screenshots/camp.png)

[Menü](docs/screenshots/menu.png) · [Karakter profili](docs/screenshots/portrait.png) · [Godot kaydı · 13 sn](docs/video/Kamp.mp4)

Kamp ve Menü ekranlarında savaşçıyı yatay sürükleyerek çevirebilirsin. **Kamp** düğmesi başlangıç açısına döndürür. Karaktere veya sol üstteki portreye dokunarak profilini aç. Menüdeki **Hedefler** önerilen bölüme, **Macera** sefer haritasına gider. Ana görevdeki yıldızlar kayıtlı bölüm hedeflerini gösterir.

## Sefer · Kırık Kapı ve Kül Köprüsü

Godot 4.7.2 ile `game/project.godot` dosyasını açın ve F5’e basın. **Kamp → Sefer → Başlat** ile başlayın. Kırık Kapı zaferinden sonra **Sonraki bölüm** ile Kül Köprüsü’ne geçin. İki bölüm de **PvE → Macera** haritasından veya sefer ekranındaki simgelerden seçilebilir. İlk bölüm kazanıldığında Sefer doğrudan Kül Köprüsü’nü önerir. 1-3 ve sonrası kilitlidir.

![Dökümhane haritası](docs/screenshots/campaign.png)

[Kırık Kapı hazırlığı](docs/screenshots/gate_prep.png) · [Kül Köprüsü hazırlığı](docs/screenshots/bridge_prep.png) · [Kırık Kapı yetenekleri](docs/screenshots/gate_skills.png) · [1-1 zafer](docs/screenshots/gate_win.png) · [1-2 zafer](docs/screenshots/bridge_win.png)

Bu sürümde v0.15 taslağındaki yetenek açma sırası ve ilk bölüm ödülleri değişti. Her iki bölümde de aynı dört yetenek, bekleme süreleri ve zafer ekranı kullanılır. Zafer, tek yetenekle iki isabet ve en az yarı canla bitirme birer yıldız kazandırır. Yıldızlar bölüm başına birikir. Üç yıldıza ilk ulaşmada bir bilet gelir. Haritada beş yıldız sandığına dokununca bir kez 40 altın ve 2 demir alınır.

| Bölüm | İlk zafer | Tekrar | Her zaferde %20 şans |
|---|---|---|---|
| 1-1 Kırık Kapı | 40 altın, 2 demir | 20 altın, 1 demir | N +0 kılıç |
| 1-2 Kül Köprüsü | 60 altın, 3 demir | 20 altın, 1 demir | N +0 göğüs zırhı |

`user://bridge.cfg` eski Kül Köprüsü kayıtlarını korur. Bölümlerin zafer ve yıldızları ayrı, kaynak ve eşya bakiyeleri ortaktır. Bilet harcama henüz açık değildir.

## Sefer 1-2 · Kül Köprüsü

![Kül Köprüsü’nde Geniş Kesik](docs/screenshots/bridge_cleave.png)

[Kül Eşiği](docs/screenshots/bridge.png) · [Zincir Geçidi](docs/screenshots/bridge_chains.png) · [İkiz Ocaklar](docs/screenshots/bridge_foundry.png) · [Köprü Beyi](docs/screenshots/bridge_boss.png)

[Yarma](docs/screenshots/bridge_dash.png) · [Geniş Kesik](docs/screenshots/bridge_cleave.png) · [Delici Hamle](docs/screenshots/bridge_pierce.png) · [Son Kesik](docs/screenshots/bridge_finish.png) · [Zafer](docs/screenshots/bridge_victory.png) · [Yenilgi](docs/screenshots/bridge_defeat.png)

Kül Köprüsü sekiz dalgadan oluşur. Dört kesimde 27 düşman var. Tek sayılı dalgaların sonunda en fazla 125 can geri gelir. İkinci, dördüncü ve altıncı dalgalar tamamlanınca can dolar ve önünüzdeki kapı kalkar. Sonraki kesime geçmek için kapının altından yürüyün.

| Kesim | İlk dalga | İkinci dalga |
|---|---|---|
| Kül Eşiği | 2 Imp | 1 Puglin ve 2 Imp |
| Zincir Geçidi | 2 Puglin ve 1 Imp | 3 Imp |
| İkiz Ocaklar | 2 Puglin ve 2 Imp | 1 Puglin ve 3 Imp |
| Son Nöbet | 3 Puglin ve 1 Imp | Köprü Beyi, 1 Puglin ve 2 Imp |

Imp elinde ateş topladığında hareket edin. Taş muhafızlar Imp’in görüşünü keser. Puglin çömeldiğinde hücum yönü sabitlenir. Yana kaçıp duvara çarpmasını sağlayın. Taçlı Köprü Beyi hücum ve ağır vuruşu dönüşümlü yapar. Düşmanın saldırı alanı zeminde gösterilmez.

| Tuş | Dokunmatik | Etki |
|---|---|---|
| 1 | Yarma | 4 m atılma, hedef başına 48 hasar |
| 2 | Geniş Kesik | 150° yay içinde hedef başına 63 hasar |
| 3 | Delici Hamle | 6 m atılma, 42 hasar, normal düşmana 1,5 sn sersemletme |
| F | Son Kesik | 2 m içindeki en fazla %20 canlı normal düşmanı bitirir |
| Q | Üst alana çift dokunma | Kamerayı en yakın tehdide veya açık kapıya çevirir |

WASD ile hareket edin, sağ fareyle kamerayı döndürün. J ile art arda vurun, K ile takla atın. Mobilde yön çubuğunu ve sağdaki düğmeleri kullanın.

### Görsel tasarım

Kül Eşiği’ndeki taş muhafızların gözleri ve kılıç kabzaları köz ışığıyla parlıyor. Zincir Geçidi’nde asılı fenerler ve soğuk sis, İkiz Ocaklar’da eriyik metal kanalları, Son Nöbet’te sancaklar ve yakut taşlı taç öne çıkıyor. Muhafız heykelleri oyuncuyu ya da saldırı hareketini kapattığında saydamlaşıyor. Siper ve çarpışma kuralları korunuyor.

Köprü döşemesi 2K renk, normal ve yüzey haritalarını kullanır. Taş duvar, oksitlenmiş metal ve jakarlı kumaş için 1K renk ve normal haritaları kullanılır. [Doku kaynakları ve CC0 lisansı](game/bridge/materials/CREDITS.md). Dokuların uzaklık düzeyleri içe aktarımda üretilir. Proje masaüstünde S3TC, uyumlu mobil cihazlarda ETC2 sıkıştırmasını destekler. Köprü boyunca dört yerel meşale ışığı yeniden kullanılır.

### Köprü testleri

İlk içe aktarmadan sonra `game` klasöründen çalıştırın. Tam koşu testi geçici kayıtla yön, takla, kombo ve beceri girdilerini kullanır. Son parametre simülasyon frekansıdır. Görüntü komutları grafik ekranı ve mevcut bir çıktı klasörü gerektirir. Görsel kontrol için konumlar ve saldırı anları seçilidir. Sonuç ekranı örnekleri, tüm ödül simgelerini sınamak için temsili veriler kullanır ve kayıt dosyasına yazmaz.

```sh
godot --headless -s test_bridge.gd
godot --headless -s test_bridge_run.gd -- 30
godot --headless -s test_bridge_run.gd -- 60
godot --headless -s test_bridge_run.gd -- 120
godot --fixed-fps 30 -s capture_bridge.gd -- /tmp
godot --fixed-fps 30 -s capture_bridge.gd -- /tmp spans
godot --fixed-fps 30 -s capture_bridge.gd -- /tmp skills
godot --fixed-fps 30 -s capture_bridge.gd -- /tmp results
```

## Sefer 1-1 · Kırık Kapı

![Dördüncü dalga, Ayaz Galerisi](docs/screenshots/ayaz.png)

[Köz Muhafızı · 24 sn](docs/video/Warrior.mp4) · [Kamp](docs/screenshots/camp.png) · [Karakter profili](docs/screenshots/portrait.png) · [Oyun kamerası](docs/screenshots/arena.png)

Godot 4.7.2 ile çalışan kamp ve sekiz dalgalık Dökümhane bölümü. Godot proje yöneticisinde `game/project.godot` dosyasını içe aktarın. İlk içe aktarma tamamlanınca F5 ile çalıştırın. Arşivleri açmak gerekmez.

| İşlem | Bilgisayar | Dokunmatik |
|---|---|---|
| Karakteri incele | Kampta karaktere tıkla | Karaktere dokun |
| Profili döndür | Modeli sürükle | Modeli sürükle |
| Lobiye dön | Esc | Kampa dön |
| Hareket | W A S D | YÖN alanında sürükle |
| Kamerayı döndür | Sağ fare tuşuyla sürükle | Boş alanda sürükle |
| Savaş kamerasını yakınlaştır | Fare tekerleği | Boş alanda iki parmağı aç veya kapat |
| Kılıç kombosu | J tuşuna bas veya basılı tut | KILIÇ düğmesine dokun veya basılı tut |
| Takla | K | TAKLA |

Oyun kampta açılır. Sol üstteki portreden zırhı her açıdan görebilirsin. **Yakından incele** düğmesi yüzü ve omuzlukları gösterir. İlk oyunda **Sefer → Başlat** ile Kırık Kapı avlusuna girilir. Ses, FPS ve kamp közleri için yapılan seçimler cihazda saklanır.

### Dökümhane

Sekiz dalga aynı sahnede, yaklaşık 110 metrelik bir rotaya yayılır. Kırmızı şeritler baltalıların hücum yolunu, daireler büyücülerin ve Ustabaşı’nın vuracağı alanı gösterir. Taklanın başında hasar almazsın. Bir dalga bittiğinde altın oklar sonraki çatışmaya giden yolu gösterir. Dört büyük kapı açıldığında can tamamen yenilenir. Diğer geçişlerde 85 can kazanırsın.

| Dalga | Konum | Karşılaşma |
|---|---|---|
| 1 | Kırık Kapı | 2 baltalı |
| 2 | Taş Kemer | 1 baltalı ve 1 büyücü |
| 3 | Taş Nöbetçiler | 2 baltalı ve 1 büyücü |
| 4 | Ayaz Galerisi | 2 baltalı ve 1 büyücü |
| 5 | Safir Mührü | 2 baltalı ve 2 büyücü |
| 6 | Cüruf Yolu | 3 baltalı ve 1 büyücü |
| 7 | Demir Geçit | 3 baltalı ve 2 büyücü |
| 8 | Son Ocak | Ustabaşı, canı yarıya inince 2 büyücü çağırır |

Yenilince aynı dalgayı tam canla tekrarlayabilirsin. Kamptan yeniden giriş bölümü baştan başlatır.

`foundry.gd` yolun mimarisini, hareketli kapıları, ateşleri ve ışığı oluşturur. `expedition.gd` sınırları ve karşılaşmaları yönetir. `raider.gd` saldırı alanını hazırlık anında sabitler. Düşmanın hasar hesabı aynı konumu kullanır.

## Köz Muhafızı

- `game/warrior.gd` model, zırh, kılıç ve pelerini hem profil hem de arena için kurar. `armor.gd` alınlığı, plakaları ve kılıcı iskeletin dinlenme pozunda tek yüzey olarak üretir. Pelerin omuzdan göğüs plakasını takip ederken alt kenarı koşuya ve dönüşe gecikmeli tepki verir.
- `guard.gd` nefes, gard, ayak teması ve bilek düzeltmelerini uygular. `arena.gd` her saldırının hazırlık, kesiş ve toparlanma zamanlarını ayrı ayarlar. İlk iki darbenin son 125 milisaniyesinde taklaya geçilebilir. `slash.gd` sağ elin izlediği yaydan kılıç izini oluşturur.
- `citadel.gd` kemerleri, kale kapılarını, burçları ve sancakları tek bir sabit yüzeyde toplar. Zemin ve taş malzemeler her noktada en yakın ateşin ışığını hesaplar. Proje GL Compatibility ve 2× MSAA kullanır. Gerçek cihazda görüntü kalitesi ve kare süresi ayrıca ölçülmelidir.

## Godot çekimi

Sekiz dalgayı baştan sona kaydetmek için aşağıdaki komutu çalıştır. `route_driver.gd` hareket, saldırı ve takla girdilerini üretir. Kayıt, kare başına dört fizik adımıyla 30 FPS’de iki kat hızlı ve sessiz oynatılır. Kayıt sırasında kenar yumuşatma kapalıdır.

```sh
cd game
godot --audio-driver Dummy --write-movie ../Sefer.avi --fixed-fps 30 -s record_expedition.gd
```

İlk içe aktarmadan sonra grafik ekranı bulunan bir ortamda aşağıdaki komutla 24 saniyelik sessiz karakter videosu kaydedilebilir.

```sh
cd game
godot --write-movie ../Warrior.avi --fixed-fps 30 -s showcase.gd
```

Kayıt, projenin varsayılan 1280 × 720 çözünürlüğünü kullanır. 1600 × 900 çekim için Godot proje ayarlarında **Display → Window → Size** altındaki viewport boyutlarını geçici olarak değiştir. Oyun arayüzü yalnızca çekimde gizlenir. İlk kombo yavaşlatılmış, ikincisi normal hızdadır. F5 ile standart oyun kamerasına dönülür.

## Başsız test

```sh
cd game
godot --headless --editor --import
godot --headless -s test_arena.gd
godot --headless -s test_lobby.gd
godot --headless -s test_gear.gd
godot --headless -s test_motion.gd
godot --headless -s test_expedition.gd
godot --headless -s test_campaign.gd
```

Bölüm testi dört geçidi, dalga sırasını, yenilgiden dönüşü, Ustabaşı’nın takviyelerini, 26 düşmanın yenilmesini ve zafer sonrası tekrarı doğrular. Diğer testler profil kontrollerini, kampa dönüşü, zırh bağlantısını, kamera yakınlaştırmasını ve kombo ile takla mesafelerini denetler. Hareket testi 30, 60 ve 120 Hz simülasyon adımları kullanır. Bu değerler cihazda ölçülen görüntü hızları değildir.

## Kaynaklar

Quaternius Universal Base Characters erkek modeli ve Universal Animation Library 1–2 hareketleri CC0 1.0 kapsamında kullanıldı. `game/art/warrior.res` iki kütüphaneden seçilen altı klibi içerir. Kaynak ZIP dosyaları ve lisansları Assets/Archives altındadır. Kül Köprüsü’nün Imp ve Puglin sahneleri Quaternius Bestiary – Dungeon Monsters Kit modellerini QAL v1.0 kapsamında kullanır. Universal Animation Library klipleri iki iskelete ayrı ayrı uyarlandı. Lisans Bestiary arşivindeki License_Standard.txt dosyasındadır. Modelleri bağımsız paket olarak dağıtmayın.

## Görsel doğrulama

Her geliştirmede çalışan oyunun güncel görüntüsünü paylaşın. Grafik ekranı olan ortamda game klasöründen aşağıdaki komutu çalıştırın. Son argüman mevcut bir klasörün mutlak yolu olmalı. Kamp, menü, bölüm hazırlığı, harita, ayarlar, karakter profili ve iki arena açısı PNG olarak kaydedilir.

```sh
godot --resolution 1600x900 -s capture.gd -- /tmp
```

İki bölümü peş peşe oynatıp altı güncel görüntü almak için `godot --resolution 1600x900 --fixed-fps 30 -s test_campaign.gd -- /tmp` komutunu kullanın. Kamp zemini ve harita özgün yapay zekâ illüstrasyonlarıdır. Kamptaki karakter, oyunun 3B modeliyle gerçek zamanlı çizilir. Bölüm hazırlığında oyun modelleri gösterilir. [Cinzel](game/ui/Cinzel-OFL.txt) SIL OFL 1.1, [Game Icons simgeleri](game/ui/icons/CREDITS.txt) CC BY 3.0 lisanslıdır.
