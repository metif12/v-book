# The cross Target

`-os cross` meminta C portabel alih-alih biner:

```bash
v -os cross -o app.c main.v
```

Teks help-nya presisi soal ini: V tidak me-resolusi `$if` yang bergantung target saat menghasilkan kode; ia mempertahankan setiap cabang dan mengeluarkan kondisinya sebagai guard preprocessor C. Anda bisa melihat efeknya di file yang dihasilkan - build `-os linux` hanya berisi literal cabang Linux, sementara build `-os cross` berisi semuanya. Guard-nya berbentuk seperti ini:

```c
#if (defined(__linux__) && !defined(__ANDROID__))
...
#else
...
#endif
```

Begitulah `vc/v.c` bootstrap dihasilkan: satu file C yang bisa diselesaikan kompiler platform mana pun.
