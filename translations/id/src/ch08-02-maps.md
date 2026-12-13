# Map

Map adalah koleksi pasangan key/value: setiap key muncul sekali, dan mencari
sebuah key itu cepat berapa pun banyak entri yang disimpan map. Tipenya
`map[K]V`, di mana `K` adalah tipe key dan `V` tipe value.

Map adalah alat yang tepat ketika Anda menghitung sesuatu, mengelompokkan sesuatu, atau
mengingat sesuatu di bawah sebuah nama. Urutan iterasinya adalah detail yang
tidak boleh Anda bangun di atasnya, dan fakta tunggal itu menyebabkan lebih banyak bug daripada
semua hal lain tentang map digabungkan.

## Dasarnya

```v
fn main() {
    mut ages := map[string]int{}
    ages['Ada'] = 36
    ages['Grace'] = 45
    println(ages['Ada'])
    println(ages.len)
    println(ages['Nobody'])
}
```
```output
36
2
0
```

Baris pertama membuat map kosong. Assignment menyisipkan atau mengganti, `.len`
menghitung entri, dan membaca key yang tidak pernah diisi mengembalikan nilai nol
`V` - di sini `0`. Perilaku terakhir itu disengaja: ia memungkinkan penghitung ditulis
sebagai `m[k]++` tanpa pemeriksaan dulu.

Literal mengisi map dalam satu ekspresi:

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    println(prices['book'])
    println(prices.len)
}
```
```output
12
2
```

### Apakah key-nya ada?

Nilai nol membuat key yang tidak ada tidak bisa dibedakan dari nol yang tersimpan. Ketika
itu penting, uji keanggotaan dengan `in`, atau baca dengan `or`:

```v
fn main() {
    ages := {
        'Ada': 36
    }
    println('Ada' in ages)
    println('Alan' in ages)
    println(ages['Alan'] or { -1 })
    println(ages['Ada']!)
}
```
```output
true
false
-1
36
```

`ages['Alan']!` akan panic - `V panic: map key does not exist` - karena `!`
menegaskan key-nya ada. Pakai `or` ketika ketiadaan itu normal, dan `!` hanya ketika
ketiadaan adalah bug yang ingin Anda dengar.

### Menulis

Menulis butuh `mut`. Assignment ke key yang sudah ada menggantikan nilainya:

```v
fn main() {
    mut capitals := map[string]string{}
    capitals['france'] = 'paris'
    capitals['france'] = 'PARIS'
    println(capitals['france'])

    mut counts := map[string]int{}
    counts['a']++
    counts['a']++
    println(counts['a'])
}
```
```output
PARIS
2
```

### Iterasi

Iterasi map menghasilkan key dan value. Anda harus mendeklarasikan keduanya - pakai `_` untuk
yang tidak Anda butuhkan:

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    mut total := 0
    for _, price in prices {
        total += price
    }
    println(total)
}
```
```output
14
```

`for v in m` adalah compile error: `declare a key and a value variable when
ranging a map`.

**Jangan bergantung pada urutan iterasi.** Dokumentasi V saat ini menyebut urutan
penyisipan, tetapi jaminan itu secara eksplisit boleh berubah, jadi jangan pernah membangun logika
atas key mana yang lebih dulu. Ketika output harus stabil, kumpulkan key-nya dan urutkan:

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    mut keys := prices.keys()
    keys.sort()
    for key in keys {
        println('${key}: ${prices[key]}')
    }
}
```
```output
book: 12
pencil: 2
```

### Menghapus dan membersihkan

```v
fn main() {
    mut cache := map[string]int{}
    for i in 0 .. 4 {
        cache['k${i}'] = i
    }
    assert cache.len == 4
    cache.delete('k1')
    assert cache.len == 3
    assert 'k1' !in cache
    cache.clear()
    assert cache.len == 0
}
```

## Value bertipe apa pun

Value map bisa berupa koleksi lagi, begitulah pengelompokan dan penghitungan
biasanya ditulis:

```v
fn main() {
    mut words := map[string][]int{}
    words['a'] << 1
    words['a'] << 2
    println(words['a'])
    println(words.len)
}
```
```output
[1, 2]
1
```

`words['a']` pada key yang tidak ada terbaca sebagai array kosong, lalu `<<` mengisinya -
entri dibuat oleh penulisan itu. Map bersarang berperilaku sama untuk penulisan:

```v
fn main() {
    mut m := map[string]map[string]int{}
    m['a']['b'] = 1
    println(m['a']['b'])
    println(m.len)
}
```
```output
1
1
```

Membaca key bersarang yang tidak ada tetap mengembalikan nilai nol, jadi
`m['missing']['x']` adalah `0`; hanya penulisan yang membuat map dalamnya.

## Map adalah referensi

Variabel map menunjuk data bersama, dan V 0.5.3 tidak mengizinkan Anda menyalin
referensi itu lewat assignment:

```v ignore
fn main() {
    m := {
        'a': 1
    }
    n := m // error: cannot copy map: call `move` or `clone` method (or use a reference)
}
```

Pakai `.clone()` untuk salinan independen, atau berikan map ke fungsi:

```v
fn add(mut m map[string]int) {
    m['x'] = 1
}

