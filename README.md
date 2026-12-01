# taskmanagement-app

**FlowTask**: desain aplikasi to-do list (tugas kuliah), dibuat dengan Google Stitch lalu dibangun ulang sebagai file desain yang bisa diedit di [FigCraft](https://github.com/storytold/figcraft).

![Screens](handoff/screens/04-home.png)

## Isi repo

| Folder / file | Isi |
|---|---|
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
