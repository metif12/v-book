# Memory Strategies

`-gc none` menonaktifkan collector sepenuhnya. Memori tetap dialokasikan sampai Anda membebaskannya atau prosesnya keluar:

```v
fn main() {
    mut data := []int{len: 1000, init: 0}
    for i in 0 .. 1000 {
        data[i] = i * 2
    }
    println(data[500])
    unsafe {
        data.free()
    }
}
```
```output
1000
```

Untuk alat berumur pendek - kompiler, konverter, skrip - ini sering menguntungkan: tanpa penelusuran, tanpa jeda, dan sistem operasi merebut kembali semuanya saat keluar. Untuk program berumur panjang ini adalah kebocoran kecuali Anda membebaskan dengan hati-hati.

`free()` bekerja pada pointer dan pada container bawaan. Ia termasuk di dalam blok `unsafe` - kompiler memperingatkan ketika dipanggil di luarnya:

```bash
v -gc none main.v
```

## Autofree

`-autofree` membuat kompiler menyisipkan panggilan `free` di tempat masa hidup sebuah nilai berakhir, sehingga lebih sedikit objek yang mencapai collector:

```v
fn build(n int) []int {
    mut data := []int{}
    for i in 0 .. n {
        data << i
    }
    return data
}

fn main() {
    result := build(4)
    println(result)
}

// v -autofree main.v
```
```output
[0, 1, 2, 3]
```

Kompiler membebaskan apa yang bisa dibuktikannya sudah mati dan menyerahkan sisanya ke GC, jadi autofree bukan saklar yang menghapus collector - ia pelengkap. Ia masih ditandai work-in-progress; collector default tetap pilihan yang aman. `-manualfree` mematikan free yang disisipkan, per build atau per fungsi dengan `@[manualfree]`.

## Alokasi arena: `-prealloc`

`-prealloc` mengalokasikan dari arena besar dan membebaskannya sekaligus. Ia ditujukan untuk program berumur pendek, single-threaded, bergaya batch - ceruk yang sama dengan `-gc none`, tanpa free manual:

```v
fn main() {
    $if prealloc {
        println('arena allocation')
    } $else {
        println('default allocation')
    }
}
```
```output
default allocation
```

`v -prealloc run main.v` mencetak `arena allocation`. Kondisi `$if prealloc` memungkinkan kode library menyesuaikan diri dengan mode tersebut.

Untuk arena berscope di dalam program, import modul `arena`. Selama sebuah arena di-push pada thread, alokasi thread itu diambil darinya dan dilepas bersama:

```v
import arena

fn main() {
    mut a := arena.new()
    mut results := []string{}
    for i in 0 .. 3 {
        a.push()
        s := 'iteration ${i}: ' + 'x'.repeat(i)
        a.pop()
        results << s.clone()
        a.reset()
    }
    a.free()
    println(results)
}
```
```output
['iteration 0: ', 'iteration 1: x', 'iteration 2: xx']
```

`clone()` menyalin setiap hasil keluar dari arena sebelum `reset()` memakai ulang memorinya. Arena menjaga memori tetap terbatas dalam program berumur panjang yang dibangun dengan `-gc none`.
