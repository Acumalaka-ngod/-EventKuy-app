# EventKuy → Google Stitch Export Spec

> Sumber: kode aplikasi **EventKuy v1.0.0 (versionCode 3)** — `lib/core/theme.dart`, `lib/core/responsive.dart`, `lib/screens/**`, `lib/widgets/**`.
> Tujuan: mereproduksi UI yang **sama persis secara visual** di Google Stitch, lalu diekspor ke Figma/HTML.
>
> Dokumen ini bukan spec fungsi (itu ada di `DESIGN_SPEC.md`). Ini **spec visual + prompt siap tempel**.

---

## 0. Batasan yang perlu diketahui

- Google Stitch **tidak mengimpor kode Flutter**. Yang bisa dimasukkan adalah **prompt teks** dan **gambar referensi**.
- Karena itu dokumen ini menerjemahkan kode menjadi: token desain, aturan visual, dan prompt per layar.
- Semua teks UI ditulis **bahasa Indonesia** dan harus dipertahankan apa adanya.
- Prompt ditulis dalam **bahasa Inggris** karena Stitch paling akurat dengan instruksi Inggris; copy UI tetap Indonesia di dalam tanda kutip.
- Font yang dipakai tersedia di Google Fonts: **Manrope** dan **DM Sans**. Tidak perlu font kustom.
- Jika Stitch meminta gambar referensi, unggah screenshot aplikasi asli dari HP. Prompt di bawah berfungsi mengunci token agar hasilnya tidak melenceng.

---

## 1. Cara pakai di Stitch (urutan yang disarankan)

1. Buat project baru: **EventKuy — Mobile**.
2. Pilih frame **Mobile / Android, 390 × 844**.
3. Untuk layar pertama (**Beranda**), tempel **Master Prompt (Bagian 3)** lalu langsung diikuti **Prompt Beranda (4.4)** dalam satu kiriman.
4. Setelah Beranda jadi, jadikan layar itu **style reference** (jika tersedia). Untuk layar berikutnya, tempel **Style lock** (satu baris di awal tiap prompt) + prompt layarnya.
5. Generate satu layar per prompt. Jangan gabungkan dua layar dalam satu prompt — Stitch akan mencampur hierarchy-nya.
6. Urutan yang paling aman:
   `Beranda → Login → Register → Jelajahi → Detail Event → Checkout → Tiket Saya → Profil → Dashboard Organizer → Scan QR → Favorit → Dialog Sukses → Splash`.
   Splash terakhir karena paling sederhana dan tidak memengaruhi layar lain.
7. Setelah semua jadi, baru buat varian **Desktop 1440 × 900** untuk Login, Beranda, Jelajahi, Detail Event, Checkout, dan Profil (Bagian 7).

> Tips: jika hasil pertama meleset, jangan menambah instruksi baru. Hapus layar, lalu tempel ulang prompt yang sama. Menambah instruksi di atas hasil yang salah biasanya membuat Stitch menumpuk gaya.

---

## 2. Token desain (angka asli dari kode)

### 2.1 Warna

| Token | Hex | Pemakaian |
|---|---|---|
| `canvas` | `#F4F1E8` | Latar semua layar (kertas hangat) |
| `surface` | `#FFFFFF` | Kartu, bottom sheet, nav bar |
| `field` | `#FBF8F1` | Latar input |
| `ink` | `#161310` | Teks utama, tombol primer, header tiket |
| `muted` | `#6D665B` | Teks sekunder |
| `faint` | `#736C60` | Hint, placeholder |
| `border` | `#E3DCCF` | Garis 1 px semua kartu |
| `primary` (vermilion) | `#C63C14` | Aksen, link, harga, state aktif |
| `primaryDark` | `#8F2A0D` | Harga, label kategori di atas putih |
| `primarySoft` | `#FAE7DF` | Empty state, chip terpilih, tint |
| `green` | `#1B7A5B` | Sukses, check-in |
| `greenSoft` | `#E7F3EE` | Latar sukses |
| `red` | `#B3261E` | Bahaya, error, harga habis |
| `redSoft` | `#FBEAE7` | Latar bahaya |
| `amber` | `#8A5A0B` | Menunggu pembayaran |
| `amberSoft` | `#FBF0DC` | Latar pending |
| `coolSurface` | `#F8F8FB` | Kartu organizer, panel netral |
| `chipSurface` | `#F0F0F5` | Tag, track segmented |
| `segmentTrack` | `#EEEFF5` | Track quick filter |
| `badgeYellow` | `#FFF0A4` | Badge "Member EventKuy" di kartu ink |
| `scrim` | `#000000` 20% | Overlay tombol di atas foto |

Proporsi yang benar: **±70% krem/putih, ±25% tinta, ±5% vermilion.** Jangan pernah menjadikan vermilion sebagai latar blok besar.

### 2.2 Tipografi

| Peran | Font | Ukuran / bobot / tracking |
|---|---|---|
| H1 layar | Manrope | 34 px / 800 / -1.2 (mobile 28–30) |
| H2 section | Manrope | 22 px / 800 / -0.6 |
| H3 kartu | Manrope | 16 px / 800 / -0.3 |
| Judul kartu event | Manrope | 14 px / 700 / -0.2 |
| Body | DM Sans | 14 px / 400 / line-height 1.6 |
| Body muted | DM Sans | 13 px / 400 / 1.55 |
| Label mikro (eyebrow) | DM Sans | 10.5 px / 700 / +1.2, uppercase |
| Label nav bawah | DM Sans | 10 px / 600–800 |

Aturan: **tidak ada serif**, tidak ada huruf miring dekoratif, tidak ada teks all-caps panjang. Huruf besar hanya untuk eyebrow, badge, dan label status.

### 2.3 Radius

| Token | Nilai | Dipakai |
|---|---|---|
| `xs` | 3 px | checkbox |
| `sm` | 8 px | tombol, input, chip kategori, badge kecil |
| `md` | 12 px | kartu event, hero banner, kartu tiket |
| `lg` | 14 px | panel, payment option |
| `xl` | 20 px | info card detail event, stat card |
| `2xl` | 28 px | kartu profil, empty state besar |
| `3xl` | 32 px | kotak ikon empty state |
| `pill` | 999 px | HANYA badge status bulat |

**Penting:** tombol dan chip **tidak pill**. Ini yang membedakan EventKuy dari UI generik.

### 2.4 Bayangan & garis

- Kartu: **border 1 px `#E3DCCF`**, shadow `0 1px 2px rgba(22,19,16,0.04)`.
- Tombol: **tanpa shadow, tanpa gradien**.
- Pemisah: garis 1 px `#E3DCCF`.
- Tidak ada glow, tidak ada neumorphism, tidak ada glassmorphism — pengecualian: 3 tombol bulat di atas foto hero Detail Event, dan garis scan lavender di layar Scan QR.

