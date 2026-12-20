# مشقیں

ہر مشق اپنا باب بتاتی ہے۔ حل پڑھنے سے پہلے مسئلہ آزمائیں — حل اسی انداز میں لکھا گیا ہے جیسا وہ اس باب میں لکھا جاتا، اور دونوں کا موازنہ ہی اصل مقصود ہے۔

## آغاز

**1. ذرا ہٹ کر ہیلو۔** ایسا پروگرام لکھیں جو پہلی کمانڈ لائن دلیل پرنٹ کرے، یا جب کوئی نہ ہو تو `hello`. *(باب 1)*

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

**2. ایک مستطیل۔** `w` اور `h` والا `Rect` struct، اور میتھڈز `area() int` اور `is_square() bool` لکھیں۔ *(باب 5)*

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

## عام تصورات

**3. FizzBuzz، ایک بار۔** 1 سے 15 تک اعداد پرنٹ کریں، 3 کے مضاعفوں کی جگہ `fizz`، 5 کے مضاعفوں کی جگہ `buzz`، اور دونوں کے مضاعفوں کی جگہ `fizzbuzz`۔ *(باب 3)*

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

**4. الفاظ گنیں۔** ایسا فنکشن لکھیں جو ایک جملہ لے اور لفظ سے گنتی کا میپ واپس دے، حروفِ کیس نظر انداز کرتے ہوئے۔ *(باب 8)*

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

## میموری

**9. کاپی یا شیئر؟** چلانے سے پہلے ہر لائن کا اندازہ لگائیں: کیا کاپی بدلنے سے اصل بدلتا ہے؟ *(باب 4)*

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

struct ایک قدر ہے: `q` ایک کاپی ہے۔ ارے متغیر ایک ہیڈر ہے جو مشترکہ ڈیٹا کی طرف اشارہ کرتا ہے: `other[0] = 99`، `arr` کے ذریعے بھی نظر آتا ہے۔

## ماڈیولز اور ٹائپس

**5. ٹریفک لائٹ۔** ٹریفک لائٹ کو enum کے طور پر ماڈل بنائیں جس میں اگلی حالت واپس کرنے والا میتھڈ ہو، اور ایک میتھڈ جو بتائے کہ پار کرنا محفوظ ہے یا نہیں۔ *(باب 6)*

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

**6. ایک منسلک آپشن۔** ایسا `?int` فنکشن لکھیں جو غیر عددی اسٹرنگ کے لیے `none` واپس کرے، اور اسے ڈیفالٹ کے ساتھ بلائیں۔ *(باب 9)*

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

**10. ایک جنرک اسٹیک۔** `Stack[T]` لکھیں جس میں `push(item T)` اور `pop() ?T` ہوں، پھر اسے `int` اور `string` کے لیے استعمال کریں۔ *(باب 10)*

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

`pop`، `?T` واپس کرتا ہے، اس لیے خالی اسٹیک `none` ہے - اور کال کی جگہ پر `or` بلاک طے کرتا ہے کہ اس کا مطلب کیا ہے۔

**11. کمپائل ٹائم پر فیلڈ نام۔** `$for` استعمال کرتے ہوئے ایسا جنرک فنکشن لکھیں جو struct کی فیلڈز کے نام واپس کرے۔ *(باب 12)*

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

`$for` کمپائل ہوتے وقت چلتا ہے، ہر فیلڈ کے لیے ایک بار، اور چلتے پروگرام سے غائب ہو جاتا ہے۔

## ہم آہنگی

**7. متوازی جمع۔** ارے کے دو نصف حصے الگ تھریڈز پر جمع کریں، پھر نتائج چینل سے ملائیں۔ *(باب 14)*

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

## ایک مکمل پروگرام

**8. کمانڈ لائن ورڈ کاؤنٹر۔** ایسا ٹول لکھیں جو فائل کا نام لے، اس میں لکیریں، الفاظ اور حروف گنے، اور ایک جدول پرنٹ کرے۔ غائب فائل کو پینک کیے بغیر سنبھالنا ہوگا۔ *(باب 22 اور 20)*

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

## آگے کہاں جائیں

اوپر والی مشقیں جان بوجھ کر چھوٹی ہیں؛ کتاب کا ہر باب تین مزید پر ختم ہوتا ہے، موضوع کے حساب سے۔ جب وہ آسان لگیں، اگلا قدم آپ کا اپنا پروجیکٹ ہے: کوئی ٹول جو آپ چاہتے ہیں کہ موجود ہو، کوئی سرور جو کسی سوال کا جواب دے، یا کسی دوسری زبان کے چھوٹے پروگرام کا پورٹ۔
