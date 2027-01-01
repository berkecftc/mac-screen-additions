# Mac Screen Additions (prototip)

Dock'taki bir uygulama ikonuna sağ tıkladığında, uygulamanın başka ekranda penceresi varsa Dock menüsünün yanında
`Bu ekrana getir` paneli çıkar. Tıklayınca pencere, Dock'un bulunduğu ekrana oranlanarak taşınır. Birden fazla pencere
varsa adları listelenir (en fazla 8), en altta `Tümünü getir` bulunur.

Fikir ve davranış, Windows için yazılmış
[multiple-screen-additions](https://github.com/rusenorcun/multiple-screen-additions) projesinden gelir.

Menü çubuğundaki simgede iki seçenek vardır:

- `Etkin`: kapatınca uygulama açık kalır ama tıklamaları izlemez; simge soluk görünür.
- `Girişte başlat`: Mac'te oturum açılınca uygulamayı başlatır. Uygulamayı başka klasöre taşırsan kapatıp yeniden aç.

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

İkinci ekran bağlıyken uygulamayı argümansız aç (açıksa önce menü çubuğundaki simgeden `Çıkış`). İşaretliler 1512×982
dahili ve 2560×1440 harici ekranla denendi:

- [x] Simgenin menüsünde `İki ekran taklidi` yazmamalı
- [x] Diğer ekrandaki tek pencere Dock'un olduğu ekrana geliyor
- [x] `Tümünü getir` birden fazla pencereyi sırayı koruyarak getiriyor
- [ ] Dock öbür ekrandayken ters yönde de çalışıyor
- [x] Farklı çözünürlükte boyut oranlanıyor, pencere ekrandan taşmıyor
- [x] Tam ekran pencere taşınıyor
- [ ] Küçültülmüş pencere taşınıyor
- [x] Dock soldayken, sağdayken ve otomatik gizlenirken panel doğru yerde

## Testler

    swift test

`AppTests` masaüstünde kısa süreli pencereler açar; izin istemez. İki ekran arasındaki taşıma testi, ikinci ekran bağlı
değilse atlanır.

## Sınırlar

- Başka masaüstündeki (Space) pencereler listelenmeyebilir.
- Dock menüsü basılı tutarak açılırsa panel çıkmaz.

Günlük: `~/Library/Logs/MacScreenAdditions.log`.
