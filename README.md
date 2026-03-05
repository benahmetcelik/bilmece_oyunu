# Bilmece Oyunu

Türkçe bilmecelerle oynanan, puan kazandıkça sıralamada yükseldiğini hissettiren mobil bilmece uygulaması. **Flutter** ile geliştirilmiştir.

## Özellikler

- **Backend yok** — Tüm veri ve mantık cihazda, tamamen offline çalışır.
- **Türkçe bilmeceler** — 30 bilmece; ileride farklı diller eklenecek.
- **Sahte liderlik tablosu** — Puan aldıkça listede yükseliyormuş hissi veren, önceden tanımlı sıralama.
- **Mobil uygulama** — Flutter ile iOS ve Android için tek kod tabanı.

## Gereksinimler

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (en güncel kararlı sürüm önerilir)
- Android Studio / Xcode (emülatör veya fiziksel cihaz için)

## Kurulum

```bash
cd bilmece_oyunu
flutter pub get
flutter run
```

### Yerel yapılandırma (gizli dosyalar)

Bu depoda **API anahtarları ve Firebase yapılandırması yer almaz**. Projeyi çalıştırmak veya derlemek için:

1. **Firebase:** [Firebase Console](https://console.firebase.google.com) üzerinden projeyi oluşturup:
   - `android/app/google-services.json` dosyasını indirip `android/app/` içine kopyalayın (şablon: `google-services.json.example`).
   - `ios/Runner/GoogleService-Info.plist` dosyasını indirip `ios/Runner/` içine kopyalayın (şablon: `GoogleService-Info.plist.example`).
2. **Ortam değişkenleri:** Gerekirse `.env` kullanıyorsanız `.env.example` üzerinden `.env` oluşturup kendi değerlerinizi yazın.

Bu dosyalar `.gitignore` ile izlenmez; GitHub’a hiçbir gizli bilgi gönderilmez.

## Proje yapısı

- `lib/main.dart` — Uygulama girişi ve alt sekmeli gezinme (Oyun, Liderlik, Profil)
- `lib/models/riddle.dart` — Bilmece modeli
- `lib/data/riddles_data.dart` — Türkçe bilmeceler
- `lib/data/leaderboard_data.dart` — Sahte liderlik listesi
- `lib/services/score_service.dart` — Puan kaydetme (SharedPreferences)
- `lib/services/leaderboard_service.dart` — Kullanıcı + sahte liste birleştirme
- `lib/screens/game_screen.dart` — Bilmece oynama ekranı
- `lib/screens/leaderboard_screen.dart` — Liderlik tablosu
- `lib/screens/profile_screen.dart` — Profil ve puan sıfırlama

## Oynanış

- **Oyun** sekmesinde bilmece görüntülenir; cevabı yazıp "Cevabı kontrol et" ile doğruluğu kontrol edilir.
- Doğru cevap **+10 puan** kazandırır.
- **Liderlik** sekmesinde kendi puanın sahte oyuncularla birleştirilir; puan arttıkça sırada yukarı çıkarsın.
- **Profil** sekmesinde toplam puan, doğru bilmece sayısı ve sıralamadaki yerin görünür; istersen puanı sıfırlayabilirsin.

## Dil desteği

- **Şu an:** Sadece Türkçe bilmeceler.
- **Planlanan:** İleride farklı diller için dil dosyaları ve yerelleştirme eklenecek.

## Lisans

Bu proje kişisel / eğitim amaçlı kullanım içindir.
