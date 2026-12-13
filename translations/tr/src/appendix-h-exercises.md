# Alıştırmalar

Her alıştırma ait olduğu bölümü adlandırır. Çözümü okumadan önce problemi deneyin — çözüm o bölümde yazılacağı şekilde yazılmıştır ve ikisini karşılaştırmak meselenin kendisidir.

## Başlangıç

**1. Bir bükülmeli merhaba.** İlk komut satırı argümanını, yoksa `hello` yazdıran bir program yazın. *(Bölüm 1)*

```v
import os

fn main() {
	name := if os.args.len > 1 { os.args[1] } else { 'hello' }
	println(name)
	assert name in ['hello', 'world']
}
```
```output
hello
```

**2. Bir dikdörtgen.** `w` ve `h` alanları, `area() int` ve `is_square() bool` metotları olan bir `Rect` struct'ı yazın. *(Bölüm 5)*

```v
struct Rect {
	w int
	h int
}

fn (r Rect) area() int {
	return r.w * r.h
}

fn (r Rect) is_square() bool {
	return r.w == r.h
}

fn main() {
	square := Rect{
		w: 3
		h: 3
	}
	wide := Rect{
		w: 4
		h: 2
	}
	assert square.is_square()
	assert !wide.is_square()
	assert wide.area() == 8
}
```

## Ortak kavramlar

**3. FizzBuzz, bir kez.** 1'den 15'e kadar sayıları yazdırın; 3'ün katlarını `fizz`, 5'in katlarını `buzz`, her ikisinin katlarını `fizzbuzz` ile değiştirin. *(Bölüm 3)*

```v
fn main() {
	mut out := []string{}
	for i in 1 .. 16 {
		out << if i % 15 == 0 {
			'fizzbuzz'
		} else if i % 3 == 0 {
			'fizz'
		} else if i % 5 == 0 {
			'buzz'
		} else {
			i.str()
		}
	}
	println(out.join(' '))
	assert out[2] == 'fizz'
	assert out[14] == 'fizzbuzz'
}
```
```output
1 2 fizz 4 buzz fizz 7 8 fizz buzz 11 fizz 13 14 fizzbuzz
```

**4. Kelimeleri say.** Bir cümle alan ve büyük/küçük harfi yok sayarak kelimeden sayıya bir map döndüren bir fonksiyon yazın. *(Bölüm 8)*

```v
import strings

fn word_counts(sentence string) map[string]int {
	mut counts := map[string]int{}
	for word in sentence.split(' ') {
		key := word.trim_string_right('!').to_lower()
		if key != '' {
			counts[key]++
		}
	}
	return counts
}

fn main() {
	counts := word_counts('The cat the Cat!')
	assert counts['the'] == 2
	assert counts['cat'] == 2
	assert counts.len == 2
}
```

## Bellek

**9. Kopya mı paylaşım mı?** Çalıştırmadan önce her satırı tahmin edin: kopyayı değiştirmek orijinali değiştirir mi? *(Bölüm 4)*

```v
struct Point {
mut:
	x int
}

fn main() {
	p := Point{x: 1}
	mut q := p
	q.x = 2
	println('${p.x} ${q.x}')
	mut arr := [1, 2]
	mut other := arr
	other[0] = 99
	println(arr)
	println(other)
}
```
```output
1 2
[99, 2]
[99, 2]
```

Bir struct bir değerdir: `q` bir kopyadır. Bir dizi değişkeni paylaşılan veriyi işaret eden bir başlıktır: `other[0] = 99` `arr` üzerinden de görünür.

## Modüller ve tipler

**5. Bir trafik lambası.** Bir trafik lambasını, sonraki durumu döndüren bir metot ve geçmenin güvenli olup olmadığını söyleyen bir metotla bir enum olarak modelleyin. *(Bölüm 6)*

```v
enum Light {
	red
	green
	amber
}

fn (l Light) next() Light {
	return match l {
		.red   { .green }
		.green { .amber }
		.amber { .red }
	}
}

fn (l Light) safe() bool {
	return l == .green
}

fn main() {
	mut l := Light.red
	assert !l.safe()
	l = l.next()
	assert l.safe()
	assert l.next() == .amber
}
```

