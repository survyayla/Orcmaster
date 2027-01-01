# Orcmaster

[Oyun tasarım belgesi v0.15](docs/Orcmaster-GDD-v0.15.md) · [Test sahnesi](game/arena.tscn)

Godot 4.7.2 ile çalışan ilk hareket denemesi. Godot proje yöneticisinde `game/project.godot` dosyasını içe aktarın. İlk içe aktarma tamamlanınca F5 ile çalıştırın. Arşivleri açmak gerekmez.

| İşlem | Bilgisayar | Dokunmatik |
|---|---|---|
| Hareket | W A S D | YÖN alanında sürükle |
| Kamerayı döndür | Sağ fare tuşuyla sürükle | Boş alanda sürükle |
| Kılıç kombosu | J tuşuna art arda bas | KILIÇ düğmesine art arda dokun |
| Takla | K | TAKLA |

Sahnede tam zırhlı bir Warrior, tek kılıç ve altı temel animasyon bulunur. Düşmanlar, hasar, lobi ve kayıt sonraki aşamalardadır. GDD’deki Mobile görüntüleyici önerisi cihaz testi için saklıdır. Bu sahne GL Compatibility kullanır.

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
```

Test hareket, dokunma, kombo sırası, takla mesafesi, bekleme ve kamera açısını denetler. Görsel ve fiziksel cihaz testi ayrıca gereklidir.

## Kaynaklar

Quaternius Universal Base Characters erkek modeli ve Universal Animation Library 1–2 hareketleri CC0 1.0 kapsamında kullanıldı. `game/art/warrior.res` iki kütüphaneden seçilen altı klibi içerir. Kaynak ZIP dosyaları ve lisansları Assets/Archives altındadır. Bestiary arşivi ayrı QAL lisansına tabidir ve bu sahnede kullanılmaz.