### 2.5 Spacing & layout

- Grid 8 px. Jarak antar blok 20–32 px.
- Padding halaman: **18 px** (HP), 28 px (tablet), 32 px (desktop).
- Lebar konten maksimum: **1200 px**, selalu di tengah.
- Target sentuh minimum **48 × 48 px**.
- Bottom nav: tinggi **78 px**, border atas 1 px, 5 item.
- Input: tinggi ±52 px, padding 16 × 15, radius 8.

---

## 3. Master Prompt (tempel sekali di awal project)

```text
EVENTKUY — GLOBAL DESIGN SYSTEM (apply to every screen)

Product: EventKuy, an Indonesian event-discovery and e-ticketing app for concerts, seminars, workshops and sports. Android mobile app, 390 x 844 dp.

Art direction: "printed event programme". Warm paper, near-black ink, one vermilion accent, hairline rules instead of shadows. Editorial, calm, confident — like a well-printed arts-festival programme, not a generic SaaS dashboard, not a fintech app.

COLORS
- Canvas / page background: #F4F1E8 (warm cream paper)
- Card surface: #FFFFFF
- Input fill: #FBF8F1
- Ink / primary text: #161310
- Muted text: #6D665B
- Faint text: #736C60
- Hairline border: #E3DCCF, always 1 px
- Vermilion accent: #C63C14
- Deep vermilion: #8F2A0D
- Soft vermilion tint: #FAE7DF
- Success: #1B7A5B on #E7F3EE
- Danger: #B3261E on #FBEAE7
- Warning: #8A5A0B on #FBF0DC
- Neutral panel: #F8F8FB
- Chip grey: #F0F0F5
- Segmented-control track: #EEEFF5

TYPOGRAPHY (Google Fonts)
- Headings: Manrope ExtraBold 800, tight tracking: -1.2 px on 34 px, -0.6 px on 22 px, -0.3 px on 16 px.
- Body and UI: DM Sans 400/500/700.
- H1 34/38, H2 22/26, H3 16/20, body 14/22, small 13/20, micro label 10.5 uppercase with 1.2 letter-spacing.
- Never use a serif. Never use long all-caps text.

SHAPE
- Cards 12 px radius; panels 20–28 px; fields and buttons 8 px; category chips 8 px; search bar 18 px.
- Every card has a 1 px #E3DCCF border and a barely visible shadow: 0 1 px 2 px rgba(22,19,16,0.04).
- Primary button: solid #161310, white label, height 48 (main CTA 52–56), radius 8, no gradient, no shadow, no glow.
- Secondary button: white, 1 px #E3DCCF border, ink label, height 48, radius 8.
- Inputs: filled #FBF8F1, 1 px #E3DCCF border, radius 8, 15 px vertical padding; focused border becomes ink at 1.4 px.
- Icon buttons: 40 px visual circle inside a 48 x 48 hit area.

LAYOUT
- Page padding 18 px mobile, 28 px tablet, 32 px desktop. Max content width 1200 px, centered.
- 8 px spacing grid. Generous vertical rhythm: 20–32 px between blocks.
- Bottom navigation: 78 px white bar, 1 px top border, 5 items, 22 px icon + 10 px label. Active = ink with filled icon; inactive = #6D665B.
- Status bar sits on the cream canvas; no colored status bar.

IMAGERY
- Bold typographic event posters and warm, high-contrast concert/workshop photography. Poster fills the card and is clipped by the card radius.
- No collage, no stock-photo grids, no abstract 3D blobs.

ICONS
- Material Symbols Rounded, 20–22 px, weight 300–400. Sparse and functional.

HARD RULES
- No purple, no blue, no teal gradients. The only exception is the legacy lavender #8B8FF5 scan line on the dark Scan QR screen.
- No glassmorphism, except three translucent circular buttons over the event hero photo and the circular controls on the dark Scan QR screen.
- No oversized pill buttons, no floating blobs, no huge rounded-corner cards with centered icons.
- No emoji in UI chrome.
- Vermilion is an accent, never a large background block.
- Keep AA contrast: ink on cream, white on ink.

OUTPUT
- A clean, production-ready mobile screen. Realistic Indonesian copy, correct hierarchy, aligned to an 8 px grid. No annotations, no lorem ipsum.
```

---

## 4. Prompt per layar

Setiap prompt sudah memuat **Style lock** satu baris. Tempel apa adanya.

### 4.1 Splash

```text
STYLE LOCK: EventKuy design system — ink #161310, vermilion #C63C14, Manrope ExtraBold headings, DM Sans body, 1 px #E3DCCF borders, 8 px button radius, no gradients, no shadows.

Create a mobile splash screen for "EventKuy", 390 x 844 dp, Android.

Full-bleed background: solid ink #161310. No image, no gradient, no texture.
Two thin decorative rings sit partially off-screen: a 520 px circle outlined 1 px white at 9% opacity, positioned so only its lower-left arc shows at the top-right; and a 470 px circle outlined 1 px white at 14% opacity, positioned so only its upper-right arc shows at the bottom-left.

Centered composition:
- The EventKuy logo mark: a 52 x 52 rounded square with a translucent white 16% fill and a 1 px white 28% border, radius 15, rotated -3 degrees, containing three white rounded equalizer bars of heights 17, 31 and 23 px, width 7.6 px, aligned to the bottom with 10 px padding.
- Wordmark "EVENTKUY" to the right of the mark, Manrope ExtraBold 36 px, white, letter-spacing -1.4. The gap between mark and wordmark is 17 px.
- 26 px below the logo: "TEMUKAN • IKUTI • HADIRI" in DM Sans 10 px, weight 700, letter-spacing 2.8, white at 72% opacity.

Bottom center, 28 px above the screen edge:
"Versi 1.0.0 • Mobile Event Ticketing" in DM Sans 10 px, white at 45% opacity, letter-spacing 0.5.

The static frame should feel calm and premium. No spinner, no buttons, no loading text.
```

### 4.2 Login

