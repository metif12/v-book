# تمرین‌ها

هر تمرین فصلی را که به آن تعلق دارد نام می‌برد. پیش از خواندن راه‌حل، مسئله را امتحان کنید — راه‌حل همان‌طور نوشته شده که در آن فصل نوشته می‌شد، و مقایسه آن دو نکته اصلی است.

## شروع کار

**1. سلام با یک پیچ.** برنامه‌ای بنویسید که اولین آرگومان خط فرمان را چاپ کند، یا وقتی هیچ نیست `hello`. *(فصل ۱)*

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

**2. یک مستطیل.** یک struct `Rect` با `w` و `h` و متدهای `area() int` و `is_square() bool` بنویسید. *(فصل ۵)*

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

## مفاهیم رایج

**3. FizzBuzz، یک بار.** اعداد ۱ تا ۱۵ را چاپ کنید، مضارب ۳ را با `fizz`، مضارب ۵ را با `buzz` و مضارب هر دو را با `fizzbuzz` جایگزین کنید. *(فصل ۳)*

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

**4. شمارش کلمات.** تابعی بنویسید که یک جمله می‌گیرد و نقشه‌ای از کلمه به تعداد را برمی‌گرداند، بدون توجه به حروف بزرگ و کوچک. *(فصل ۸)*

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

## حافظه

**9. کپی یا اشتراک؟** پیش از اجرا هر خط را پیش‌بینی کنید: آیا تغییر کپی، اصل را تغییر می‌دهد؟ *(فصل ۴)*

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

یک struct مقدار است: `q` یک کپی است. متغیر آرایه هدری است که به داده مشترک اشاره می‌کند: `other[0] = 99` از طریق `arr` هم دیده می‌شود.

## ماژول‌ها و انواع

**5. یک چراغ راهنمایی.** چراغ راهنمایی را به عنوان enum مدل کنید با متدی که وضعیت بعدی را برمی‌گرداند و متدی که می‌گوید عبور امن است یا نه. *(فصل ۶)*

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

**6. یک option زنجیره‌ای.** تابعی `?int` بنویسید که برای رشته غیرعددی `none` برگرداند و با یک پیش‌فرض فراخوانی‌اش کنید. *(فصل ۹)*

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

**10. یک پشته ژنریک.** `Stack[T]` با `push(item T)` و `pop() ?T` بنویسید، سپس برای `int` و `string` استفاده‌اش کنید. *(فصل ۱۰)*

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

`pop` یک `?T` برمی‌گرداند، پس پشته خالی `none` است - و بلوک `or` در محل فراخوانی تصمیم می‌گیرد معنای آن چیست.

**11. نام فیلدها در زمان کامپایل.** تابع ژنریکی بنویسید که با `$for` نام فیلدهای یک struct را برگرداند. *(فصل ۱۷)*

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

`$for` هنگام کامپایل، یک بار برای هر فیلد، اجرا می‌شود و از برنامه در حال اجرا ناپدید می‌شود.

## همزمانی

**7. جمع موازی.** دو نیمه یک آرایه را روی thread های جدا جمع کنید، سپس نتایج را با یک کانال ترکیب کنید. *(فصل ۱۴)*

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

## یک برنامه کامل

**8. شمارنده کلمات خط فرمان.** ابزاری بنویسید که نام یک فایل را می‌گیرد، خطوط، کلمات و کاراکترهای آن را می‌شمارد و یک جدول چاپ می‌کند. باید فایل گمشده را بدون panic مدیریت کند. *(فصل‌های ۱۲ و ۲۰)*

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

## قدم بعدی کجاست

تمرین‌های بالا عمداً کوچک‌اند؛ هر فصل کتاب با سه تمرین دیگر، به اندازه موضوعش، تمام می‌شود. وقتی آسان شدند، قدم بعدی پروژه خودتان است: ابزاری که می‌خواهید وجود داشته باشد، سروری که به یک پرسش پاسخ دهد، یا پورت برنامه کوچکی از زبان دیگر.
