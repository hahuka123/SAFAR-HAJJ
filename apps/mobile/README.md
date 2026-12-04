# SAFAR Mobile (`apps/mobile`)

Aplikasi mobile lintas-platform berbasis Flutter untuk platform SAFAR.

## Prasyarat

- Flutter SDK (channel `stable`, Dart SDK `>=3.5.0`)

## Catatan Inisialisasi Platform Runner

Karena Flutter SDK belum terpasang pada lingkungan saat fondasi dibuat, direktori native platform (`android/`, `ios/`) belum di-generate. Setelah Flutter SDK tersedia, jalankan di dalam `apps/mobile`:

```bash
flutter create . --platforms=android,ios
flutter pub get
flutter analyze
```

## Menjalankan Aplikasi

```bash
flutter run --dart-define-from-file=.env
```