fn main() {
    mut m := map[string]int{}
    add(mut m)
    println(m.len)
    mut c := m.clone()
    c['y'] = 2
    println(m.len)
    println(c.len)
}
```
```output
1
1
2
```

Map yang disimpan dalam struct dibagi dengan siapa pun yang membaca field-nya:

```v
struct Registry {
mut:
    counts map[string]int
}

fn (mut r Registry) add(word string) {
    r.counts[word]++
}

fn main() {
    mut r := Registry{}
    r.add('the')
    r.add('the')
    r.add('cat')
    println(r.counts['the'])
    println(r.counts.len)
}
```
```output
2
2
```

## Key

Tipe key yang didukung antara lain string, integer, boolean, rune, enum dan
float:

```v
enum Color {
    red
    green
}

fn main() {
    mut by_color := map[Color]int{}
    by_color[.red] = 1
    println(by_color[.red])

    mut by_rune := map[rune]int{}
    by_rune[`a`] = 2
    println(by_rune[`a`])

    mut by_bool := map[bool]string{}
    by_bool[true] = 'yes'
    println(by_bool[true])

    mut by_float := map[f64]int{}
    by_float[1.5] = 3
    println(by_float[1.5])
}
```
```output
1
2
yes
3
```

Struct bukan tipe key yang didukung:
`map key type 'Key' not supported`. Array diterima sebagai key di 0.5.3, tetapi
ia di-hash berdasarkan identitas, bukan isi - menyimpan di bawah `[1, 2]` lalu mencari
literal `[1, 2]` yang baru tidak menemukan entrinya. Pakai key string, integer atau
enum sebagai gantinya.

## Menyelam lebih dalam

- **Urutan adalah detail yang tidak boleh Anda andalkan.** Hari ini ia mengikuti
  penyisipan, tetapi dokumentasinya membolehkan itu berubah; anggap urutan apa pun kebetulan.
- **`keys()` dan `values()` mengikuti urutan iterasi map**, yang tidak boleh Anda
  andalkan; urutkan sebelum memakainya untuk output.
- **Kesetaraan membandingkan isi.** `m == n` benar ketika kedua map punya
  key dan value yang sama, termasuk value bersarang:

  ```v
  fn main() {
      a := {
          'x': 1
      }
      b := {
          'x': 1
      }
      c := {
          'x': 2
      }
      println(a == b)
      println(a == c)
  }
  ```
```output
true
false
```

- **Menghapus atau menyisipkan saat iterasi** mudah salah. Kumpulkan
  key-nya dulu, lalu hapus atau perbarui.
- **`for k, mut v in m` mengedit value di tempat**, praktis untuk
  menormalkan map:

  ```v
  fn main() {
      mut m := {
          'a': 1
      }
      for _, mut v in m {
          v += 10
      }
      println(m['a'])
  }
  ```
```output
11
```

- **Pencarian map adalah pencarian hash.** Biaya rata-ratanya tidak bertambah dengan
  jumlah entri, itulah sebabnya map mengalahkan pemindaian array untuk keanggotaan.

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| `for v in m` | `declare a key and a value variable when ranging a map` | `for k, v in m` atau `for _, v in m` |
| `n := m` | `cannot copy map: call move or clone method` | `m.clone()`, atau berikan ke fungsi |
| Bergantung pada urutan iterasi map | Dokumentasinya membolehkan urutannya berubah | Urutkan key-nya dulu |
| Menganggap key yang tidak ada sebagai error | Anda mendapat nilai nol, atau panic dengan `!` | Pakai `in` atau `or` |
| `m['missing']!` | `V panic: map key does not exist` | Pakai `or { ... }` |
| Struct sebagai key | `map key type 'Key' not supported` | Pakai string atau enum |
| Array sebagai key dan mengharapkan kesetaraan isi | Pencarian berdasarkan identitas; literal baru tidak menemukan | Pakai key string |
| Menulis ke map tanpa `mut` | `` `m` is immutable, declare it with `mut` to make it mutable `` | `mut m := ...` |

## Referensi

| Bentuk | Arti |
|---|---|
| `map[K]V{}` | Map kosong |
| `{'a': 1, 'b': 2}` | Literal (tipe disimpulkan) |
| `m[k]` | Baca, nilai nol jika tidak ada |
| `m[k] = v` | Sisipkan atau ganti (butuh `mut`) |
| `m[k]++` | Tambah satu, mulai dari nol |
| `k in m`, `k !in m` | Keanggotaan |
| `m[k] or { default }` | Baca dengan cadangan |
| `m[k]!` | Baca, panic jika tidak ada |
| `m.len` | Jumlah entri |
| `m.delete(k)`, `m.clear()` | Hapus satu / semua |
| `m.keys()`, `m.values()` | Key / value (jangan andalkan urutannya) |
| `m.clone()` | Salinan independen |
| `m == n` | Kesetaraan isi |
| `for k, v in m`, `for k, mut v in m` | Iterasi (jangan andalkan urutannya) |

## Latihan

1. Tulis `fn invert(m map[string]int) map[int]string`.
2. Tulis fungsi yang melaporkan kata paling sering dalam slice string.
3. Tebak apa yang dilakukan `map[[]int]bool` ketika Anda menyimpan di bawah satu array dan mencari
   literal yang setara, lalu verifikasi dan jelaskan hasilnya.

## Berikutnya

[String](ch08-03-strings.md)
