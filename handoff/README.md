# FlowTask: paket implementasi

Aplikasi to-do list (tugas dosen). Desain sudah final; folder ini berisi semua yang dibutuhkan untuk membangunnya di perangkat lain. Data disimpan **lokal di perangkat** (tanpa server).

## Isi folder

| Folder / file | Isi | Dipakai untuk |
|---|---|---|
| `DESIGN.md` | Design system: aturan warna (+ hasil cek kontras), tipografi, spasi, radius, shadow, ikon, spesifikasi tiap komponen, pola screen, animasi, aksesibilitas | Baca sebelum bikin komponen. |
| `screens/` | 9 PNG hasil export FigCraft (@2x, lebar 780 px = layar 390 px) | Acuan tampilan utama. Samakan hasil coding dengan gambar ini. |
| `design/tokens.json`, `design/tokens.css` | Warna, font, ukuran teks, radius, shadow, spacing | Salin ke config/theme proyek. |
| `design/FlowTask.figcraft` | File desain yang bisa diedit (butuh FigCraft) | Cek ukuran detail, export aset tambahan. |
| `design/referensi-dosen.webp` | Referensi UI dari dosen | Pembanding. |
| `stitch-html/` | Kode HTML + Tailwind dari Google Stitch per screen | Bahan coding kalau pakai web/Tailwind. Baca catatan di bawah dulu. |
| `assets/fonts/` | Plus Jakarta Sans (variable, semua ketebalan) + lisensi OFL | Font aplikasi. |
| `assets/icons/` | 53 ikon Material Symbols (SVG, outlined) | Ikon. Nama file = nama ikon. |
| `assets/brand/` | Logo Google & Apple (SVG) | Tombol login sosial. |
| `assets/photos/` | Foto avatar contoh | Data dummy. `home-02.jpg` = foto user (Meifta). |
| `assets/onboarding-illustration.svg` | Ilustrasi onboarding (vektor) | Screen 01. |

## Urutan kerja yang disarankan

1. **Setup proyek + theme.** Baca `DESIGN.md`, lalu masukkan token dari `design/tokens.*`, pasang font Plus Jakarta Sans, siapkan ikon.
2. **Bikin komponen dasar dulu** (daftar di bawah). Hampir semua screen tersusun dari komponen ini.
3. **Bikin penyimpanan lokal + model data** (bagian "Model data"). Isi dengan data contoh supaya screen langsung ada isinya.
4. **Bangun screen satu per satu** sesuai urutan nomor, cocokkan dengan PNG di `screens/`.
5. **Sambungkan navigasi** (bagian "Alur").
6. **Cek pakai checklist** di akhir dokumen.

## Pilihan stack

| Stack | Cocok kalau | Catatan |
|---|---|---|
| Web (React/Next.js/Vite + Tailwind) | Demo cukup lewat link/browser HP | Paling cepat: HTML Stitch bisa dipakai ulang. Simpan data di `localStorage` atau IndexedDB. Bisa dijadikan PWA. |
| Flutter | Dosen minta APK Android | Simpan data pakai `shared_preferences` (sederhana) atau `sqflite`/`hive`. Tampilan ditulis ulang di Dart. |
| React Native / Expo | Mau app mobile tapi pakai JavaScript | `AsyncStorage` atau `expo-sqlite`. Tampilan ditulis ulang. |
| Android native (Kotlin + Compose) | Dosen minta Kotlin | Room / DataStore. |

## Model data (lokal)

Cukup tiga koleksi. Simpan sebagai JSON (localStorage/AsyncStorage/shared_preferences) atau tabel SQLite.

```ts
type User = {
  id: string;
  name: string;          // "Meifta Fauziyah"
  email: string;
  passwordHash: string;  // jangan simpan password polos; cukup hash (mis. SHA-256)
  avatar?: string;       // path gambar
  theme: "light" | "dark";
  createdAt: string;     // ISO date
};

type Category = {
  id: string;
  name: string;          // Work, Personal, Design, Meeting
  color: string;         // hex, dipakai untuk titik warna
};

type Task = {
  id: string;
  userId: string;
  title: string;
  description?: string;
  categoryId?: string;
  project?: string;              // label chip, mis. "Fintech Revamp"
  priority: "low" | "medium" | "high";
  date: string;                  // "2025-02-15" (tanggal tugas / due date)
  startTime?: string;            // "10:00"
  endTime?: string;              // "11:30"
  status: "todo" | "in_progress" | "done";
  subtasks: { id: string; title: string; done: boolean }[];
  assignees: string[];           // nama/avatar kolaborator (dummy, karena data lokal)
  reminderMinutes?: number;      // 15 = ingatkan 15 menit sebelum mulai; kosong = tanpa reminder
  completedAt?: string;
  createdAt: string;
  updatedAt: string;
};
```

