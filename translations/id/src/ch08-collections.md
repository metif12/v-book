# Bab 8: Koleksi

Sebagian besar program sebagian besar berisi koleksi: daftar baris, tabel pencarian, sepotong
teks. V punya tiga yang akan Anda pakai setiap hari - array, map dan string - plus
modul standard library yang memperluasnya. Bab ini adalah tur singkatnya; tiga halaman
berikutnya adalah referensinya.

## Dasarnya

### Array

```v
fn main() {
    mut nums := [1, 2, 3]
    nums << 4
    println(nums)
    println(nums.len)
    println(nums#[-1])
}
```
```output
[1, 2, 3, 4]
4
4
```

Array terurut dan bisa diindeks. `<<` menambahkan, `.len` menghitung, dan `#[-1]`
membaca dari belakang. Lihat [Array](ch08-01-arrays.md).

### Map

```v
fn main() {
    mut ages := map[string]int{}
    ages['Ada'] = 36
    ages['Ada']++
    println(ages['Ada'])
    println(ages.len)
    println('Ada' in ages)
}
```
```output
37
1
true
```

Map adalah tabel pencarian berkey. Key yang tidak ada terbaca sebagai nilai nol
tipe nilainya, `in` menguji keanggotaan, dan urutan iterasi bukan sesuatu yang bisa
diandalkan. Lihat [Map](ch08-02-maps.md).

### String

```v
fn main() {
    s := 'Hello, World!'
    println(s.len)
    println(s.contains('World'))
    println(s.to_upper())
    println(s.split(', '))
}
```
```output
13
true
HELLO, WORLD!
['Hello', 'World!']
```

String adalah teks UTF-8 yang immutable. `.len` menghitung byte, indexing menghasilkan byte,
dan metode mengembalikan string baru alih-alih mengubah yang asli. Lihat
[String](ch08-03-strings.md).

## Ketiga halamannya

| Halaman | Tipe | Gunakan untuk |
|---|---|---|
| [Array](ch08-01-arrays.md) | `[]T`, `[N]T` | Urutan terurut, stack, buffer |
| [Map](ch08-02-maps.md) | `map[K]V` | Pencarian berdasarkan key, menghitung, mengelompokkan |
| [String](ch08-03-strings.md) | `string` | Teks, parsing, membangun output |
| [Koleksi](ch08-04-by-example-collections.md) | |

## Menyelam lebih dalam

- **Ketiganya memakai `.len`.** Itu field pada nilainya, bukan pemanggilan metode.
- **Array dan map mirip referensi; string immutable.** Variabel array atau
  map menunjuk data bersama, jadi salinannya perlu hati-hati (`.clone()` bila Anda
  ingin independen). String bisa dibagikan bebas karena tidak ada yang bisa mengubahnya
  di tempat.
- **Indexing gagal dengan cara berbeda.** Indeks array di luar rentang panic; key map
  yang tidak ada mengembalikan nilai nol (atau panic dengan `!`); indeks string
  adalah byte.
- **`or` adalah idiom untuk "mungkin tidak ada".** `m[k] or { default }` untuk map,
  `s.index(x) or { -1 }` untuk metode string yang mengembalikan option.
- **V terbaru: `byte` sudah dihapus.** Pakai `u8` - itulah yang dikembalikan indexing string.
- **V terbaru: indeks negatif adalah `a#[-1]`.** `a[-1]` biasa adalah compile
  error.
- **Jangan pernah bergantung pada urutan map.** Urutkan key ketika output harus stabil.

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| `a[-1]` | `negative index -1` | `a#[-1]` |
| Mengira `b := a` menyalin array | Kedua nama berbagi buffer | `a.clone()` |
| `for v in m` pada map | Compile error | `for k, v in m` |
| Mencetak map dan mengharapkan urutan | Urutan tidak ditentukan | Urutkan key-nya |
| `s[0]` dianggap karakter | Itu byte `u8` | `s.runes()[0]` untuk rune |
| Menganggap `s.len` sebagai karakter | Byte, bukan rune | `s.runes().len` |
| `byte(...)` | `unknown function: byte` | `u8(...)` |

## Referensi

| Operasi | Array | Map | String |
|---|---|---|---|
| Panjang | `a.len` | `m.len` | `s.len` (byte) |
| Baca | `a[i]` | `m[k]` (nol jika tidak ada) | `s[i]` (`u8`) |
| Tulis | `a[i] = v` | `m[k] = v` | Tidak diizinkan |
| Tambah | `a << v` | - | `s += t` |
| Keanggotaan | `a.contains(v)` | `k in m` | `s.contains(t)` |
| Iterasi | `for v in a` | `for k, v in m` | `for r in s.runes()` |
| Salin | `a.clone()` | `m.clone()` | Berbagi aman |

## Latihan

1. Hitung berapa kali setiap kata muncul dalam sebuah kalimat, memakai map.
2. Balik sebuah array di tempat tanpa memakai `reverse_in_place`.
3. Ambil sebuah string, pecah menjadi kata-kata, dan bangun kembali dengan setiap kata
   dikapitalisasi.

## Berikutnya

[Bab 9: Penanganan Error](ch09-error-handling.md)
