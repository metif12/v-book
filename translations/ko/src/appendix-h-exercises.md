# 연습 문제

각 연습 문제는 속한 장을 알려 줍니다. 해답을 읽기 전에 먼저 풀어 보세요 — 해답은 그 장에서 쓰였을 방식으로 작성되었고, 둘을 비교하는 것이 핵심입니다.

## 시작하기

**1. 한 가지를 더한 Hello.** 첫 번째 명령줄 인자를 출력하고, 없으면 `hello`를 출력하는 프로그램을 작성하세요. *(Chapter 1)*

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

**2. 사각형.** `w`와 `h`를 가진 `Rect` struct와 `area() int`, `is_square() bool` 메서드를 작성하세요. *(Chapter 5)*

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

## 공통 개념

**3. FizzBuzz 한 번에.** 1부터 15까지 출력하되, 3의 배수는 `fizz`, 5의 배수는 `buzz`, 둘 다의 배수는 `fizzbuzz`로 바꾸세요. *(Chapter 3)*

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

**4. 단어 세기.** 문장을 받아 대소문자를 무시하고 단어별 개수를 담은 맵을 반환하는 함수를 작성하세요. *(Chapter 8)*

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

## 메모리

**9. 복사인가 공유인가?** 실행하기 전에 각 줄을 예측해 보세요: 복사본을 바꾸면 원본이 바뀌나요? *(Chapter 4)*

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

struct는 값입니다: `q`는 복사본입니다. 배열 변수는 공유 데이터를 가리키는 헤더입니다: `other[0] = 99`는 `arr`을 통해서도 보입니다.

## 모듈과 타입

**5. 신호등.** 신호등을 다음 상태를 반환하는 메서드와, 건너도 안전한지 알려 주는 메서드를 가진 enum으로 모델링하세요. *(Chapter 6)*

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

**6. 연결된 옵션.** 숫자가 아닌 문자열에 `none`을 반환하는 `?int` 함수를 작성하고 기본값으로 호출하세요. *(Chapter 9)*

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

**10. 제네릭 스택.** `push(item T)`와 `pop() ?T`를 가진 `Stack[T]`을 작성하고, `int`와 `string`에 사용하세요. *(Chapter 10)*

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

`pop`은 `?T`를 반환하므로 빈 스택은 `none`입니다 - 그리고 호출 지점의 `or` 블록이 그것이 무엇을 뜻하는지 결정합니다.

**11. 컴파일 시점 필드 이름.** `$for`를 사용해 struct 필드의 이름들을 반환하는 제네릭 함수를 작성하세요. *(Chapter 12)*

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

`$for`는 컴파일 중에 필드마다 한 번씩 실행되고, 실행 중인 프로그램에서는 사라집니다.

## 동시성

**7. 병렬 합.** 배열의 두 절반을 별개의 스레드에서 합한 뒤, 결과를 채널로 합치세요. *(Chapter 14)*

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

## 완성된 프로그램

**8. 명령줄 단어 카운터.** 파일 이름을 받아 줄, 단어, 문자 수를 세고 표로 출력하는 도구를 작성하세요. 없는 파일을 패닉 없이 처리해야 합니다. *(Chapters 12 and 20)*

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

## 다음으로 갈 곳

위 연습 문제들은 일부러 작습니다; 책의 각 장은 주제에 맞는 크기의 연습 문제 세 개로 끝납니다. 그것들이 쉬워지면 다음 단계는 자신만의 프로젝트입니다: 존재했으면 하는 도구, 질문에 답하는 서버, 또는 다른 언어의 작은 프로그램 포팅.
