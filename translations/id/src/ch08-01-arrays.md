# Array

Array adalah koleksi pekerja utama V. Array adalah urutan nilai satu tipe yang
berdampingan dan bisa bertumbuh, ditulis `[]T` - dan itu adalah tipe yang akan Anda pakai
untuk hampir setiap daftar dalam program. Halaman ini membahas array dinamis, array
berukuran tetap, slice, dan metode yang membuatnya nyaman dipakai.

## Dasarnya

Literal array mendaftar elemennya di dalam kurung siku. `<<` menambahkan, `.len`
menghitung, dan `[i]` membaca satu elemen:

```v
fn main() {
    mut names := []string{}
    names << 'Ada'
    names << 'Grace'
    println(names)
    println(names.len)
    println(names[0])
}
```
```output
['Ada', 'Grace']
2
Ada
```

Tipenya selalu bisa ditulis lengkap: `[]int`, `[]string`, `[][]f64` (array dari
array). Tipe elemen disimpulkan dari literal atau dari nilai yang Anda
tambahkan.

### Membuat dengan ukuran

`[]T{len: n}` membuat `n` nilai nol, `init:` mengisinya, dan `cap:` menyediakan
ruang tanpa mengubah panjangnya:

```v
fn main() {
    zeros := []int{len: 3}
    sevens := []int{len: 3, init: 7}
    roomy := []int{cap: 10}
    println(zeros)
    println(sevens)
    println(roomy.len)
    println(roomy.cap)
}
```
```output
[0, 0, 0]
[7, 7, 7]
0
10
```

### Pemeriksaan batas

Indexing diperiksa. Membaca atau menulis melewati akhir akan panic alih-alih menyentuh
apa pun yang kebetulan ada di memori:

```v ignore
fn main() {
    a := [1, 2, 3]
    println(a[3]) // V panic: array.get: index out of range (i,a.len):3, 3
}
```

Panic itu memang tujuannya: indeks di luar rentang adalah bug yang nyaring, bukan yang diam-diam.

### Iterasi

`for v in a` menghasilkan nilai, `for i, v in a` menghasilkan indeksnya juga, dan
`for mut v in a` menghasilkan referensi mutable ke setiap elemen:

```v
fn main() {
    mut nums := [10, 20, 30]
    for n in nums {
        println(n)
    }
    for i, n in nums {
        println('${i}: ${n}')
    }
    for mut n in nums {
        n *= 2
    }
    println(nums)
}
```
```output
10
20
30
0: 10
1: 20
2: 30
[20, 40, 60]
```

## Slice

Slice adalah tampilan ke elemen-elemen array, ditulis dengan range:

```v
fn main() {
    data := [1, 2, 3, 4, 5]
    println(data[1..4])
    println(data[..2])
    println(data[3..])
    println(data[..])
}
```
```output
[2, 3, 4]
[1, 2]
[4, 5]
[1, 2, 3, 4, 5]
```

Awalnya inklusif dan akhirnya eksklusif, jadi `data[1..4]` berisi
elemen 1, 2 dan 3. `a[n]` membuang `n` elemen pertama dan `..n` berhenti di `n`.

### Indeks negatif dan gerbang `#`

Indexing biasa menolak angka negatif (`error: negative index -1`). `#`
di antara array dan kurung siku mengaktifkan bentuk dari belakang:

```v
fn main() {
    a := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]
    println(a#[-1])
    println(a#[-3..])
    println(a#[..-3])
    println(a#[20..30])
}
```
```output
9
[7, 8, 9]
[0, 1, 2, 3, 4, 5, 6]
[]
```

`a#[-1]` adalah elemen terakhir, `a#[-3..]` tiga terakhir, dan `a#[..-3]`
membuang tiga terakhir. Pada slice bentuk `#` juga membatasi: `a#[20..30]` pada
array 10 elemen menghasilkan array kosong, bukan panic.

### Slice berbagi memori

Slice menunjuk ke buffer induknya. Menulis melaluinya menulis ke induknya:

