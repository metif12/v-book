# 演習

各演習はそれが属する章を名指しています。解答を読む前に問題を試してください — 解答はその章で書かれるように書かれており、両者を比較することが要点です。

## はじめに

**1. ひとひねりのHello。** 最初のコマンドライン引数を表示するプログラムを書いてください。引数がなければ`hello`と表示します。*(第1章)*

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

**2. 矩形。** `w`と`h`を持つ`Rect` structと、`area() int`と`is_square() bool`のメソッドを書いてください。*(第5章)*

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

## 共通概念

**3. FizzBuzzを一度。** 1から15までの数を表示し、3の倍数を`fizz`、5の倍数を`buzz`、両方の倍数を`fizzbuzz`に置き換えてください。*(第3章)*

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

**4. 単語を数える。** 文を受け取り、大文字小文字を無視して単語ごとの出現回数のマップを返す関数を書いてください。*(第8章)*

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

## メモリ

**9. コピーか共有か？** 実行する前に各行を予想してください：コピーを変えると元が変わるでしょうか？ *(第4章)*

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

structは値です：`q`はコピーです。配列の変数は共有データを指すヘッダです：`other[0] = 99`は`arr`からも見えます。

## モジュールと型

**5. 信号機。** 信号機をenumとしてモデル化し、次の状態を返すメソッドと、渡って安全かどうかを言うメソッドを付けてください。*(第6章)*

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

**6. つながったoption。** 数値でない文字列に`none`を返す`?int`関数を書き、デフォルト付きで呼んでください。*(第9章)*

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

**10. ジェネリックなスタック。** `push(item T)`と`pop() ?T`を持つ`Stack[T]`を書き、`int`と`string`に使ってください。*(第10章)*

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

`pop`は`?T`を返すので、空のスタックは`none`です - そして呼び出し側の`or`ブロックがそれが何を意味するかを決めます。

**11. コンパイル時のフィールド名。** `$for`を使ってstructのフィールドの名前を返すジェネリック関数を書いてください。*(第17章)*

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

`$for`はコンパイル中にフィールドごとに一度走り、実行中のプログラムからは消えます。

## 並行性

**7. 並列の合計。** 配列の2つの半分を別々のスレッドで合計し、チャネルで結果を合わせてください。*(第14章)*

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

## 1つのプログラム

**8. コマンドラインのワードカウンタ。** ファイル名を受け取り、その中の行数、単語数、文字数を数えて表を表示するツールを書いてください。存在しないファイルをパニックせずに扱わなければなりません。*(第12章と第20章)*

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

## 次にどこへ行くか

上の演習は意図的に小さいものです。本の各章はさらに3つで終わり、トピックに合った大きさになっています。それらが易しくなったら、次の一歩は自分自身のプロジェクトです：存在して欲しいツール、問いに答えるサーバー、あるいは別の言語の小さなプログラムの移植。
