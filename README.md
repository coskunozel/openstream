# OpenStream

Windows, Android ve iOS için açık kaynak M3U / M3U8 / JSON oynatıcı (Flutter).
Tüm kod sizde; istediğiniz yeri değiştirebilirsiniz. Bu proje sıfırdan yazılmıştır,
herhangi bir üçüncü taraf uygulamanın kodunu, görselini ya da arka ucunu içermez.

## Özellikler
- Kaynak ekleme: URL, metin yapıştırma, dosya (.m3u, .m3u8, .json, .txt)
- M3U: `tvg-logo`, `group-title`, `#EXTGRP`, `#EXTVLCOPT` (User-Agent, Referer)
- JSON: `[{"name","url","group","logo","headers"}]` veya `{"channels":[...]}`
- Arama, grup filtresi, favoriler
- Oynatıcı: `media_kit` (libmpv + FFmpeg; HLS, DASH, mp4, TS vb.)
- İsteğe bağlı (varsayılan kapalı) uyarı modülü: HttpCanary, Reqable, PCAPdroid,
  APK Editor gibi araçlar kuruluysa Android'de uyarır (`lib/services/security_check.dart`)

## Kurulum
1. Flutter SDK (stable) kurun.
2. `python3 setup.py`  → android/ios/windows klasörlerini üretir, yamaları uygular
3. Çalıştırın:
   - `flutter run -d windows`
   - `flutter run -d android`
   - `flutter run -d ios` (macOS + Xcode gerekir)

Derleme: `flutter build apk --release`, `flutter build windows --release`,
`flutter build ios --release` (iOS için Apple geliştirici imzası gerekir).
Windows'ta eklentiler için Ayarlar > Geliştirici Modu açık olmalı.
GitHub'a yüklerseniz `.github/workflows/build.yml` üç platformu da derler.

## JSON örneği
```json
{ "channels": [
  { "name": "Örnek", "url": "https://example.com/live.m3u8",
    "group": "Genel", "logo": "https://example.com/logo.png",
    "headers": { "Referer": "https://example.com" } }
]}
```

## Önemli notlar
- Yalnızca kullanma hakkınız olan içerikleri/listeleri ekleyin.
- Uyarı modülü istemci tarafıdır ve kod açık olduğu için gerçek bir koruma değildir;
  yalnızca bilgilendirir, uygulamayı engellemez.
- Lisans: kod MIT. `media_kit_libs_video` ile gelen libmpv/FFmpeg kendi (LGPL/GPL)
  lisanslarına tabidir; dağıtırken kontrol edin.
- Bu kod bu ortamda derlenip çalıştırılmadı (Flutter SDK yok). İlk derlemede küçük
  sürüm uyumsuzlukları çıkarsa `flutter pub upgrade` ve hata mesajları yeterli olur.
