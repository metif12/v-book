# Lampiran B: Operator

V punya himpunan operator yang Anda harapkan dari bahasa keluarga C, dengan beberapa aturan sendiri: operasi tidak mengonversi tipe secara implisit, dan `&&`/`||` melakukan short-circuit.

## Aritmetika

```v
fn main() {
    println(1 + 2 * 3)
    println(7 / 2)
    println(7 % 2)
    println(2 ** 10)
}
```
```output
7
3
1
1024
```

| Operator | Arti |
|---|---|
| `+` | Penjumlahan (juga penggabungan string) |
| `-` | Pengurangan |
| `*` | Perkalian |
| `/` | Pembagian - memotong untuk integer |
| `%` | Sisa bagi (modulo) |
| `**` | Pangkat (baru di 0.5.x) |

Operand harus bertipe sama: `1 + 2.0` tidak bisa dikompilasi. Konversi secara eksplisit (`f64(1) + 2.0`).

## String

```v
fn main() {
    name := 'V'
    mut s := 'Hello, ' + name
    s += '!'
    println(s)
}
```
```output
Hello, V!
```

`+` menggabungkan string; `+=` menambahkan. Tidak ada operator pengulangan string.

## Perbandingan

| Operator | Arti |
|---|---|
| `==` | Sama dengan |
| `!=` | Tidak sama dengan |
| `<` | Kurang dari |
| `>` | Lebih dari |
| `<=` | Kurang dari atau sama dengan |
| `>=` | Lebih dari atau sama dengan |

Perbandingan mengembalikan `bool` dan membutuhkan operand sebanding bertipe sama.

## Logika

```v
fn boom() bool {
    println('boom')
    return true
}

fn main() {
    println(1 < 2)
    println(1 == 2)
    println(false && boom())
    println(true || boom())
}
```
```output
true
false
false
true
```

| Operator | Arti |
|---|---|
| `&&` | AND logika |
| `\|\|` | OR logika |
| `!` | NOT logika |

`boom()` tidak pernah berjalan: operand kiri sudah menentukan hasilnya. Itulah short-circuiting.

## Bitwise

```v
fn main() {
    println(10 & 6)
    println(10 | 6)
    println(10 ^ 6)
    println(~10)
    println(1 << 4)
    println(16 >> 2)
}
```
```output
2
14
12
-11
16
4
```

| Operator | Arti |
|---|---|
| `&` | AND bitwise |
| `\|` | OR bitwise |
| `^` | XOR bitwise |
| `~` | NOT bitwise |
| `<<` | Geser kiri |
| `>>` | Geser kanan |

Semuanya bekerja pada tipe integer.

## Assignment

```v
fn main() {
    mut x := 10
    x += 5
    x -= 3
    x *= 2
    x /= 4
    x %= 4
    println(x)
    mut bits := 12
    bits &= 10
    bits |= 1
    bits ^= 15
    bits <<= 2
    bits >>= 1
    println(bits)
}
```
```output
2
12
```

| Operator | Arti |
|---|---|
| `=` | Assign ke variabel yang sudah ada |
| `:=` | Deklarasikan dan inisialisasi |
| `+=` `-=` `*=` `/=` `%=` | Aritmetika dan assign |
| `&=` `\|=` `^=` `<<=` `>>=` | Bitwise dan assign |

## Increment dan decrement

`++` dan `--` adalah statement, bukan ekspresi:

```v
fn main() {
    mut i := 0
    i++
    i++
    i--
    println(i)
}
```
```output
1
```

## Keanggotaan dan range

```v
fn main() {
    println(3 in [1, 2, 3])
    println('a' in {'a': 1})
    for i in 0 .. 3 {
        println(i)
    }
}
```
```output
true
true
0
1
2
```

| Operator | Arti |
|---|---|
| `in` | Keanggotaan dalam array atau map |
| `is` | Uji tipe (interface dan tipe sum) |
| `..` | Range, batas atas tidak termasuk |

## Presedensi dalam praktik

Jika ragu, tambahkan kurung. Ekspresi ini menunjukkan bagaimana V sebenarnya mengelompokkannya - nilai yang tercetak adalah jawabannya:

```v
fn main() {
    println(1 + 2 * 3)
    println(1 << 2 + 1)
    println(1 & 3 == 3)
    println(true || false && false)
}
```
```output
7
5
false
true
```

## Bukan operator

V tidak punya ternary `? :` - gunakan ekspresi `if`:

```v
fn main() {
    n := 5
    println(if n % 2 == 0 { 'even' } else { 'odd' })
}
```
```output
odd
```

`&` (alamat) dan `*` (dereference) dibahas di [Referensi](ch04-04-references.md).

## Berikutnya

[Lampiran C: Referensi Sintaks V](appendix-c-syntax-reference.md)