```text
STYLE LOCK: EventKuy design system — cream #F4F1E8, ink #161310, vermilion #C63C14, Manrope ExtraBold headings, DM Sans body, 1 px #E3DCCF borders, 8 px button radius, no gradients, no shadows.

Create the Login screen for "EventKuy", 390 x 844 dp, Android. White page background #FFFFFF. Horizontal padding 22 px, content max width 470, top padding 32.

Top: EventKuy logo mark 34 x 34 + wordmark "EVENTKUY" Manrope ExtraBold 19 px ink.
44 px gap.

H1 "Selamat Datang Kembali", Manrope ExtraBold 32 px, ink, letter-spacing -1.1.
8 px gap. Subtitle "Masuk dan temukan pengalaman seru yang sudah menantimu.", DM Sans 13.5 px, #6D665B, line-height 1.6.
28 px gap.

Form, all labels DM Sans 12.5 px weight 700 ink, 8 px below label:
1. Label "Email" → input hint "nama@email.com" with a small @ icon on the left.
2. Label "Password" → input hint "Minimal 8 karakter" with a lock icon on the left and an eye-off icon on the right.
Input style: fill #FBF8F1, 1 px #E3DCCF border, radius 8, height 52, hint 13.5 px #736C60, icon 20 px #6D665B.
16 px between fields.

8 px gap. A row: a checkbox inside a 48 px hit area (6 px radius, vermilion #C63C14 fill when checked, 1.4 px #E3DCCF border when unchecked) + "Ingat saya" DM Sans 12.5 #6D665B, and right-aligned link "Lupa Password?" DM Sans 12.5 weight 700 #C63C14.

16 px gap. Primary button full width, 48 px height, radius 8, solid ink #161310, label "Masuk Sekarang" DM Sans 14 px weight 700 white.

26 px gap. Divider row: 1 px #E3DCCF lines on both sides and centered small text "Atau masuk dengan" DM Sans 11.5 px #8A8378.

18 px gap. Secondary button full width, 48 px, white, 1 px #E3DCCF border, radius 8: a 24 px Google "G" mark and label "Google" DM Sans 13 px weight 700 ink.

30 px gap. Centered footer: "Belum memiliki akun?" DM Sans 13 #6D665B + "Daftar Sekarang" DM Sans 13 weight 800 #C63C14.

No illustration, no background pattern, no social login other than Google.
```

**Varian desktop (1440 × 900):** panel kiri 5/11 berwarna ink penuh berisi logo on-dark, eyebrow "TEMUKAN • IKUTI • HADIRI", headline "Satu tempat untuk setiap momen yang berarti." Manrope 46 px putih, body 15 px putih 72%, dan kartu preview event kecil; panel kanan 6/11 putih dengan form yang sama, max 470, di tengah.

### 4.3 Register

```text
STYLE LOCK: EventKuy design system — cream #F4F1E8, ink #161310, vermilion #C63C14, Manrope ExtraBold headings, DM Sans body, 1 px #E3DCCF borders, 8 px button radius, no gradients, no shadows.

Create the Register screen for "EventKuy", 390 x 844 dp, Android. White page, padding 22 px, content max 470, top 32.

Logo mark 34 + wordmark "EVENTKUY" 19 px.
36 px gap.
H1 "Mulai Petualanganmu", Manrope ExtraBold 32 px, ink, tracking -1.1.
8 px gap. Subtitle "Buat akunmu dan jangan lewatkan momen terbaik di kotamu.", DM Sans 13.5 #6D665B, line-height 1.6.
26 px gap.

Four fields, same input style as login (fill #FBF8F1, 1 px border, radius 8, height 52):
- "Nama lengkap" → hint "Masukkan nama kamu", person icon.
- "Email" → hint "nama@email.com", @ icon.
- "Password" → hint "Minimal 8 karakter", lock icon, eye toggle.
- "Konfirmasi password" → hint "Ulangi password", lock-reset icon.
16 px between fields.

8 px gap. A checkbox row: a checkbox inside a 48 px hit area (6 px radius, vermilion fill when checked) + rich text "Saya setuju Syarat & Ketentuan serta Kebijakan Privasi" 12 px #6D665B, with the two link phrases in #C63C14, weight 600, underlined.

18 px gap. Primary button full width 48 px, solid ink, radius 8, "Daftar Sekarang" white DM Sans 14 weight 700.

26 px gap. Footer centered: "Sudah punya akun? Masuk" — "Masuk" in #C63C14 weight 800.

No password-strength meter, no illustration.
```

### 4.4 Beranda (layar utama)

```text
STYLE LOCK: EventKuy design system — cream #F4F1E8, ink #161310, vermilion #C63C14, Manrope ExtraBold headings, DM Sans body, 1 px #E3DCCF borders, 8 px button radius, no gradients, no shadows.

Create the Home screen of "EventKuy", 390 x 844 dp, Android, on a cream #F4F1E8 canvas. Padding 18 px, vertical 20 px. The screen scrolls.

TOP BAR (height 48):
- Left: small pin icon 15 px #6D665B, then "Semua Kota" Manrope ExtraBold 15 px ink, then a chevron-down 18 px #6D665B.
- Right: bell icon 22 px ink inside 48 px hit area, then a 40 px ink circle avatar with white initial "A".
28 px gap.

GREETING:
- "Hai, Ata!" DM Sans 15 px weight 500 #6D665B.
- 6 px gap. "Mau seru-seruan di mana hari ini?" Manrope ExtraBold 28 px ink, letter-spacing -1.0, line-height 1.2, max 2 lines.
24 px gap.

SEARCH BAR (58 px tall):
White, radius 18, 1 px #E3DCCF border, soft shadow 0 8px 28px rgba(30,25,70,0.04). Left search icon 21 px #6D665B, hint "Cari event, kategori, atau lokasi..." 13.5 px #736C60. Right: 40 px ink rounded square (radius 12) with white sliders icon.
32 px gap.

HERO CAROUSEL (400 px tall):
A white card, radius 12, 1 px #E3DCCF border. It is split vertically, NOT text over photo.
- Top 62%: event poster photo, full bleed, clipped by the card radius. Show a bold typographic poster for "UI/UX Design Workshop".
- Bottom 38%: white info block, padding 16. Eyebrow "WORKSHOP · 5 JUL 2025" DM Sans 10.5 px weight 700 letter-spacing 1.1 #8F2A0D. 8 px gap. Title "UI/UX Design Workshop" Manrope ExtraBold 24 px ink, max 2 lines. 8 px gap. Venue "GoWork Chubb Square" DM Sans 12.5 #6D665B.
16 px gap. Centered pagination dots: one active 20 x 8 px vermilion bar, four 8 x 8 px #E3DCCF dots.
32 px gap.

CATEGORY TABS (48 px row, horizontally scrollable, no boxes):
"Semua" (active), "Konser", "Seminar", "Workshop", "Olahraga". Active: Manrope 13 px weight 800 ink with a 22 x 2 px vermilion underline 7 px below. Inactive: Manrope 13 px weight 600 #6D665B. 22 px gap between items.
36 px gap.

SECTION HEADER:
- "Event Terdekat Untukmu" Manrope ExtraBold 20 px ink.
- 2 px gap. "Pilihan event spesial di sekitarmu." DM Sans 13 px #6D665B.
- Right: "Lihat Semua" DM Sans 13 px weight 700 #C63C14 + arrow 16 px.
20 px gap.

EVENT GRID: 2 columns, 16 px gutter. Each card:
- White, radius 12, 1 px border.
- Top 58%: poster image, clipped. Overlay top-left: white 92% badge, radius 8, text "WORKSHOP" 9 px weight 800 letter-spacing 0.7 #8F2A0D. Top-right: 36 px white circle with ink heart outline.
- Bottom 42%: padding 14 x 11. Date "5 JUL 2025" 10 px weight 800 letter-spacing 0.8 #6D665B. Title 14 px Manrope 700 ink, 2 lines max. Location row with a 13 px vermilion pin: "Jakarta Pusat · GoWork Chubb Square" 10.5 px #6D665B. Price "Rp 200.000" 14 px weight 800 #8F2A0D + "/orang" 9.5 px #6D665B.

Show 4 cards: "UI/UX Design Workshop", "Sound of Tomorrow", "Future of Technology", "Jakarta Running Festival". Bottom of the screen has the fixed navigation bar.

BOTTOM NAV (78 px, white, 1 px top border):
5 items — Beranda (active), Jelajahi, Tiket, Favorit, Profil. Active: filled home icon 22 px ink + 10 px weight 800 ink label. Inactive: outline icon 22 px #6D665B + 10 px weight 600 #6D665B. Optional small red count badge on Tiket and Favorit.
```

