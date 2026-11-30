# OurBalance

**English** | [Bahasa Indonesia](#bahasa-indonesia)

An offline Android app for tracking a shared household fund: monthly rent shares and dues paid by housemates, and the shared expenses paid out of it (Wi-Fi, electricity, groceries). Built with Flutter and SQLite as a learning project and a portfolio piece. One person keeps the books on one phone; there is no server and no account.

<table>
  <tr>
    <td><img src="docs/screenshots/01-beranda.png" width="200" alt="Home: balance and transactions"></td>
    <td><img src="docs/screenshots/02-status-periode.png" width="200" alt="Period status: who has paid"></td>
    <td><img src="docs/screenshots/03-form-pembayaran.png" width="200" alt="Record a payment"></td>
    <td><img src="docs/screenshots/04-transaksi-dibatalkan.png" width="200" alt="A cancelled transaction with its reason"></td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/05-laporan.png" width="200" alt="Report per category"></td>
    <td><img src="docs/screenshots/06-form-pengeluaran.png" width="200" alt="Record an expense"></td>
    <td><img src="docs/screenshots/07-cadangan.png" width="200" alt="Backup and restore"></td>
    <td><img src="docs/screenshots/08-ikon.png" width="200" alt="App icon on the home screen"></td>
  </tr>
</table>

## Features

- **Members**: add, rename, and deactivate housemates; duplicate names are rejected.
- **Categories**: income and expense categories that you can add and edit.
- **Periods**: a billing period is tied to a category and a per-member amount (for example, monthly rent). The period status shows who has paid and who has not.
- **Payments and expenses**: record a member's payment for a period, or a shared expense. A member cannot pay twice for the same period and category.
- **Cancel with a reason**: a wrong transaction is cancelled rather than erased. The balance and payment status adjust automatically, and the history keeps the reason.
- **Reports**: per-category summaries of money in and out.
- **Backup and restore**: export all data to a JSON file (share it, or save it to the phone) and restore it later, with validation.
- **Adaptive icon**: includes a themed (monochrome) icon for Android 13+.

## Technical decisions

- **Balances are computed, not stored.** A member's paid status and the overall balance are derived from the transaction table on every read, so they cannot drift out of sync with the records.
- **Soft delete.** Cancelled transactions stay in the table with `dibatalkan = 1` and a reason. Every balance query filters them out; for the `LEFT JOIN` that computes payment status, the filter sits in the `ON` clause so that members with only cancelled payments still appear as unpaid instead of disappearing from the result.
- **Schema migrations.** The database is versioned (currently 2). `onCreate` and `onUpgrade` are kept in step so that fresh installs and upgraded installs end up with the same schema.
- **Backups are validated and restored atomically.** Before anything is touched, the backup is checked for: valid JSON, the right app marker, a sane schema version (newer-than-supported versions are refused), and all four tables with well-formed rows. Unknown columns are dropped. Restoring replaces all data in a single database transaction, so a bad file cannot leave the app half-restored.
- **Backward-compatible backup marker.** The app was renamed from "Kas Kontrakan" to "OurBalance", but the marker inside backup files is still `kas_kontrakan` so older backups remain restorable. A unit test guards this value.

## Run and test

Requirements: Flutter 3.50.1 (Dart ^3.14.0) and an Android device or emulator.

```
flutter pub get
flutter run
flutter test
```

The unit tests cover the formatting helpers and the backup logic (building, reading, and rejecting invalid files). Database behaviour such as balances, payment status, and cancellation is currently verified by hand on a device and is not yet covered by automated tests.

**Release builds.** Signing uses a personal keystore that is deliberately not part of this repository. To build a release APK yourself, create your own keystore, add `android/key.properties` (it is git-ignored) with `storeFile`, `storePassword`, `keyAlias`, and `keyPassword`, and run `flutter build apk --release`.

## Status and limitations

- Android only. It has been tested on one phone (Redmi Note 13, Android 15); other devices and versions are untested.
- Single user, offline, no sync between devices. The JSON backup is the only way to move data.
- Backups are plain JSON and are not encrypted.

## Credits

Built by Zulfan, Information Systems student at ITB Tuban. The logo was generated with an AI image tool.

---

# Bahasa Indonesia

Aplikasi Android offline untuk mencatat kas bersama kontrakan: iuran sewa bulanan dan iuran lain dari anggota, serta pengeluaran bersama yang dibayarkan dari kas (wifi, listrik, belanja kebutuhan). Dibuat dengan Flutter dan SQLite sebagai proyek belajar sekaligus portofolio. Satu orang mencatat di satu HP; tidak ada server dan tidak ada akun.

Tangkapan layar ada di bagian atas halaman ini.

## Fitur

- **Anggota**: tambah, ubah nama, dan nonaktifkan anggota; nama ganda ditolak.
- **Kategori**: kategori pemasukan dan pengeluaran yang bisa kamu tambah dan ubah sendiri.
- **Periode**: periode tagihan terikat pada satu kategori dan nominal per anggota (misalnya sewa bulanan). Status periode menunjukkan siapa yang sudah dan belum bayar.
- **Pembayaran dan pengeluaran**: catat pembayaran anggota untuk suatu periode, atau pengeluaran bersama. Anggota tidak bisa membayar dua kali untuk periode dan kategori yang sama.
- **Batalkan dengan alasan**: transaksi yang salah dibatalkan, bukan dihapus. Saldo dan status bayar menyesuaikan otomatis, dan riwayat menyimpan alasannya.
- **Laporan**: ringkasan uang masuk dan keluar per kategori.
- **Cadangan dan pemulihan**: ekspor seluruh data ke berkas JSON (dibagikan atau disimpan di HP) lalu pulihkan kapan saja, dengan validasi.
- **Ikon adaptif**: termasuk ikon bertema (monokrom) untuk Android 13+.

## Keputusan teknis

- **Saldo dihitung, bukan disimpan.** Status bayar anggota dan saldo keseluruhan diturunkan dari tabel transaksi setiap kali dibaca, sehingga tidak bisa tidak sinkron dengan catatannya.
- **Soft delete.** Transaksi yang dibatalkan tetap ada di tabel dengan `dibatalkan = 1` beserta alasannya. Semua kueri saldo menyaringnya; pada `LEFT JOIN` penghitung status bayar, saringan ditaruh di klausa `ON` agar anggota yang hanya punya pembayaran batal tetap muncul sebagai belum bayar dan tidak hilang dari hasil.
- **Migrasi skema.** Database punya nomor versi (sekarang 2). `onCreate` dan `onUpgrade` dijaga tetap sejalan supaya pemasangan baru dan pemasangan yang ditingkatkan menghasilkan skema yang sama.
- **Cadangan divalidasi dan dipulihkan secara atomik.** Sebelum menyentuh data, cadangan diperiksa: JSON valid, penanda aplikasi benar, versi skema masuk akal (versi yang lebih baru dari yang didukung ditolak), serta keempat tabel ada dengan baris yang wajar. Kolom yang tidak dikenal dibuang. Pemulihan mengganti semua data dalam satu transaksi database, sehingga berkas yang rusak tidak membuat aplikasi setengah pulih.
- **Penanda cadangan yang kompatibel ke belakang.** Aplikasi diganti namanya dari "Kas Kontrakan" menjadi "OurBalance", tetapi penanda di dalam berkas cadangan tetap `kas_kontrakan` agar cadangan lama masih bisa dipulihkan. Sebuah tes unit menjaga nilai ini.

## Menjalankan dan menguji

Kebutuhan: Flutter 3.50.1 (Dart ^3.14.0) dan perangkat Android atau emulator.

```
flutter pub get
flutter run
flutter test
```

Tes unit mencakup fungsi pemformat dan logika cadangan (menyusun, membaca, dan menolak berkas yang tidak valid). Perilaku database seperti saldo, status bayar, dan pembatalan saat ini diuji manual di perangkat dan belum tercakup tes otomatis.

**Build rilis.** Penandatanganan memakai keystore pribadi yang sengaja tidak disertakan di repositori ini. Untuk membangun APK rilis sendiri, buat keystore sendiri, tambahkan `android/key.properties` (sudah diabaikan Git) berisi `storeFile`, `storePassword`, `keyAlias`, dan `keyPassword`, lalu jalankan `flutter build apk --release`.

## Status dan keterbatasan

- Hanya Android. Baru diuji di satu HP (Redmi Note 13, Android 15); perangkat dan versi lain belum diuji.
- Satu pengguna, offline, tanpa sinkronisasi antarperangkat. Cadangan JSON adalah satu-satunya cara memindahkan data.
- Cadangan berupa JSON biasa dan tidak dienkripsi.

## Kredit

Dibuat oleh Zulfan, mahasiswa Sistem Informasi ITB Tuban. Logo dibuat dengan alat pembuat gambar AI.