```v
fn main() {
    mut a := [1, 2, 3, 4, 5]
    mut s := unsafe { a[1..4] }
    s[0] = 99
    println(a)
    s << 6
    println(a)
    println(s)
}
```
```output
[1, 99, 3, 4, 5]
[1, 99, 3, 4, 5]
[99, 3, 4, 6]
```

`s[0] = 99` mengubah `a[1]`. Menambahkan berbeda: `s << 6` menumbuhkan slice,
yang meng-clone backing store terlebih dahulu, jadi `a` tidak tersentuh. Blok `unsafe`
hanya ada untuk menenangkan contoh - V mencetak pemberitahuan ketika slice
diambil dari array mutable (atau ke variabel mutable), karena append berikutnya
akan meng-clone. Pakai `.clone()` bila Anda ingin salinan independen sejak awal:

```v
fn main() {
    a := [1, 2, 3]
    b := a.clone()
    println(b)
}
```
```output
[1, 2, 3]
```

## Array berukuran tetap

`[N]T` adalah array yang panjangnya bagian dari tipenya. Ia tidak bertumbuh, dan ia
adalah nilai: assignment menyalin seluruh isinya.

```v
fn main() {
    mut f := [3]int{init: 1}
    mut g := f
    g[0] = 9
    println(f)
    println(g)
}
```
```output
[1, 1, 1]
[9, 1, 1]
```

`f` tetap `[1, 1, 1]` sementara `g` menjadi `[9, 1, 1]`. Pakai array tetap untuk
buffer yang ukurannya bagian dari spesifikasi - header 4 byte, triplet warna -
dan `[]T` untuk semua yang bertumbuh.

Dua detail mudah menjebak: array tetap diinisialisasi dengan `{}` atau
`{init: value}`, bukan dengan daftar (`[3]int{1, 2, 3}` adalah error:
`array initializer elements must use square brackets`), dan slice darinya menghasilkan
array dinamis biasa: `f[1..]` adalah `[]int`.

## Metode yang layak dihafal

Metode array mencakup sebagian besar yang dilakukan program pada sebuah daftar:

```v
fn main() {
    mut nums := [5, 3, 9, 1]
    nums.sort()
    println(nums)
    nums.sort(a > b)
    println(nums)
    println(nums.index(9))
    println(nums.index(42))
    println(nums.contains(3))
    println(nums.filter(it % 2 == 0))
    println(nums.map(it * 2))
    println(nums.any(it == 3))
    println(nums.all(it > 0))
    println(nums.count(it > 3))
    println(['a', 'b'].join('-'))
}
```
```output
[1, 3, 5, 9]
[9, 5, 3, 1]
0
-1
true
[]
[18, 10, 6, 2]
true
true
2
a-b
```

`it` adalah elemen saat ini di `filter`, `map`, `any`, `all` dan `count`.
`sort()` mengurutkan menaik dan `sort(a > b)` menurun. `index` mengembalikan `-1`
ketika nilainya tidak ada.

Menyisipkan dan menghapus menggeser elemen-elemennya:

```v
fn main() {
    mut a := [3, 1, 2]
    a.insert(1, 9)
    a.prepend(0)
    println(a)
    println(a.pop())
    a.pop_left()
    a.delete(0)
    println(a)
}
```
```output
[0, 3, 9, 1, 2]
2
[9, 1]
```

`pop` menghapus elemen terakhir, `pop_left` yang pertama, `delete(i)` elemen di
`i`. `reverse()` mengembalikan salinan terbalik dan `reverse_in_place()` membalik
array itu sendiri.

## Modul arrays

Modul `arrays` di standard library menyimpan algoritma yang tidak pantas
ada di setiap array: pencarian, folding, chunking, operasi mirip set.

```v
import arrays

fn main() {
    println(arrays.sum([1, 2, 3])!)
    println(arrays.max([3, 1, 2])!)
    println(arrays.binary_search([1, 3, 5, 7], 5)!)
}
```
```output
6
3
2
```

Fungsi yang bisa gagal mengembalikan result, jadi dibuka dengan `!`; daftar
lengkapnya ada di `v doc arrays`.

## Menyelam lebih dalam