### 4.5 Jelajahi

```text
STYLE LOCK: EventKuy design system — cream #F4F1E8, ink #161310, vermilion #C63C14, Manrope ExtraBold headings, DM Sans body, 1 px #E3DCCF borders, 8 px button radius, no gradients, no shadows.

Create the Explore screen of "EventKuy", 390 x 844 dp, Android. Cream #F4F1E8 canvas, padding 18 px.

TOP: title "Jelajahi Event", Manrope ExtraBold 30 px ink, letter-spacing -1.2, top 20 px.
20 px gap. Search bar identical to Home: 58 px, white, radius 18, hint "Cari event, kategori, atau lokasi...", dark filter square on the right.
20 px gap.

CATEGORY CHIPS (48 px row, horizontally scrollable):
Rectangular chips, radius 8, height 40, padding 14 x 8, 1 px border.
Active: solid ink background, white label, ink border.
Inactive: white background, ink label, #E3DCCF border.
Labels: "Semua" (active), "Konser", "Seminar", "Workshop", "Olahraga". DM Sans 12.5 px weight 700. 10 px gap.

22 px gap. QUICK FILTER ROW:
- Left: segmented control on a #EEEFF5 track, radius 14, 5 px inner padding. Three segments: "Semua", "Terpopuler", "Terdekat". Selected segment is a white rounded 10 px card with a soft shadow and ink 13 px weight 700 label; unselected labels #6D665B.
- Right: "24 event" DM Sans 13 px weight 700 ink.
20 px gap.

EVENT LIST — use horizontal cards, not a grid:
Each card 138 px tall, white, radius 12, 1 px border. Left 118 px poster, clipped. Top-left category badge (white 92%, radius 8, 9 px weight 800 #8F2A0D). Top-right 32 px white circle heart. Right content padding 14 x 12: date "12 JUL 2025" 10 px weight 800 #6D665B; title 14 px Manrope 700 ink up to 2 lines; location row with 13 px vermilion pin, 10.5 px #6D665B; price "Rp 750.000" 14 px weight 800 #8F2A0D + "/orang".
16 px between cards.

Show 5 cards: "Sound of Tomorrow", "We The Fest 2025", "Future of Technology", "UI/UX Design Workshop", "Jakarta Running Festival".
Fixed bottom navigation bar with 5 items, "Jelajahi" active.
```

### 4.6 Detail Event

```text
STYLE LOCK: EventKuy design system — cream #F4F1E8, ink #161310, vermilion #C63C14, Manrope ExtraBold headings, DM Sans body, 1 px #E3DCCF borders, 8 px button radius, no gradients, no shadows.

Create the Event Detail screen of "EventKuy", 390 x 844 dp, Android. White page.

HERO (44% of screen height, min 340):
Full-bleed event photo of a concert crowd. On top:
- Top-left: 40 px translucent black circle (white icon) with a back arrow, inside a 48 px hit area.
- Top-right: two 40 px translucent black circles — share icon and heart outline — with a 12 px gap.
- Bottom-right: small white pill "1 / 4" at 70% white.

CONTENT (padding 18 px, max width 860, centered):
25 px gap.
Row: category chip "KONSER" — #FAE7DF background, radius 9, text 10 px weight 800 letter-spacing 0.8 #C63C14. Right side: amber star 17 px, "4.9" 12.5 px weight 800 #8A5A0B, "(320 ulasan)" 11 px #6D665B.
18 px gap.
Title "Sound of Tomorrow", Manrope ExtraBold 35 px ink, letter-spacing -1.5, line-height 1.08, max 3 lines.
10 px gap. Tagline "Musik • Festival" 13 px #6D665B.
26 px gap.

INFO CARD 1 — date and time:
White, radius 20, 1 px border, padding 18. Left: 46 x 46 #FAE7DF rounded square (radius 14) with a 21 px vermilion calendar icon. 15 px gap. Column: micro label "TANGGAL & WAKTU" 10 px weight 800 letter-spacing 1.2 #6D665B; "Sabtu, 12 Juli 2025" 15 px weight 800 ink; "15:00 - 23:00 WIB" 12.5 px #6D665B.
12 px gap.

INFO CARD 2 — location:
Same structure with a pin icon. "LOKASI" / "Istora Senayan" / "Jl. Pintu Satu Senayan No. 1, Jakarta Pusat" — the full address must wrap to multiple lines.

26 px gap. ORGANIZER CARD:
Background #F8F8FB, radius 20, padding 18. 48 x 48 ink rounded square (radius 14) with white initial "E". Name "EventKuy Official" 15 px weight 800 ink, micro label "PENYELENGGARA" above it. Right: small #E7F3EE badge with a green verified icon and "Terverifikasi" 9 px weight 800 #1B7A5B.

30 px gap. "Tentang Acara" Manrope ExtraBold 21 px ink.
12 px gap. Two paragraphs of description, DM Sans 14.5 px #6D665B, line-height 1.7.
22 px gap. Tag chips: "#Musik", "#Festival", "#Jakarta" — #F0F0F5 background, radius 12, 12 px weight 600 #6D665B, padding 14 x 8.

STICKY BOTTOM BAR (white, top shadow, padding 20 x 16 + safe area):
Left column: "Harga Tiket" 11 px #6D665B; "Rp 750.000" Manrope ExtraBold 22 px #8F2A0D; "Sisa 42 tiket" 10.5 px weight 700 #6D665B.
Right: primary button, 56 px tall, solid ink, radius 8, label "Daftar & Beli Tiket" white 14 px weight 700. The button takes the remaining width.

No map, no "directions" button, no review list.
```

### 4.7 Checkout

