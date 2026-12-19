# Bab 18: Manajemen Memori Mendalam

Setiap nilai dalam program hidup di suatu tempat: di frame stack sebuah fungsi, atau di heap tempat ia bisa hidup lebih lama dari frame yang membuatnya. Siapa yang membebaskan memori heap setelahnya - garbage collector, kompiler, atau Anda - adalah pilihan yang dibahas bab ini. Jawaban default V bekerja untuk hampir setiap program; sisa bab ini untuk kasus-kasus di mana Anda butuh yang lain.


## In this chapter

- [Stack, Heap and the Collector](ch18-01-stack-heap-and-the-collector.md)
- [Memory Strategies](ch18-02-memory-strategies.md)

## Menyelam lebih dalam

### VGC: collector milik V

V juga menyertakan collector-nya sendiri, ditulis dalam V: `-gc vgc`. Ia adalah collector mark-and-sweep tri-color konkuren dengan penandaan paralel dan alokasi size-class, dan karena ia kode V plus satu header platform kecil, ia juga bekerja saat cross-compiling. Ia dipilih secara eksplisit:

```v
fn main() {
    $if vgc ? {
        println('using VGC')
    } $else {
        println('using another mode')
    }
}
```
```output
using another mode
```

Boehm masih default; `-gc vgc` bersifat opt-in. Mode yang tersedia tercantum di referensi.

### Pemeriksaan kepemilikan: `-ownership`

V punya sistem kepemilikan opsional, terinspirasi Rust, yang menangkap use-after-move saat kompilasi. Ia mati secara default dan diaktifkan dengan `-ownership`. Ia melacak nilai yang dimiliki - string yang dibuat dengan `.to_owned()` atau `.clone()`, dan agregat yang berisi field pemilik - dan menolak pemakaian satu nilai setelah dipindahkan:

```v ignore
fn main() {
    s1 := 'hello'.to_owned()
    s2 := s1          // s1 is moved into s2
    println(s1)       // error: use of moved value: `s1`
}
```

Assignment pada nilai yang dimiliki memindahkannya; meneruskannya ke fungsi by value juga memindahkannya. `.clone()` membuat salinan independen, dan `&` meminjam tanpa memindahkan:

```v
fn length(s &string) int {
    return s.len
}

fn main() {
    s := 'hello'
    n := length(&s)
    println(n)
    println(s)
}
```
```output
5
hello
```

Mode ownership mendefinisikan flag kompilasi `ownership`, sehingga kode bisa menyesuaikan diri:

```v
fn main() {
    $if ownership ? {
        println('ownership checking on')
    } $else {
        println('ownership checking off')
    }
}
```
```output
ownership checking off
```

Ia pemeriksa, bukan pengganti collector: program bisa dibangun dengan `-ownership` dan mode GC apa pun. Jalankan pada program yang sudah bekerja, dan perbaiki apa yang dilaporkannya - atau biarkan mati, seperti yang dilakukan sebagian besar program.

### Tata letak struct: `sizeof`, packing dan penempatan heap

`sizeof` dan `__offsetof` mengekspos apa yang diputuskan kompiler tentang sebuah tipe:

```v
struct Mixed {
    a u8
    b int
    c f64
}

fn main() {
    println(sizeof(int))
    println(sizeof(u8))
    println(sizeof(bool))
    println(sizeof(f64))
    println(sizeof(string))
    println(sizeof([]int))
    println(sizeof(Mixed))
    println(__offsetof(Mixed, a))
    println(__offsetof(Mixed, b))
    println(__offsetof(Mixed, c))
}
```
```output
8
1
1
8
24
48
24
0
8
16
```

Angka-angka ini untuk build 64-bit. Struct diberi padding agar setiap field mulai di offset yang sejajar - itulah sebabnya `Mixed` lebih besar dari jumlah field-nya. `@[packed]` menghapus padding ketika ukuran lebih penting daripada kecepatan:

```v
@[packed]
struct Packed {
    a u8
    b int
}

struct Normal {
    a u8
    b int
}

fn main() {
    println(sizeof(Packed))
    println(sizeof(Normal))
}
```
```output
9
16
```

`@[heap]` adalah arah sebaliknya: ia memberi tahu kompiler untuk selalu mengalokasikan struct di heap, yang penting ketika referensi ke sana harus hidup lebih lama dari fungsi yang membuatnya:

```v
@[heap]
struct Node {
mut:
    value int
}

fn make_node(value int) &Node {
    return &Node{value: value}
}

fn main() {
    node := make_node(7)
    println(node.value)
}
```
```output
7
```

### Struct of arrays: `@[soa]`

Untuk data yang dipindai field demi field - partikel, entity, kolom tabel - array of structs membuang cache: setiap elemen menyeret semua field-nya. `@[soa]` membuat backend C menghasilkan tipe struct-of-arrays pendamping untuk sebuah struct: satu array per field, plus `len` dan `cap`, dengan helper `_new`, `_push`, `_get`, `_free` dan terkait. Pendampingnya adalah tipe level C, jadi Anda menjangkaunya lewat interop C:

```v
@[soa]
struct Particle {
    id   int
    name string
}

@[typedef]
struct C.Particle_SOA {
    len  int
    cap  int
    id   &int
    name &string
}

fn C.Particle_SOA_new(int, int) C.Particle_SOA
fn C.Particle_SOA_push(&C.Particle_SOA, Particle)
fn C.Particle_SOA_get(C.Particle_SOA, int) Particle
fn C.Particle_SOA_free(&C.Particle_SOA)

fn main() {
    mut soa := C.Particle_SOA_new(0, 2)
    for i in 0 .. 5 {
        C.Particle_SOA_push(&soa, Particle{id: i * 10, name: 'p' + i.str()})
    }
    last := C.Particle_SOA_get(soa, 4)
    println('${soa.len}:${soa.cap}:${last.id}:${last.name}')
    C.Particle_SOA_free(&soa)
    println('${soa.len}:${soa.cap}')
}
```
```output
5:8:40:p4
0:0
```

Menelusuri setiap `id` hanya menyentuh array `id` - itulah inti tata letaknya.

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| Memakai `byte` | `byte(65)` adalah `unknown function: byte` | Pakai `u8`; `sizeof(u8) == 1` |
| `-gc none` di program berumur panjang | Memori bertumbuh tanpa batas | Pertahankan collector, pakai `-autofree`, atau bebaskan manual |
| `-prealloc` di server | Arena dibebaskan sekaligus, bukan per request | Pakai collector atau arena berscope `arena` |
| Meneruskan string yang dimiliki dua kali dengan `-ownership` | Compile error: use of moved value | `.clone()` atau teruskan `&s` |
| Memakai nilai setelah `free()` | Perilaku tak terdefinisi - memorinya bisa dipakai ulang | Bebaskan hanya yang tidak dipakai lagi |
| Mengira assignment `[]int` menyalin | Kedua nama berbagi buffer | Panggil `.clone()` |
| Mencetak alamat seolah stabil | Ia berubah antar run dan build | Jangan pernah membandingkan alamat hasil cetak |

## Referensi

### Flag collector dan memori

| Flag | Efek |
|---|---|
| (default) / `-gc boehm` | Collector konservatif Boehm |
| `-gc boehm_full`, `-gc boehm_incr` | Koleksi penuh / inkremental-generasional |
| `-gc boehm_full_opt`, `-gc boehm_incr_opt` | Varian teroptimasi dari keduanya |
| `-gc boehm_leak` | Mode deteksi kebocoran untuk `gc_check_leaks()` |
| `-gc none` | Tanpa collector; bebaskan manual atau biarkan OS membersihkan |
| `-gc vgc` | Collector mark-and-sweep konkuren milik V |
| `-autofree` | Sisipkan free di tempat nilai mati |
| `-manualfree` | Jangan sisipkan |
| `-prealloc` | Alokasi arena untuk program batch berumur pendek |
| `-ownership` | Pemeriksaan move/borrow saat kompilasi |
| `-race` | Detektor race; tidak memakai GC dan tidak memakai `-prealloc` |

### Atribut alokasi

| Atribut | Efek |
|---|---|
| `@[heap]` | Selalu alokasikan struct di heap |
| `@[packed]` | Hapus padding antar field |
| `@[soa]` | Hasilkan tipe pendamping struct-of-arrays |

### Fungsi runtime

| Fungsi | Arti |
|---|---|
| `gc_collect()` | Jalankan koleksi sekarang (jika ada collector) |
| `gc_heap_usage()` | `GCHeapUsage{heap_size, free_bytes, total_bytes, unmapped_bytes, bytes_since_gc}` |
| `gc_memory_use()` | Byte blok teralokasi yang sedang terpakai |
| `gc_check_leaks()` | Laporkan kebocoran di bawah `-gc boehm_leak`; no-op jika tidak |
| `free(ptr)` | Bebaskan sebuah pointer (di `unsafe`) |
| `container.free()` | Bebaskan array, map atau string (di `unsafe`) |

### Kondisi saat kompilasi

| Kondisi | True ketika |
|---|---|
| `prealloc` | Dibangun dengan `-prealloc` |
| `autofree` | Dibangun dengan `-autofree` |
| `ownership ?` | Dibangun dengan `-ownership` |
| `gcboehm` | Memakai Boehm |
| `vgc ?` | Memakai VGC |

## Latihan

1. Jalankan contoh heap-usage dengan GC default dan dengan `-gc none`, lalu jelaskan setiap boolean.
2. Tulis struct dengan field string, teruskan by value ke sebuah fungsi dua kali di bawah `-ownership`, baca error-nya, lalu perbaiki dengan parameter `&`.
3. Tambahkan `@[packed]` pada struct berisi `u8` dan `int`, lalu bandingkan `sizeof` dengan dan tanpanya.

## Berikutnya

[Bab 19: Tooling](ch19-tooling.md)
