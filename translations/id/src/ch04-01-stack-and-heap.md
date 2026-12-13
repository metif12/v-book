# Stack dan Heap

Setiap nilai yang dibuat program berada di suatu tempat dalam memori. V memakai dua
wilayah untuk itu, dan perbedaannya menjelaskan sebagian besar arti "manajemen
memori": **stack** cepat, kecil dan otomatis; **heap** besar, fleksibel dan
butuh kebijakan untuk membebaskannya.

## Stack

Setiap pemanggilan fungsi mendapat frame di stack yang menampung variabel lokalnya dan
alamat kembalian. Stack bertumbuh dan menyusut seiring pemanggilan, dan frame
dibebaskan begitu fungsinya return - tanpa pembukuan, tanpa collector.

Yang berada di sana: nilai yang ukurannya diketahui saat kompilasi - angka,
boolean, rune, nilai struct, array berukuran tetap, pointer.

```v
struct Point {
    x int
    y int
}

fn main() {
    n := 42
    p := Point{x: 1, y: 2}
    println('${n} ${p}')
}
```
```output
42 Point{
    x: 1
    y: 2
}
```

## Heap

Heap untuk hal-hal yang ukuran atau masa hidupnya tidak diketahui saat fungsi
dikompilasi: array yang bertumbuh, string yang dibangun saat runtime, data yang
dikembalikan fungsi dan dipakai setelah frame-nya hilang.

```v
fn main() {
    mut big := []int{}
    for i in 0 .. 1000 {
        big << i
    }
    println(big.len)
}
```
```output
1000
```

Alokasi di heap lebih lambat daripada stack, dan - inilah bagian pentingnya -
sesuatu harus memutuskan kapan memori itu dibebaskan lagi. Itu tugas
[garbage collector](ch04-02-garbage-collection.md), [autofree](ch04-03-autofree.md),
atau Anda sendiri.

## Variabel bukanlah datanya

Untuk tipe dinamis, variabel menyimpan header kecil - pointer, panjang,
kapasitas - sementara elemennya berada di buffer heap. Menyalin variabel
menyalin header, bukan buffer:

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

Kedua nama melihat `[99, 2, 3]`. [Referensi](ch04-04-references.md) menyelam lebih dalam
tentang apa yang dibagi dan apa yang disalin.

## Nilai yang keluar

Nilai yang harus hidup lebih lama dari fungsinya tidak bisa tetap di frame stack
fungsi itu, jadi V menaruhnya di heap:

```v
fn make() []int {
    mut v := []int{}
    v << 1
    v << 2
    return v
}

fn main() {
    println(make())
}
```
```output
[1, 2]
```

## Anda tidak menempatkan nilai sendiri

Tidak ada `new` atau `malloc` di kode V normal. Kompiler memutuskan di mana
nilai ditempatkan; Anda memilih *kebijakan* memori (mode GC) dan, saat perlu,
Anda meminta alamat dengan `&`.

## Menyelam lebih dalam

- Stack kecil (paling banyak beberapa megabyte) dan heap dibatasi oleh mesin.
  Rekursi dalam menumbuhkan stack; data besar sebaiknya di heap.
- `unsafe { &x }` memberi Anda alamat nilai stack. Alamat itu valid hanya
  selama frame-nya hidup - jangan pernah mengembalikannya.
- `v -stats run main.v` melaporkan alokasi, cara jujur melihat apakah sebuah
  hot path berat di heap sebelum mengoptimalkannya.

## Referensi

| | Stack | Heap |
|---|---|---|
| Ukuran | Kecil, tetap per frame | Besar, bertumbuh sesuai kebutuhan |
| Kecepatan | Sangat cepat | Lebih lambat |
| Dibebaskan | Otomatis saat return | Oleh mode GC, autofree atau Anda |
| Menyimpan | Angka, bool, rune, struct, array tetap, pointer | Buffer array, tabel map, string, nilai yang keluar |
| Dibagi antar pemanggilan | Tidak | Ya, melalui header dan pointer |

## Latihan

1. Tebak di mana `x := 5`, `[2]int{}` dan `[1, 2, 3]` berada, lalu jelaskan satu per satu.
2. Tulis fungsi yang mengembalikan string yang dibangun lokal, dan jelaskan mengapa string itu bertahan setelah return.

## Berikutnya

[Garbage Collection](ch04-02-garbage-collection.md)