```text
STYLE LOCK: EventKuy design system — cream #F4F1E8, ink #161310, vermilion #C63C14, Manrope ExtraBold headings, DM Sans body, 1 px #E3DCCF borders, 8 px button radius, no gradients, no shadows.

Create the Checkout screen of "EventKuy", 390 x 844 dp, Android. Cream #F4F1E8 canvas.

TOP BAR (70 px tall, white, 1 px #E3DCCF bottom border, padding 18):
- Left: 48 px circular back button, white, 1 px #E3DCCF border, ink arrow.
- Center: EventKuy logo mark 26 px + wordmark "EVENTKUY" 15 px Manrope 800.
- Right: a 42 px empty spacer so the logo stays optically centered.

30 px below the bar, centered title "Checkout & Pembayaran" Manrope ExtraBold 28 px ink, letter-spacing -1.1.
26 px below the title, STEP INDICATOR (centered, max width 480):
- Step 1: 28 px green #1B7A5B circle with a white check, label "Pilih" 9 px weight 600 green.
- Connector: dashed 1 px #E3DCCF line, flexible width.
- Step 2: 28 px vermilion circle with white "2", label "Bayar" 9 px weight 600 vermilion.
- Dashed connector.
- Step 3: 28 px white circle, 1 px #E3DCCF border, "3" #736C60, label "E-Tiket" 9 px weight 600 #736C60.
26 px gap.

EVENT SUMMARY CARD:
White, radius 12, 1 px border, padding 12. 64 x 64 poster thumbnail radius 10 on the left. Right: category "KONSER" 9 px weight 800 #8F2A0D; title "Sound of Tomorrow" 14 px weight 800 ink; "12 Jul 2025 • 1x Regular Pass" 11.5 px #6D665B.

16 px gap. QUANTITY CARD:
White, radius 16, 1 px border, padding 16. Row: "Jumlah Tiket" 13.5 px weight 700 ink and "Sisa 42 tiket" 10.5 px #6D665B. Right: 36 px outline circle minus, "1" Manrope 16 px weight 800, 36 px ink circle plus (white icon).

16 px gap. FORM CARD "Informasi Pemesan":
Three fields, same input style: "Nama Lengkap" hint "Nama sesuai identitas"; "Email Konfirmasi Tiket" hint "nama@email.com"; "Nomor WhatsApp / HP" hint "08xx xxxx xxxx".

16 px gap. "Pilih Metode Pembayaran" Manrope 16 px weight 800.

Three payment radio-cards, 72 px tall, radius 14, 10 px gap:
- "GoPay" / "Saldo & QRIS instan" — selected: 2 px vermilion border, #FBFAFF fill, vermilion check circle on the right.
- "Virtual Account" / "BCA • BNI • Mandiri".
- "Kartu Kredit / Debit" / "Visa • Mastercard".
Each has a 38 x 38 ink rounded square (radius 11) with a white initial.

16 px gap. VOUCHER CARD:
Label "Voucher Promo" 13 px weight 700. Row: input hint "Punya voucher? Cth: EVENTKUY" + 48 px ink "Pakai" button, radius 8.

16 px gap. SUMMARY CARD "Ringkasan Pesanan":
Rows 13 px: "Harga Tiket (1x)" → "Rp 750.000"; "Biaya Layanan (1x)" → "Rp 2.500"; "Diskon Voucher" → "-Rp 25.000" in green. Divider 1 px. "Total Pembayaran" 14 px weight 800 ink → "Rp 727.500" Manrope 18 px weight 800 #8F2A0D.
Bottom: lock icon 13 px + "Pembayaran 100% aman & terenkripsi" 10.5 px #6D665B.

STICKY BOTTOM CTA: full-width 56 px ink button, radius 8, label "Bayar Sekarang • Rp 727.500" white 14 px weight 700.

Desktop variant at 1440 x 900: two columns, left 66% form and payment, right 34% summary card. Two-column layout starts at 1024 px wide, max content width 1120, title 34 px; below 1024 the summary stacks and the CTA becomes a sticky bottom bar.
```

### 4.8 Tiket Saya

```text
STYLE LOCK: EventKuy design system — cream #F4F1E8, ink #161310, vermilion #C63C14, Manrope ExtraBold headings, DM Sans body, 1 px #E3DCCF borders, 8 px button radius, no gradients (except the ink ticket header), no shadows.

Create the "My Tickets" screen of "EventKuy", 390 x 844 dp, Android. Cream #F4F1E8 canvas, padding 18 px.

Title "Tiket & Pass Saya", Manrope ExtraBold 30 px ink, tracking -1.2, top 20.
24 px gap. Segmented filter on a #EEEFF5 track, radius 14, 5 px padding: "Semua 3" (selected, white card radius 10, ink label), "Aktif 2", "Selesai 1". DM Sans 12 px weight 700.
24 px gap.

ONE E-TICKET CARD, width full, white, radius 12, 1 px border, clipped. This is a boarding-pass layout:

HEADER (ink #161310, padding 24, min height 190):
- Row: small white EventKuy mark 25 px + "EVENTKUY" Manrope 13 px weight 800 white; right: outlined status badge, 1 px white 45% border, radius 4, text "TIKET AKTIF" 8 px weight 800 letter-spacing 0.8 white.
- 30 px gap. Event title "Sound of Tomorrow" Manrope ExtraBold 21 px white, max 2 lines.
- 10 px gap. Calendar icon 13 px white 70% + "Sabtu, 12 Juli 2025 · Istora Senayan" 11 px white 72%.

PERFORATION (22 px tall, white background):
Two 22 px circular cutouts in the page cream color at the left and right edges, and a dashed #E3DCCF line between them (7 px dash, 6 px gap).

BODY (padding 24 x 15):
- Centered 128 x 128 QR code in ink on white.
- 12 px gap. Micro label "TICKET ID" 9 px weight 700 letter-spacing 1.2 #6D665B.
- 3 px gap. "EVK-8F2K9Q" Manrope 13 px weight 800 ink.
- 17 px gap. A full-width #FAE7DF strip, radius 12, 12 px padding: QR icon 18 px + "Tunjukkan QR ini ke petugas" 12 px weight 700 #C63C14, centered.
- 20 px gap. Divider 1 px #E3DCCF.
- Row: left column micro label "PEMILIK TIKET" 8 px weight 700 letter-spacing 1.1 #6D665B + "Athaillah Muhammad" 12 px weight 800 ink. Right: text button with download icon 15 px + "Unduh PDF" 10 px weight 700 #C63C14.

Show a second card below, cropped by the viewport, with a green "SUDAH CHECK-IN" header badge.

BOTTOM NAV with "Tiket" active.
```

### 4.9 Profil

