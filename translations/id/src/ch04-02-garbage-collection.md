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
[Manajemen Memori](ch18-memory-management.md)).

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

## Berikutnya

[Autofree](ch04-03-autofree.md)