**6. Bağlantılı bir option.** Sayısal olmayan bir string için `none` döndüren bir `?int` fonksiyonu yazın ve onu bir varsayılanla çağırın. *(Bölüm 9)*

```v
fn parse(text string) ?int {
	if text.len == 0 {
		return none
	}
	for c in text {
		if c < `0` || c > `9` {
			return none
		}
	}
	return text.int()
}

fn main() {
	ok := parse('42') or { -1 }
	bad := parse('4x') or { -1 }
	empty := parse('') or { -1 }
	println('${ok} ${bad} ${empty}')
	assert ok == 42
	assert bad == -1
	assert empty == -1
}
```
```output
42 -1 -1
```

**10. Generic bir yığın.** `push(item T)` ve `pop() ?T` ile `Stack[T]` yazın, sonra onu `int` ve `string` için kullanın. *(Bölüm 10)*

```v
struct Stack[T] {
mut:
	items []T
}

fn (mut s Stack[T]) push(item T) {
	s.items << item
}

fn (mut s Stack[T]) pop() ?T {
	if s.items.len == 0 {
		return none
	}
	last := s.items[s.items.len - 1]
	s.items = s.items[..s.items.len - 1]
	return last
}

fn main() {
	mut ints := Stack[int]{}
	ints.push(1)
	ints.push(2)
	println(ints.pop() or { -1 })
	println(ints.pop() or { -1 })
	println(ints.pop() or { -1 })
	mut words := Stack[string]{}
	words.push('V')
	println(words.pop() or { '' })
}
```
```output
2
1
-1
V
```

`pop` `?T` döndürür, yani boş bir yığın `none`'dır - ve çağrı yerindeki `or` bloğu bunun ne anlama geldiğine karar verir.

**11. Derleme zamanında alan adları.** `$for` kullanarak bir struct'ın alan adlarını döndüren generic bir fonksiyon yazın. *(Bölüm 17)*

```v
struct User {
	name string
	age  int
	seen bool
}

fn field_names[T]() []string {
	mut names := []string{}
	$for field in T.fields {
		names << field.name
	}
	return names
}

fn main() {
	println(field_names[User]())
}
```
```output
['name', 'age', 'seen']
```

`$for` derleme sırasında, alan başına bir kez çalışır ve çalışan programdan kaybolur.

## Eşzamanlılık

**7. Paralel toplam.** Bir dizinin iki yarısını ayrı iş parçacıklarında toplayın, sonra sonuçları bir kanalla birleştirin. *(Bölüm 14)*

```v
fn sum(part []int, ch chan int) {
	mut total := 0
	for v in part {
		total += v
	}
	ch <- total
}

fn main() {
	ch := chan int{}
	for part in [[1, 2, 3], [4, 5, 6]] {
		spawn sum(part, ch)
	}
	total := <-ch + <-ch
	println('total ${total}')
	assert total == 21
}
```
```output
total 21
```

## Tam bir program

**8. Komut satırı kelime sayacı.** Bir dosya adı alan, içindeki satırları, kelimeleri ve karakterleri sayan ve bir tablo yazdıran bir araç yazın. Eksik bir dosyayı paniklemeden ele almalıdır. *(Bölüm 12 ve 20)*

```v
import os

struct Stats {
mut:
	lines int
	words int
	chars int
}

fn stats_of(text string) Stats {
	mut s := Stats{}
	for line in text.split_into_lines() {
		s.lines++
		s.words += line.split(' ').filter(it != '').len
		s.chars += line.len + 1
	}
	return s
}

fn main() {
	path := 'stats.txt'
	os.write_file(path, 'one two\nthree\n') or { panic(err) }
	text := os.read_file(path) or { panic(err) }
	s := stats_of(text)
	println('lines ${s.lines} words ${s.words} chars ${s.chars}')
	assert s.lines == 2
	assert s.words == 3
	assert s.chars == 14
}
```
```output
lines 2 words 3 chars 14
```

## Sırada nereye

Yukarıdaki alıştırmalar bilerek küçüktür; kitabın her bölümü konuya uygun boyutta üç tane daha alıştırmayla biter. Kolaylaştıklarında sonraki adım kendi projenizdir: var olmasını istediğiniz bir araç, bir soruyu yanıtlayan bir sunucu ya da başka bir dilden küçük bir programın portu.
