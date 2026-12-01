# taskmanagement-app

**FlowTask**: aplikasi to-do list (tugas kuliah) dibuat dengan **Flutter**. Desainnya dibuat dengan Google Stitch lalu dibangun ulang sebagai file desain yang bisa diedit di [FigCraft](https://github.com/storytold/figcraft); tampilan app mengikuti desain itu.

![Screens](handoff/screens/04-home.png)

## Menjalankan app

Butuh Flutter dengan Dart 3.13 atau lebih baru (syarat di `pubspec.yaml`); diuji dengan Flutter 3.50.1.

```sh
flutter pub get
flutter run              # pilih device: Android, Chrome, Windows, ...
flutter test             # 10 test: data contoh, login, centang task, subtask, riwayat, animasi
```

**Akun demo:** `meifta@flowtask.app` / `password123` (email sudah terisi di layar Login). Data disimpan lokal di perangkat (`shared_preferences`), tanpa server.

### Struktur kode

| Folder | Isi |
|---|---|
| `lib/ui/` | Komponen tampilan sesuai desain: `kit.dart` (tombol, chip, avatar, progress, toggle, …), `task_parts.dart` (card On Going, baris Today Task, Task Card, bottom nav), `field.dart` (input), `motion.dart` (animasi). |
| `lib/screens/` | 9 screen: onboarding, auth (login/register), home, calendar, tasks (my tasks, add/edit, details), profile. |
| `lib/services/` | `app_state.dart` (login, register, simpan/hapus/centang task, subtask), `local_storage.dart` (penyimpanan + data contoh + riwayat penyelesaian). |
| `lib/models/`, `lib/theme/` | Model data dan token desain (warna, radius, shadow). |
| `test/` | Test logika app dan animasi. |

### Catatan

- **Font**: Plus Jakarta Sans dipakai sebagai 5 file statis (Regular–ExtraBold). File *variable font* tidak selalu mengikuti `FontWeight` di Flutter sehingga teks tebal tampil tipis.
- **Animasi** (DESIGN.md §11): transisi halaman, konten muncul berurutan, tekan tombol, progress bar/cincin terisi, centang, grafik & angka statistik. Semua otomatis mati bila perangkat memakai setelan *kurangi animasi*.
- **Statistik Profile** dihitung dari riwayat penyelesaian task (tetap ada walau task dihapus). Grafik = 7 hari terakhir.
- **Mode screenshot** (hanya untuk membandingkan dengan desain): `flutter build web --dart-define=FLOWTASK_SHOTS=true`, lalu buka `?screen=home|calendar|tasks|profile|add|edit|details|login|register|onboarding`. Build biasa tidak memakai mode ini.

## Isi repo

| Folder / file | Isi |
|---|---|
| `lib/`, `test/`, `assets/`, `android/`, `ios/`, `web/`, … | Aplikasi Flutter (lihat di atas). |
| [`handoff/`](handoff/) | **Mulai dari sini.** Paket implementasi: [`README.md`](handoff/README.md) (panduan, model data, fitur per screen, checklist), [`DESIGN.md`](handoff/DESIGN.md) (design system), 9 screen PNG, token desain, aset (font, ikon, foto, ilustrasi), HTML Stitch. |
| `FlowTask.figcraft` | File desain lengkap: page Screens (9 layar), Components, Icons. Buka dengan FigCraft. |
| `figcraft-build/` | Script Python yang membangun `FlowTask.figcraft` lewat `figcraft-cli run` (`build.py`, `screens.py`, `fc.py`, `build.sh`). |
| `stitch/` | Bahan mentah dari project Stitch: HTML + screenshot tiap screen, foto, ikon Material Symbols, font. |
| `taskmanagement.webp` | Referensi UI dari dosen. |

## Screen

Onboarding · Login · Register · Home · Calendar · My Tasks · Add Task · Task Details · Profile

## Build ulang file desain

Butuh Python 3 dan FigCraft (`figcraft-cli`). Sesuaikan path `CLI` dan `P` di `figcraft-build/build.sh`, lalu:

```sh
bash figcraft-build/build.sh
```

## Lisensi aset

- Font Plus Jakarta Sans: SIL Open Font License (`handoff/assets/fonts/OFL.txt`).
- Ikon Material Symbols: Apache License 2.0 (Google).
- Logo Google & Apple: dari Simple Icons (CC0); merek dagang milik pemiliknya, dipakai hanya untuk tombol login.
- Foto avatar dan ilustrasi: dihasilkan oleh Google Stitch untuk keperluan mockup.
