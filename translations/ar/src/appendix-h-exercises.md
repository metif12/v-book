# التمارين

كل تمرين يسمّي الفصل الذي ينتمي إليه. جرّب المسألة قبل قراءة الحل — فالحل مكتوب كما كان سيُكتب في ذلك الفصل، والمقارنة بينهما هي المقصود.

## البداية

**1. مرحباً بلمسة مختلفة.** اكتب برنامجاً يطبع أول وسيط سطر أوامر، أو `hello` عندما لا يوجد. *(الفصل 1)*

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

**2. مستطيل.** اكتب struct باسم `Rect` فيه `w` و `h`، ودالتي `area() int` و `is_square() bool`. *(الفصل 5)*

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

## المفاهيم الشائعة

**3. FizzBuzz، مرة واحدة.** اطبع الأعداد من 1 إلى 15، مستبدلاً مضاعفات 3 بـ `fizz`، ومضاعفات 5 بـ `buzz`، ومضاعفات الاثنين معاً بـ `fizzbuzz`. *(الفصل 3)*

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

**4. عدّ الكلمات.** اكتب دالة تأخذ جملة وتعيد خريطة من الكلمة إلى عددها، متجاهلةً حالة الأحرف. *(الفصل 8)*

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

## الذاكرة

**9. نسخ أم مشاركة؟** توقّع كل سطر قبل تشغيله: هل تغيير النسخة يغيّر الأصل؟ *(الفصل 4)*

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

الـ struct قيمة: `q` نسخة. أما متغير المصفوفة فرأس يشير إلى بيانات مشتركة: `other[0] = 99` مرئي عبر `arr` أيضاً.

## الوحدات والأنواع

**5. إشارة مرور.** موذج إشارة مرور كـ enum بدالة تعيد الحالة التالية، ودالة تقول هل العبور آمن. *(الفصل 6)*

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

**6. Option مرتبط.** اكتب دالة `?int` تعيد `none` لنص غير رقمي، واستدعها ببديل افتراضي. *(الفصل 9)*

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

**10. مكدس معمم.** اكتب `Stack[T]` فيه `push(item T)` و `pop() ?T`، ثم استخدمه لـ `int` و `string`. *(الفصل 10)*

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

`pop` تعيد `?T`، فالمكدس الفارغ `none` - وبلوك `or` في موقع الاستدعاء يقرر ماذا يعني ذلك.

**11. أسماء الحقول وقت التصريف.** اكتب دالة معممة تعيد أسماء حقول struct، باستخدام `$for`. *(الفصل 17)*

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

`$for` تعمل أثناء التصريف، مرة لكل حقل، وتختفي من البرنامج العامل.

## التزامن

**7. جمع متوازٍ.** اجمع نصفي مصفوفة على خيطين منفصلين، ثم ادمج النتيجتين بقناة. *(الفصل 14)*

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

## برنامج كامل

**8. عدّاد كلمات سطر الأوامر.** اكتب أداة تأخذ اسم ملف، وتعدّ الأسطر والكلمات والحروف فيه، وتطبع جدولاً. يجب أن تتعامل مع ملف غائب دون توقف. *(الفصلان 12 و20)*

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

## إلى أين بعد ذلك

التمارين أعلاه صغيرة عمداً؛ كل فصل من الكتاب ينتهي بثلاثة أخرى بحجم الموضوع. عندما تصبح سهلة، الخطوة التالية مشروعك الخاص: أداة تريد أن توجد، أو خادم يجيب عن سؤال، أو نقل برنامج صغير من لغة أخرى.
