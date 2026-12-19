# Counting and Multiple Files

Naif sürüm iki ilginç şekilde yanlıştır. `split('\n')` satır sonuyla biten bir dosya için bir fazla satır sayar ve `split(' ')` iki boşluğun her dizisini boş bir kelime sayar:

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

`split_into_lines()` satır sonlarında böler ve boş bir son satır uydurmaz. `fields()` her boşluk dizisinde böler - boşluklar, sekmeler, satır sonları. Bir string üzerinde `len` bir alandır: bayt sayısı.

Sayaçları bir struct'a sarın, böylece programın geri kalanı onları tek bir değer olarak dolaştırabilir:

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

`replace` saymadan önce Windows satır sonlarını normalleştirir. Bu kozmetik değildir: `split_into_lines()` `\r`'yi atar ama `fields()` atmaz, bu yüzden bir CRLF dosyası her kelimenin sonuna yapışmış bir `\r` bırakırdı.

## Adım 4: birçok dosya ve çalışmayı durdurmayan hatalar

Bir `for` döngüsü artı `or` bloğunda `continue`, olağan CLI davranışını verir: kötü dosyayı bildir, iyi olanlarla devam et:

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

Hata için üretim tercihi `exit(1)` olurdu, ama ortada çıkmak kalan dosyaları atlardı, bu yüzden araç başarısızlığı kaydeder ve sonunda çıkar.

## Adım 5: stdin ve çıkış kodları

Dosya argümanı yokken bir Unix filtresi standart girdiyi okur. `os.get_raw_stdin()` ham baytları döndürür; `bytestr()` onları bir string'e çevirir. Blok `v no_run`'dur çünkü girdinin bitmesini bekler - onu etkileşimli değil, bir boru hattıyla çalıştırın:

```v no_run
import os

fn main() {
	data := os.get_raw_stdin()
	text := data.bytestr()
	println(text.fields().len)
}
```

`echo 'one two' | wordcount` gibi boru girdisi onu besler. `get_raw_stdin`'in girdinin bitmesini beklediğini unutmayın - borular ve yönlendirmeler içindir, bir istem için değil. Etkileşimli bir soru için bunun yerine `os.input('name? ')` vardır.

Çıkış kodları bir CLI'ın kabuğa başarıyı bildirme yoludur. `exit(0)` başarı demektir, sıfır olmayan her değer başarısızlık demektir ve kabuk sayıyı görür: bir V programında `exit(3)`, `$LASTEXITCODE` (PowerShell) ya da `$?` (sh) değerini 3 yapar. `exit`'ten sonraki kod ulaşılamazdır ve derleyici bunun hakkında uyarır.
