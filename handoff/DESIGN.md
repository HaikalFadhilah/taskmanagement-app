# FlowTask Design System

Sistem desain untuk aplikasi to-do list **FlowTask**. Sumber kebenaran visual: PNG di `screens/` dan file `design/FlowTask.figcraft`. Nilai mentahnya ada di `design/tokens.json` dan `design/tokens.css`; dokumen ini menjelaskan **kapan dan bagaimana** memakainya.

---

## 1. Karakter

**Tenang, rapi, ramah.** Aplikasi produktivitas yang tidak membuat stres: banyak ruang kosong, sudut membulat besar, satu warna aksen (indigo), dan kartu lavender lembut sebagai pengelompok.

Prinsip:

1. **Satu aksen.** Indigo `#4B45B2` untuk semua yang bisa ditekan atau sedang aktif. Warna lain hanya untuk status (prioritas, selesai, bahaya).
2. **Kartu, bukan garis.** Kelompokkan isi dengan kartu (putih + shadow halus, atau lavender tanpa shadow). Hindari garis pemisah kecuali di dalam list.
3. **Hierarki lewat ketebalan.** Satu keluarga font; bedakan level dengan ketebalan (500 → 800) dan ukuran, bukan dengan banyak warna.
4. **Informasi ringkas.** Satu baris judul, satu baris keterangan, sisanya chip/ikon. Teks panjang dipotong dengan `…`.

---

## 2. Warna

### Palet

| Token | Hex | Peran |
|---|---|---|
| `primary` | `#4B45B2` | Aksen utama: tombol, tab aktif, link, angka penting, progress |
| `primaryDark` | `#332B9A` | Chip aktif gelap (bulan terpilih, kategori "Work", chip "UI Kit") |
| `primarySoft` | `#6C63E0` | Ujung gradien, titik dekoratif |
| `background` | `#FCF8FF` | Latar seluruh layar |
| `surface` | `#FFFFFF` | Kartu, input putih, bottom nav, tombol ikon |
| `lavender` | `#EFECFF` | Kartu sekunder, chip, track progress, tombol ikon lembut |
| `lavenderStrong` | `#E3DFFF` | Chip terpilih, checkbox kosong, segmen bar kosong |
| `lavenderLow` | `#F5F2FF` | Latar input, kartu form, kartu info |
| `text` | `#1A1A29` | Judul dan teks utama |
| `textMuted` | `#474553` | Teks sekunder, label, keterangan |
| `textSubtle` | `#777584` | Placeholder, waktu, teks dicoret, ikon non-aktif (lihat aturan kontras) |
| `outline` | `#C8C4D5` | Garis pemisah (opacity 50%), border tipis |
| `success` | `#22C55E` | Tanda selesai (bulatan centang, progress 100%) |
| `danger` / `dangerSoft` | `#BA1A1A` / `#FFDAD6` | Prioritas High, deadline mepet, Log Out |
| `warning` | `#F59E0B` | Titik kategori "Meeting" |
| `priorityLow` | `#8981FF` | Garis kiri kartu prioritas Low |

### Gradien

- `primary` horizontal: `#4B45B2 → #6C63E0` (kiri ke kanan). Tombol utama, FAB, logo, isi progress bar.
- `primaryVertical`: `#6C63E0 → #4B45B2` (atas ke bawah). Batang grafik yang disorot.
- Kartu intro Onboarding: `#5550BD → #4B45B2` (atas ke bawah).

### Warna per status

| Status | Garis kiri kartu | Chip | Chip tanggal |
|---|---|---|---|
| High | `danger` | `dangerSoft` + teks `danger` + titik | `dangerSoft` + ikon jam `danger` |
| Medium | `primary` | `lavender` + teks `primary` | `lavenderLow` + ikon kalender `textMuted` |
| Low | `priorityLow` | `lavenderLow` + teks `textMuted` | `lavenderLow` + ikon kalender `textMuted` |
| Done | `success` | `lavenderLow` + ikon `check_circle` | `lavenderLow` + ikon `done_all` |

### Aturan kontras (sudah dihitung, WCAG 2.1)

| Pasangan | Rasio | Boleh untuk |
|---|---|---|
| `primary` di putih / `background` / `lavender` | 7,5 / 7,2 / 6,5 | Semua ukuran teks |
| Putih di `primary` | 7,5 | Semua ukuran teks |
| Putih di `primarySoft` | 4,7 | Teks normal (lolos tipis); hindari teks < 14 px di ujung gradien |
| `text` di `background` | 16,4 | Semua |
| `textMuted` di putih / `lavender` | 9,4 / 8,1 | Semua |
| `textSubtle` di putih | 4,50 | Pas di batas; teks ≥ 14 px saja |
| `textSubtle` di `background` / `lavenderLow` | 4,3 / 4,1 | **Gagal** untuk teks normal. Di latar ini pakai `textMuted`, atau hanya untuk placeholder/teks ≥ 18 px |
| `danger` di `dangerSoft` | 5,0 | Semua |
| `success` di putih | **2,3** | **Gagal** (bahkan untuk ikon, butuh 3:1). Lihat catatan |
| `priorityLow` di putih | 3,2 | Elemen grafis (garis, ikon), bukan teks |
| `outline` di putih | 1,7 | Hanya garis dekoratif |

