# Autofree

Autofree adalah mode di mana kompiler menyisipkan panggilan `free` untuk Anda,
melacak masa hidup setiap nilai saat kompilasi alih-alih menjalankan garbage
collector.

```bash
v -autofree main.v
```

## Cara berpikirnya

Setiap nilai heap punya pemilik. Ketika pemiliknya keluar dari scope, kompiler
menempatkan free di akhir scope itu. Mengembalikan nilai memindahkan kepemilikan
ke pemanggil; menyimpannya dalam struct memindahkannya ke sana.

```v
fn build(n int) []int {
    mut data := []int{}
    for i in 0 .. n {
        data << i
    }
    return data // ownership moves to the caller
}

fn main() {
    result := build(4)
    println(result)
}
```
```output
[0, 1, 2, 3]
```

## Apa yang Anda bayar

Kompiler hanya bisa membebaskan apa yang bisa diikutinya. Kode yang membagi nilai
dengan cara yang tidak bisa dibuktikan aman oleh analisisnya ditolak alih-alih
dibocorkan, dan aturannya lebih ketat daripada aturan tracing collector. Itulah
sebabnya autofree adalah pilihan untuk lingkungan terbatas, bukan default.

## Kapan memakainya

- Anda tidak boleh mengirim collector (target embedded, WASM, kode mirip realtime).
- Anda ingin memori dilepas secara deterministik di akhir scope.
- Bukan untuk program biasa - collector lebih pemaaf
  ([Garbage Collection](ch04-02-garbage-collection.md)).

## Dibandingkan dengan collector

| | GC (default) | Autofree |
|---|---|---|
| Siapa yang membebaskan | Collector saat runtime | Kompiler, secara statis |
| Mengikuti data bersama | Ya | Hanya yang bisa dibuktikan |
| Jeda | Jeda penelusuran | Tidak ada |
| Batasan pada kode Anda | Tidak ada | Aturan lebih ketat |

## Referensi

| Flag | Efek |
|---|---|
| `-autofree` | Sisipkan free di akhir scope alih-alih mengumpulkan |

## Latihan

1. Bangun contohnya dengan dan tanpa `-autofree` dan amati bahwa keduanya mencetak hasil yang sama.
2. Jelaskan mengapa autofree tidak bisa mengikuti array yang disimpan di dua tempat.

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

## Berikutnya

[Referensi](ch04-04-references.md)
