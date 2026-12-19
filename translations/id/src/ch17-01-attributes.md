# Attributes

Atribut adalah instruksi kompiler yang ditulis dalam `@[...]` tepat sebelum sebuah deklarasi. Ia hanya berlaku untuk deklarasi itu, dan beberapa bisa digabung dengan `;`.

`@[deprecated]` menandai sebuah item sebagai lama. Kompiler memberi peringatan di mana pun ia masih dipakai, dan argumen menambahkan alasannya:

```v
@[deprecated]
fn old_add(a int, b int) int {
    return a + b
}

@[deprecated: 'Use old_multiply instead']
fn old_multiply(a int, b int) int {
    return a * b
}

fn main() {
    println(old_add(1, 2))
    println(old_multiply(3, 4))
}
```
```output
3
12
```

Peringatannya adalah pesan saat kompilasi di stderr - programnya tetap berjalan.

`@[inline]` meminta kompiler C menempelkan fungsi kecil ke titik pemanggilannya, menghapus overhead pemanggilan dengan harga biner yang lebih besar:

```v
@[inline]
fn square(x int) int {
    return x * x
}

fn main() {
    println(square(5))
}
```
```output
25
```

`@[unsafe]` menandai fungsi sebagai fungsi yang melakukan hal berbahaya. Pemanggil diperingatkan kecuali mereka memanggilnya di dalam blok `unsafe`:

```v
@[unsafe]
fn read_pointer(ptr voidptr) int {
    return unsafe { *(&int(ptr)) }
}

fn main() {
    x := 42
    println(unsafe { read_pointer(&x) })
}
```
```output
42
```
