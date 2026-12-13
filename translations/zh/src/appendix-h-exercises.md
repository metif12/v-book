# 练习

每个练习都标明了它所属的章节。先尝试解决问题，再看答案——答案是按那一章的写法写的，把两者对照才是重点。

## 入门

**1. 换个花样的 Hello。** 写一个程序打印第一个命令行参数，没有参数时打印 `hello`。*(第 1 章)*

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

**2. 一个矩形。** 写一个带 `w` 和 `h` 的 `Rect` 结构体，以及 `area() int` 和 `is_square() bool` 方法。*(第 5 章)*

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

## 通用概念

**3. FizzBuzz，一次搞定。** 打印 1 到 15 的数字，3 的倍数替换为 `fizz`，5 的倍数替换为 `buzz`，同时是两者倍数的替换为 `fizzbuzz`。*(第 3 章)*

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

**4. 统计单词。** 写一个函数，接受一个句子并返回单词到次数的映射，忽略大小写。*(第 8 章)*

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

## 内存

**9. 复制还是共享？** 运行前预测每一行：修改副本会改变原值吗？*(第 4 章)*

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

结构体是值：`q` 是副本。数组变量是指向共享数据的头部：`other[0] = 99` 通过 `arr` 也可见。

## 模块与类型

**5. 一个红绿灯。** 把红绿灯建模为枚举，带一个返回下一状态的方法，以及一个说明是否可以安全通过的方法。*(第 6 章)*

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

**6. 一个可选的链式调用。** 写一个 `?int` 函数，对非数字字符串返回 `none`，并用一个默认值调用它。*(第 9 章)*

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

**10. 一个泛型栈。** 写带 `push(item T)` 和 `pop() ?T` 的 `Stack[T]`，然后分别用于 `int` 和 `string`。*(第 10 章)*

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

`pop` 返回 `?T`，所以空栈就是 `none`——而调用处的 `or` 块决定这意味着什么。

**11. 编译期的字段名。** 用 `$for` 写一个返回结构体字段名的泛型函数。*(第 17 章)*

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

`$for` 在编译时运行，每个字段一次，并从运行的程序中消失。

## 并发

**7. 并行求和。** 在两个线程上分别对数组的两半求和，然后用 channel 合并结果。*(第 14 章)*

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

## 一个完整的程序

**8. 命令行单词计数器。** 写一个工具，接受文件名，统计其中的行数、单词数和字符数，并打印一张表。它必须在不 panic 的情况下处理缺失的文件。*(第 12 章和第 20 章)*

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

## 接下来去哪儿

上面的练习刻意很小；本书每一章末尾还有三个更贴合主题的练习。当它们变得轻松时，下一步就是你自己的项目：一个你希望存在的工具、一个能回答问题的服务器，或从另一种语言移植过来的小程序。
