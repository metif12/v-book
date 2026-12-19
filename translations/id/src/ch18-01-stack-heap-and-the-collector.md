# Stack, Heap and the Collector

Skalar lokal dan struct kecil hidup di stack. Mereka murah: mengalokasikan satu berarti menggeser pointer stack, dan membebaskannya terjadi otomatis ketika fungsinya return.

Memori heap berbeda. Ia dialokasikan sesuai kebutuhan, dibagi melalui pointer, dan dibebaskan terpisah. String, array dan map berbasis heap, dan struct yang alamatnya keluar dari fungsi dipromosikan ke heap oleh kompiler.

Itulah sebabnya penyalinan berperilaku berbeda untuk kedua kelompok:

```v
struct Point {
mut:
    x int
    y int
}

fn main() {
    a := Point{x: 1, y: 2}
    mut b := a
    b.x = 99
    println('a.x = ${a.x}, b.x = ${b.x}')

    mut xs := [1, 2, 3]
    mut ys := xs
    ys[0] = 99
    println(xs)
    println(ys)
}
```
```output
a.x = 1, b.x = 99
[99, 2, 3]
[99, 2, 3]
```

Struct adalah nilai: `b := a` menyalinnya, jadi `a` tidak tersentuh. Variabel array adalah header kecil yang menunjuk buffer bersama: `ys := xs` menyalin header, jadi kedua nama melihat elemen yang sama. Pakai `.clone()` bila Anda ingin array yang independen.

## Garbage collector default

Secara default V menyertakan garbage collector: memori heap yang tidak lagi ditunjuk apa pun direbut kembali untuk Anda. Anda mengalokasi seperti biasa dan tidak pernah memanggil `free`:

```v
fn main() {
    mut names := []string{}
    for i in 0 .. 100 {
        names << 'name ${i}'
    }
    println(names.len)
}
```
```output
100
```

Collector default adalah Boehm-Demers-Weiser (`-gc boehm`). Ia menelusuri apa yang masih bisa dijangkau program dan merebut sisanya: memori yang tidak ditunjuk apa pun dibebaskan, dan memori yang masih bisa dijangkau dipertahankan, meskipun sedikit lebih lama dari yang sebenarnya perlu.

Anda bisa menanyakan apa yang sedang dilakukan collector. `gc_heap_usage()` mengembalikan struct `GCHeapUsage` dan `gc_memory_use()` mengembalikan byte yang terpakai:

```v
fn main() {
    mut data := []int{len: 1000, init: 1}
    data << 2
    usage := gc_heap_usage()
    println(usage.heap_size > 0)
    println(usage.total_bytes > 0)
    println(gc_memory_use() > 0)
    gc_collect()
    println(data.len)
}
```
```output
true
true
true
1001
```

Program yang sama yang dikompilasi dengan `-gc none` mencetak `false` tiga kali: tanpa collector tidak ada yang bisa dilaporkan.
