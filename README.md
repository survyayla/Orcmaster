# Orcmaster

[Oyun tasarım belgesi v0.15](docs/Orcmaster-GDD-v0.15.md) · [Bölüm sahnesi](game/arena.tscn) · [Sekiz dalganın videosu · 2×](docs/video/Sefer.mp4)

![Dördüncü dalga, Ayaz Galerisi](docs/screenshots/ayaz.png)

[Köz Muhafızı · 24 sn](docs/video/Warrior.mp4) · [Kamp](docs/screenshots/camp.png) · [Warrior profili](docs/screenshots/portrait.png) · [Oyun kamerası](docs/screenshots/arena.png)

Godot 4.7.2 ile çalışan kamp ve sekiz dalgalık Dökümhane bölümü. Godot proje yöneticisinde `game/project.godot` dosyasını içe aktarın. İlk içe aktarma tamamlanınca F5 ile çalıştırın. Arşivleri açmak gerekmez.

| İşlem | Bilgisayar | Dokunmatik |
|---|---|---|
| Karakteri incele | Kampta Warrior profiline tıkla | Warrior profiline dokun |
| Profili döndür | Modeli sürükle | Modeli sürükle |
| Lobiye dön | Esc | Kampa dön |
| Hareket | W A S D | YÖN alanında sürükle |
| Kamerayı döndür | Sağ fare tuşuyla sürükle | Boş alanda sürükle |
| Savaş kamerasını yakınlaştır | Fare tekerleği | Boş alanda iki parmağı aç veya kapat |
| Kılıç kombosu | J tuşuna bas veya basılı tut | KILIÇ düğmesine dokun veya basılı tut |
| Takla | K | TAKLA |

Oyun kampta açılır. Sol üstteki Warrior profilinden zırhı her açıdan görebilirsin. **Yakından incele** düğmesi yüzü ve omuzlukları gösterir. **Sefer → Başlat** ile Kırık Kapı avlusuna girilir. Ses, FPS ve kamp közleri için yapılan seçimler cihazda saklanır.

## Dökümhane

Sekiz dalga aynı sahnede, yaklaşık 110 metrelik bir rotaya yayılır. Kırmızı şeritler baltalıların hücum yolunu, daireler büyücülerin ve Ustabaşı’nın vuracağı alanı gösterir. Taklanın başında hasar almazsın. Bir dalga bittiğinde altın oklar sonraki çatışmaya giden yolu gösterir. Dört büyük kapı açıldığında can tamamen yenilenir. Diğer geçişlerde 85 can kazanırsın.

| Dalga | Konum | Karşılaşma |
|---|---|---|
| 1 | Kırık Kapı | 2 baltalı |
| 2 | Kül Köprüsü | 1 baltalı ve 1 büyücü |
| 3 | Taş Nöbetçiler | 2 baltalı ve 1 büyücü |
| 4 | Ayaz Galerisi | 2 baltalı ve 1 büyücü |
| 5 | Safir Mührü | 2 baltalı ve 2 büyücü |
| 6 | Cüruf Yolu | 3 baltalı ve 1 büyücü |
| 7 | Demir Geçit | 3 baltalı ve 2 büyücü |
| 8 | Son Ocak | Ustabaşı, canı yarıya inince 2 büyücü çağırır |

Yenilince aynı dalgayı tam canla tekrarlayabilirsin. Kamptan yeniden giriş bölümü baştan başlatır. Ganimet ve kalıcı bölüm kaydı bu sürümde yoktur.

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
godot --headless -s test_motion.gd
godot --headless -s test_expedition.gd
```

Bölüm testi dört geçidi, dalga sırasını, yenilgiden dönüşü, Ustabaşı’nın takviyelerini, 26 düşmanın yenilmesini ve zafer sonrası tekrarı doğrular. Diğer testler profil kontrollerini, kampa dönüşü, zırh bağlantısını, kamera yakınlaştırmasını ve kombo ile takla mesafelerini denetler. Hareket testi 30, 60 ve 120 Hz simülasyon adımları kullanır. Bu değerler cihazda ölçülen görüntü hızları değildir.

## Kaynaklar

Quaternius Universal Base Characters erkek modeli ve Universal Animation Library 1–2 hareketleri CC0 1.0 kapsamında kullanıldı. `game/art/warrior.res` iki kütüphaneden seçilen altı klibi içerir. Kaynak ZIP dosyaları ve lisansları Assets/Archives altındadır. Bestiary arşivi ayrı QAL lisansına tabidir ve bu sahnede kullanılmaz.


## Görsel doğrulama

Her geliştirmede çalışan oyunun güncel görüntüsünü paylaşın. Grafik ekranı olan ortamda game klasöründen aşağıdaki komutu çalıştırın. Son argüman mevcut bir klasörün mutlak yolu olmalı. Kamp, menü, bölüm hazırlığı, harita, ayarlar, karakter profili ve iki arena açısı PNG olarak kaydedilir.

```sh
godot --resolution 1600x900 -s capture.gd -- /tmp
```

Kamp için özgün bir yapay zekâ illüstrasyonu kullanıldı. [Cinzel](game/ui/Cinzel-OFL.txt) SIL OFL 1.1, [Game Icons simgeleri](game/ui/icons/CREDITS.txt) CC BY 3.0 lisanslıdır.
