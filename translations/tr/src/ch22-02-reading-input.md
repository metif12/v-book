# Girdiyi okumak

### Adım 1: argümanları okuma

`os.args` süreç argüman listesidir. `0` indeksi çalıştırılabilir dosyanın kendisidir, yani kullanıcının argümanları `1`'den başlar:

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

Argümansız çalıştırın ve kullanım satırını alırsınız. `wordcount notes.txt` olarak çalıştırın ve `os.args[1]` `notes.txt` olur.

### Adım 2: bir dosyayı okuma

`os.read_file` bir `!string` döndürür: ya dosyanın içeriği ya da bir hata. Result'ı ele almak zorundasınız - V hatası yok sayılan bir çağrıyı derlemeyi reddeder:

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

`or { ... }` bloğu yalnızca başarısızlıkta çalışır ve içinde `err` hata değeridir. `panic(err)` programı durdurur ve mesajı yazdırır; gerçek bir CLI bunun yerine dostça bir satır yazdırıp çıkar, bunu 5. adım yapar.
