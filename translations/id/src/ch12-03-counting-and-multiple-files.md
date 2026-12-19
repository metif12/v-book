# Counting and Multiple Files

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

## Langkah 4: banyak file, dan error yang tidak menghentikan run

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

## Langkah 5: stdin dan kode keluar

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