**Catatan `success`:** bulatan hijau dengan centang putih kontrasnya rendah. Di desain ini status selesai juga ditandai teks dicoret, jadi masih terbaca. Kalau mau aman, ganti `success` jadi `#16A34A` (≈ 3,3:1) tanpa mengubah tampilan secara berarti. Teks hijau (mis. "+18%") pakai `#166534` di atas `#DCFCE7` (6,5:1).

---

## 3. Tipografi

**Font:** Plus Jakarta Sans (variable, `assets/fonts/`, lisensi OFL). Fallback: `system-ui, sans-serif`. Tidak ada font kedua.

| Peran | Ukuran / line-height | Tebal | Letter-spacing | Contoh |
|---|---|---|---|---|
| Display | 32 / 38 | 800 | -3% | "Manage your day in detail", "Welcome Back!" |
| Headline | 28–30 / 34 | 800 | -3% | "Create Account", "My Tasks" |
| Section | 20 / 26 | 800 | -2% | "On Going Task", "Timeline", "Subtasks" |
| Hero title | 24 / 30 | 800 | -3% | Judul di Task Details |
| Card title | 17 / 22 | 800 | -2% | Judul Task Card, event Calendar |
| Title | 14–15 / 20 | 700 | 0 | Judul Ongoing Card, Today Task |
| Top bar | 18 / 24 | 800 | -2% | "Calendar Task", "Task Details" |
| Body | 14–15 / 20–22 | 500 | 0 | Deskripsi, isi input |
| Label | 12–14 / 16 | 600 | 0 | "Progress", "Team", label field |
| Overline | 11–12 / 14 | 700–800 | +6–8%, KAPITAL | "TASK TITLE", "OR CONTINUE WITH", "ACCOUNT & APP" |
| Angka statistik | 28 / 32 | 800 | -3% | "48", "12", "7" |

Aturan:

- Judul satu baris; kalau kepanjangan potong dengan `…` (kecuali judul hero di Task Details, boleh 3 baris).
- Teks selesai: warna `textSubtle` + coret (`line-through`).
- Angka penting dan persentase memakai `primary`.
- Jangan pakai ketebalan di bawah 500 untuk teks di aplikasi.

---

## 4. Spasi & layout

- **Lebar acuan:** 390 px (iPhone 12–15). Harus rapi di 360–430 px.
- **Padding layar:** 20 px kiri-kanan.
- **Jarak antar-section:** 22–24 px. **Antar item list:** 12 px (Task Card 16 px). **Grid 2 kolom:** jarak 14 px.
- **Padding kartu:** 16–22 px (kartu besar 22–24 px).
- **Grid kelipatan 2/4:** 4, 6, 8, 10, 12, 14, 16, 18, 20, 24, 28.
- **Status bar** 44 px (mockup), **bottom nav** 84 px, **FAB** melayang 74 px di atas tepi bawah, 20 px dari kanan.
- Beri ruang bawah konten (± 80 px) di screen yang punya FAB supaya item terakhir tidak tertutup.

---

## 5. Radius

| Elemen | Radius |
|---|---|
| Chip, tombol, input pill, toggle, avatar, FAB | penuh (9999) |
| Input kotak, baris subtask | 18–20 |
| Kartu standar | 22–24 |
| Kartu besar (form, profil, grafik) | 28–32 |
| Kartu intro Onboarding (atas saja) | 36 |
| Logo | 16 (48 px) / 22 (64 px) |
| Bottom nav (atas saja) | 28 |

---

## 6. Elevasi (shadow)

Shadow selalu berwarna indigo tipis, bukan hitam.

| Level | Nilai | Dipakai di |
|---|---|---|
| Card | `0 8px 24px rgba(75,69,178,.06)` | Kartu putih, input putih, tombol sosial |
| Soft | `0 4px 12px rgba(75,69,178,.12)` | Tombol ikon, chip aktif, knob toggle |
| FAB | `0 10px 24px rgba(75,69,178,.35)` | FAB, tombol utama, tanggal terpilih |
| Nav | `0 -4px 20px rgba(26,26,41,.05)` | Bottom nav |

Kartu lavender **tidak** pakai shadow. Maksimal satu level shadow per elemen.

---

## 7. Ikon