```text
STYLE LOCK: EventKuy design system — cream #F4F1E8, ink #161310, vermilion #C63C14, Manrope ExtraBold headings, DM Sans body, 1 px #E3DCCF borders, 8 px button radius, no gradients (except the solid ink profile card), no shadows.

Create the Profile screen of "EventKuy", 390 x 844 dp, Android. Cream #F4F1E8 canvas, padding 18 px, content max 860 centered.

HEADER ROW: title "Profil Saya" Manrope ExtraBold 30 px ink, tracking -1.2; right: 48 px white circle button with 1 px border and a settings icon 22 px ink.
28 px gap.

PROFILE CARD (solid ink #161310, radius 28, padding 32, centered):
- 90 px avatar circle with a 4 px white 30% ring; avatar is a vermilion circle with white initial "A" 34 px Manrope 800. A 30 px white circle camera button overlaps the bottom-right of the avatar.
- 20 px gap. Name "Athaillah Muhammad" Manrope ExtraBold 24 px white, centered.
- 4 px gap. Email "athaillah1af@gmail.com" DM Sans 14 px white 70%.
- 20 px gap. Pill badge: white 12% background, 1 px white 15% border, radius 20; sparkle icon 14 px #FFF0A4 + "Member EventKuy" 11 px weight 800 #FFF0A4.
20 px gap.

STATS ROW (3 equal cards, 12 px gap):
White, radius 20, 1 px border, padding 20 x 8, centered. Vermilion icon 22 px, 8 px gap, value Manrope ExtraBold 22 px ink, 2 px gap, label 10.5 px #6D665B.
Values: "3" Tiket Saya (ticket icon), "12" Favorit (heart icon), "1" Check-in (QR icon).
32 px gap.

MENU GROUP "AKUN & AKTIVITAS":
Group label 12 px weight 800 letter-spacing 1.2 #6D665B, 10 px gap.
A white card radius 16, 1 px border. Rows 56 px: 36 px #FAE7DF rounded square (radius 10) with a vermilion icon 18 px, title DM Sans 13.5 px weight 600 ink, right chevron 18 px #736C60.
Rows: "Edit Informasi Profil", "Riwayat Transaksi", "Hapus Akun".

16 px gap. MENU GROUP "BANTUAN":
Rows: "Pusat Bantuan & FAQ", "Kebijakan Privasi", "Syarat & Ketentuan".

24 px gap. LOGOUT BUTTON: full width 56 px, #FBEAE7 background, 1 px #FFD7DC border, radius 16, logout icon 20 px + "Keluar dari Akun" 14 px weight 700 #B3261E.

BOTTOM NAV with "Profil" active.
```

### 4.10 Dashboard Organizer

```text
STYLE LOCK: EventKuy design system — cream #F4F1E8, ink #161310, vermilion #C63C14, Manrope ExtraBold headings, DM Sans body, 1 px #E3DCCF borders, 8 px button radius, no gradients, no shadows.

Create the Organizer Dashboard of "EventKuy", 390 x 844 dp, Android. Cream #F4F1E8 canvas, padding 20 px, content max 860.

TOP BAR: small EventKuy logo mark 24 + "EVENTKUY" 14.5 px Manrope 800; right: 34 px circle avatar #FAE7DF with vermilion initial "A".
18 px gap.
Title "Dashboard Event Organizer" 20 px weight 800 ink, tracking -0.4.
6 px gap. "Kelola event yang kamu selenggarakan." 12.5 px #6D665B.
18 px gap.

STATS ROW (3 white cards, radius 14, 1 px border, padding 14 vertical x 8 horizontal), centered content:
Each card, top to bottom: a 31 px tinted circle (icon 17 px; vermilion #C63C14 at 12% for "Total Peserta", green #1B7A5B at 12% for "Check-in", amber #8A5A0B at 12% for "Tiket Terjual"), 8 px gap, value Manrope ExtraBold 16 px ink, 2 px gap, label DM Sans 10.5 px #6D665B.
Labels: "Total Peserta" (128), "Check-in" (96), "Tiket Terjual" (128).
22 px gap.

"Event Saya (2)" 15.5 px weight 800 ink, right link "Buat Event Baru" 12.5 px weight 700 #C63C14 with a plus icon.
10 px gap.

Two event rows, white, radius 14, 1 px border, padding 12, 10 px gap:
64 x 64 poster radius 12, title 14 px weight 700 ink, "12 Jul 2025 • Istora Senayan" 11.5 px #6D665B, status badge 9 px weight 800:
- "Akan Datang" #C63C14 on #FAE7DF
- "Hari Ini" #1B7A5B on #E7F3EE
Right chevron 20 px.

12 px gap. "Kelola Event" 15.5 px weight 800 ink.
10 px gap. A white card radius 14 with three rows 56 px: "Peserta" / "Lihat & kelola data peserta", "Tiket" / "Kelola tiket & kuota", "Laporan" / "Lihat ringkasan event". Each has a 36 px #FAE7DF icon square and a chevron.

BOTTOM NAV ORGANIZER (84 px, white, 1 px top border): only 3 slots — Beranda (active), a 54 x 54 vermilion rounded square (radius 16) with a white QR icon centered and "Scan QR" label, and Profil.
```

### 4.11 Scan QR

```text
STYLE LOCK: EventKuy design system, dark variant — background #0B0D14, panels #151925 and #181C28, white typography, vermilion #C63C14 accent, legacy lavender #8B8FF5 for the scan line, Manrope ExtraBold headings, DM Sans body, no gradients except the thin scan line.

Create the QR Check-in screen of "EventKuy", 390 x 844 dp, Android. Dark, full-screen check-in tool for organizers. There is no bottom navigation.

BACKGROUND: solid #0B0D14, edge to edge. The screen is not covered by a dim overlay.

LAYOUT: padding 20 px left and right, 10 px top, 20 px bottom.

TOP BAR (40 px tall):
- Left: a 40 px circle, white 8% fill, white back-arrow icon 20 px, inside a 48 px hit area.
- Right: the same 40 px circle with a white flashlight icon.
No title or pill in the top bar.

Title "Scan QR Code" centered below the bar, Manrope ExtraBold 22 px white, letter-spacing -0.3.
8 px gap. "Arahkan kamera ke kode QR peserta untuk melakukan check-in." DM Sans 13 px white at 54%, centered, line-height 1.5, horizontal inset 28.

SCANNER (centered, 260 x 260, radius 24, 34 px below the subtitle):
- Filled #151925, showing either a live camera preview or the placeholder "Kamera nonaktif" with a 34 px white-38 camera-off icon.
- Four white corner brackets, 4 px thick, 30 px long, rounded ends, 20 px corner radius.
- A 2.5 px horizontal scan line near the top third: transparent at the edges, solid #8B8FF5 in the middle, with a soft #8B8FF5 glow at 60% opacity. This lavender is intentional legacy; do not recolor it vermilion.
- While processing: a black 55% overlay with a 28 px white spinner and "Memproses check-in…" 12 px white.

12 px below the frame: "Posisikan QR di dalam kotak" DM Sans 11.5 px white at 40%, centered.
2 px gap. A text button with a 17 px keyboard icon and "Masukkan Kode Manual" DM Sans 12 px weight 700, color #B9B5FF.

BOTTOM STATUS CARD (full width, 20 px above the safe area, #181C28, radius 16, 1 px white 6% border, padding 14):
- Left: 44 px rounded square, radius 12, 16% tint. Neutral state uses vermilion tint with a #9B94FF QR icon; success state uses green tint #1B7A5B with a green verified icon.
- 12 px gap. Right column: title DM Sans 13 px weight 700 white, max 1 line. Neutral state: "Mode Petugas". Success state: the event title or "Check-in berhasil".
- 3 px gap. Subtitle DM Sans 11.5 px white at 54%, max 2 lines. Neutral state: "Masuk dengan akun organizer pemilik event. Setiap check-in tersimpan ke Supabase." Success state: "<ticket code> · tercatat".

The scan frame is the hero of the screen. No tabs, no white sheet, no bottom navigation.
```

