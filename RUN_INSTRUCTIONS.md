# Cara Menjalankan Aplikasi NFC HCE Demo

## Metode 1: Development Mode (Langsung dari Komputer)

**Keuntungan:**
- Lebih cepat untuk testing
- Hot reload tersedia
- Tidak perlu build APK

**Langkah-langkah:**

1. **Pastikan perangkat Android terhubung via USB:**
   ```bash
   flutter devices
   ```
   Pastikan perangkat Android Anda muncul dalam daftar.

2. **Aktifkan USB Debugging di perangkat Android:**
   - Buka Settings > About Phone
   - Ketuk "Build Number" 7 kali untuk mengaktifkan Developer Options
   - Buka Settings > Developer Options
   - Aktifkan "USB Debugging"

3. **Jalankan aplikasi:**
   ```bash
   flutter run
   ```
   Atau untuk memilih perangkat tertentu:
   ```bash
   flutter run -d 115413749N003727
   ```

4. **Aplikasi akan otomatis terinstall dan berjalan di perangkat Anda.**

---

## Metode 2: Build APK (Install Manual)

**Keuntungan:**
- Bisa diinstall tanpa komputer
- Bisa dibagikan ke perangkat lain
- Lebih mirip dengan aplikasi production

**Langkah-langkah:**

### A. Build APK Debug (untuk testing)

1. **Build APK:**
   ```bash
   flutter build apk --debug
   ```

2. **APK akan tersimpan di:**
   ```
   build/app/outputs/flutter-apk/app-debug.apk
   ```

3. **Transfer APK ke perangkat Android:**
   - Via USB: Copy file APK ke perangkat
   - Via email/cloud: Kirim APK ke email atau upload ke Google Drive

4. **Install APK di perangkat:**
   - Buka File Manager di Android
   - Temukan file `app-debug.apk`
   - Ketuk untuk install
   - Izinkan "Install from Unknown Sources" jika diminta

### B. Build APK Release (untuk distribusi)

1. **Build APK Release:**
   ```bash
   flutter build apk --release
   ```

2. **APK akan tersimpan di:**
   ```
   build/app/outputs/flutter-apk/app-release.apk
   ```

3. **Catatan untuk Release APK:**
   - APK release lebih kecil ukurannya
   - Perlu signing key untuk production (opsional untuk testing)
   - Lebih optimal performanya

---

## Troubleshooting

### Jika perangkat tidak terdeteksi:
```bash
# Cek koneksi USB
adb devices

# Restart ADB
adb kill-server
adb start-server
```

### Jika build gagal:
```bash
# Clean build
flutter clean
flutter pub get
flutter build apk
```

### Jika ada error permission:
- Pastikan AndroidManifest.xml sudah dikonfigurasi dengan benar
- Pastikan NFC aktif di perangkat
- Pastikan perangkat mendukung HCE (Android 4.4+)

---

## Testing Aplikasi

1. **Buka aplikasi di perangkat Android**

2. **Test NFC Reader:**
   - Tekan tombol "Baca Kartu NFC"
   - Tempelkan kartu akses ke belakang ponsel
   - Data kartu akan muncul

3. **Test HCE (Menggunakan HP sebagai Access Card):**
   - Setelah membaca kartu, tekan "Simpan untuk HCE"
   - **Langkah penting:** Buka Settings > NFC (atau Settings > Connections > NFC)
   - Cari opsi "Contactless payments" atau "Default payment app" atau "Tap & pay"
   - Pilih aplikasi "NFC HCE Demo" sebagai default HCE service
   - Pastikan NFC aktif di perangkat
   - Tempelkan ponsel ke NFC reader (seperti saat membuka akses pintu)
   - HP sekarang berfungsi sebagai access card

---

## Catatan Penting

⚠️ **Untuk HCE bekerja:**
- Perangkat harus mendukung HCE (Android 4.4+)
- NFC harus aktif
- Aplikasi harus di-set sebagai default payment/HCE service di Settings
- Beberapa perangkat mungkin memerlukan konfigurasi tambahan

⚠️ **Keamanan:**
- Pastikan Anda memiliki izin untuk menggunakan aplikasi ini
- Jangan gunakan untuk tujuan ilegal
- Data kartu disimpan di memori aplikasi (temporary)