- **Set:** Material Symbols Outlined (`assets/icons/`, nama file = nama ikon). Jangan campur set lain.
- **Ukuran:** 24 (navigasi), 22 (tombol ikon, input), 18–20 (dalam chip/baris), 14–16 (meta kecil).
- **Warna:** `text` default, `primary` untuk aktif/aksi, `textSubtle` untuk non-aktif, putih di atas indigo/hijau.
- **Dalam wadah:** "tile" bulat atau kotak radius 16, latar `lavender` + ikon `primary` (menu Profile, Add Task, Task Details).
- Pemetaan utama: Home `home`, Calendar `calendar_today`, Tasks `content_paste`, Profile `person`, tambah `add`, jam `schedule`, prioritas `priority_high`, subtask `checklist`, reminder `notifications_active`, cari `search`, filter `tune`, urutkan `swap_vert`.

---

## 8. Gambar

- **Avatar:** foto bulat dengan cincin putih 2 px (di tumpukan). Ukuran 24 / 28–30 / 36–44 / 48 (header) / 100 (profil, cincin `primarySoft` 3 px + titik online hijau).
- **Tumpukan avatar:** tumpang tindih 10–12 px, diakhiri bulatan "+N" (`lavender`, teks `primary`).
- **Ilustrasi:** gaya flat, palet indigo-lavender, latar blob lembut (`assets/onboarding-illustration.svg`). Jangan pakai ilustrasi bergaya lain.

---

## 9. Komponen

Nama mengikuti page **Components** di `FlowTask.figcraft`.

### Button Primary
- Tinggi 56, lebar penuh, radius penuh, gradien `primary`, shadow FAB.
- Label 16/700 putih, opsional ikon `arrow_forward` 20 px di kanan.
- State: tekan = turunkan opacity 90% + skala 0,98; nonaktif = latar `lavenderStrong`, teks `textSubtle`, tanpa shadow; loading = ganti label dengan spinner putih.

### Button Secondary (Edit)
- Tinggi 56, latar putih, border 1,5 px `lavenderStrong`, ikon + label `primary` 16/700.

### Icon Button
- Bulat 44 (variasi 36–54). Putih + shadow soft, atau `lavender` tanpa shadow. Badge notifikasi: titik `primary` 9 px dengan border putih 2 px di kanan atas.

### Input
- Label di atas (14/600 `textMuted`, atau overline kapital di Register) + teks bantu di kanan (`textSubtle`, atau link `primary`).
- Kotak tinggi 54, radius 20, latar `lavenderLow`, ikon kiri 22 `textMuted`, ikon kanan opsional (`visibility_off`).
- Fokus: border 2 px `primary`. Error: border `danger` + pesan 12/600 `danger` di bawah.

### Chip / Pill
- Padding 4–6 × 10–12, radius penuh, teks 11–13/700. Opsional titik 7 px atau ikon di kiri.
- Varian: lavender (default), aktif gelap (`primaryDark` + putih), putih (di atas kartu lavender), bahaya (`dangerSoft` + `danger`).

### Filter chip (My Tasks)
- Padding 10 × 18, teks 14/600. Aktif: `primary` + putih. Tidak aktif: putih + `textMuted`. Bisa digeser horizontal.

### Segmented control (prioritas)
- Track `lavender` radius penuh, padding 4. Segmen aktif: `primary` + putih + ikon `priority_high` + shadow soft.

### Toggle
- 50 × 30, knob putih 24. On: track `primary`, knob kanan. Off: track `lavenderStrong`, knob kiri.

### Checkbox bulat
- 24–26 px. Kosong: `lavender` (atau border 3 px `lavenderStrong`). Selesai: `success` + `check` putih 16.
- Checkbox kotak (setuju syarat): 24, radius 8, `primary` + centang putih.

### Progress bar
- Tinggi 8 (6 di Task Details), radius penuh. Track `lavender` (putih kalau di atas kartu lavender). Isi gradien `primary`; 100% selesai = `success`.

### Progress ring
- Diameter 92, tebal ≈ 18% (inner 0,8). Track `lavender`, isi `primary` mulai dari jam 12 searah jarum jam. Tengah: persen 20/800 + overline "IN PROGRESS".

### Ongoing Card (Home)
- Lebar setengah grid (± 168), padding 16, radius 24. Varian latar putih (shadow) / `lavender` (tanpa shadow), selang-seling.
- Isi: judul 14/700 → baris "Progress" + persen → progress bar → baris "Team" + tumpukan avatar → ikon kalender + tanggal 12/700.

### Today Task Row (Home)
- Lebar penuh, padding 16 × 20, radius 22, putih + shadow.
- Judul 15/700 → baris: ikon `schedule` `primary` 18 + jam 14/500 + chip tag. Kanan: checkbox bulat.

### Task Card (My Tasks)
- Putih, radius 24, shadow card, **garis kiri 5 px** warna prioritas (lihat tabel status).
- Isi: chip prioritas + chip project + checkbox di kanan → judul 17/800 (satu baris) → keterangan 13/500 → "Progress" + persen + bar → chip tanggal + tumpukan avatar + `chevron_right`.

