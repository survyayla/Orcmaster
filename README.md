# Orcmaster

[Oyun tasarım belgesi v0.15](docs/Orcmaster-GDD-v0.15.md) · [Test sahnesi](game/arena.tscn)

![Kırık Kapı avlusundaki Köz Muhafızı](docs/screenshots/guard.png)

[Godot videosu · 24 sn](docs/video/Warrior.mp4) · [Kamp](docs/screenshots/camp.png) · [Warrior profili](docs/screenshots/portrait.png) · [Oyun kamerası](docs/screenshots/arena.png)

Godot 4.7.2 ile çalışan kamp ve hareket prototipi. Godot proje yöneticisinde `game/project.godot` dosyasını içe aktarın. İlk içe aktarma tamamlanınca F5 ile çalıştırın. Arşivleri açmak gerekmez.

| İşlem | Bilgisayar | Dokunmatik |
|---|---|---|
| Karakteri incele | Kampta Warrior profiline tıkla | Warrior profiline dokun |
| Profili döndür | Modeli sürükle | Modeli sürükle |
| Lobiye dön | Esc | Kampa dön |
| Hareket | W A S D | YÖN alanında sürükle |
| Kamerayı döndür | Sağ fare tuşuyla sürükle | Boş alanda sürükle |
| Savaş kamerasını yakınlaştır | Fare tekerleği | Boş alanda iki parmağı aç veya kapat |
| Kılıç kombosu | J tuşuna art arda bas | KILIÇ düğmesine art arda dokun |
| Takla | K | TAKLA |

Oyun kampta açılır. Sol üstteki Warrior profilinden zırhı her açıdan görebilirsin. **Yakından incele** düğmesi yüzü ve omuzlukları gösterir. **Sefer → Başlat** ile Kırık Kapı avlusuna girilir. Ses, FPS ve kamp közleri için yapılan seçimler cihazda saklanır.

Bu sürümde arena hareket ve animasyon denemesi için kullanılır. Düşmanlar, hasar, ganimet, ekipman değiştirme ve ilerleme kaydı henüz etkin değil. Kamp arka planı sabit bir illüstrasyondur. Profil ve arena aynı 3B karakteri kullanır.

## Köz Muhafızı

- `game/warrior.gd` model, zırh, kılıç ve pelerini hem profil hem de arena için kurar. `armor.gd` alınlığı, plakaları ve kılıcı iskeletin dinlenme pozunda tek yüzey olarak üretir. Pelerin omuzdan göğüs plakasını takip ederken alt kenarı koşuya ve dönüşe gecikmeli tepki verir.
- `guard.gd` nefes, gard, ayak teması ve bilek düzeltmelerini uygular. `arena.gd` her saldırının hazırlık, kesiş ve toparlanma zamanlarını ayrı ayarlar. İlk iki darbenin son 125 milisaniyesinde taklaya geçilebilir. `slash.gd` sağ elin izlediği yaydan kılıç izini oluşturur.
- `citadel.gd` kemerleri, kale kapılarını, burçları ve sancakları tek bir sabit yüzeyde toplar. Zemin ve taş malzemeler her noktada en yakın ateşin ışığını hesaplar. Proje GL Compatibility ve 2× MSAA kullanır. Gerçek cihazda görüntü kalitesi ve kare süresi ayrıca ölçülmelidir.

## Godot çekimi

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
```

Testler profil kontrollerini, kampa dönüşü, zırh bağlantısını, kamera yakınlaştırmasını ve kombo ile takla mesafelerini denetler. Hareket testi 30, 60 ve 120 Hz simülasyon adımları kullanır. Bu değerler cihazda ölçülen görüntü hızları değildir.

## Kaynaklar

Quaternius Universal Base Characters erkek modeli ve Universal Animation Library 1–2 hareketleri CC0 1.0 kapsamında kullanıldı. `game/art/warrior.res` iki kütüphaneden seçilen altı klibi içerir. Kaynak ZIP dosyaları ve lisansları Assets/Archives altındadır. Bestiary arşivi ayrı QAL lisansına tabidir ve bu sahnede kullanılmaz.


## Görsel doğrulama

Her geliştirmede çalışan oyunun güncel görüntüsünü paylaşın. Grafik ekranı olan ortamda game klasöründen aşağıdaki komutu çalıştırın. Son argüman mevcut bir klasörün mutlak yolu olmalı. Kamp, menü, bölüm hazırlığı, harita, ayarlar, karakter profili ve iki arena açısı PNG olarak kaydedilir.

```sh
godot --resolution 1600x900 -s capture.gd -- /tmp
```

Kamp için özgün bir yapay zekâ illüstrasyonu kullanıldı. [Cinzel](game/ui/Cinzel-OFL.txt) SIL OFL 1.1, [Game Icons simgeleri](game/ui/icons/CREDITS.txt) CC BY 3.0 lisanslıdır.
