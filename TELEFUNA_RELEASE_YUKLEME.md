# Release Modda Telefona Yükleme (Bilgisayara Bağlı Değilken Kullanım)

Uygulama bir kez telefona yüklendikten sonra **bilgisayara bağlı olmadan** kullanabilirsin.

---

## Yöntem: Xcode ile Release yükle

1. **Telefonu USB ile Mac’e bağla.**

2. **Xcode’da projeyi aç:**
   ```bash
   open ios/Runner.xcworkspace
   ```

3. **Cihazı seç**  
   Xcode üst çubuğunda cihaz listesinden **Ahmet iPhone’u**nu seç.

4. **Release olarak çalıştır**
   - **Product → Scheme → Edit Scheme…** (veya ⌘<)
   - Soldan **Run** seç
   - **Build Configuration:** **Release** yap
   - **Close** de

5. **Yükle ve çalıştır**
   - **Product → Run** (veya ⌘R)
   - Xcode uygulamayı release modda derleyip **doğrudan telefona yükler**.

6. **Kabloyu çek**  
   Yükleme bitince telefonu Mac’ten çıkar. Uygulama telefonda kalır ve **bilgisayar bağlı olmadan** kullanılır.

---

## İlk açılışta “Güvenilir Değil” uyarısı

İlk kez açtığında “Güvenilir Olmayan Geliştirici” diyorsa:

- **Ayarlar → Genel → VPN ve Cihaz Yönetimi**
- Geliştirici uygulamasına dokun → **“Güvene Al”** de
- Uygulamayı tekrar aç

---

## Özet

| Ne zaman bilgisayar gerekir? | Sadece yükleme anında (USB bağlı, Xcode’dan Run) |
| Ne zaman gerekmez?          | Yükleme bittikten sonra; uygulama her zaman telefonda çalışır |