### Timeline event (Calendar)
- Kolom jam 52 px (jam 14/800 + AM/PM 11/600). Kartu `lavender` radius 24 padding 18: chip + jam → judul 17/800 → deskripsi 1 baris → avatar + aksi (centang / "Up Next" / "Google Meet").
- Jam kosong: titik 9 px + garis 1 px `lavenderStrong`.

### Week strip (Calendar)
- Kartu putih radius 28. 7 kolom: hari 13/600 + angka 19/700 dalam lingkaran 40. Hari ini: lingkaran `text` + titik kecil di bawah. Terpilih: lingkaran `primary` + shadow FAB.

### Bottom Nav
- Putih, tinggi 84, radius atas 28, shadow nav. 4 tab: ikon 24 + label 12.
- Aktif: ikon & label `primary` (700) + garis 20 × 3 di bawah. Tidak aktif: `textSubtle` (600).

### FAB
- Bulat 58, gradien `primary`, ikon `add` 30 putih, shadow FAB. Hanya di Home, Calendar, My Tasks.

### Settings row (Profile)
- Tile ikon 42 bulat `lavender` → label 16/600 → aksesori kanan (`chevron_right`, chip "3 active", toggle, atau panah merah untuk Log Out dengan tile `dangerSoft`).

---

## 10. Pola per screen

| Screen | Pola |
|---|---|
| Onboarding | Brand di atas, ilustrasi di tengah, kartu intro gradien menempel di bawah (radius atas 36) berisi pager, headline putih, langkah, tombol bulat putih. |
| Login / Register | Hero terpusat (logo, overline, display, subjudul) → kartu form putih radius 28 → divider "OR CONTINUE WITH" → 2 tombol sosial → link pindah halaman. |
| Home | Header (avatar 48, sapaan, 2 tombol ikon) → grid 2 kolom Ongoing Card → list Today Task → FAB + bottom nav. |
| Calendar | Top bar (kembali, judul + bulan, cari) → pil bulan → week strip → header Timeline → event per jam → kartu "Open Window". |
| My Tasks | Headline + ringkasan → cari + filter → chip filter → list Task Card. |
| Add Task | Top bar (tutup) → kartu field lavender → kategori → jadwal → prioritas → tim → subtask → reminder → tombol utama. Tanpa bottom nav. |
| Task Details | Top bar (kembali, edit) → kartu hero + ring → 2 kartu info → kolaborator → deskripsi → subtask → lampiran → aktivitas → kolom komentar → Edit + Mark as Complete. |
| Profile | Kartu profil terpusat → 3 kartu statistik → grafik mingguan → 2 grup menu → versi app → bottom nav (tanpa FAB). |

---

## 11. Gerak (motion)

- Durasi 150–250 ms, easing `ease-out`. Tidak ada animasi yang memantul berlebihan.
- Centang task: bulatan mengisi hijau + ikon muncul (skala 0,6 → 1), teks dicoret bertahap.
- Progress bar/ring: animasikan perubahan lebar/sudut 300 ms.
- Pindah screen: geser horizontal untuk navigasi maju-mundur; Add Task muncul dari bawah (sheet).
- Hormati pengaturan "kurangi gerakan" sistem: matikan animasi non-esensial.

---

## 12. Aksesibilitas

- Area sentuh minimal **44 × 44** (checkbox 26 px diberi area tap tambahan).
- Ikon tanpa teks (cari, notifikasi, filter, kembali, FAB) wajib punya label aksesibilitas.
- Status jangan hanya lewat warna: prioritas sudah ada teks di chip, selesai ada coretan + ikon.
- Ikuti tabel kontras di bagian 2; teks `textSubtle` jangan dipakai untuk informasi penting di latar lavender.
- Dukung ukuran teks sistem yang diperbesar: kartu harus bisa tumbuh ke bawah, bukan memotong teks penting.

---

## 13. Boleh / jangan

| Boleh | Jangan |
|---|---|
| Satu aksen indigo untuk semua aksi | Menambah warna aksen baru (oranye, biru, dsb.) |
| Kartu lavender untuk mengelompokkan | Border tebal atau garis pemisah di mana-mana |
| Shadow indigo tipis | Shadow hitam pekat atau bertumpuk |
| Plus Jakarta Sans dengan variasi ketebalan | Font kedua, atau teks tipis (< 500) |
| Ikon Material Symbols Outlined | Mencampur ikon Filled/set lain |
| Teks panjang dipotong `…` | Teks kepotong tanpa tanda, atau keluar dari kartu |
| Radius besar dan konsisten (20–28) | Sudut tajam atau radius acak |
| Data contoh yang realistis | Lorem ipsum di demo |
