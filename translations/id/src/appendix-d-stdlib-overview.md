# Lampiran D: Ikhtisar Standard Library

V menyertakan standard library yang besar, `vlib/`. Lampiran ini adalah peta modul-modul utamanya, bukan referensi API lengkap - untuk setiap fungsi, lihat dokumentasi modul di `https://modules.vlang.io/`.

## Meng-import

| Bentuk | Yang di-import |
|---|---|
| `import os` | seluruh modul |
| `import net.http` | sebuah submodul |
| `import os as system` | dengan alias |
| `import os { input }` | hanya simbol tertentu |

Konstanta selalu harus ditulis dengan prefiks modulnya (`math.pi`, bahkan setelah import selektif).

```v
import strings

fn main() {
    mut sb := strings.new_builder(16)
    sb.write_string('hello')
    sb.write_string(', world')
    println(sb.str())
}
```
```output
hello, world
```

```v
import math

fn main() {
    println(math.sqrt(16))
    println(math.pi)
}
```
```output
4.0
3.141592653589793
```

## Bahasa inti dan runtime

| Modul | Isinya |
|---|---|
| `builtin` | Selalu tersedia: `println`, array, map, string |
| `runtime` | Internal runtime |
| `arrays` | Helper untuk algoritma array |
| `maps` | Helper untuk map |
| `strings` | Pembangunan string dan helper |
| `strconv` | Konversi antara string dan angka |
| `math` | Konstanta dan fungsi numerik |
| `time` | Tanggal, durasi, pemformatan |
| `rand` | Angka acak |
| `semver` | Versi semantik |
| `uuid` | UUID |
| `cmp` | Helper perbandingan |
| `bytes` | Helper buffer byte |
| `bitfield` | Bit field |
| `datatypes` | Container generik (set, stack, queue) |
| `sync` | `Mutex`, `RwMutex`, `WaitGroup`, `Once`, `Pool`, `arc` (`Arc`, `Weak`, `Atomic`) |
| `pool` | Object pool |
| `arena`, `dlmalloc` | Alokator |
| `coroutines`, `goroutines` | Helper coroutine |
| `eventbus` | Publish/subscribe |
| `context` | Context request, deadline, pembatalan |
| `metrics`, `trace` | Observabilitas |
| `benchmark` | Mengukur waktu |

## OS, I/O dan terminal

| Modul | Isinya |
|---|---|
| `os` | File, direktori, proses, environment |
| `io` | Reader, writer, stream berbuffer |
| `flag` | Flag command-line |
| `log` | Logging |
| `term` | Warna dan kontrol terminal |
| `readline` | Input baris interaktif |
| `clipboard` | Clipboard sistem |
| `path` | Manipulasi path |
| `mime` | Tipe MIME |
| `config` | Helper konfigurasi |
| `debug` | Helper debugging |
| `dl` | Memuat library dinamis |

## Format data dan teks

| Modul | Isinya |
|---|---|
| `json2` | Encoding dan decoding JSON |
| `toml`, `yaml` | Format konfigurasi |
| `regex` | Regular expression |
| `encoding.base64`, `encoding.hex`, `encoding.csv`, `encoding.xml`, `encoding.protobuf`, `encoding.utf8` | Encoder dan decoder |
| `hash` | Helper hashing |
| `archive`, `compress` | Arsip dan kompresi |

## Web, jaringan dan database

| Modul | Isinya |
|---|---|
| `net.http` | Klien dan server HTTP (HTTP/2; klien HTTP/3 dengan `-d http3`) |
| `net.websocket`, `net.ssl`, `net.urllib`, `net.html` | Bagian jaringan terkait |
| `veb` | Web framework yang dipakai buku ini |
| `fasthttp` | Primitif HTTP level rendah |
| `mcp` | Model Context Protocol (baru di 0.5.2; `v mcp` menyajikan kompiler melaluinya) |
| `ratelimit` | Pembatasan laju |
| `db`, `orm` | Akses database dan ORM |

## Kriptografi

| Modul | Isinya |
|---|---|
| `crypto.sha256`, `crypto.sha512`, `crypto.md5`, ... | Hash |
| `crypto.aes`, `crypto.chacha20`... | Cipher |
| `crypto.rand` | Keacakan kriptografis |
| `crypto.x509` | Sertifikat |

## Platform dan grafis

| Modul | Isinya |
|---|---|
| `js` | Wrapper API JavaScript untuk backend JS |
| `wasm` | Helper WebAssembly |
| `ios`, `macos` | API platform Apple tanpa Objective-C (baru di 0.5.2) |
| `gg` | Grafis 2D |
| `sokol`, `fontstash`, `stbi` | Windowing, font, gambar |
| `ncurses` | UI terminal |
| `simd` | Tipe vektor SIMD berukuran tetap |

## `x` - semua yang lain

`vlib/x/` menyimpan modul komunitas dan eksperimental yang dikirim bersama V. Mereka di-import dengan cara yang sama (`import x.foo`) dan boleh berubah lebih bebas daripada modul standar.

## Menemukan modul

1. Mulai dari peta ini berdasarkan tugas: file → `os`, JSON → `json2`, HTTP → `net.http`.
2. Telusuri `vlib/<module>/` untuk sumbernya dan contoh `*_test.v`-nya.
3. Periksa `https://modules.vlang.io/` untuk API lengkapnya.

## Latihan

1. Tulis ulang contoh `strings` dengan `+` alih-alih builder, dan jelaskan mana yang menghindari penyalinan berulang.
2. Import `math` secara selektif dan cetak `sqrt(2)`.

## Berikutnya

[Lampiran E: Referensi Interop V dan C](appendix-e-c-interop-reference.md)