**Aturan turunan (dihitung, tidak disimpan):**

- **Progress task** = subtask selesai ÷ total subtask × 100. Kalau tidak ada subtask: 0% (todo/in progress) atau 100% (done).
- **Status otomatis**: semua subtask selesai → `done`; sebagian selesai → `in_progress`. Mencentang task di list langsung jadi `done` (dan mencentang lagi membatalkannya).
- **On Going Task** (Home) = task `in_progress`, urut due date terdekat.
- **Today Task** (Home) = task dengan `date` = hari ini, urut `startTime`.
- **"3 Task waiting for you today"** = jumlah Today Task yang belum `done`.
- **Statistik Profile**: Completed = jumlah `done`; In Progress = jumlah `in_progress`; Projects = jumlah `project` unik.
- **Weekly Productivity** = jumlah task yang `completedAt`-nya jatuh di tiap hari minggu ini (Sen–Min). Persentase = dibanding minggu lalu.

## Fitur per screen

| # | Screen | Yang harus berfungsi |
|---|---|---|
| 01 | Onboarding | Hanya tampil saat app pertama dibuka. "Skip" dan tombol panah → Login. Simpan flag "sudah onboarding". |
| 02 | Login | Validasi email & password terhadap user lokal; pesan error kalau salah. "Keep me focused" = tetap login (simpan sesi). Ikon mata = tampilkan/sembunyikan password. "Sign Up" → Register. Tombol Google/Apple/Face ID boleh tampilan saja (beri catatan "segera hadir"). |
| 03 | Register | Validasi: nama wajib, format email, password minimal 8 karakter, konfirmasi harus sama, centang syarat wajib. Indikator kekuatan password (4 bar). Simpan user lalu masuk ke Home. Panah kiri / "Log In" → Login. |
| 04 | Home | Sapaan pakai nama user. Grid On Going Task (progress bar, tim, due date). Today Task dengan bulatan centang (tap = selesai, teks dicoret). "See more" → My Tasks (sudah terfilter). Ikon cari → My Tasks dengan kolom cari aktif. FAB + → Add Task. |
| 05 | Calendar | Pilih bulan & tanggal; timeline menampilkan task di tanggal itu sesuai jam mulai. Tanggal hari ini ditandai lingkaran gelap, tanggal terpilih lingkaran ungu. Slot kosong antar task ditampilkan sebagai garis. Tap card → Task Details. |
| 06 | My Tasks | Cari (judul/project/tag), filter chip All / To Do / In Progress / Completed beserta jumlahnya, tombol urutkan (due date / prioritas). Card warna garis kiri sesuai prioritas; centang = selesai. Tap card → Task Details. |
| 07 | Add Task | Form: judul (wajib), deskripsi, kategori, tanggal, jam mulai–selesai (selesai harus setelah mulai), prioritas, tim, subtask (tambah/hapus), reminder. "Create Task" menyimpan lalu kembali. Dipakai juga untuk **edit** (judul jadi "Edit Task"). |
| 08 | Task Details | Tampilkan semua data task + cincin progress. Centang subtask memperbarui progress. "Add New Subtask", "Edit" (→ form Add Task terisi), "Mark as Complete". Tambahkan opsi **hapus task** (mis. di tombol Edit atau menu). Lampiran & aktivitas boleh data dummy. |
| 09 | Profile | Data user + statistik + grafik mingguan. Toggle Appearance = mode gelap (opsional, minimal simpan pilihannya). "Edit Profile" ubah nama/foto. "Log Out" hapus sesi → Login. |

## Alur / navigasi

```
Onboarding ─► Login ◄──► Register
                │
                ▼
   ┌──── Bottom nav: Home · Calendar · Tasks · Profile ────┐
   │  FAB (+) di Home, Calendar, Tasks ─► Add Task         │
   │  Tap task di mana pun ─► Task Details ─► Edit/Hapus   │
   └────────────────────────────────────────────────────────┘
Profile ─► Log Out ─► Login
```

