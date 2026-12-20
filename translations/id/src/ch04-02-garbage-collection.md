# Garbage Collection

Setiap alokasi heap butuh seseorang yang membebaskannya. Jawaban default V adalah
garbage collector: ia menemukan memori yang tidak lagi ditunjuk apa pun dan
merebutnya kembali. Sebagian besar program mempertahankan default itu dan tidak
pernah memikirkannya.

## Collector default

V memakai Boehm-Demers-Weiser conservative garbage collector kecuali Anda meminta
mode lain. "Conservative" berarti ia memperlakukan apa pun yang terlihat seperti
pointer sebagai pointer: ia mungkin menahan objek hidup sedikit lebih lama dari
perlunya, tetapi tidak pernah membebaskan objek yang masih dapat dijangkau.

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

Anda tidak pernah memanggil `free()` untuk ini. Kompensasinya sedikit CPU untuk
menelusuri, dan memori yang mungkin dikembalikan lebih lambat dari yang Anda
inginkan.

## Memilih mode

| Mode | Flag | Siapa yang membebaskan | Terbaik untuk |
|---|---|---|---|
| Boehm GC (default) | `-gc boehm` atau tidak ada | Collector | Program biasa, server, apa pun yang berjalan lama |
| Tanpa collector | `-gc none` | Anda, atau OS saat keluar | Alat berumur pendek, kompiler, batch job |
| Arena | `-prealloc` | Semuanya sekaligus, saat keluar | Pekerjaan batch sekali jalan, single-threaded |
| Autofree | `-autofree` | Kompiler menyisipkan free | Program yang tidak boleh menjalankan collector |

## -gc none

```bash
v -gc none main.v
```

Tidak ada yang dikumpulkan. Memori tetap ada sampai Anda membebaskannya atau proses
keluar. Untuk alat yang berjalan sekali lalu keluar - kompiler, konverter, skrip - itu
sering kali keuntungan besar: tanpa tracing, tanpa jeda, dan sistem operasi merebut
kembali semuanya saat keluar.

Yang Anda lepaskan: siklus referensi bocor, dan program berumur panjang bertumbuh
tanpa batas kecuali ia membebaskan secara manual dengan `unsafe { ptr.free() }` (lihat
[Manajemen Memori](ch04-ownership-and-memory.md)).

## -prealloc

```bash
v -prealloc main.v
```

Alokasi diambil dari arena besar, dan semuanya dibebaskan saat proses
keluar. Cocok untuk program berumur pendek, single-threaded, bergaya batch - bukan
server.

## -autofree

Kompiler menyisipkan free di tempat sebuah nilai berhenti dipakai. Ia lebih ketat
daripada collector: berbagi nilai dengan cara yang tidak bisa diikuti kompiler
ditolak alih-alih dibocorkan. [Autofree](ch04-03-autofree.md) membahasnya.

## Baru di 0.5.x

V 0.5.2 menambahkan dua fitur memori yang layak diketahui:

- **VGC** - collector mark-and-sweep tri-color konkuren yang ditulis dalam V
  (diterjemahkan dari Go), berdampingan dengan mode klasik di atas.
- **`-ownership`** - pemeriksa saat kompilasi opsional yang menolak pemakaian
  nilai setelah dipindahkan:

```bash
v -ownership file.v
```

```v ignore
fn main() {
    s1 := 'hello'.to_owned()
    s2 := s1          // s1 is moved into s2
    println(s1)       // error: use of moved value: `s1`
}
```

## Build race

`-race` membutuhkan collector default: `-gc none` dan `-prealloc` menyembunyikan
alokasi dari ThreadSanitizer. Program yang ingin Anda race-test adalah program
yang Anda jalankan di bawah GC.

## Menyelam lebih dalam

- Boehm menghentikan dunia saat menelusuri. Hot loop yang sensitif latensi harus
  sedikit mengalokasi, atau jedanya akan muncul di ekor distribusi.
- Memori tidak segera dikembalikan ke sistem operasi, jadi RSS sebuah proses
  bisa tetap tinggi setelah lonjakan. Itu normal untuk collector.
- `v -stats run main.v` melaporkan alokasi - ukur dulu sebelum mengganti mode.

## Referensi

| Flag | Efek |
|---|---|
| (default) / `-gc boehm` | Collector penelusuran Boehm |
| `-gc none` | Tanpa collector; pembersihan manual atau oleh OS |
| `-prealloc` | Alokasi arena, dibebaskan saat keluar |
| `-autofree` | Free yang disisipkan kompiler |
| `-ownership` | Pemeriksaan move saat kompilasi (bukan collector) |
| `-race` | Detektor race; membutuhkan collector default |

## Latihan

1. Bangun program yang sama dengan GC default dan dengan `-gc none`, lalu bandingkan output `v -stats run`.
2. Jelaskan mengapa server tidak sebaiknya dibangun dengan `-prealloc`.
3. Mengapa `-race` menolak bekerja dengan `-gc none`?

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

## Berikutnya

[Autofree](ch04-03-autofree.md)
