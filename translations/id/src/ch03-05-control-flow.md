# Alur Kontrol

Program mengambil keputusan dan mengulang. V punya tiga alat untuk itu: `if`, `for`, dan
`match` (yang mendapat halamannya sendiri di
[Enum dan Tipe Sum](ch06-enums-and-sum-types.md)).

## If

Kondisinya harus `bool`, kurung kurawal selalu wajib, dan tanda kurung
khas bahasa mirip C bersifat opsional:

```v
fn main() {
    age := 25
    if age >= 18 {
        println('Adult')
    } else if age >= 13 {
        println('Teenager')
    } else {
        println('Minor')
    }
}
```
```output
Adult
```

Tidak ada truthiness: `if 1 {` atau `if 'text' {` tidak bisa dikompilasi. Bandingkan
secara eksplisit - `if items.len > 0 {` alih-alih `if items.len {`.

## If sebagai ekspresi

`if` menghasilkan nilai, jadi ia bisa menginisialisasi variabel atau berada di dalam
ekspresi lain:

```v
fn main() {
    age := 25
    category := if age >= 18 { 'adult' } else { 'minor' }
    println(category)
    println(if age % 2 == 0 { 'even' } else { 'odd' })
}
```
```output
adult
odd
```

Kedua cabang harus menghasilkan tipe yang sama.

## For

V punya satu kata kunci loop, `for`, dengan beberapa bentuk:

| Bentuk | Mengiterasi |
|---|---|
| `for {}` | selamanya - keluar dengan `break` |
| `for i := 0; i < n; i++ {}` | penghitung gaya C |
| `for i in 0 .. n {}` | sebuah range, `n` tidak termasuk |
| `for x in arr {}` | nilai array |
| `for i, x in arr {}` | indeks dan nilai array |
| `for k, v in m {}` | key dan value map |

```v
fn main() {
    for i in 0 .. 3 {
        println(i)
    }
    fruits := ['apple', 'banana']
    for i, fruit in fruits {
        println('${i}: ${fruit}')
    }
    m := {'a': 1}
    for k, v in m {
        println('${k}=${v}')
    }
}
```
```output
0
1
2
0: apple
1: banana
a=1
```

`0 .. 3` adalah `0, 1, 2`: batas atasnya tidak termasuk.

Bentuk gaya C tersedia ketika Anda butuh penghitung yang Anda kendalikan sendiri:

```v
fn main() {
    for i := 0; i < 3; i++ {
        println(i)
    }
}
```
```output
0
1
2
```

## Break dan continue

`break` keluar dari loop, `continue` melompat ke iterasi berikutnya:

```v
fn main() {
    nums := [1, 2, 3, 4, 5]
    mut total := 0
    for n in nums {
        if n == 4 {
            break
        }
        if n % 2 == 0 {
            continue
        }
        total += n
    }
    println(total)
}
```
```output
4
```

Itu menjumlahkan 1 dan 3, lalu berhenti di 4: totalnya 4.

Loop tak terbatas dengan `break` adalah cara normal menulis "ulangi sampai":

```v
fn main() {
    mut guard := 0
    for {
        guard++
        if guard == 2 {
            break
        }
    }
    println(guard)
}
```
```output
2
```

## Match

`match` memilih cabang berdasarkan nilai dan diperiksa kelengkapannya untuk enum:

```v
fn main() {
    color := 'blue'
    match color {
        'red' { println('Red!') }
        'blue' { println('Blue!') }
        else { println('Other color') }
    }
}
```
```output
Blue!
```

Lihat [Pattern Matching](ch06-03-pattern-matching.md) untuk range, tipe dan tipe sum
dalam pola.

## Operator `in`

`in` menguji keanggotaan dalam array atau key map:

```v
fn main() {
    x := 3
    println(x in [1, 2, 3])
    ages := {'ada': 36}
    println('ada' in ages)
    println('bob' in ages)
}
```
```output
true
true
false
```

## Menyelam lebih dalam

- Range `a .. b` dengan `a > b` berjalan nol kali, yang membuat `for i in 0 .. n`
  aman untuk `n == 0`.
- Urutan iterasi map tidak dijamin. Urutkan key-nya jika urutannya penting.
- `for x in arr` menyalin setiap elemen ke `x`. Untuk mengubah array itu sendiri,
  indeks-lah (`for i in 0 .. arr.len { ... arr[i] ... }`) atau pakai bentuk elemen
  `mut` - detailnya di [Koleksi](ch08-collections.md).

## Kesalahan umum

| Kesalahan | Mengapa | Perbaikan |
|---|---|---|
| `if x {` dengan angka | V tidak punya truthiness | `if x != 0 {` |
| `if x = 1 {` | `=` melakukan assignment; kondisinya butuh bool | `if x == 1 {` |
| Mengharapkan `0 .. 5` mencakup 5 | Batas akhirnya eksklusif | Pakai `0 .. 6` |
| Bergantung pada urutan map | Urutan iterasi bisa berubah | Urutkan key-nya |

## Latihan

1. Cetak bilangan genap dari 0 sampai 20 dengan range loop.
2. Temukan angka pertama dalam array yang habis dibagi 7, memakai `break`.
3. Tulis ulang loop gaya C sebagai range loop, dan jelaskan kapan bentuk gaya C masih dibutuhkan.

## Berikutnya

[Variabel dan Tipe](ch03-06-by-example-variables-and-types.md)
