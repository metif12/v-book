# Bab 12: Proyek I/O: Membangun Alat CLI

Alat command-line adalah bentuk berguna terkecil dari program sungguhan: ia membaca argumen, membuka file, menangani error, menulis output, dan mengembalikan kode keluar yang bisa ditindaklanjuti shell. Bab ini membangun satu - `wordcount`, tiruan kecil `wc` - dan memakainya untuk melatih semua dari bab-bab sebelumnya sekaligus.

Alat yang selesai menghitung baris, kata dan karakter dalam file atau pada standard input, menerima flag `-l`, `-w` dan `-c`, tetap berjalan ketika satu file tidak ada, dan keluar non-nol ketika ada yang gagal. Setiap bagian ditampilkan sebagai program lengkap, jadi Anda bisa menjalankan masing-masing saat membacanya.

## In this chapter

- [The Project](ch12-01-the-project.md)
- [Reading Input](ch12-02-reading-input.md)
- [Counting and Multiple Files](ch12-03-counting-and-multiple-files.md)
- [Flags and the Complete Tool](ch12-04-flags-and-the-complete-tool.md)
- [Testing the Tool](ch12-05-testing-the-tool.md)

## Menyelam lebih dalam

**Byte bukan karakter.** `text.len` menghitung byte UTF-8, jadi `'héllo'` adalah 6 byte tetapi 5 karakter. `len_utf8()` menghitung code point:

```v
fn main() {
	s := 'héllo'
	println(s.len)
	println(s.len_utf8())
}
```
```output
6
5
```

Untuk tiruan `wc -c` byte adalah yang benar; untuk "karakter" di UI, pakai `len_utf8()`. Keduanya tidak menghitung grapheme cluster - emoji dengan modifier warna kulit adalah beberapa code point - itulah sebabnya `graphemes()` ada.

**Akhir baris.** `split_into_lines()` menerima `\n`, `\r\n` dan `\r`, dan membuang terminatornya. `fields()` hanya menganggap spasi, tab dan baris baru sebagai whitespace, jadi `\r` yang tersisa tetap menempel pada kata. Normalkan lebih awal.

**Streaming file besar.** `os.read_file` memuat seluruh file ke memori. Untuk log berukuran gigabyte, baca satu buffer sekaligus:

```v
import os

fn main() {
	path := 'data.txt'
	os.write_file(path, 'abcdefghij') or { panic(err) }
	mut f := os.open(path) or { panic(err) }
	mut total := 0
	mut buf := []u8{len: 4}
	for {
		n := f.read(mut buf) or { break }
		if n == 0 {
			break
		}
		total += n
	}
	f.close()
	println(total)
}
```
```output
10
```

`read` mengisi buffer dan mengembalikan berapa byte yang dibacanya; `0` berarti akhir file. Program yang sama bisa menghitung baris dengan memindai buffer untuk `\n` tanpa pernah menyimpan seluruh file.

**Membaca baris.** Ketika baris adalah satuannya, `os.read_lines` adalah bentuk singkatnya - ia membuang terminator baris:

```v
import os

fn main() {
	os.write_file('lines.txt', 'alpha\nbeta\n') or { panic(err) }
	lines := os.read_lines('lines.txt') or { panic(err) }
	println(lines.len)
	println(lines[0])
}
```
```output
2
alpha
```

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| `text.split('\n').len` | Menghitung satu baris ekstra ketika file diakhiri baris baru | `text.split_into_lines().len` |
| `text.split(' ').len` | Menghitung kata kosong untuk spasi, tab dan baris baru berulang | `text.fields().len` |
| `os.read_file(path)` tanpa penangan | Compile error: `os.read_file() returns !string, so it should have either an or {} block, or ! at the end` | Tambahkan `or { ... }` atau `!` |
| `fn main() !` | Compile error: `function main cannot return values` | Tangani error di dalam `main`, atau pindahkan logika ke helper yang mengembalikan `!` |
| Kode setelah `exit()` | Peringatan: unreachable code after a `@[noreturn]` call | Hapus, atau susun ulang |
| Penanganan error di `defer` | Compile error: error propagation not allowed inside `defer` blocks | Tangani error di sana: `os.rm(path) or {}` |
| File `_test.v` tidak bisa melihat fungsi sebelah | `v test` melaporkan `unknown function` | Deklarasikan `module main` di kedua file, atau pindahkan kode ke modul bernama |

## Referensi

| API | Signature (yang dipakai) | Catatan |
|---|---|---|
| `os.args` | `[]string` | `[0]` adalah executable |
| `os.read_file(path)` | `!string` | Seluruh file ke memori |
| `os.read_lines(path)` | `![]string` | Terminator dibuang |
| `os.write_file(path, text)` | `!` | Membuat atau memotong |
| `os.open(path)` | `!File` | Untuk pembacaan streaming |
| `os.get_raw_stdin()` | `[]u8` | Byte dari standard input |
| `os.input(prompt)` | `string` | Baris interaktif |
| `exit(code)` | noreturn | Status keluar proses |
| `eprintln(s)` | - | Standard error |
| `text.split_into_lines()` | `[]string` | Menangani `\n`, `\r\n`, `\r` |
| `text.fields()` | `[]string` | Memecah pada whitespace apa pun |
| `text.len` / `text.len_utf8()` | `int` | Byte / code point |

## Latihan

1. Tambahkan flag `-L` yang hanya mencetak panjang baris terpanjang, memakai `os.read_lines` dan sebuah loop.
2. Buat `wordcount` mencetak baris per file sebelum total, seperti `a.txt: 2 5 24`, dan pertahankan grand total di akhir.
3. Beri alat itu flag `--help` yang mencetak usage dan keluar dengan kode `0`, dan buat flag yang salah keluar dengan kode `2`.

Berikutnya, [Bab 13: Fitur Fungsional](ch13-functional-features.md) beralih ke sisi fungsional V.