- **Variabel array adalah header, bukan datanya.** Ia menyimpan pointer,
  panjang dan kapasitas. `mut b := a` menyalin header, jadi `b[0] = 99` juga
  terlihat melalui `a`. `.clone()` menyalin buffer-nya.
- **Pemeriksaan kepemilikan V menghentikan aliasing yang tidak aman.** Menyalin array dari
  variabel immutable ke variabel `mut` ditolak:
  `` `c` aliases mutable data from an immutable value, clone it first (or use `unsafe`) ``.
- **Kapasitas bertumbuh geometris.** Menambahkan menggandakan kapasitas ketika
  array penuh (2, 4, 8, 16...), itulah sebabnya `<<` murah rata-rata:

  ```v
  fn main() {
      mut a := []int{}
      for i in 0 .. 5 {
          a << i
      }
      println(a.len)
      println(a.cap)
  }
  ```
```output
5
8
```

- **Menambahkan array berarti menambahkan elemennya.** `a << b` di mana keduanya `[]int`
  memperpanjang `a` dengan seluruh `b`, dan `[0, ...a, 5]` menyebar array di dalam
  literal:

  ```v
  fn main() {
      mut a := [1, 2]
      b := [3, 4]
      a << b
      println(a)
      println([0, ...a, 5])
  }
  ```
```output
[1, 2, 3, 4]
[0, 1, 2, 3, 4, 5]
```

- **`join` untuk string.** `['a', 'b'].join('-')` bekerja karena tipe elemennya
  `string`; `[1, 2].join('-')` adalah `unknown function: join`. Konversi
  dulu dengan `.map(it.str())`.

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| Membaca `a[a.len]` | `V panic: array.get: index out of range` | Indeks hanya `0 .. a.len - 1` |
| `a[-1]` | `error: negative index -1` | Pakai `a#[-1]` |
| `[1, 2].join('-')` | `unknown function: join` | Map ke string dulu |
| Menambahkan ke array immutable | `a` is immutable, declare it with `mut` | `mut a := ...` |
| Mengira `b := a` menyalin | Kedua nama berbagi buffer | Pakai `a.clone()` |
| Menambahkan ke slice dan mengira induknya bertumbuh | Slice meng-clone buffer-nya | Simpan induknya, atau pakai hasil slice |
| `[3]int{1, 2, 3}` | `array initializer elements must use square brackets` | `[3]int{}` lalu isi, atau `{init: 7}` |

## Referensi

| Bentuk | Arti |
|---|---|
| `[]T{}` / `[]T{len: n}` / `[]T{len: n, init: v}` / `[]T{cap: n}` | Buat array dinamis |
| `[N]T{}` / `[N]T{init: v}` | Buat array tetap |
| `a << v` | Tambahkan satu elemen (atau semua elemen sebuah array) |
| `a[i]`, `a[i] = v` | Indeks yang diperiksa |
| `a#[-1]` | Indeks dari belakang |
| `a[1..3]`, `a[..3]`, `a[1..]`, `a[..]` | Slice |
| `a#[..-3]`, `a#[-3..]` | Slice dari belakang (dibatasi) |
| `a.len`, `a.cap` | Panjang dan kapasitas |
| `a.clone()` | Salinan independen |
| `for v in a`, `for i, v in a`, `for mut v in a` | Iterasi |
| `a.sort()`, `a.sort(a > b)` | Urutkan menaik / dengan komparator |
| `a.filter(it > 0)`, `a.map(it * 2)`, `a.any(...)`, `a.all(...)`, `a.count(...)` | Helper fungsional |
| `a.contains(v)`, `a.index(v)` | Cari (`index` bernilai `-1` jika tidak ada) |
| `a.insert(i, v)`, `a.delete(i)`, `a.prepend(v)`, `a.pop()`, `a.pop_left()` | Ubah berdasarkan posisi |

## Latihan

1. Tulis fungsi yang mengembalikan elemen terbesar `[]int` tanpa memakai
   `sort`.
2. Bangun matriks `[][]int` dan tulis fungsi yang mentransposenya.
3. Hanya dengan `filter` dan `map`, ubah `[1, 2, 3, 4, 5]` menjadi `[4, 8]`.

## Berikutnya

[Map](ch08-02-maps.md)
