# Tatlı Durağı

Eski bir tramvayda tatlı dükkânı işlettiğin sakin bir oyun. Flutter ile tek kod
tabanından web ve Android. Adı, çizimleri, karakterleri, diyalogları, sesleri ve
kodu bu proje için sıfırdan yapıldı.

## Geliştirme

```sh
flutter pub get
flutter test          # kurallar, akışlar, erişilebilirlik ve öğretici testleri
flutter run -d chrome
```

İçerik `assets/data/*.json`, metinler `assets/l10n/app_tr.arb` ve `app_en.arb`
dosyalarındadır. Ayar değerleri `lib/domain/tuning.dart` içinde toplanır. Sesler
`assets/audio` altındadır ve bu oyun için sentezlenmiştir.

## Web yayını

```sh
flutter build web --release
```

`build/web` klasörü herhangi bir statik sunucuda çalışır (alt klasörde
yayınlanacaksa `--base-href /klasor/` ekle).

## İmzalı Android APK

Android SDK gerekir (Android Studio ile kurulur; sonra `flutter doctor`).

1. Yükleme anahtarını bir kez oluştur ve parolasını güvenli bir yerde sakla:

   ```sh
   keytool -genkey -v -keystore %USERPROFILE%\tatli-duragi-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

2. `android/key.properties.example` dosyasını `android/key.properties` olarak
   kopyala ve kendi değerlerini yaz. Bu dosya ve `.jks` asla depoya girmez.
3. Derle:

   ```sh
   flutter build apk --release
   ```

   Çıktı: `build/app/outputs/flutter-apk/app-release.apk`. `key.properties` yoksa
   APK hata ayıklama anahtarıyla imzalanır; telefonda denemek için yeterlidir,
   mağaza için değil.

Uygulama kimliği `com.tatliduragi.tatli_duragi` (`android/app/build.gradle.kts`).
Mağazaya çıkmadan önce kendi alan adına göre değiştir.
