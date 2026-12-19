# The Project

```
wordcount/
  v.mod
  main.v
```

Satu file cukup untuk alat sebesar ini. `main.v` berisi logika penghitungan, parser argumen dan `fn main`; file test menyertainya nanti.

## Penyiapan proyek

`v init` membuat file modul dan `main.v` hello-world:

```bash
mkdir wordcount
cd wordcount
v init
```

Ia menulis `v.mod` dengan nama proyek, dan `main.v` yang mencetak `Hello World!`. Mulai sekarang kita mengganti `main.v` dengan kode kita sendiri dan menjalankannya dengan `v run .`.
