# Bölüm 12: I/O Projesi: Bir CLI Aracı Oluşturma

Bir komut satırı aracı, gerçek bir programın en küçük kullanışlı biçimidir: argümanları okur, dosyalar açar, hataları ele alır, çıktı yazar ve kabuğun üzerine işlem yapabileceği bir çıkış kodu döndürür. Bu bölüm bir tane inşa eder - `wc`'nin küçük bir klonu olan `wordcount` - ve onu önceki bölümlerdeki her şeyi bir anda alıştırmak için kullanır.

Bitmiş araç dosyalardaki ya da standart girdideki satırları, kelimeleri ve karakterleri sayar, `-l`, `-w` ve `-c` bayraklarını kabul eder, bir dosya eksik olduğunda devam eder ve bir şey başarısız olduğunda sıfırdan farklı çıkar. Her parça tam bir program olarak gösterilir, böylece okurken her birini çalıştırabilirsiniz.

## Ne inşa ediyoruz

```
wordcount/
  v.mod
  main.v
```

Bu boyutta bir araç için tek dosya yeterlidir. `main.v` sayma mantığını, argüman ayrıştırıcıyı ve `fn main`'i tutar; bir test dosyası sonra yanına gelir.

## Proje kurulumu

`v init` modül dosyasını ve bir hello-world `main.v` oluşturur:

```bash
mkdir wordcount
cd wordcount
v init
```

Proje adını taşıyan bir `v.mod` ve `Hello World!` yazdıran bir `main.v` yazar. Bundan sonra `main.v`'i kendi kodumuzla değiştirir ve `v run .` ile çalıştırırız.

## Temeller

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

### Adım 3: satırları, kelimeleri ve karakterleri sayma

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

### Adım 4: birçok dosya ve çalışmayı durdurmayan hatalar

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

### Adım 5: stdin ve çıkış kodları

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

### Adım 6: bayraklar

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

### Adım 7: tam araç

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

## Sayma kodunu test etme

Küçük bir fonksiyon için `assert` tüm test çerçevesidir:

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

Bir projede her `test_` fonksiyonu bir `_test.v` dosyasında yaşar ve `v test .` onları çalıştırır:

```v ignore
module main

fn test_word_count() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
}
```

Burada iki ayrıntı önemlidir. Bu V sürümünde test dosyası, kardeş dosyalardaki fonksiyonları görmek için `module main` bildirmelidir - bildirim olmadan `v test .` `unknown function: word_count` bildirir. Ve bir test dosyasında `fn main` yoktur; çalıştırıcıyı `v test` sağlar.

```bash
v test .
```

## Derinlemesine

**Baytlar karakter değildir.** `text.len` UTF-8 baytlarını sayar, yani `'héllo'` 6 bayttır ama 5 karakterdir. `len_utf8()` kod noktalarını sayar:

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

Bir `wc -c` klonu için baytlar doğrudur; bir UI'daki "karakterler" için `len_utf8()` kullanın. İkisi de grapheme kümelerini saymaz - cilt tonu değiştiricili bir emoji birkaç kod noktasıdır - `graphemes()`'in var olmasının nedeni budur.

**Satır sonları.** `split_into_lines()` `\n`, `\r\n` ve `\r` kabul eder ve sonlandırıcıyı atar. `fields()` yalnızca boşluk, sekme ve satır sonunu boşluk sayar, bu yüzden başıboş bir `\r` bir kelimeye yapışık kalır. Erken normalleştirin.

**Büyük bir dosyayı akıtma.** `os.read_file` tüm dosyayı belleğe yükler. Çok gigabaytlık bir log için bir seferde bir tampon okuyun:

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

`read` tamponu doldurur ve kaç bayt okuduğunu döndürür; `0` dosya sonu demektir. Aynı program tüm dosyayı hiç tutmadan tamponda `\n` arayarak satırları sayabilir.

**Satırları okuma.** Birimin satır olduğu durumda `os.read_lines` kısa biçimdir - satır sonlandırıcılarını atar:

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

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| `text.split('\n').len` | Dosya satır sonuyla bittiğinde bir fazla satır sayar | `text.split_into_lines().len` |
| `text.split(' ').len` | Tekrarlanan boşluklar, sekmeler ve satır sonları için boş kelimeler sayar | `text.fields().len` |
| İşleyicisiz `os.read_file(path)` | Derleme hatası: `os.read_file() returns !string, so it should have either an or {} block, or ! at the end` | `or { ... }` ya da `!` ekleyin |
| `fn main() !` | Derleme hatası: `function main cannot return values` | Hataları `main` içinde ele alın ya da mantığı `!` döndüren bir yardımcıya taşıyın |
| `exit()`'ten sonraki kod | Uyarı: unreachable code after a `@[noreturn]` call | Silin ya da yeniden yapılandırın |
| `defer` içinde hata yönetimi | Derleme hatası: error propagation not allowed inside `defer` blocks | Hatayı orada ele alın: `os.rm(path) or {}` |
| Bir `_test.v` dosyası kardeş bir fonksiyonu göremiyor | `v test` `unknown function` bildirir | İki dosyada da `module main` bildirin ya da kodu adlandırılmış bir modüle taşıyın |

## Başvuru

| API | İmza (kullanıldığı gibi) | Notlar |
|---|---|---|
| `os.args` | `[]string` | `[0]` çalıştırılabilir dosyadır |
| `os.read_file(path)` | `!string` | Tüm dosya belleğe |
| `os.read_lines(path)` | `![]string` | Sonlandırıcılar atılır |
| `os.write_file(path, text)` | `!` | Oluşturur ya da kısaltır |
| `os.open(path)` | `!File` | Akışlı okumalar için |
| `os.get_raw_stdin()` | `[]u8` | Standart girdiden baytlar |
| `os.input(prompt)` | `string` | Etkileşimli satır |
| `exit(code)` | noreturn | Süreç çıkış durumu |
| `eprintln(s)` | - | Standart hata |
| `text.split_into_lines()` | `[]string` | `\n`, `\r\n`, `\r` ele alır |
| `text.fields()` | `[]string` | Her boşlukta böler |
| `text.len` / `text.len_utf8()` | `int` | Bayt / kod noktaları |

## Alıştırmalar

1. `os.read_lines` ve bir döngü kullanarak yalnızca en uzun satırın uzunluğunu yazdıran bir `-L` bayrağı ekleyin.
2. `wordcount`'un toplamdan önce dosya başına bir satır yazdırmasını sağlayın, `a.txt: 2 5 24` gibi, ve genel toplamı sonda tutun.
3. Araca kullanımı yazdırıp `0` koduyla çıkan bir `--help` bayrağı verin ve yanlış bir bayrağın `2` koduyla çıkmasını sağlayın.

Sırada, [Bölüm 13: Fonksiyonel Özellikler](ch13-functional-features.md) V'nin fonksiyonel tarafına dönüyor.
