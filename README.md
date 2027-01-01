# Mac Screen Additions (prototip)

Dock'taki bir uygulama ikonuna sağ tıkladığında, uygulamanın başka ekranda penceresi varsa Dock menüsünün yanında
`Bu ekrana getir` paneli çıkar. Tıklayınca pencere, Dock'un bulunduğu ekrana oranlanarak taşınır. Birden fazla pencere
varsa adları listelenir (en fazla 8), en altta `Tümünü getir` bulunur.

Fikir ve davranış, Windows için yazılmış
[multiple-screen-additions](https://github.com/rusenorcun/multiple-screen-additions) projesinden gelir.

## Derleme ve çalıştırma

Gerekenler: macOS 14 veya üstü, Xcode.

    ./build.sh
    open dist/MacScreenAdditions.app

İlk açılışta Erişilebilirlik izni ister. İznin sonraki derlemelerde de geçerli kalması için, `security find-identity -v
-p codesigning` çıktısındaki Apple Development sertifikasının SHA-1 değerini `.sign-identity` dosyasına yaz. Dosya yoksa
imza geçicidir ve her derlemeden sonra izin yeniden verilmelidir.

Tek ekranla denemek için ekranın iki yarısını ayrı ekran sayan mod:

    open dist/MacScreenAdditions.app --args --simulate-two-screens

## İki ekranla deneme listesi

Şimdiye kadar yalnızca yukarıdaki modla denendi. Gerçek ikinci ekranda uygulamayı argümansız aç (açıksa önce menü
çubuğundaki simgeden `Çıkış`) ve şunlara bak:

- [ ] Simge durumu `Etkin`; `(iki ekran taklidi)` yazmamalı
- [ ] Diğer ekrandaki tek pencere Dock'un olduğu ekrana geliyor
- [ ] `Tümünü getir` birden fazla pencereyi sırayı koruyarak getiriyor
- [ ] Dock öbür ekrandayken ters yönde de çalışıyor
- [ ] Farklı çözünürlükte boyut oranlanıyor, pencere ekrandan taşmıyor
- [ ] Tam ekran ve küçültülmüş pencereler taşınıyor
- [ ] Dock yandayken ve otomatik gizlenirken panel doğru yerde

## Testler

    swift test

`AppTests` masaüstünde kısa süreli pencereler açar; izin istemez.

## Sınırlar

- Başka masaüstündeki (Space) pencereler listelenmeyebilir.
- Dock menüsü basılı tutarak açılırsa panel çıkmaz.
- Ayarlar ve otomatik başlatma henüz yok.

Günlük: `~/Library/Logs/MacScreenAdditions.log`.
