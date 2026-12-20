# Bab 4: Kepemilikan dan Memori

Setiap program mengelola memori: ia membuat nilai, memakainya, dan akhirnya
harus melepaskannya. Bahasa-bahasa berbeda dalam siapa yang bertanggung jawab
atas langkah terakhir itu. Jawaban V adalah aman secara default - sebuah garbage
collector - dengan cara eksplisit untuk mengambil kendali saat Anda butuh.

Bab ini membangun model mentalnya. Kelima bagiannya menyelam lebih dalam:

- [Stack dan Heap](ch04-01-stack-and-heap.md) - di mana nilai berada.
- [Garbage Collection](ch04-02-garbage-collection.md) - kebijakan default untuk membebaskan memori.
- [Autofree](ch04-03-autofree.md) - membebaskan tanpa collector.
- [Referensi](ch04-04-references.md) - bagaimana nilai dibagi dan diubah.
- [Memory Internals](ch04-05-memory-internals.md) - layout, attributes and the collector reference.

## Modelnya dalam satu gambaran

Tiga pertanyaan mencakup seluruh bab ini:

1. **Di mana sebuah nilai berada?** Di stack (cepat, kecil, dibebaskan saat return) atau di heap (dinamis, dibagi, dibebaskan oleh sebuah kebijakan).
2. **Siapa yang membebaskan memori heap?** Secara default Boehm garbage collector. Anda bisa memilih `-gc none`, `-prealloc` atau `-autofree` sebagai gantinya.
3. **Siapa yang boleh mengubah sebuah nilai?** Hanya variabel `mut` atau argumen `mut` - dan untuk field struct, hanya field yang dideklarasikan `mut`.

## Menyalin versus berbagi

Tipe nilai menyalin saat assignment:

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
    println(a)
    println(b)
}
```
```output
Point{
    x: 1
    y: 2
}
Point{
    x: 99
    y: 2
}
```

`a` tidak berubah: `b` adalah salinan independen.

Array berperilaku berbeda - variabelnya adalah header yang menunjuk buffer
bersama:

```v
fn main() {
    mut a := [1, 2, 3]
    mut b := a
    b[0] = 99
    println(a)
}
```
```output
[99, 2, 3]
```

Keduanya mencetak `[99, 2, 3]`. Gunakan `.clone()` ketika Anda ingin array yang
independen. [Referensi](ch04-04-references.md) menjelaskan detailnya.

## Memilih kebijakan memori

| Situasi Anda | Gunakan |
|---|---|
| Program biasa, server | GC default - tidak perlu apa-apa |
| Alat berumur pendek atau batch job | `-gc none` |
| Pekerjaan batch sekali jalan, single-threaded | `-prealloc` |
| Anda tidak bisa mengirim collector | `-autofree` |
| Menangkap use-after-move saat kompilasi | `-ownership` |
| Anda ingin race-test | GC default ditambah `-race` |

Mode-mode itu dibandingkan di [Garbage Collection](ch04-02-garbage-collection.md).

## Baru di 0.5.x

V 0.5.2 menambahkan VGC (collector mark-and-sweep konkuren) dan pemeriksa
`-ownership` opsional yang menolak pemakaian nilai setelah dipindahkan. Keduanya
dibahas di [Garbage Collection](ch04-02-garbage-collection.md).

## Ringkasan

Sekarang Anda tahu bentuk cerita memori V: penempatan stack dan heap, GC secara
default, mode manual opsional, dan `mut` yang mengendalikan apa yang boleh
berubah. Di bab berikutnya kita melihat struct - cara utama mengelompokkan data
di V.

## Berikutnya

[Bab 5: Struct](ch05-structs.md)
