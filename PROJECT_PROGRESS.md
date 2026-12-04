# PROJECT PROGRESS — Forex Journal

Terakhir diperbarui: 2026-12-01
Status: **Fondasi aplikasi selesai (source lengkap), siap dijalankan setelah Flutter SDK tersedia.**

---

## 1. Kondisi Awal & Catatan Penting

- Workspace awal **kosong**: tidak ada project Flutter maupun file progres sebelumnya.
- **Flutter/Dart SDK tidak terpasang** di sandbox (`flutter not found`), dan sisa disk hanya ~2.7 GB.
- Error **P30001** yang dilaporkan bukan kode error Flutter/Dart standar (kemungkinan dari IDE/plugin) dan tidak ada artefak project yang tersisa untuk dilanjutkan.
- Karena itu, seluruh source aplikasi dibangun dari nol sesuai spesifikasi, **tanpa menginstal Flutter** dan **hemat dependensi**.

> Artinya: kode lengkap sudah tersedia, tetapi `flutter pub get` / `flutter analyze` / `flutter run`
> belum bisa dijalankan di sandbox ini. Jalankan di mesin yang sudah punya Flutter (lihat §6).

---

## 2. Struktur Project

```
forex_journal/
├─ pubspec.yaml                 # dependencies (minimal, stabil)
├─ analysis_options.yaml
├─ PROJECT_PROGRESS.md
└─ lib/
   ├─ main.dart                 # entry point + init sqflite FFI (desktop)
   ├─ app.dart                  # MultiProvider + MaterialApp + tema
   ├─ core/
   │  ├─ constants.dart         # AppInfo, arah/status trade, warna, opsi mood
   │  ├─ app_theme.dart         # tema terang & gelap (Material 3)
   │  └─ formatters.dart        # format uang, angka, tanggal
   ├─ data/
   │  ├─ database_helper.dart   # SQLite (trades, journal_entries, settings)
   │  ├─ models/                # trade.dart, journal_entry.dart
   │  └─ repositories/          # trade / journal / settings repository
   ├─ services/
   │  ├─ stats_service.dart     # statistik + equity curve + daily stats
   │  ├─ csv_service.dart       # impor & ekspor CSV (toleran header)
   │  ├─ pdf_service.dart       # laporan PDF + share/print
   │  └─ backup_service.dart    # backup & restore file .db
   ├─ providers/                # settings / trade / journal (ChangeNotifier)
   ├─ widgets/                  # StatCard, chart, PnlText, thumbnail, dll.
   └─ screens/
      ├─ root_shell.dart        # bottom navigation 5 tab
      ├─ dashboard/             # ringkasan & statistik
      ├─ trades/                # list, form, detail
      ├─ calendar/              # trading calendar bulanan
      ├─ analytics/             # equity curve & analitik lanjutan
      ├─ journal/               # psychology journal
      └─ settings/              # preferensi, impor/ekspor, backup
```

---

## 3. Fitur yang Sudah Diimplementasikan

| Fitur (sesuai spesifikasi)          | Status | Lokasi |
|-------------------------------------|:------:|--------|
| Dashboard statistik trading         | ✅ | `screens/dashboard/dashboard_screen.dart` |
| Tambah / edit / hapus / detail trade| ✅ | `screens/trades/*` |
| Pencatatan BUY / SELL               | ✅ | `TradeDirection`, form trade |
| Screenshot grafik sebelum & sesudah entry | ✅ | `trade_form_screen.dart` + `widgets/image_thumbnail.dart` |
| Perhitungan P/L & risk management   | ✅ | `data/models/trade.dart`, `services/stats_service.dart` |
| Trading calendar (P/L harian)       | ✅ | `screens/calendar/calendar_screen.dart` |
| Analytics & equity curve            | ✅ | `screens/analytics/analytics_screen.dart` |
| Psychology journal                  | ✅ | `screens/journal/*` |
| CSV import                          | ✅ | `services/csv_service.dart` (Settings) |
| PDF export                          | ✅ | `services/pdf_service.dart` (Settings) |
| Backup & restore data               | ✅ | `services/backup_service.dart` (Settings) |

Perhitungan detail:
- **P/L** = (exit − entry) × lot × contractSize (dibalik untuk SELL) − komisi − swap.
- **Risiko** = |entry − stopLoss| × lot × contractSize.
- **R:R** = reward / risk; **R multiple** = P/L / risiko.
- Statistik: win rate, profit factor, avg R, expectancy, max drawdown, best/worst trade,
  P/L per simbol, P/L bulanan, equity curve (dimulai dari saldo awal).

---

## 4. Database Lokal (SQLite)

- Tabel: `trades`, `journal_entries`, `settings`.
- Android/iOS: memakai **sqflite**.
- Desktop (Windows/Linux/macOS): memakai **sqflite_common_ffi** (diinisialisasi di `main.dart`).
- Lokasi file DB: `getDatabasesPath()` (mobile) / dokumen aplikasi (desktop).

Firebase **belum** digunakan sesuai arahan (akan dikonfigurasi menyusul oleh pengguna).

---

## 5. Dependensi (minimal, stabil)

```
sqflite, sqflite_common_ffi, path, path_provider   # database lokal
provider, intl                                      # state & format
fl_chart                                            # equity curve & chart
file_picker                                         # gambar, CSV, backup
pdf, printing                                       # laporan PDF
csv                                                 # parsing CSV
```

UI/Utility dibangun manual (calendar, kartu statistik, badge) agar tidak menambah
dependensi pihak ketiga yang berat.

---

## 6. Cara Menjalankan (di mesin dengan Flutter)

```bash
cd forex_journal
flutter pub get

# Android (platform utama)
flutter run -d <device-id>

# Desktop (untuk pengujian cepat; DB via FFI)
flutter config --enable-linux-desktop   # atau --enable-windows-desktop
flutter run -d linux                    # atau: -d windows
```

Analisis statis:

```bash
flutter analyze
```

---

## 7. Verifikasi yang Sudah Dilakukan di Sandbox

Karena Flutter tidak tersedia, verifikasi dilakukan secara statis:

- ✅ Semua `import` relatif antar-file valid (0 import hilang).
- ✅ Kurung `{}`, `()`, `[]` seimbang di seluruh file (0 masalah).
- ✅ Struktur folder & pemisahan layer (data / services / providers / screens / widgets) konsisten.

Belum dapat dijalankan di sandbox: `flutter pub get`, `flutter analyze`, `flutter run`.

---

## 8. Langkah Selanjutnya (rekomendasi)

1. Jalankan `flutter pub get` lalu `flutter analyze` di mesin ber-Flutter; perbaiki bila ada warning.
2. Tambahkan `flutter create .` **hanya bila** ingin melengkapi folder platform (android/ios/windows)
   pada project ini (tidak menghapus `lib/`).
3. Uji alur: tambah trade → dashboard/kalender/analitik ter-update → impor CSV → ekspor PDF → backup/restore.
4. Opsional: tambah grafik lanjutan, notifikasi, dan sinkronisasi Firebase.
