# Release modda telefona yükleme

Flutter bazen release build’i cihaza kendisi yükleyemiyor. Aynı release uygulamasını Xcode ile yükleyebilirsin.

## Adımlar

1. **Xcode’da projeyi aç**
   ```bash
   open ios/Runner.xcworkspace
   ```

2. **Cihazı seç**  
   Üstteki cihaz menüsünden **Ahmet iPhone’u**nu seç.

3. **Release scheme**  
   Scheme’i **Runner** yapıp yanındaki konfigürasyonu **Release** seç (Edit Scheme > Run > Build Configuration: Release).

4. **Çalıştır**  
   **Product > Run** (veya ⌘R).

Xcode uygulamayı release modda derleyip imzalayıp cihaza yükleyecektir. İlk seferde “Untrusted Developer” uyarısı çıkarsa:  
**Ayarlar > Genel > VPN ve Cihaz Yönetimi**’nden geliştirici sertifikana güven ver.
