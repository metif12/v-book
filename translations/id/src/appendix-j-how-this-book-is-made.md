# Lampiran J: Cara Buku Ini Dibuat

Lampiran ini untuk pembaca yang ingin tahu apa yang ada di balik buku ini - bagaimana halaman yang Anda baca dibangun, diuji dan diterjemahkan. Anda tidak memerlukannya untuk belajar V.

## Sumbernya

Buku ini adalah Markdown, disimpan dalam satu repositori, [`metif12/v-book`](https://github.com/metif12/v-book):

| Direktori | Isinya |
|---|---|
| `src/` | Buku bahasa Inggris: satu file Markdown per halaman, plus `SUMMARY.md` |
| `listings/` | Contoh V yang lebih panjang, disusun per bab |
| `translations/<code>/src/` | Satu pohon yang dicerminkan per bahasa |
| `site/` | Generator situs, ditulis dalam V |
| `static/` | CSS, JavaScript, font, ikon dan offline shell |
| `tools/` | Tester kode dan validator struktur |

`SUMMARY.md` adalah daftar isi *sekaligus* input build: halaman yang tidak terdaftar di sana tidak dipublikasikan. Setiap terjemahan punya `SUMMARY.md` sendiri, jadi sebuah bahasa bisa tertinggal dari bahasa Inggris halaman demi halaman.

## Pembangun situs

Situs dihasilkan oleh V sendiri - `site/` adalah program V yang memakai web framework `veb`, tanpa mdBook, Rust atau Node di toolchain. Ia merender Markdown menjadi HTML, membangun sidebar kiri dan indeks pencarian di browser, menulis sitemap, halaman 404 dan manifest web app, serta menyalin `static/` ke output. Bahasa Inggris dipublikasikan di akar dan setiap terjemahan di bawah direktori bahasanya sendiri.

Generator membutuhkan **V 0.5.3+**, karena ia memakai API `$tmpl('file.html', data)` yang sekarang dan kompresi statis veb. Bangun seluruh buku dengan:

```bash
v run site                  # write dist/
v run site serve            # build, then preview at localhost:8090/v-book/
```

Situs ini di-deploy ke GitHub Pages di [metif12.github.io/v-book](https://metif12.github.io/v-book/) melalui workflow di `.github/workflows/`.

## Kode yang diuji

Setiap blok kode `v` di buku ini adalah sebuah program, dan CI memperlakukannya begitu:

- `tools/code_check.vsh` mengekstrak setiap blok, menulisnya ke `main.v` sementara miliknya sendiri, dan menjalankannya dengan `v run`. Blok yang gagal menggagalkan build.
- Blok `v no_run` dikompilasi dengan `v -check` tetapi tidak dieksekusi.
- Blok `v ignore` dilewati.
- Ketika fence `output` mengikuti sebuah blok, teks yang dicetak harus cocok persis dengannya. `tools/show_outputs.v` menulis fence itu, dan hanya menyimpan output ketika sebuah blok mencetak hal yang sama dua kali, sehingga waktu, urutan map dan alamat tidak pernah masuk ke buku.
- `tools/validate.vsh` memeriksa struktur: setiap tautan SUMMARY ada, setiap halaman bisa dijangkau, dan setiap terjemahan punya halaman yang sama dengan bahasa Inggris.

Workflow GitHub Actions menjalankan tester kode, memeriksa pembangun situs dengan `v -check site`, membangun situs dan menjalankan validator.

## Terjemahan

Sumber bahasa Inggris adalah kanonik; `translations/<code>/src/` mencerminkannya untuk setiap bahasa, dan prosanya diterjemahkan sementara setiap blok kode tetap persis seperti di bahasa Inggris - tester menjalankan program yang sama di setiap bahasa. Pohon `ar`, `fa` dan `ur` adalah kanan-ke-kiri, yang ditangani shell situs dengan `dir` dan aturan RTL di `book.css`.

Lihat [`translations/README.md`](https://github.com/metif12/v-book/blob/main/translations/README.md) untuk cara berkontribusi terjemahan.

## Kontribusi

Issue, koreksi dan pull request diterima di [`metif12/v-book`](https://github.com/metif12/v-book). Jika Anda menemukan kesalahan di sebuah contoh, kompiler adalah otoritas final - jalankan contohnya dan bandingkan.
