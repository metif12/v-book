# Bab 17: Tooling

Perintah `v` adalah toolchain, bukan sekadar kompiler. Bab ini membahas perintah yang benar-benar akan Anda pakai, apa yang dilakukan masing-masing, dan apa yang dicetaknya.


## Di bab ini

- [Perintah sehari-hari](ch17-01-everyday-commands.md)
- [Debug dan skrip](ch17-02-debugging-and-scripts.md)
- [Dump sebuah ekspresi](ch17-03-dumping-an-expression.md)
- [Shader GPU](ch17-04-gpu-shaders.md)
- [Working with Coding Agents](ch17-05-working-with-coding-agents.md)

## Paket dan tool

Modul dipasang dari [VPM](https://vpm.url4e.com) ke `~/.vmodules`:

```bash
v install mymodule
v install --local mymodule              # into the project instead
v list                                  # what is installed
v outdated                              # what has an update
v update mymodule                       # update one
v upgrade                               # update everything
v remove mymodule                       # uninstall
v search mymodule                       # search the registry
v show mymodule                         # details of a published module
v mod why mymodule                      # why a module is in the build graph
```

Dependensi yang diresolusi untuk sebuah proyek dicatat di `v.mod.lock`, dan `v install --locked` menolak me-resolusinya secara berbeda.

`v link` membuat symlink proyek saat ini ke `~/.vmodules`, begitulah Anda mengembangkan modul dan memakainya sekaligus. `v unlink` membatalkannya.

`v tool NAME` membangun dan menjalankan modul tool berdasarkan nama, seperti import menyelesaikannya - tanpa path yang perlu diingat:

```bash
v tool greet        # run ~/.vmodules/greet, or a checkout beside the project
v tool              # list the tool modules V can see
```

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| Menjalankan `v fmt` dan mengharapkan file berubah | Sumber yang terformat dicetak | Pakai `v fmt -w` |
| Memakai `v fmt -c` sebagai satu-satunya gerbang CI | Lebih cepat tetapi kurang presisi dari `-verify` | Pakai `-verify` di CI |
| Salah ketik di `-run-only` | Tidak ada yang cocok, dan V melaporkan sukses dengan 0 test | Periksa pola dan totalnya |
| Mengira `v -check` menangkap error C | Hanya kode V yang di-parse dan diperiksa | Lakukan build sungguhan juga |
| `v up` di dalam pipeline CI | Mengubah kompiler di bawah build | Pin sebuah versi |
| Menganggap `v doctor` opsional di laporan bug | Ia membawa peringatan ketidakcocokan vlib/compiler | Tempel utuh |
| Menjalankan `v watch` di skrip | Ia terus berjalan dan menjalankan ulang setiap perubahan | Jalankan di terminal |
| Memakai ulang direktori coverage | Penghitungnya ditambahkan, jadi laporannya usang | Hapus antar run |
| Mem-parsing diagnostik berwarna di skrip | Escape ANSI mengotori teksnya | `-nocolor`, atau `-json-errors` untuk struktur |
| Mengira `v mcp install` butuh token | Entri itu hanya menyebut kompiler | Tidak ada yang perlu dikonfigurasi |

## Referensi

| Perintah | Pertanyaan yang dijawabnya |
|---|---|
| `v fmt` | Apakah sumbernya terformat? (`-w`, `-diff`, `-l`, `-verify`, `-c`) |
| `v vet` | Apakah ada yang terlihat mencurigakan? (`-W`, `-F`, `-I`, `-r`, `-p`) |
| `v test` | Apakah test-nya lulus? (`-run-only`, `-stats`, `VTEST_ONLY`) |
| `v doc` | Apa yang didokumentasikan modul ini? (`-all`, `-f`, `-o`, `-os cross`) |
| `v ast` | Bagaimana bentuk file ini? (`-p` untuk JSON di stdout) |
| `v where` | Di mana simbol ini dideklarasikan? (`-mod`, `-dir`, `-vis`) |
| `v mod why` | Apa yang meng-import modul ini? |
| `v reduce` | Apa sumber terkecil yang masih gagal? |
| `v cover` | Apa yang dieksekusi test run? (`-H`, `--uncovered`, `--lcov`) |
| `v missdoc` | Fungsi publik mana yang tidak punya komentar dokumentasi? (`-p`, `--verify`) |
| `v check-md` | Apakah blok V di Markdown ini bisa dikompilasi? |
| `v bump` | Majukan versi di `v.mod` (`--patch`, `--minor`, `--major`) |
| `v bin2v` | Sematkan file-file ini sebagai konstanta V |
| `v time`, `v repeat`, `v retry` | Berapa lama, dan apakah flaky? |
| `v mcp` | Bagaimana agen coding berbicara dengan kompiler ini? (`serve`, `tools`, `install`) |
| `v skills` | Skill agen apa yang dikirim kompiler ini? (`list`, `add`, `update`, `remove`, `path`) |
| `v -check` | Apakah kode V masih bisa dikompilasi? |
| `v -json-errors`, `v -agent-errors` | Bisakah tool membaca diagnostik sebagai JSON? (bentuk agen menyiratkan bentuk JSON) |
| `v -color`, `v -nocolor` | Haruskah diagnostik menyimpan warna ANSI? |
| `v -profile` | Di mana program menghabiskan waktunya? |
| `v doctor`, `v env` | Apa yang sedang dilakukan instalasi ini? |
| `v up`, `v clean` | Perbarui kompiler, hapus sisa build |
| `v install`, `v list`, `v outdated`, `v update`, `v upgrade`, `v remove` | Manajemen paket |
| `v link`, `v unlink` | Pakai checkout lokal sebagai modul terpasang |
| `v tool` | Jalankan modul tool berdasarkan nama |

## Latihan

1. Jalankan `v fmt -l .` di sebuah proyek, format satu file yang terdaftar dengan `-w`, dan pastikan ia hilang dari daftar.
2. Tambahkan dua fungsi `test_`, buat satu gagal, dan jalankan hanya yang lain dengan `-run-only`.
3. Kompilasi program kecil dengan `-profile profile.txt`, lalu urutkan laporannya berdasarkan waktu eksklusif dan sebutkan fungsi terlambatnya.

## Berikutnya

[Bab 18: Kompilasi Silang dan Deployment](ch18-cross-compilation-and-deployment.md)
