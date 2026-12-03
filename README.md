# Thermomikos

Aplikasi konverter **Suhu** dan **Satuan Panjang** berbasis **Flutter** (*Android & Web*).

## Fitur Utama

- **Dual-Mode Konverter**:
  - **Suhu**: Celcius (`°C`), Fahrenheit (`°F`), Kelvin (`K`), Réaumur (`°R`).
  - **Panjang**: Kilometer (`km`), Meter (`m`), Sentimeter (`cm`), Milimeter (`mm`), Inci (`in`), Kaki (`ft`), Mil (`mi`).
- **Pembaruan Real-Time & Salin Cepat**: Hasil tampil otomatis saat mengetik, mengganti satuan via `DropdownButton`, atau menukar arah konversi via tombol tukar (`↑↓`). Ketuk hasil konversi untuk menyalin ke *clipboard*.
- **Penanganan Input Aman**: Mendukung angka negatif, desimal bertanda titik (`.`) maupun koma (`,`), input kosong, serta menolak huruf/format ambigu tanpa *crash*.
- **Pengaturan Ringkas**: Panel preferensi menggunakan `SegmentedButton` untuk beralih kategori, presisi desimal (`Auto`, `2 Desimal`, `4 Desimal`), dan bahasa tampilan (`Indonesia` / `English`).

## Struktur Proyek

```text
lib/
├── main.dart
├── app/
│   ├── app.dart
│   └── theme/app_theme.dart
├── domain/
│   ├── models/        # Enum kategori, satuan, bahasa, & model hasil
│   └── services/      # InputParser, ConverterEngine, NumberFormatter
├── state/
│   └── converter_controller.dart
└── ui/
    ├── screens/       # Tata letak responsif ponsel & web
    └── widgets/       # Header, InputPane, OutputPane, SwapSeamButton, dll.
```

## Menjalankan & Menguji

```bash
flutter analyze
flutter test
flutter run
```
