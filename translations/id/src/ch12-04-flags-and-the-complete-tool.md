# Flags and the Complete Tool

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

## Langkah 7: alat lengkap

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
