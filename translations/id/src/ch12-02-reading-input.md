# Reading Input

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
