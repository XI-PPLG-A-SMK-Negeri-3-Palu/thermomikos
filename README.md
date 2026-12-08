# Thermomikos — Konverter Suhu & Satuan Panjang

**[Unduh APK (Releases)](https://github.com/XI-PPLG-A-SMK-Negeri-3-Palu/thermomikos/releases)** · **[Pratinjau](#pratinjau-tampilan)** · **[Fitur Utama](#fitur-utama)** · **[Struktur Folder](#struktur-folder)** · **[Cara Menjalankan](#cara-menjalankan--membangun-apk)** · **[Pedoman Kontribusi](#pedoman-singkat-kontribusi)**

---

**Thermomikos** adalah aplikasi konverter **Suhu** dan **Satuan Panjang** Android berbasis **Flutter** yang dikembangkan oleh **XI PPLG A — SMK Negeri 3 Palu**. Aplikasi ini dirancang untuk memberikan konversi satuan secara *real-time* dengan antarmuka dua panel (*split-canvas*) yang bersih dan nyaman digunakan di perangkat Android.

Seluruh proyek dibangun menggunakan arsitektur terpisah antara lapisan *domain* (parser, mesin konversi, formatter), *state management* (`ChangeNotifier`), dan antarmuka Material 3 tanpa ketergantungan *package* eksternal yang berat.

---

## Pratinjau Tampilan

| Konverter Suhu | Konverter Panjang | Panel Preferensi & Rumus |
| :---: | :---: | :---: |
| <img src="docs/screenshots/konverter-suhu.png" alt="Konverter Suhu Thermomikos" width="240" /> | <img src="docs/screenshots/konverter-panjang.png" alt="Konverter Panjang Thermomikos" width="240" /> | <img src="docs/screenshots/panel-preferensi.png" alt="Panel Preferensi Thermomikos" width="240" /> |

---

## Tujuan Pengembangan

1. **Konversi Cepat & Akurat:** Menyediakan alat bantu konversi satuan suhu dan panjang yang langsung menghitung saat pengguna mengetik, lengkap dengan rumus pembandingnya.
2. **Arsitektur Bersih & Mudah Dipelajari:** Memisahkan logika perhitungan murni (`domain`), pengelolaan *state* (`state`), dan tampilan (`ui`) agar kode mudah dipahami, diuji, dan dikembangkan bersama.
3. **Penanganan Input Aman:** Mencegah *crash* pada input kosong, angka negatif, pemisah desimal titik (`.`) maupun koma (`,`), hingga teks non-numerik dan *overflow*.
4. **Antarmuka Dua Panel yang Jelas:** Menyajikan panel atas dan bawah yang kontras agar perbandingan nilai asal dan hasil konversi langsung terbaca di layar ponsel Android.

---

## Fitur Utama

- **Dual-Mode Konverter**
  - **Suhu:** Celcius (`°C`), Fahrenheit (`°F`), Kelvin (`K`), dan Réaumur (`°R`), dilengkapi peringatan otomatis untuk suhu di bawah nol mutlak (`0 K`).
  - **Panjang:** Kilometer (`km`), Meter (`m`), Sentimeter (`cm`), Milimeter (`mm`), Inci (`in`), Kaki (`ft`), dan Mil (`mi`), dilengkapi peringatan untuk nilai panjang negatif.
- **Konversi Dua Arah (*Bidirectional*) *Real-Time*** — Kedua kolom input (atas dan bawah) dapat langsung diketik dan otomatis saling menghitung secara *real-time*, dilengkapi *popover* dropdown beranimasi halus, *auto-swap*, serta tombol tukar cepat (`↑↓`).
- **Penanganan Input Aman & *Auto-Shrink Font*** — Mendukung angka negatif, tanda minus Unicode, desimal titik (`.`) maupun koma (`,`), batas input 15 karakter dengan rentang aman `±1.000.000.000`, penyesuaian ukuran font otomatis (`42 → 34 → 28`), serta tombol hapus cepat (`×`).
- **Panel Preferensi Ringkas** — *Bottom sheet* dengan `SegmentedButton` untuk beralih kategori, mengatur presisi desimal (`Auto`, `2 Desimal`, `4 Desimal`), mengganti bahasa tampilan (`Indonesia` / `English`), serta melihat rumus aktif.

---

## Stack Teknologi

- **Framework:** Flutter (Material 3)
- **Bahasa Pemrograman:** Dart (`^3.6.0`)
- **State Management:** `ChangeNotifier` & `ListenableBuilder` bawaan Flutter
- **Pengujian:** `flutter_test` (Unit Test & Widget Test)
- **Target Platform:** Android (APK + Adaptive Icon)

---

## Struktur Folder

```text
thermomikos/
├── android/
│   └── app/src/main/res/            # Konfigurasi Android & Adaptive Icon (Vector + Mipmap PNG)
├── assets/
│   └── icon/
│       └── thermomikos_logo.svg     # Sumber logo vektor SVG Thermomikos
├── docs/
│   └── screenshots/                 # Cuplikan tampilan Suhu, Panjang, & Panel Preferensi
├── lib/
│   ├── main.dart                    # Titik masuk aplikasi
│   ├── app/
│   │   ├── app.dart                 # Konfigurasi root MaterialApp
│   │   └── theme/app_theme.dart     # Palet warna Suhu/Panjang & durasi animasi
│   ├── domain/
│   │   ├── models/                  # Enum kategori, satuan, bahasa, & model hasil
│   │   └── services/                # InputParser, ConverterEngine, NumberFormatter
│   ├── state/
│   │   └── converter_controller.dart # Pengelolaan state aktif per kategori & preferensi
│   └── ui/
│       ├── screens/                 # Tata letak dua panel konverter
│       └── widgets/                 # Header, InputPane, OutputPane, AnimatedDropdownMenu, dll.
├── test/
│   ├── domain/                      # Unit test parser, engine, & formatter
│   ├── state/                       # Unit test ConverterController
│   └── ui/                          # Widget test interaksi layar
├── pubspec.yaml
└── README.md
```

---

## Cara Menjalankan & Membangun APK

Pastikan **Flutter SDK** (dengan Dart `^3.6.0`) dan **Android SDK** sudah terpasang di perangkat Anda.

1. *Clone* repositori dan masuk ke direktori proyek:
   ```bash
   git clone https://github.com/XI-PPLG-A-SMK-Negeri-3-Palu/thermomikos.git
   cd thermomikos
   ```
2. Unduh dependensi proyek:
   ```bash
   flutter pub get
   ```
3. Jalankan aplikasi di emulator atau perangkat Android:
   ```bash
   flutter run
   ```
4. Jalankan analisis kode dan seluruh pengujian otomatis:
   ```bash
   flutter analyze
   flutter test
   ```
5. Bangun file APK *release* untuk perangkat Android:
   ```bash
   flutter build apk --release
   ```
   File APK hasil build tersimpan di `build/app/outputs/flutter-apk/app-release.apk`. *(Opsional: untuk penandatanganan rilis resmi, sediakan `android/key.properties` dan berkas `.jks` secara lokal; keduanya otomatis diabaikan oleh `.gitignore`.)*

---

## Pedoman Singkat Kontribusi

Kontribusi dan saran pengembangan sangat terbuka mengikuti standar kolaborasi organisasi **XI PPLG A — SMK Negeri 3 Palu**:

- **Gunakan Cabang (*Branch*) Kerja:** Buat cabang terpisah untuk penambahan fitur atau perbaikan *bug* sebelum digabungkan melalui *Pull Request* ke cabang utama (`main`) sesuai alur **[GitHub Flow](https://docs.github.com/en/get-started/using-github/github-flow)**.
- **Tulis Pesan *Commit* yang Jelas:** Gunakan deskripsi *commit* yang singkat dan terstruktur mengacu pada format **[Conventional Commits](https://www.conventionalcommits.org/id/v1.0.0/)** (misalnya `feat:`, `fix:`, atau `docs:`).
- **Jaga Keamanan & Kebersihan Kode:** Pastikan kode lulus `flutter analyze` dan `flutter test`, serta jangan pernah mengunggah data sensitif maupun folder dependensi/hasil *build* (`build/`, `.dart_tool/`) dengan memanfaatkan konfigurasi **[File `.gitignore`](https://docs.github.com/en/get-started/getting-started-with-git/ignoring-files)**.

---

## Informasi & Tautan

- **Rilis APK:** [github.com/XI-PPLG-A-SMK-Negeri-3-Palu/thermomikos/releases](https://github.com/XI-PPLG-A-SMK-Negeri-3-Palu/thermomikos/releases)
- **Organisasi GitHub:** [github.com/XI-PPLG-A-SMK-Negeri-3-Palu](https://github.com/XI-PPLG-A-SMK-Negeri-3-Palu)
- **Instagram Kelas:** [@xi_pplga](https://www.instagram.com/xi_pplga?jplx=ZDcwMmJ5bHJ3cmZt)
- **Institusi:** [SMK Negeri 3 Palu](https://smkn3palu.sch.id/) — Program Keahlian Pengembangan Perangkat Lunak dan Gim (PPLG)
