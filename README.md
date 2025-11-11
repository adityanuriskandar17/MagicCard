# MagicCard - NFC HCE Demo

Aplikasi Flutter untuk membaca dan menyalin kartu akses NFC menggunakan Host Card Emulation (HCE) pada Android.

## Fitur

- 📱 **NFC Reader**: Membaca data dari kartu akses NFC
- 💳 **HCE Emulation**: Menggunakan HP sebagai kartu akses dengan HCE
- 🔐 **Card Data Management**: Menyimpan dan mengelola data kartu untuk emulasi
- 🎯 **Multi-Protocol Support**: Mendukung berbagai protokol NFC (NFC-A, NFC-B, NFC-F, NFC-V, NDEF)

## Persyaratan

- Android 4.4+ (API 19+)
- Perangkat dengan NFC dan dukungan HCE
- NFC aktif di perangkat

## Instalasi

1. Clone repository:
```bash
git clone https://github.com/adityanuriskandar17/MagicCard.git
cd MagicCard
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run aplikasi:
```bash
flutter run
```

## Cara Menggunakan

### 1. Membaca Kartu NFC

1. Buka aplikasi
2. Tekan tombol "Baca Kartu NFC"
3. Tempelkan kartu akses ke belakang ponsel
4. Data kartu akan muncul setelah kartu terdeteksi

### 2. Menyimpan untuk HCE

1. Setelah membaca kartu, tekan "Simpan untuk HCE"
2. Data kartu akan tersimpan untuk emulasi

### 3. Menggunakan HP sebagai Access Card

1. Buka **Settings > NFC > Default payment app** (atau **Contactless payments**)
2. Pilih **"NFC HCE Demo"** sebagai default HCE service
3. Pastikan NFC aktif
4. Tempelkan HP ke NFC reader untuk membuka akses

## Struktur Project

```
lib/
├── main.dart                    # UI utama aplikasi
└── services/
    ├── hce_service.dart        # Service untuk komunikasi dengan HCE
    └── nfc_reader_service.dart # Service untuk membaca kartu NFC

android/
└── app/
    └── src/
        └── main/
            ├── AndroidManifest.xml    # Konfigurasi manifest
            ├── kotlin/
            │   └── com/example/nfc_hce_demo/
            │       ├── MainActivity.kt
            │       └── hce/
            │           └── MyHostApduService.kt  # HCE Service
            └── res/
                ├── xml/
                │   └── apduservice.xml  # Konfigurasi APDU service
                └── values/
                    └── strings.xml
```

## Teknologi

- **Flutter**: Framework UI
- **nfc_manager**: Package untuk NFC operations
- **Kotlin**: Native Android HCE service
- **Host Card Emulation (HCE)**: Teknologi untuk emulasi kartu

## Build APK

### Debug APK
```bash
flutter build apk --debug
```

### Release APK
```bash
flutter build apk --release
```

APK akan tersimpan di `build/app/outputs/flutter-apk/`

## Catatan Penting

⚠️ **Keamanan & Legal:**
- Pastikan Anda memiliki izin untuk menggunakan aplikasi ini
- Jangan gunakan untuk tujuan ilegal
- Data kartu disimpan di memori aplikasi (temporary)

⚠️ **HCE Configuration:**
- Perangkat harus mendukung HCE (Android 4.4+)
- NFC harus aktif
- Aplikasi harus di-set sebagai default HCE service di Settings
- Beberapa sistem akses mungkin memerlukan AID yang sesuai

## Troubleshooting

### Aplikasi tidak muncul di pengaturan NFC
- Pastikan aplikasi sudah di-reinstall setelah perubahan manifest
- Restart HP
- Pastikan perangkat mendukung HCE

### Kartu tidak terbaca
- Pastikan NFC aktif
- Pastikan kartu dalam jarak yang tepat
- Coba restart aplikasi

### HCE tidak berfungsi
- Pastikan aplikasi terpilih sebagai default HCE service
- Pastikan data kartu sudah tersimpan
- Pastikan NFC aktif
- Beberapa sistem akses mungkin memerlukan AID yang disesuaikan

## Lisensi

Project ini dibuat untuk tujuan edukasi dan testing. Gunakan dengan bertanggung jawab.

## Kontribusi

Pull requests are welcome! Untuk perubahan besar, silakan buka issue terlebih dahulu untuk mendiskusikan perubahan yang ingin Anda buat.

## Author

Created by [adityanuriskandar17](https://github.com/adityanuriskandar17)