### 4.12 Dialog Sukses Pembayaran

```text
STYLE LOCK: EventKuy design system — white surface, ink #161310, success #1B7A5B on #E7F3EE, vermilion #C63C14, Manrope ExtraBold, DM Sans, radius 28, no gradients.

Create a modal success dialog over a dimmed EventKuy Checkout screen, 390 x 844 dp.

Dialog: white, radius 28, padding 28, max width 360, centered.
- 72 px circle #E7F3EE with a 34 px #1B7A5B check icon.
- 22 px gap. Eyebrow "PEMBAYARAN TERKONFIRMASI" DM Sans 9 px weight 800, letter-spacing 1.4, #1B7A5B, centered.
- 9 px gap. Title "Pembayaran Berhasil!" Manrope ExtraBold 25 px ink, tracking -0.8, centered.
- 8 px gap. Body "E-tiket untuk Sound of Tomorrow sudah diterbitkan. Buka menu Tiket Saya untuk melihatnya." DM Sans 13 px #6D665B, centered, line-height 1.65.
- 14 px gap. A soft amber strip #FBF0DC, radius 12, 11 px padding: info icon 18 px + "Mode simulasi: tidak ada dana yang ditarik." 11 px weight 700 #8A5A0B, left-aligned.
- 20 px gap. A #FAE7DF panel, radius 14, padding 15: a 38 px white rounded square (radius 11) with a vermilion ticket icon, then "TICKET ID" 8 px weight 800 letter-spacing 1.1 #C63C14 and the code "EVK-8F2K9Q" 11.5 px weight 800 ink.
- 20 px gap. Primary button 52 px ink, radius 8, "Lihat Tiket Saya" white 14 px weight 700 with a right arrow.

Also show the pending variant in a second frame: eyebrow "MENUNGGU PEMBAYARAN" in amber #8A5A0B, title "Pesanan Dibuat", body "Pesanan tiket untuk Sound of Tomorrow sudah dibuat. E-tiket aktif otomatis setelah pembayaran dikonfirmasi." The rest is identical.

Dialog cannot be dismissed by tapping outside.
```

### 4.13 Favorit (varian singkat)

```text
STYLE LOCK: EventKuy design system — cream #F4F1E8, ink #161310, vermilion #C63C14, Manrope ExtraBold headings, DM Sans body, 1 px #E3DCCF borders, 8 px button radius, no gradients, no shadows.

Create the Favorites screen of "EventKuy", 390 x 844 dp, Android. Cream canvas, padding 18 px.
Title "Event Tersimpan" Manrope ExtraBold 30 px ink, tracking -1.2; right 48 px white circle back button.
16 px gap. Row: "12 Event Disimpan" DM Sans 14 px weight 700 ink; right "Hapus Semua" 13 px weight 700 #B3261E.
20 px gap. Two-column grid of the same EventGridCard used on Home.
Bottom nav with "Favorit" active.
Empty variant: 120 px #FAE7DF rounded square (radius 40) with a 50 px vermilion heart icon, "Belum Ada Favorit" Manrope 24 px 800, "Simpan event yang kamu sukai agar tidak ketinggalan informasi terbarunya." 14 px #6D665B, and an ink button "Jelajahi Event".
```

---

## 5. Spesifikasi komponen kunci

| Komponen | Ukuran & gaya | Catatan |
|---|---|---|
| **Logo mark** | Kotak radius 29% sisi, rotasi -3°, 3 bar putih (11/34, 20/34, 15/34 tinggi). Di latar terang: vermilion `#C63C14`. Di latar gelap: putih 16% + border putih 28% | Ganti dengan aset asli saat ekspor |
| **Wordmark** | Manrope 800, tracking -4% dari ukuran font | Selalu huruf besar |
| **AppSearchBar** | 58 px, putih, radius 18, border 1 px, shadow 0 8 28 rgba(30,25,70,.04) | Tombol filter 40 px ink persegi radius 12 |
| **CategoryChip** | Tinggi 40–48, radius 8, padding 14 x 8 | Aktif = ink penuh, bukan vermilion |
| **CategoryIconItem** | Teks + underline 22 x 2 px | Hanya di Beranda |
| **EventGridCard** | Radius 12; aspect 0.60 mobile / 0.82 tablet / 0.90 desktop; poster fills the top area, info block content-sized; padding 14 x 11 | Badge kategori putih 92% |
| **EventCard** | Tinggi 138, foto 118 kiri | Untuk list di HP |
| **HeroBanner** | Radius 12, tinggi 400 (mobile) | Foto dan teks **tidak** bertumpuk |
| **TicketItem** | Header ink, perforasi, QR 128, radius 12 | Cutout 22 px di kiri-kanan |
| **CustomButton** | Tinggi 48 (CTA 52–56), radius 8, ink penuh | Tanpa gradien, tanpa shadow |
| **PaymentOption** | Tinggi min 72, radius 14, avatar 38 px ink | Terpilih = border 2 px vermilion |
| **StatCard** | Radius 20, padding 20 x 8, ikon vermilion 22 | 3 sejajar |
| **EmptyState** | Kotak ikon 96–120 px, radius 32–40, isi `#FAE7DF` | Ikon vermilion 42–50 px |
| **ErrorState** | Sama + tombol "Coba Lagi" 52 px | Jangan pakai ilustrasi berbeda |
| **SnackBar** | Ink, radius 8, teks putih 13 px, floating | Sukses boleh hijau, error merah |
| **Badge angka** | Lingkaran merah, teks putih 9 px, maks "9+" | Hanya bila ada data nyata |

---

## 6. State yang wajib digambar

