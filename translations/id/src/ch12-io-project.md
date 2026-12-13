# Bab 12: Proyek I/O: Membangun Alat CLI

Alat command-line adalah bentuk berguna terkecil dari program sungguhan: ia membaca argumen, membuka file, menangani error, menulis output, dan mengembalikan kode keluar yang bisa ditindaklanjuti shell. Bab ini membangun satu - `wordcount`, tiruan kecil `wc` - dan memakainya untuk melatih semua dari bab-bab sebelumnya sekaligus.

Alat yang selesai menghitung baris, kata dan karakter dalam file atau pada standard input, menerima flag `-l`, `-w` dan `-c`, tetap berjalan ketika satu file tidak ada, dan keluar non-nol ketika ada yang gagal. Setiap bagian ditampilkan sebagai program lengkap, jadi Anda bisa menjalankan masing-masing saat membacanya.

## Apa yang kita bangun

```
wordcount/
  v.mod
  main.v
```

Satu file cukup untuk alat sebesar ini. `main.v` berisi logika penghitungan, parser argumen dan `fn main`; file test menyertainya nanti.

## Penyiapan proyek

`v init` membuat file modul dan `main.v` hello-world:

```bash
mkdir wordcount
cd wordcount
v init
```

Ia menulis `v.mod` dengan nama proyek, dan `main.v` yang mencetak `Hello World!`. Mulai sekarang kita mengganti `main.v` dengan kode kita sendiri dan menjalankannya dengan `v run .`.

## Dasarnya

### Langkah 1: baca argumen

`os.args` adalah daftar argumen proses. Indeks `0` adalah executable itu sendiri, jadi argumen pengguna mulai dari `1`:

```v
import os

fn main() {
	if os.args.len < 2 {
		println('usage: wordcount <file>')
		return
	}
	println('counting ${os.args[1]}')
}
```
```output
usage: wordcount <file>
```

Jalankan tanpa argumen dan Anda mendapat baris usage. Jalankan sebagai `wordcount notes.txt` dan `os.args[1]` adalah `notes.txt`.

### Langkah 2: baca file

`os.read_file` mengembalikan `!string`: isi file atau error. Anda harus menangani result-nya - V menolak mengompilasi pemanggilan yang error-nya diabaikan:

```v
import os

fn main() {
	path := 'sample.txt'
	os.write_file(path, 'the quick brown fox\njumps over the lazy dog\n') or { panic(err) }
	text := os.read_file(path) or { panic(err) }
	println(text)
}
```
```output
the quick brown fox
jumps over the lazy dog
```

Blok `or { ... }` berjalan hanya saat gagal, dan `err` adalah nilai error di dalamnya. `panic(err)` menghentikan program dan mencetak pesannya; CLI sungguhan mencetak satu baris ramah lalu keluar, yang dilakukan langkah 5.

### Langkah 3: hitung baris, kata dan karakter

Versi naif salah dalam dua hal menarik. `split('\n')` menghitung satu baris ekstra untuk file yang diakhiri baris baru, dan `split(' ')` menganggap setiap dua spasi berurutan sebagai kata kosong:

```v
fn main() {
	text := 'the quick brown fox\njumps over the lazy dog\n'
	println(text.split('\n').len)
	println(text.split_into_lines().len)
	println(text.split(' ').len)
	println(text.fields().len)
	println(text.len)
}
```
```output
3
2
8
9
44
```

`split_into_lines()` memecah pada akhir baris dan tidak mengarang baris terakhir yang kosong. `fields()` memecah pada setiap rentetan whitespace - spasi, tab, baris baru. `len` pada string adalah field: jumlah byte.

Bungkus penghitungnya dalam struct agar sisa program bisa meneruskannya sebagai satu nilai:

```v
struct Stats {
mut:
	lines int
	words int
	chars int
}

fn count(text string) Stats {
	normalized := text.replace('\r\n', '\n')
	return Stats{
		lines: normalized.split_into_lines().len
		words: normalized.fields().len
		chars: text.len
	}
}

fn main() {
	s := count('one two\nthree\n')
	println('${s.lines} ${s.words} ${s.chars}')
}
```
```output
2 3 14
```

`replace` menormalkan akhir baris Windows sebelum menghitung. Itu bukan kosmetik: `split_into_lines()` membuang `\r`, tetapi `fields()` tidak, jadi file CRLF akan meninggalkan `\r` menempel di akhir setiap kata.

### Langkah 4: banyak file, dan error yang tidak menghentikan run

Loop `for` plus `continue` di blok `or` memberi perilaku CLI yang biasa: laporkan file yang buruk, lanjutkan yang baik:

```v
import os

fn main() {
	os.write_file('a.txt', 'one two\nthree\n') or { panic(err) }
	for path in ['a.txt', 'missing.txt'] {
		text := os.read_file(path) or {
			println('cannot read ${path}')
			continue
		}
		println('${path}: ${text.len} bytes')
	}
}
```
```output
a.txt: 14 bytes
cannot read missing.txt
```

`exit(1)` adalah pilihan produksi untuk error itu, tetapi keluar di tengah akan melewati file sisanya, jadi alat mencatat kegagalan dan keluar di akhir.

### Langkah 5: stdin dan kode keluar

Tanpa argumen file, filter Unix membaca standard input. `os.get_raw_stdin()` mengembalikan byte mentah; `bytestr()` mengubahnya menjadi string. Blok ini `v no_run` karena ia menunggu input berakhir - jalankan dengan pipe, bukan secara interaktif:

```v no_run
import os

fn main() {
	data := os.get_raw_stdin()
	text := data.bytestr()
	println(text.fields().len)
}
```

Input yang dipipe seperti `echo 'one two' | wordcount` memberinya makan. Perhatikan bahwa `get_raw_stdin` menunggu input berakhir - ia dimaksudkan untuk pipe dan redirect, bukan untuk prompt. Untuk pertanyaan interaktif, `os.input('name? ')` tersedia.

Kode keluar adalah cara CLI melaporkan sukses ke shell. `exit(0)` berarti sukses, nilai non-nol apa pun berarti gagal, dan shell melihat angkanya: `exit(3)` dalam program V membuat `$LASTEXITCODE` (PowerShell) atau `$?` (sh) bernilai 3. Kode setelah `exit` tidak terjangkau, dan kompiler memperingatkannya.

### Langkah 6: flag

Alat sungguhan membaca opsi selain path. `match` atas setiap argumen cukup untuk alat kecil:

```v
struct Options {
mut:
	lines bool
	words bool
	chars bool
	files []string
}

fn parse(args []string) Options {
	mut o := Options{}
	for a in args {
		match a {
			'-l' { o.lines = true }
			'-w' { o.words = true }
			'-c' { o.chars = true }
			else { o.files << a }
		}
	}
	return o
}

fn main() {
	o := parse(['-l', 'a.txt', '-c'])
	println('${o.lines} ${o.words} ${o.chars} ${o.files}')
}
```
```output
true false true ['a.txt']
```

Standard library juga menyertakan modul `flag` untuk parser bergaya GNU; layak dipakai begitu daftar opsi bertumbuh melebihi beberapa.

### Langkah 7: alat lengkap

Menyatukan potongan-potongannya - argumen, file atau stdin, pelaporan error dan kode keluar:

```v no_run
import os

struct Stats {
mut:
	lines int
	words int
	chars int
}

fn (mut s Stats) add(text string) {
	normalized := text.replace('\r\n', '\n')
	s.lines += normalized.split_into_lines().len
	s.words += normalized.fields().len
	s.chars += text.len
}

fn count_file(path string, mut total Stats) ! {
	text := os.read_file(path)!
	total.add(text)
}

fn main() {
	paths := os.args[1..]
	mut total := Stats{}
	if paths.len == 0 {
		total.add(os.get_raw_stdin().bytestr())
	} else {
		mut failed := false
		for path in paths {
			count_file(path, mut total) or {
				eprintln('wordcount: ${err}')
				failed = true
				continue
			}
		}
		if failed {
			exit(1)
		}
	}
	println('${total.lines} ${total.words} ${total.chars}')
}
```

Blok ini ditandai `v no_run` karena ia membaca stdin saat dimulai tanpa argumen - menjalankannya di harness test akan menunggu input selamanya. Ia tetap dikompilasi CI, dan Anda bisa menjalankannya sendiri:

```bash
v run . notes.txt
echo 'one two' | v run .
```

`eprintln` menulis ke standard error, jadi baris error tidak pernah bercampur dengan hitungan di standard output - hitungannya tetap bisa dipipe.

## Menguji kode penghitungan

`assert` adalah seluruh framework testing untuk fungsi kecil:

```v
fn word_count(text string) int {
	return text.fields().len
}

fn main() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
	println('assertions passed')
}
```
```output
assertions passed
```

Dalam proyek, setiap fungsi `test_` berada di file `_test.v` dan `v test .` menjalankannya:

```v ignore
module main

fn test_word_count() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
}
```

Dua detail penting di sini. File test harus mendeklarasikan `module main` untuk melihat fungsi dari file sebelahnya di versi V ini - tanpa deklarasi itu `v test .` melaporkan `unknown function: word_count`. Dan file test tidak punya `fn main`; `v test` menyediakan runner-nya.

```bash
v test .
```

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
