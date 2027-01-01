# Orcmaster

## Sefer 1-2 · Kül Köprüsü

![Kül Köprüsü’nde Geniş Kesik](docs/screenshots/bridge_cleave.png)

Godot 4.7.2’de `game/project.godot` dosyasını açın ve F5’e basın. **Kamp → Sefer → 1-2 Kül Köprüsü → Başlat** yolunu izleyin. **PvE → Macera → 1-2** üzerinden de girilebilir. Kırık Kapı’daki zafer kaydı henüz hazır olmadığı için bu dalda köprü doğrudan açıktır. 1-1 kendi hareket denemesini korur.

[Kül Eşiği](docs/screenshots/bridge.png) · [Zincir Geçidi](docs/screenshots/bridge_chains.png) · [İkiz Ocaklar](docs/screenshots/bridge_foundry.png) · [Köprü Beyi](docs/screenshots/bridge_boss.png)

[Yarma](docs/screenshots/bridge_dash.png) · [Geniş Kesik](docs/screenshots/bridge_cleave.png) · [Delici Hamle](docs/screenshots/bridge_pierce.png) · [Son Kesik](docs/screenshots/bridge_finish.png) · [Zafer](docs/screenshots/bridge_victory.png) · [Yenilgi](docs/screenshots/bridge_defeat.png)

Tasarım belgesinin iki dalgalık karşılaşması bu dalda sekiz dalgaya genişletildi. Dört kesimde 27 düşman var. Tek sayılı dalgaların sonunda en fazla 125 can geri gelir. İkinci, dördüncü ve altıncı dalgalar tamamlanınca can dolar ve önünüzdeki kapı kalkar. Sonraki kesime geçmek için kapının altından yürüyün.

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

Bölümü kazanarak, tek beceriyle iki hedefe vurarak ve en az yarı canla bitirerek yıldız toplayın. İlk zafer 60 altın ve 3 demir, sonraki zaferler 20 altın ve 1 demir verir. Her zaferde %20 göğüs zırhı şansı vardır. Üçüncü yıldız bir kez bilet kazandırır. Ödüller ve yıldızlar `user://bridge.cfg` içinde diğer bölümlerden ayrı kaydedilir. Zırh ve bilet sayıları saklanır. Ekipman kuşanma, bilet harcama ve 1-3 bu sürümde kapalıdır.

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


## Kırık Kapı · 1-1 hareket denemesi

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

Kırık Kapı arenası hareket ve animasyon denemesi için kullanılır. Düşmanlar, hasar, ganimet, ekipman değiştirme ve ilerleme kaydı henüz etkin değil. Kamp arka planı sabit bir illüstrasyondur. Profil ve arena aynı 3B karakteri kullanır.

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

Quaternius Universal Base Characters erkek modeli ve Universal Animation Library 1–2 hareketleri CC0 1.0 kapsamında kullanıldı. `game/art/warrior.res` iki kütüphaneden seçilen altı klibi içerir. Kaynak ZIP dosyaları ve lisansları Assets/Archives altındadır. Kül Köprüsü’nün Imp ve Puglin sahneleri Quaternius Bestiary – Dungeon Monsters Kit modellerini QAL v1.0 kapsamında kullanır. Universal Animation Library klipleri iki iskelete ayrı ayrı uyarlandı. Lisans Bestiary arşivindeki License_Standard.txt dosyasındadır. Modelleri bağımsız paket olarak dağıtmayın.


## Görsel doğrulama

Her geliştirmede çalışan oyunun güncel görüntüsünü paylaşın. Grafik ekranı olan ortamda game klasöründen aşağıdaki komutu çalıştırın. Son argüman mevcut bir klasörün mutlak yolu olmalı. Kamp, menü, bölüm hazırlığı, harita, ayarlar, karakter profili ve iki arena açısı PNG olarak kaydedilir.

```sh
godot --resolution 1600x900 -s capture.gd -- /tmp
```

Kamp için özgün bir yapay zekâ illüstrasyonu kullanıldı. [Cinzel](game/ui/Cinzel-OFL.txt) SIL OFL 1.1, [Game Icons simgeleri](game/ui/icons/CREDITS.txt) CC BY 3.0 lisanslıdır.
