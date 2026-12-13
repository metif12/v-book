# Lampiran A: Kata Kunci

48 kata ini dicadangkan kompiler V - Anda tidak bisa memakainya sebagai nama variabel, fungsi atau tipe. Sisanya, termasuk kata seperti `string` dan `map`, adalah identifier biasa atau nama tipe bawaan.

| Kata kunci | Arti |
|---|---|
| `as` | Alias import: `import os as system` |
| `asm` | Assembly inline |
| `assert` | Periksa sebuah kondisi saat runtime |
| `atomic` | Deklarasikan variabel atomik untuk akses konkuren |
| `break` | Keluar dari loop atau `match` |
| `const` | Konstanta saat kompilasi |
| `continue` | Lompat ke iterasi loop berikutnya |
| `defer` | Jalankan saat fungsi return |
| `dump` | Cetak ekspresi beserta nilainya (debugging) |
| `else` | Cabang alternatif |
| `enum` | Deklarasi enumerasi |
| `false` | Boolean false |
| `fn` | Deklarasi fungsi atau metode |
| `for` | Loop |
| `global` | Bagian field `__global` / akses global |
| `go` | Mulai fungsi di goroutine baru |
| `goto` | Lompat ke label |
| `if` | Kondisional |
| `import` | Bawa modul ke file |
| `in` | Uji keanggotaan |
| `interface` | Deklarasi interface |
| `is` | Uji tipe: `x is Type` |
| `isreftype` | Pemeriksaan `$isreftype(...)` saat kompilasi |
| `likely` | Petunjuk cabang: biasanya true |
| `lock` | Kunci objek `shared` untuk menulis |
| `match` | Pattern matching |
| `module` | Deklarasi modul |
| `mut` | Izinkan mutasi |
| `nil` | Pointer null |
| `none` | Nilai option yang tidak ada |
| `offsetof` | `__offsetof(Struct, field)` saat kompilasi |
| `or` | Tangani kegagalan option atau result |
| `pub` | Ekspor dari modul |
| `return` | Tinggalkan fungsi, opsional dengan nilai |
| `rlock` | Kunci objek `shared` untuk membaca |
| `select` | Tunggu beberapa operasi channel |
| `shared` | Data yang dibagi antar goroutine |
| `sizeof` | Ukuran tipe dalam byte |
| `spawn` | Mulai pekerjaan konkuren (bentuk lama; `go` yang terkini) |
| `static` | Variabel statis - hanya di kode terjemahan atau `unsafe` |
| `struct` | Deklarasi struct |
| `true` | Boolean true |
| `type` | Deklarasi atau alias tipe |
| `typeof` | `typeof(x)` - tipe sebuah nilai saat kompilasi |
| `union` | Deklarasi union |
| `unlikely` | Petunjuk cabang: jarang true |
| `unsafe` | Keluar dari pemeriksaan keamanan |
| `volatile` | Memori yang bisa diubah hardware atau kode lain |

## Kelompok yang layak diketahui

- **Mutabilitas dan visibilitas:** `mut`, `pub`, `const`.
- **Alur kontrol:** `if`, `else`, `for`, `match`, `break`, `continue`, `return`, `goto`, `defer`.
- **Konkurensi:** `go`, `spawn`, `shared`, `atomic`, `lock`, `rlock`, `select`.
- **Tipe:** `struct`, `enum`, `union`, `interface`, `type`, `fn`, `module`, `import`, `pub`.
- **Pintu darurat level rendah:** `unsafe`, `asm`, `volatile`, `static`, `global`.
- **Saat kompilasi:** `sizeof`, `typeof`, `offsetof`, `isreftype`, `likely`, `unlikely`.

## Bukan kata kunci: bentuk `$`

Konstruk comptime diawali `$` dan bukan kata yang dicadangkan: `$if`, `$else`, `$for`, `$d`, `$embed_file`, `$env`, `$tmpl`, `$isreftype`, `$offsetof`. Semuanya didokumentasikan di [Bab 17: Fitur Lanjutan](ch17-advanced-features.md).

## Berikutnya

[Lampiran B: Operator](appendix-b-operators.md)
