<div align="center">

<img src="docs/logo.svg" width="96" alt="">

# Mac Screen Additions

**Başka ekranda kalan pencereleri, Dock'a sağ tıklayarak bulunduğun ekrana getir.**

![macOS 14+](https://img.shields.io/badge/macOS-14%2B-1a1c40?logo=apple&logoColor=white) ![Swift](https://img.shields.io/badge/Swift-5.9%2B-f05138?logo=swift&logoColor=white) ![Durum: erken sürüm](https://img.shields.io/badge/durum-erken%20s%C3%BCr%C3%BCm-454094)

<img src="docs/demo.gif" width="820" alt="Dock ikonuna sağ tıklanır, açılan panelde Tümünü getir seçilir ve harici ekrandaki iki pencere dahili ekrana gelir">

<sub>Temsilî canlandırma. Uygulamanın gerçek görüntüleri aşağıda.</sub>

</div>

## Neden?

Birden fazla ekranla çalışırken aradığın pencere çoğu zaman öbür ekrandadır. Onu getirmek için pencereyi bulup sürüklemen
ya da önce öne alıp `Pencere` menüsünden taşıman gerekir. Mac Screen Additions bunu, zaten kullandığın yere getirir:
Dock'taki ikonun sağ tık menüsünün yanına.

## Özellikler

- **Tek tıkla getirme:** Pencere, Dock'un bulunduğu ekrana gelir ve öne çıkar.
- **Pencere listesi:** Birden fazla pencere varsa adlarıyla listelenir, `Tümünü getir` hepsini taşır.
- **Ekrana uyan boyut:** Konum ve boyut, iki ekranın çözünürlüğüne göre oranlanır.
- **Tam ekran desteği:** Tam ekran pencere, yeni ekranda yeniden tam ekran olur.
- **Dock nerede olursa olsun:** Dock altta, solda, sağda veya otomatik gizliyken panel menünün yanında çıkar.
- **Yoluna çıkmaz:** Başka ekranda pencere yoksa panel de görünmez.

## Ekran görüntüleri

<table>
  <tr>
    <td align="center"><img src="docs/panel-tek.png" width="380" alt="Dock menüsünün üstünde Bu ekrana getir satırı"></td>
    <td align="center"><img src="docs/panel-liste.png" width="380" alt="Dört pencere adı ve Tümünü getir satırı olan panel"></td>
  </tr>
  <tr>
    <td align="center"><b>Tek pencere</b><br>Panel, Dock menüsünün üstünde çıkar</td>
    <td align="center"><b>Birden fazla pencere</b><br>Birini seç veya hepsini getir (örnek adlarla)</td>
  </tr>
</table>

## Kurulum

Hazır indirme paketi henüz yok, uygulama kaynaktan derlenir. macOS 14 veya üstü ve Xcode gerekir.

```bash
git clone https://github.com/berkecftc/mac-screen-additions.git
cd mac-screen-additions
./build.sh
open dist/MacScreenAdditions.app
```

İlk açılışta **Sistem Ayarları → Gizlilik ve Güvenlik → Erişilebilirlik** bölümünden izin ver. Uygulama izni kendiliğinden
algılar, yeniden açman gerekmez.

> [!NOTE]
> macOS 27.3'te bu sayfanın adı **Sistem ve Uygulama Korumasını Geçersiz Kılma**. Sol menüdeki "Erişilebilirlik" başka
> bir sayfadır.

<details>
<summary><b>İznin her derlemede sıfırlanmasını önle</b></summary>

<br>

Varsayılan imza geçicidir, bu yüzden her derlemeden sonra izin yeniden istenir. Apple Development veya Developer ID
Application sertifikan varsa SHA-1 değerini bul:

```bash
security find-identity -v -p codesigning
```

Değeri proje klasöründeki `.sign-identity` dosyasına yaz. `build.sh` sonraki derlemelerde bu sertifikayı kullanır; dosya
Git'e eklenmez. Sertifikayı değiştirirsen izni bir kez daha vermen gerekir: uygulamayı izin listesinden **−** ile
sil, sonra yeniden ekle.

</details>

## Kullanım

1. Dock'ta bir uygulamanın ikonuna sağ tıkla veya <kbd>Control</kbd> ile tıkla.
2. Panelden pencereyi ya da **Tümünü getir** satırını seç.

Menü çubuğundaki simgede iki seçenek vardır:

| Seçenek | Ne yapar? |
|---|---|
| **Etkin** | Kapatınca uygulama açık kalır ama tıklamaları izlemez; simge soluk görünür. |
| **Girişte başlat** | Oturum açılınca uygulamayı başlatır. Uygulamayı taşırsan kapatıp yeniden aç. |

## Nasıl çalışır?

```mermaid
flowchart TB
    A[Dock ikonuna sağ tık] --> B{Uygulamanın başka<br>ekranda penceresi var mı?}
    B -- Evet --> C[Paneli menünün yanında göster]
    B -- Hayır --> D[Menü değişmez]
    C --> E[Pencereyi oranla, taşı ve öne getir]
```

macOS, başka uygulamaların Dock menüsüne satır eklemeye izin vermez. Bu yüzden satırlar menüye bitişik, ayrı bir panelde
gösterilir. Sistem dosyaları değişmez, sistem korumasını (SIP) kapatmak gerekmez.

## İzin ve gizlilik

- **Erişilebilirlik izni** Dock ikonlarını okumak, pencereleri taşımak ve panel tıklamasını yakalamak için gerekir.
- **İnternet bağlantısı kurmaz**, veri toplamaz.
- **Günlük yalnızca bu Mac'te** durur: `~/Library/Logs/MacScreenAdditions.log`. Pencere ve uygulama adları yazılmaz.

## Bilinen sınırlar

- Başka masaüstündeki (Space) pencereler listelenmeyebilir.
- Dock menüsü basılı tutularak açılırsa panel çıkmaz.
- Panelde en fazla 8 pencere adı görünür; `Tümünü getir` yine hepsini taşır.

## Geliştirme

```bash
swift test
```

Testler masaüstünde kısa süreli pencereler açar, izin istemez. Ekranlar arası taşıma testi ikinci ekran yoksa atlanır.

Tek ekranla denemek için, ekranın iki yarısını ayrı ekran sayan modu kullan (uygulama açıksa önce `Çıkış`):

```bash
open dist/MacScreenAdditions.app --args --simulate-two-screens
```

| Klasör | İçerik |
|---|---|
| `Sources/Core` | Yerleşim hesabı ve panel satırları; sistemden bağımsız |
| `Sources/App` | Dock okuma, panel, pencere taşıma ve menü çubuğu |
| `Tests` | Birim testleri ve gerçek pencereyle taşıma testleri |

<details>
<summary><b>Gerçek iki ekranla deneme durumu</b></summary>

<br>

1512×982 dahili ve 2560×1440 harici ekranla:

- [x] Tek pencereyi getirme
- [x] `Tümünü getir` ve pencere sırası
- [x] Farklı çözünürlükte boyut ve konum
- [x] Tam ekran pencere
- [x] Dock solda, sağda ve otomatik gizliyken panelin yeri
- [ ] Dock harici ekrandayken pencereyi oraya getirme
- [ ] Küçültülmüş pencere
- [ ] Oturum açılınca kendiliğinden başlama

</details>