## Komponen yang perlu dibuat

Sesuai komponen di file FigCraft (page **Components**):

- **StatusBar** (hanya untuk web/mockup; di app native pakai status bar sistem)
- **Logo** (kotak gradien + bintang 4 sudut)
- **Button Primary** (pill gradien 56 px, opsional ikon panah)
- **Chip / Pill** (label kecil; varian warna lavender, merah, abu)
- **IconButton** bulat 44 px (putih + shadow)
- **Input** (label, ikon kiri, ikon kanan opsional, latar lavender, radius 20)
- **AvatarStack** (2–3 avatar bertumpuk + bulatan "+N")
- **ProgressBar** (track lavender, isi gradien) dan **ProgressRing** (Task Details)
- **OngoingCard** (varian latar putih / lavender)
- **TodayTaskRow** (varian belum / selesai)
- **TaskCard** (varian prioritas High / Medium / Low / Done: warna garis kiri, chip, dan chip tanggal)
- **BottomNav** (4 tab, tab aktif ungu + garis kecil)
- **FAB** (lingkaran gradien 58 px)
- **Toggle**, **SegmentedControl** (Low/Medium/High), **Checkbox** bulat

## Catatan tentang HTML Stitch (`stitch-html/`)

- Pakai **Tailwind lewat CDN** dan konfigurasi warna di tag `<script id="tailwind-config">`. Kalau dipakai di proyek, pindahkan konfigurasinya ke `tailwind.config` dan hapus CDN-nya.
- Foto di HTML memakai URL Google (`lh3.googleusercontent.com`) yang bisa kedaluwarsa. **Ganti dengan file di `assets/photos/`.**
- Ikon memakai font Material Symbols dari Google Fonts; boleh tetap dipakai, atau ganti dengan SVG di `assets/icons/`.
- Ada bug di HTML Stitch yang **sudah diperbaiki di PNG/FigCraft**, jadi ikuti PNG kalau beda:
  - header atas Home, Calendar, My Tasks, Profile berisi gambar ikon rusak ("FlowTask App Icon …"): **buang**;
  - Onboarding: ilustrasi gagal tampil dan dibuat di kanvas desktop: pakai `assets/onboarding-illustration.svg` dan ukuran HP;
  - Register: ada teks samar "Create Account" bertumpuk di belakang header, tombol Apple/Google memakai ikon salah;
  - Task Details: judul tertulis "Add New Task" dan tombol "Create Task": yang benar **"Task Details"** dengan tombol **Edit** + **Mark as Complete**.

## Checklist selesai

- [ ] Font Plus Jakarta Sans terpasang, warna & radius sama dengan PNG
- [ ] Onboarding hanya muncul sekali
- [ ] Register → Login → Home jalan; salah password menampilkan pesan error
- [ ] Sesi tersimpan (tutup-buka app tetap login kalau "Keep me focused" dicentang)
- [ ] Tambah, edit, hapus, centang task; data tetap ada setelah app ditutup
- [ ] Subtask mengubah progress & status
- [ ] Home: On Going, Today Task, jumlah task hari ini sesuai data
- [ ] Calendar: ganti tanggal mengganti isi timeline
- [ ] My Tasks: cari, filter, urutkan jalan; jumlah di chip benar
- [ ] Profile: statistik & grafik dari data asli; Log Out kembali ke Login
- [ ] Tampilan rapi di layar HP 360–430 px

## Prompt siap pakai (kalau pakai AI coding agent di perangkat lain)

> Bangun aplikasi to-do list "FlowTask" berdasarkan folder ini. Baca `README.md` dan `DESIGN.md` sampai habis. Tampilan harus sama dengan gambar di `screens/` (prioritaskan PNG kalau beda dengan `stitch-html/`). Pakai token dari `design/tokens.json`, font dan ikon dari `assets/`. Data disimpan lokal di perangkat sesuai bagian "Model data", lengkap dengan data contoh. Kerjakan berurutan: theme → komponen → penyimpanan → screen 01–09 → navigasi, lalu verifikasi dengan checklist. Stack: **[isi stack pilihan, mis. Next.js + Tailwind / Flutter]**.
