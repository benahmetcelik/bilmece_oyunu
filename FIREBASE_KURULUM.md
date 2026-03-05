# Firebase Kurulumu (Sıralama)

Uygulama sıralamayı **Firebase Firestore** ve **Anonymous Auth** ile yapar. Aşağıdaki adımları tamamla.

## 1. Firebase projesi

1. [Firebase Console](https://console.firebase.google.com/) → Proje ekle (veya mevcut projeyi kullan).
2. Projede **Authentication** → **Sign-in method** → **Anonymous** etkinleştir.
3. **Firestore Database** → Oluştur (test modunda başlayabilirsin).

## 2. Uygulamayı Firebase’e ekleme

### Android

- **Project settings** (dişli) → **Your apps** → Android ikonu.
- **Android package name:** `com.ahmetcelik.riddlegame2026`
- İndirilen **google-services.json** dosyasını şu konuma koy:
  ```
  android/app/google-services.json
  ```

### iOS

- **Your apps** → iOS ikonu.
- **iOS bundle ID:** `com.ahmetcelik.riddlegame2026`
- İndirilen **GoogleService-Info.plist** dosyasını Xcode’da **Runner** hedefine ekle (ör. `ios/Runner/` içine sürükleyip “Copy items” işaretle).

## 3. Flutter tarafında

Android için `android/app/build.gradle` içinde en üstte (plugins’ten önce):

```gradle
buildscript {
    dependencies {
        classpath 'com.google.gms:google-services:4.4.2'
    }
}
```

Ve dosyanın en altında:

```gradle
apply plugin: 'com.google.gms.google-services'
```

(Bazı Flutter şablonlarında bu satırlar zaten vardır.)

## 4. Firestore kuralları

Firestore **Rules** sekmesinde örnek kurallar:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /leaderboard/{userId} {
      allow read: if true;
      allow create, update: if request.auth != null && request.auth.uid == userId;
      allow delete: if request.auth != null && request.auth.uid == userId;
    }
    match /questions/{questionId} {
      allow read: if true;
      allow write: if false;
    }
  }
}
```

Bu sayede herkes sıralamayı okuyabilir; sadece giriş yapmış kullanıcı kendi `userId` belgesini yazabilir/silebilir. `questions` koleksiyonu herkese açık okunur (sorular buradan gelir); yazma kapalıdır.

## 5. Sorular: `questions` koleksiyonu

Bilmeceler Firestore’daki **`questions`** koleksiyonundan okunur. Her belge örneği:

| Alan     | Tip    | Örnek |
|----------|--------|--------|
| `question` | string | "Türkiyenin Başkenti Hangisidir ?" |
| `a`, `b`, `c`, `d` | string | Her şıkkın metni (örn. "Sivas", "Erzurum", "İstanbul", "Ankara") |
| `answer` | string | Doğru şıkkın harfi: `"a"`, `"b"`, `"c"` veya `"d"` |
| `level`  | number | Örn. 1 |

Koleksiyon boş veya erişilemezse uygulama gömülü bilmece listesini kullanır.

### İlk 30 soruyu yükleme (seed)

Uygulama 30 örnek soruyu tek seferde Firestore’a ekleyebilir:

1. Firestore **Rules** içinde `questions` için geçici olarak yazma izni ver:
   - `allow write: if false;` satırını şununla değiştir: `allow create: if request.auth != null;`
2. Uygulamayı çalıştır, **Profil** sekmesine gir.
3. **"30 soruyu Firestore'a yükle"** butonuna bas; onaylayınca 30 soru `questions` koleksiyonuna eklenir (1–10: level 1, 11–20: level 2, 21–30: level 3).
4. Kuralları tekrar kilitle: `allow create: ...` yerine `allow write: if false;` yapıp **Publish** et.

## 6. İndeks (gerekirse)

Firestore’da **orderBy('score', descending)** veya **orderBy('level')** kullanıldığı için ilk çalıştırmada konsolda çıkan indiks linkine tıklayıp oluşturabilirsin; gerekmezse atlayabilirsin.

## 7. "Çevrimiçi sıralamaya bağlan" çalışmıyorsa / Veritabanında kayıt yok

Uygulama artık **neden bağlanamadığını** Liderlik ekranında kırmızı kutu içinde gösterecek. O mesaja göre:

- **"Firestore izni yok"** → Firestore Console → **Rules** sekmesinde yukarıdaki kuralları aynen yapıştırıp **Publish** de. `allow create, update: if request.auth != null && request.auth.uid == userId;` satırı mutlaka olsun.
- **"Anonim giriş başarısız"** → Authentication → **Sign-in method** → **Anonymous** → **Enable** açık olsun.
- **"Firebase başlatılamadı"** → `google-services.json` (Android) ve `GoogleService-Info.plist` (iOS) doğru klasörde mi kontrol et; sonra projeyi **temizleyip yeniden derle** (ör. `flutter clean` sonra `flutter run`).
- **"Ağ hatası"** → Cihazda internet (Wi‑Fi veya mobil veri) açık olsun.

Veritabanında hiç kayıt yoksa büyük ihtimalle ilk yazma (create) Firestore kuralları yüzünden reddediliyordur. Kuralları düzelttikten sonra uygulamada **"Çevrimiçi sıralamaya bağlan"**a tekrar bas.

---

Özet: Anonymous Auth aç, Firestore oluştur, `google-services.json` ve `GoogleService-Info.plist` ekle, kuralları yukarıdaki gibi ayarla. Sonrasında uygulama sıralamayı Firebase üzerinden kullanır.
