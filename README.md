# Vanlı

**Van'ın üreticisinden sofrana.** Van'ın yöresel ürünlerini (otlu peynir, karakovan balı, Van kilimi, savatlı gümüş…) üreticisi, köyü ve mevsimiyle tanıtan bir Flutter katalog uygulaması.

Uygulamanın görsel dili Van'ın en eski katmanından, **Urartu (Tuşpa)** sanatından geliyor: rozet (çiçek) motifi, hayat ağacı, kilimdeki zikzak ve çengeller ile Van Kalesi'nin burç silueti. Ürün kapakları fotoğraf yerine bu motiflerle **kodla çiziliyor** (`CustomPainter`), böylece uygulama hiçbir görsel dosyası olmadan da eksiksiz görünüyor. İstenirse ürünlere gerçek fotoğraf da eklenebiliyor (aşağıda).

> Software Persona – Mobil Uygulama Geliştirme projesi · Emir Samur

## Ekran görüntüleri

| Ana sayfa | Ürün listesi | Ürün detayı |
|---|---|---|
| ![Ana sayfa](docs/screenshots/01-ana-sayfa.png) | ![Ürün listesi](docs/screenshots/02-urun-listesi.png) | ![Ürün detayı](docs/screenshots/03-urun-detayi.png) |

| Üretici ve harita | Sepet |
|---|---|
| ![Ürün detayı: üretici ve harita](docs/screenshots/04-urun-detayi-uretici.png) | ![Sepet](docs/screenshots/05-sepet.png) |

## Özellikler

**Ana sayfa**
- Urartu motifli giriş alanı ve Van Kalesi silueti
- **Etkileşimli Van haritası:** Van Gölü'nün gerçek kıyı çizgisi ve 13 ilçenin gerçek sınırları; bir ilçenin alanına dokununca o ilçenin ürünleri listelenir
- **Şu an mevsiminde:** cihazın tarihine göre bu ay taze bulunan ürünler
- Kategoriler (her kategorinin kendi Urartu motifi var)

**Ürün listesi**
- `GridView` (SliverGrid) ile ekran genişliğine göre 2–5 sütun
- Türkçe karakter duyarlı arama (ş/ç/ğ/ı/ö/ü)
- Kategori, ilçe ve "mevsiminde" filtreleri; fiyata göre sıralama
- Sonuç bulunamazsa boş durum ekranı

**Ürün detayı**
- Listeden detaya `Hero` geçişli kapak
- Fiyat, birim, etiketler (Coğrafi İşaret vb.)
- 12 aylık **sezon şeridi** ve sezon etiketi ("Ekim – Şubat", "Her mevsim")
- Üretici kartı: kim, hangi köy, kaç yıldır üretiyor ve kısa hikâyesi
- Ürünün geldiği ilçenin haritada gösterimi, aynı ilçeden diğer ürünler
- Adet seçip sepete ekleme

**Sepet (simülasyon)**
- Ürünler **üreticiye göre gruplanır**: "Bu sepetle 3 üreticiye doğrudan destek oluyorsun"
- Adet değiştirme, silme, toplam tutar, sipariş onayı (ödeme alınmaz)

**Diğer**
- Açık / koyu tema
- Material 3, yalnızca Flutter'ın kendi bileşenleri

## Teknik yapı

| Konu | Çözüm |
|---|---|
| Sürüm | Flutter 3.44.0 · Dart 3.12.0 |
| Paketler | **Ek paket yok**, yalnızca `flutter` ve `flutter_test` |
| Veri | `assets/data/catalog.json` → `rootBundle` ile okunur, `fromJson` ile modellere dönüştürülür (`toJson` de mevcut) |
| Durum yönetimi | `ChangeNotifier` (sepet), `ValueNotifier` (tema), `InheritedWidget` / `InheritedNotifier` ile ağaca dağıtım |
| Sayfa geçişleri | İsimli rotalar (`/`, `/urunler`, `/urun`, `/sepet`), `onGenerateRoute` ve route argümanları |
| Çizim | `CustomPainter` ile Urartu motifleri, ürün kapakları ve Van haritası |
| Harita verisi | Göl: Natural Earth 1:10m Lakes (kamu malı) · İlçe sınırları: [geoBoundaries](https://www.geoboundaries.org) TUR ADM2 (CC BY 4.0). Sadeleştirilip `lib/widgets/van_geo.dart` içine sabit olarak gömüldü, internet gerekmez. |
| Test | Model, sepet ve widget testleri (`flutter test`) |

### Klasör yapısı

```
lib/
├── main.dart                  # Uygulama, tema, veri yükleme
├── app/routes.dart            # İsimli rotalar ve argümanlar
├── data/catalog_repository.dart
├── models/                    # Category, District, Product, Producer, Catalog, CartItem
├── state/                     # CartController, ThemeController, Scope sınıfları
├── screens/                   # home, product_list, product_detail, cart
├── theme/                     # Renk paleti ve açık/koyu tema
├── utils/format.dart          # Fiyat ve ay biçimlendirme
└── widgets/
    ├── motifs/urartu_painters.dart
    ├── van_map.dart
    ├── van_geo.dart           # Göl ve ilçe sınırı koordinatları
    ├── product_card.dart
    ├── product_cover.dart
    └── common.dart
assets/
├── data/catalog.json          # 4 kategori, 13 ilçe, 18 ürün
└── images/                    # (isteğe bağlı) ürün fotoğrafları
test/
├── model_test.dart
├── cart_controller_test.dart
└── widget_test.dart
```

## Çalıştırma

```bash
git clone https://github.com/EmirSamur/vanli.git
cd vanli

# Android / iOS platform klasörlerini oluştur (mevcut dosyaların üzerine yazmaz)
flutter create --platforms android,ios .

flutter pub get
flutter run
```

Testler ve kod analizi:

```bash
flutter analyze
flutter test
```

## Ürüne fotoğraf eklemek

1. Fotoğrafı `assets/images/` klasörüne koy (ör. `otlu-peynir.jpg`).
2. `assets/data/catalog.json` içinde ilgili ürünün `"image"` alanına dosya adını yaz:
   ```json
   "image": "otlu-peynir.jpg"
   ```
3. Uygulamayı yeniden başlat. `image` boş bırakılan ürünler motifli kapakla gösterilmeye devam eder.

## Not

Üretici isimleri, köyler ve fiyatlar örnek amaçlıdır. Ürünler ve yöresel bilgiler (Van otlu peyniri, Van kavutu, savatlı gümüş gibi coğrafi işaretli ürünler) gerçektir.
