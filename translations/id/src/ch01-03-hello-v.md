# Hello, V!

Program yang sedikit lebih menarik:

```v
fn main() {
    name := 'V'
    println('Hello, ${name}!')
    println('${name} is a great language.')
}
```
```output
Hello, V!
V is a great language.
```

Simpan sebagai `hello.v` dan jalankan:

```bash
v run hello.v
```

```text
Hello, V!
V is a great language.
```

## Interpolasi string

`${expr}` di dalam string berkutip tunggal mengevaluasi ekspresi dan mengonversi
hasilnya menjadi teks:

```v
fn main() {
    a := 42
    b := 3.14
    println('a = ${a}, b = ${b}')
    println('a + 10 = ${a + 10}')
}
```
```output
a = 42, b = 3.14
a + 10 = 52
```

Ekspresi apa pun bisa dipakai, bukan hanya nama: aritmetika, pemanggilan fungsi,
akses field.

Untuk variabel biasa, kurung kurawalnya boleh dihilangkan:

```v
fn main() {
    name := 'V'
    println('Hello, $name!')
    println('Hello, ${name.to_upper()}!')
}
```
```output
Hello, $name!
Hello, V!
```

`$name` adalah singkatan dari `${name}`; yang lebih rumit perlu kurung kurawal.

## Interpolasi mengonversi; `+` tidak

`+` mengharuskan kedua sisinya bertipe sama, jadi angka tidak bisa ditempel ke
string:

```v ignore
fn main() {
    n := 1
    println('n = ' + n) // does not compile: string + int
}
```

Interpolasi adalah solusinya - ia mengonversi apa pun:

```v
fn main() {
    n := 1
    println('n = ${n}')
}
```
```output
n = 1
```

## Variabel

`:=` mendeklarasikan variabel dan menginisialisasinya. Tipenya disimpulkan:

```v
fn main() {
    name := 'V'
    version := 0.5
    is_awesome := true
    println('${name} v${version} is awesome: ${is_awesome}')
}
```
```output
V v0.5 is awesome: true
```

Variabel immutable secara default - lihat
[Variabel dan Mutabilitas](ch03-01-variables.md) untuk `mut`.

## Interpolasi memanggil `str()`

Untuk struct, `${value}` memakai metode `str()`-nya bila ada:

```v
struct Point {
    x int
    y int
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 1, y: 2}
    println('point: ${p}')
}
```
```output
point: (1, 2)
```

Begitulah tipe kustom mencetak dirinya dengan rapi - lihat
[Metode](ch05-02-methods.md).

## Berikutnya

[Bab 2: Membangun Proyek](ch02-building-a-project.md)
