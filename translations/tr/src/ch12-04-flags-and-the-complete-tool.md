# Flags and the Complete Tool

Gerçek araçlar yolların yanı sıra seçenekleri de okur. Her argüman üzerinde bir `match`, küçük bir araç için yeterlidir:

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

Standart kütüphane GNU tarzı ayrıştırıcılar için bir `flag` modülü de sunar; seçenek listesi birkaç taneyi aşınca kullanmaya değer.

## Adım 7: tam araç

Parçaları bir araya getirmek - argümanlar, dosyalar ya da stdin, hata bildirimi ve bir çıkış kodu:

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

Bu blok `v no_run` olarak işaretlidir çünkü argümansız başlatıldığında stdin okur - bir test düzeneğinde çalıştırmak sonsuza kadar girdi beklerdi. Yine de CI tarafından derlenir ve kendiniz de çalıştırabilirsiniz:

```bash
v run . notes.txt
echo 'one two' | v run .
```

`eprintln` standart hataya yazar, böylece hata satırları standart çıktıdaki sayılarla asla karışmaz - sayılar borulanabilir kalır.
