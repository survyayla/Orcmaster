# Orcmaster

[Oyun tasarım belgesi v0.15](docs/Orcmaster-GDD-v0.15.md) · [Test sahnesi](game/arena.tscn)

![Godot kamp ekranı](docs/screenshots/camp.png)

Godot 4.7.2 ile çalışan kamp ve hareket prototipi. Godot proje yöneticisinde `game/project.godot` dosyasını içe aktarın. İlk içe aktarma tamamlanınca F5 ile çalıştırın. Arşivleri açmak gerekmez.

| İşlem | Bilgisayar | Dokunmatik |
|---|---|---|
| Lobiye dön | Esc | Kampa dön |
| Hareket | W A S D | YÖN alanında sürükle |
| Kamerayı döndür | Sağ fare tuşuyla sürükle | Boş alanda sürükle |
| Kılıç kombosu | J tuşuna art arda bas | KILIÇ düğmesine art arda dokun |
| Takla | K | TAKLA |

Bu sürüm doğrudan lobide açılır. Sefer → Başlat ile hareket denemesine geçilir. Menü, profil, mod listeleri, PvE → Macera haritası ve bölüm hazırlığı incelenebilir. Ses, FPS ve köz ayarları yerel olarak saklanır. Kilitli seçenekler bilgi verir. Kılıç ve altı animasyon arenadaki 3D karaktere bağlıdır. Kamp, hareketli közlerin önünde gösterildiği sabit bir illüstrasyon kullanır. Canlı ekipman görünümü, düşmanlar, hasar, ganimet ve ilerleme kaydı sonraki aşamalardadır. GDD’deki Mobile görüntüleyici önerisi cihaz testi için saklıdır. Bu sahne GL Compatibility kullanır.

## Köz Muhafızı

`game/armor.gd` katmanlı plakaları ve kılıcı modelin dinlenme pozunda üretir. Tek bir yüzey iskelete bağlanır. `guard.gd` mevcut kliplerin üzerine nefes, gard ve bilek düzeltmeleri uygular. `slash.gd` savuruş sırasında sağ elin izlediği yolu örnekler. Normal kombonun ilk iki darbesinin son 125 milisaniyesinde taklaya geçilebilir.

Godot Movie Maker ile 20 saniyelik sessiz karakter çekimini tekrarlamak için önce projeyi içe aktarın. Aşağıdaki komutu ekranı olan bir ortamda çalıştırın.

```sh
cd game
godot --write-movie ../Warrior.avi --fixed-fps 30 -s showcase.gd
```

Çekimde arayüz gizlenir. Kamera yakın plan ve takip açıları arasında geçer. İlk kombo yavaşlatılmış, ikinci kombo normal hızdadır. F5 ile standart oyun kamerasına ve dokunmatik kontrollere dönülür.

## Başsız test

```sh
cd game
godot --headless --editor --import
godot --headless -s test_arena.gd
godot --headless -s test_lobby.gd
```

Test hareket, dokunma, kombo sırası, takla mesafesi, bekleme ve kamera açısını denetler. Görsel ve fiziksel cihaz testi ayrıca gereklidir.

## Kaynaklar

Quaternius Universal Base Characters erkek modeli ve Universal Animation Library 1–2 hareketleri CC0 1.0 kapsamında kullanıldı. `game/art/warrior.res` iki kütüphaneden seçilen altı klibi içerir. Kaynak ZIP dosyaları ve lisansları Assets/Archives altındadır. Bestiary arşivi ayrı QAL lisansına tabidir ve bu sahnede kullanılmaz.


## Görsel doğrulama

Her geliştirmede çalışan oyunun güncel görüntüsünü paylaşın. Grafik ekranı olan ortamda game klasöründen aşağıdaki komutu çalıştırın. Son argüman mevcut bir klasörün mutlak yolu olmalı. Lobi, menü, bölüm hazırlığı, harita ve ayarlar PNG olarak kaydedilir.

```sh
godot --resolution 1600x900 -s capture.gd -- /tmp
```

Kamp için özgün bir yapay zekâ illüstrasyonu kullanıldı. [Cinzel](game/ui/Cinzel-OFL.txt) SIL OFL 1.1, [Game Icons simgeleri](game/ui/icons/CREDITS.txt) CC BY 3.0 lisanslıdır.
