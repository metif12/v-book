# Bölüm 12: I/O Projesi: Bir CLI Aracı Oluşturma

Bir komut satırı aracı, gerçek bir programın en küçük kullanışlı biçimidir: argümanları okur, dosyalar açar, hataları ele alır, çıktı yazar ve kabuğun üzerine işlem yapabileceği bir çıkış kodu döndürür. Bu bölüm bir tane inşa eder - `wc`'nin küçük bir klonu olan `wordcount` - ve onu önceki bölümlerdeki her şeyi bir anda alıştırmak için kullanır.

Bitmiş araç dosyalardaki ya da standart girdideki satırları, kelimeleri ve karakterleri sayar, `-l`, `-w` ve `-c` bayraklarını kabul eder, bir dosya eksik olduğunda devam eder ve bir şey başarısız olduğunda sıfırdan farklı çıkar. Her parça tam bir program olarak gösterilir, böylece okurken her birini çalıştırabilirsiniz.

## In this chapter

- [The Project](ch12-01-the-project.md)
- [Reading Input](ch12-02-reading-input.md)
- [Counting and Multiple Files](ch12-03-counting-and-multiple-files.md)
- [Flags and the Complete Tool](ch12-04-flags-and-the-complete-tool.md)
- [Testing the Tool](ch12-05-testing-the-tool.md)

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
