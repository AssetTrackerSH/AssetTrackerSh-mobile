# Servet — Flutter

**Uzun vadeli yatırımcılar için finans varlık takip uygulaması.**

iOS + Android tek kod tabanı. HTML prototipindeki "v1" tasarımının birebir Flutter karşılığı.

---

## Hızlı başlangıç

```bash
# 1) Flutter SDK kurulu olmalı (3.19+)
flutter --version

# 2) Bağımlılıklar
cd flutter
flutter pub get

# 3) Çalıştır
flutter run                    # bağlı bir cihaz/simülatör seç
flutter run -d ios             # iOS simulator
flutter run -d android         # Android emulator
flutter run -d chrome          # web preview (mock veriyle)
```

---

## Proje yapısı

```
flutter/
├── pubspec.yaml
└── lib/
    ├── main.dart                       # MaterialApp + alt tab bar + route shell
    ├── theme.dart                      # Tasarım token'ları (renkler, tipografi)
    ├── data/
    │   ├── models.dart                 # Holding, Allocation, Platform, Goal, NewsItem, Activity, Fmt
    │   └── mock_data.dart              # Sahte veri + seri üretici
    ├── widgets/
    │   ├── primitives.dart             # SCard, SPill, SDelta, SSectionLabel, SRangeSelector, SStackedBar
    │   ├── line_chart.dart             # SLineChart (CustomPainter + scrub)
    │   └── holding_row.dart            # SAssetIcon, SHoldingRow
    └── screens/
        ├── portfolio_screen.dart       # Ana ekran: hero, grafik, dağılım, varlıklar, son işlemler
        ├── asset_detail_screen.dart    # Varlık detayı: pozisyon, notlar, işlem geçmişi
        ├── goals_screen.dart           # Hedefler ve yıllık tempo
        ├── news_screen.dart            # Haberler + filtre
        └── profile_screen.dart         # Bağlı platformlar + ayarlar
```

---

## Tasarım sistemi

### Renkler (tüm hex `lib/theme.dart`'ta `AppTokens` içinde)

| Token             | Hex         | Kullanım                  |
|-------------------|-------------|---------------------------|
| `bg`              | `#0A0A0A`   | Ana arka plan             |
| `surface`         | `#141414`   | Kart yüzeyleri            |
| `surface2`        | `#1C1C1C`   | İkincil yüzey, track      |
| `border`          | `#FFFFFF0F` | Kart sınırları (%6 white) |
| `text`            | `#FAFAFA`   | Birincil yazı             |
| `textMute`        | `#FFFFFF8C` | Yardımcı yazı (%55)       |
| `textDim`         | `#FFFFFF52` | Etiket, meta (%32)        |
| `accent`          | `#C5F04A`   | Vurgu (lime)              |
| `danger`          | `#FF6B5E`   | Negatif değişim           |

### Tipografi

- **Başlıklar**: Inter Tight (Google Fonts)
- **Gövde**: Inter
- **Sayılar**: `FontFeature.tabularFigures()` — sütun hizalama için zorunlu

### Geometri

- Kart radius: `20`
- Pill radius: `999`
- Padding tek standart: 18

---

## Sonraki adımlar (gerçek uygulama için)

Bu prototip **mock veri** üzerinde çalışır. Üretime almak için:

1. **State yönetimi** — `Riverpod` veya `Bloc` ekle (`provider` da olur)
2. **Veri katmanı** — API entegrasyonları:
   - Aracı kurumlar (İş Yatırım, Garanti vb.) → REST/SOAP API'leri yoksa CSV import
   - BIST verileri → resmi BIST veri sağlayıcı veya 3. taraf (Finnhub, Foreks)
   - Kripto → Binance/CoinGecko public API
   - Döviz/altın → TCMB EVDS veya `exchangerate.host`
3. **Güvenli depolama** — `flutter_secure_storage` (API key'ler)
4. **Yerel veritabanı** — `drift` veya `isar` (offline destek + cache)
5. **Bildirimler** — `firebase_messaging` (haftalık özet)
6. **Auth** — Firebase Auth, Apple Sign-In, biyometrik (`local_auth`)
7. **Para birimi/locale** — `intl` zaten kurulu; çoklu para birimi için modeli genişlet
8. **Test** — `flutter_test` ile widget testleri; sayısal helper'lar için unit test

---

## Tasarım referansı

HTML prototip `Servet.html` dosyasında, bileşen referansı `Servet v1.html`'de duruyor. Pixel ölçümleri ve animasyon davranışı için bu dosyaları yan yana açabilirsiniz.
