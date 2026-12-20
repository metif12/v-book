# Bab 12: Fitur Lanjutan

Sebagian besar V adalah kode biasa: nilai, fungsi, alur kontrol. Bab ini membahas lapisan di atasnya - bagian bahasa yang berjalan saat program masih dikompilasi. Atribut memberi tahu kompiler sesuatu tentang sebuah deklarasi, `$if` dan `$for` menentukan apa yang akan terkandung di program, dan operator overloading serta refleksi saat kompilasi memungkinkan sebuah tipe mendeskripsikan dirinya sendiri. Jika dipakai dengan baik, keduanya menghilangkan duplikasi dan tidak memakan biaya saat runtime.


## Di bab ini

- [Atribut](ch12-01-attributes.md)
- [Kondisi compile-time](ch12-02-compile-time-conditions.md)
- [Loop compile-time](ch12-03-compile-time-loops.md)
- [Operator Overloading](ch12-04-operator-overloading.md)

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| `@[if debug]` pada fungsi yang mengembalikan nilai | Compile error: only functions that do NOT return values can have `@[if debug]` tags | Kembalikan lewat parameter, atau pindahkan `$if` ke body |
| `$for x in some_array` | Body diam-diam tidak pernah berjalan - `$for` bukan loop runtime | Pakai `for` biasa untuk array |
| `println('${u.$(field.name)}')` | Parse error: unexpected token `${`, expecting name | Baca ke variabel lokal: `value := u.$(field.name)` |
| Mendefinisikan `>` atau `!=` | Compile error: they are auto generated from `==` and `<` | Definisikan `==` dan `<` saja |
| Memanggil fungsi `@[unsafe]` di luar `unsafe` | Peringatan: must be called from an `unsafe` block | Bungkus pemanggilannya dengan `unsafe { }` |
| `$if sizeof(int) == 1` | Compile error: cannot evaluate the condition at compile time | Pakai `if` saat runtime, atau `$compile_error` di dalam `$if` yang didukung |

## Referensi

### Atribut

| Atribut | Efek |
|---|---|
| `@[deprecated]` | Peringatkan di tempat deklarasinya dipakai |
| `@[deprecated: 'reason']` | Sama, dengan alasan di peringatannya |
| `@[inline]` / `@[noinline]` | Minta kompiler C meng-inline (atau tidak) sebuah fungsi |
| `@[unsafe]` | Tandai fungsi unsafe; pemanggil diperingatkan di luar `unsafe` |
| `@[if flag]` | Kompilasi deklarasi hanya ketika `flag` terpenuhi; fungsi harus tidak mengembalikan apa pun |
| `@[direct_array_access]` | Percayai indeks array programmer di fungsi itu, lewati pemeriksaan batas |
| `@[heap]` | Selalu alokasikan struct di heap (lihat [Bab 4](ch04-ownership-and-memory.md)) |
| `@[packed]` | Padatkan field struct tanpa padding (lihat [Bab 4](ch04-ownership-and-memory.md)) |

### Bentuk saat kompilasi

| Bentuk | Arti |
|---|---|
| `$if cond { } $else { }` | Kompilasi hanya cabang yang cocok |
| `$if flag ? { }` | Bercabang pada `-d flag` |
| `$if cond { a } $else { b }` | Sama, sebagai ekspresi |
| `$for field in T.fields` | Bentangkan atas field struct |
| `$for e in T.values` | Bentangkan atas nilai enum |
| `$for v in T.variants` | Bentangkan atas varian tipe sum |
| `$for m in T.methods` | Bentangkan atas metode |
| `$for a in T.attributes` | Bentangkan atas atribut deklarasi |
| `$for part in 'a/b'.split('/')` | Bentangkan atas split string saat kompilasi |
| `$d('name', default)` | Baca nilai `-d name=value` |
| `$(field.name)` | Akses field berdasarkan nama hasil refleksinya |
| `$method(args)` | Panggil metode berdasarkan nama hasil refleksinya |
| `$embed_file(path)` | Sematkan file ke executable saat kompilasi |
| `$compile_error('msg')` / `$compile_warn('msg')` | Hentikan / beri peringatan kompilasi |

### Kondisi `$if`

| Kondisi | True ketika |
|---|---|
| `windows`, `linux`, `macos` | Membangun untuk OS itu |
| `x64` | Membangun untuk target 64-bit |
| `debug` | Dibangun dengan `-g` |
| `test` | Dibangun oleh `v test` |
| `prealloc` | Dibangun dengan `-prealloc` |
| `autofree` | Dibangun dengan `-autofree` |
| `ownership` | Dibangun dengan `-ownership` |
| `gcboehm` | Memakai collector Boehm |
| `vgc` | Memakai collector milik V |
| `myflag ?` | Dibangun dengan `-d myflag` |

### Operator yang bisa di-overload

| Operator | Bentuk metode | Catatan |
|---|---|---|
| `+ - * / %` | `fn (a T) + (b T) T` | Compound assignment dihasilkan otomatis |
| `< ==` | `fn (a T) < (b T) bool` | Menghasilkan `> <= >=` dan `!=` |
| `[]` | `fn (a T) [] (i int) E` | Baca indeks |
| `[]=` | `fn (mut a T) []= (i int, v E)` | Tulis indeks |

## Latihan

1. Tulis wrapper `@[deprecated: 'use area2']` di sekitar sebuah fungsi, panggil, dan baca peringatannya.
2. Tulis `fn sum[T](values []T) T` yang hanya bisa dikompilasi untuk `T` numerik memakai `$if T is int { ... } $else $if T is f64 { ... }`.
3. Tambahkan metode `validate` yang memakai `$for field in Config.fields` untuk menolak string kosong, dan atribut `@[json: 'name']` pada satu field yang dicetak loop itu.

## Berikutnya

[Bab 13: Formal Verification dan V](ch13-formal-verification.md)
