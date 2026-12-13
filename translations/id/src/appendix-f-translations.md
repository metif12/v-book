# Lampiran F: Terjemahan

Buku ini tersedia dalam 16 bahasa. Sumber bahasa Inggris adalah kanonik: setiap
bahasa lain adalah pohon Markdown yang mencerminkan `src/` dan dibangun dari
daftar isi yang sama.

| Kode | Bahasa | Arah | Status |
|------|----------|-----------|-------|
| en | English | LTR | Kanonik |
| de | Deutsch | LTR | Tertinggal dari edisi Inggris |
| es | Español | LTR | Tertinggal dari edisi Inggris |
| fr | Français | LTR | Tertinggal dari edisi Inggris |
| zh | 简体中文 | LTR | Tertinggal dari edisi Inggris |
| ru | Русский | LTR | Tertinggal dari edisi Inggris |
| ja | 日本語 | LTR | Tertinggal dari edisi Inggris |
| ko | 한국어 | LTR | Tertinggal dari edisi Inggris |
| pt | Português | LTR | Tertinggal dari edisi Inggris |
| it | Italiano | LTR | Tertinggal dari edisi Inggris |
| ar | العربية | RTL | Tertinggal dari edisi Inggris |
| fa | فارسی | RTL | Tertinggal dari edisi Inggris |
| hi | हिन्दी | LTR | Tertinggal dari edisi Inggris |
| bn | বাংলা | LTR | Tertinggal dari edisi Inggris |
| ur | اردو | RTL | Tertinggal dari edisi Inggris |
| id | Bahasa Indonesia | LTR | Tertinggal dari edisi Inggris |
| tr | Türkçe | LTR | Tertinggal dari edisi Inggris |

Tiga bahasa kanan-ke-kiri adalah yang perlu diperhatikan saat mengubah shell
situs: `book.css` membawa aturan RTL, dan atribut `dir` halamanlah yang
mengganti sidebar, pager dan kolom bacaan.

## Apa arti "tertinggal"

Setiap locale punya semua halamannya, tetapi diterjemahkan dari edisi
sebelumnya. Bahasa Inggris saat ini punya sekitar 430 blok kode V; setiap terjemahan
punya sekitar 166. Terjemahan yang menggambarkan edisi lama tetap berguna,
tetapi prosanya bisa bertentangan dengan kode di sampingnya.

Dua aturan membuat pembaruan aman:

- **Jangan pernah menerjemahkan kode.** Blok V disalin dari bahasa Inggris tanpa perubahan,
  termasuk fence-nya (`v`, `v ignore`, `v no_run`) dan fence `output`
  di bawahnya.
- **Terjemahkan hanya prosa di sekitarnya.** Judul, paragraf, tabel dan
  teks tautan - kodenya membawa maknanya sendiri.

## Membangun satu bahasa

Setiap bahasa adalah direktori dengan bentuk yang sama:

```
translations/zh/src/SUMMARY.md
translations/zh/src/ch00-introduction.md
translations/zh/src/ch01-getting-started.md
```

`SUMMARY.md` menggerakkan build: halaman yang tidak ada di sana tidak ada di situs
bahasa itu. `tools/validate.vsh` memeriksa bahwa setiap terjemahan mencantumkan setiap
halaman yang dicantumkan sumber bahasa Inggris, dan melaporkan yang tidak.

```bash
v run tools/validate.vsh             # structure: every translation lists every page
v run tools/code_check.vsh translations/zh/src   # compile every V block in one language
v run site                          # builds every language into dist/
```

## Memperbarui satu halaman

1. Baca halaman bahasa Inggris dan terjemahan yang ada berdampingan.
2. Salin setiap fence kode dari bahasa Inggris persis apa adanya, termasuk fence `output`.
3. Terjemahkan prosa di sekitarnya.
4. Jalankan `v run tools/code_check.vsh translations/<code>/src` untuk membuktikan kode dan output yang ditampilkan tetap sepakat.
5. Build dengan `v run site` dan baca halaman itu dalam bahasa Anda.

## Berkontribusi

Lihat [translations/README.md](https://github.com/metif12/v-book/blob/main/translations/README.md) untuk alur kerja dan
cara menambahkan locale baru.