Setiap layar data punya 4 state. Untuk ekspor Stitch, buat minimal **Beranda** dan **Tiket Saya** dalam 4 state:

| State | Tampilan |
|---|---|
| **Loading** | Spinner vermilion 3 px di tengah, latar canvas, tanpa skeleton |
| **Terisi** | Konten normal |
| **Kosong** | Kotak ikon `#FAE7DF` + judul Manrope 24/800 + 1 kalimat saran + tombol ink |
| **Error** | Kotak ikon cloud-off + "Gagal Memuat …" + pesan + tombol "Coba Lagi" 52 px |

State kosong yang sudah ada di app:
- Beranda: "Event Tidak Ditemukan" / "Coba ubah kata kunci, kategori, atau kota." / "Reset Pencarian"
- Tiket: "Belum Ada Tiket" / "Jelajahi berbagai event menarik dan amankan tiket pertamamu sekarang juga!" / "Cari Event"
- Favorit: "Belum Ada Favorit" / tombol "Jelajahi Event"
- Notifikasi: "Belum Ada Notifikasi" / "Belum ada pengumuman untukmu saat ini." / "Tutup"

---

## 7. Varian responsif

Buat project terpisah agar Stitch tidak mencampur layout.

| Frame | Lebar | Perubahan |
|---|---|---|
| **Mobile** | 390 × 844 | Baseline. Bottom nav 78 px. Grid 2 kolom. Padding 18. |
| **Tablet** | 834 × 1112 | Rail kiri 96 px berlabel. Grid 3 kolom. Padding 28. Tanpa bottom nav. |
| **Desktop** | 1440 × 900 | Sidebar 240 px (logo, menu berlabel, badge, footer versi). Grid 4 kolom. Padding 32. Konten max 1200 di tengah. |

Perubahan desktop yang penting:
- **Login:** split 5/11 panel ink + 6/11 form.
- **Checkout:** 2 kolom (65% form, 35% ringkasan sticky).
- **Detail Event:** konten max 860, hero lebih tinggi (57% layar).
- **Profil:** konten max 860.
- **Dashboard Organizer:** konten max 860.

---

## 8. Larangan visual (agar tidak jadi "AI slop")

1. Jangan pakai gradien ungu/biru. Aksen tunggal hanya vermilion `#C63C14`; satu-satunya pengecualian adalah garis scan lavender `#8B8FF5` di layar Scan QR yang memang masih ada di app.
2. Jangan pakai glassmorphism, blur, atau glow — kecuali 3 tombol bundar di atas foto hero dan garis scan di layar Scan QR.
3. Jangan pakai sudut pil untuk tombol. Radius tombol **8 px**.
4. Jangan pakai shadow besar. Kedalaman dibentuk border 1 px.
5. Jangan pakai ilustrasi 3D, blob, atau karakter maskot.
6. Jangan taruh judul event di atas poster hero Beranda — poster dan teks punya bidang sendiri.
7. Jangan pakai ikon berwarna-warni per kategori. Ikon tetap ink/vermilion.
8. Jangan pakai emoji di UI chrome.
9. Jangan pakai copy generik seperti "Discover amazing events" — semua teks sudah ditentukan dalam bahasa Indonesia.
10. Jangan membuat kartu dengan ikon besar di tengah dan tiga baris teks — itu pola template yang sengaja dihindari.

---

## 9. Checklist QA setelah generate

- [ ] Latar halaman krem `#F4F1E8`, bukan abu-abu kebiruan.
- [ ] Semua kartu punya border 1 px `#E3DCCF`; tidak ada shadow tebal.
- [ ] Tombol utama hitam pekat, bukan vermilion, bukan gradien.
- [ ] Radius tombol 8 px; tidak ada tombol pil.
- [ ] Judul memakai Manrope ExtraBold dengan tracking rapat.
- [ ] Body memakai DM Sans, bukan Inter/Roboto.
- [ ] Vermilion hanya muncul di aksen kecil (harga, link, underline, badge).
- [ ] Hero Beranda terbagi dua bidang: foto di atas, teks di bawah.
- [ ] Tiket berbentuk boarding pass dengan perforasi dan cutout.
- [ ] Bottom nav 78 px dengan label 10 px.
- [ ] Semua teks Indonesia, tanpa lorem ipsum.
- [ ] Tidak ada elemen dekoratif yang tidak ada di app.

---

## 10. Peta kode → layar

| Layar | File sumber |
|---|---|
| Token warna/tipe/radius | `lib/core/theme.dart` |
| Breakpoint & grid | `lib/core/responsive.dart` |
| Splash | `lib/screens/splash/splash_screen.dart` |
| Login / Register | `lib/screens/auth/login_screen.dart`, `register_screen.dart`, `auth_layout.dart` |
| Shell navigasi | `lib/screens/main_navigation.dart` |
| Beranda | `lib/screens/home/home_screen.dart` |
| Jelajahi | `lib/screens/explore/explore_screen.dart` |
| Detail Event | `lib/screens/event/event_detail_screen.dart` |
| Checkout | `lib/screens/checkout/checkout_screen.dart` |
| Tiket Saya | `lib/screens/ticket/my_tickets_screen.dart`, `lib/widgets/ticket_item.dart` |
| Favorit | `lib/screens/favorite/favorite_screen.dart` |
| Profil | `lib/screens/profile/profile_screen.dart` |
| Dashboard Organizer | `lib/screens/organizer/organizer_dashboard_screen.dart` |
| Scan QR | `lib/screens/scan/scan_screen.dart` |
| Komponen | `lib/widgets/*.dart` |

---

## 11. Catatan inkonsistensi kecil di app (opsional diperbaiki saat ekspor)

Ini bukan instruksi untuk mengubah app, hanya catatan agar desainer tahu:

1. **Scan QR** masih memakai tiga warna lavender dari palet lama: `#B9B5FF` (teks "Masukkan Kode Manual"), `#8B8FF5` (garis scan + glow), dan `#9B94FF` (ikon QR di kartu status). Spec prompt di atas mempertahankannya karena itu kondisi app sekarang; jika ingin diseragamkan, ganti ketiganya dengan vermilion `#C63C14` atau `#FAE7DF`.
2. **Quick filter Jelajahi** memakai track `#EEEFF5` yang lebih dingin dari palet krem. Boleh dipertahankan sebagai netral, atau diganti `#F0F0F5`.
3. **Tombol Google** adalah satu-satunya social login yang aktif. Spec lama menyebut Apple, tetapi kode tidak merendernya.
4. **Badge notifikasi** hanya muncul bila ada data nyata; jangan menggambar badge palsu di mockup.

---

*Dibuat dari kondisi kode EventKuy v1.0.0 build 3. Jika tema berubah, perbarui `lib/core/theme.dart` lebih dulu, lalu sinkronkan Bagian 2 dan 3 dokumen ini.*
