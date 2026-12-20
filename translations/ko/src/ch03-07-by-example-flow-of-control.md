# 제어 흐름

`if`, `match`, `for`. `while`은 없습니다 - 조건을 가진 `for`가 그 역할을 합니다. 설명은 [제어 흐름](ch03-05-control-flow.md)에 있습니다.

## if / else

```v
fn main() {
	n := 7
	if n % 2 == 0 {
		println('even')
	} else if n > 5 {
		println('odd and big')
	} else {
		println('odd')
	}
}
```
```output
odd and big
```

`if`는 표현식이기도 합니다:

```v
fn main() {
	n := 10
	label := if n > 5 { 'big' } else { 'small' }
	println(label)
}
```
```output
big
```

## match

```v
fn main() {
	for n in [1, 2, 3, 5] {
		match n {
			1 { println('one') }
			2 { println('two') }
			else { println('many') }
		}
	}
}
```
```output
one
two
many
many
```

## for: 유일한 반복문

범위 형식, 조건 형식, 인덱스/값 형식:

```v
fn main() {
	for i in 0 .. 3 {
		println(i)
	}
	mut n := 0
	for n < 3 {
		n++
	}
	println(n)
	words := ['a', 'b']
	for i, word in words {
		println('${i}: ${word}')
	}
}
```
```output
0
1
2
3
0: a
1: b
```

## break와 continue

```v
fn main() {
	mut total := 0
	for i in 1 .. 10 {
		if i % 2 == 0 {
			continue
		}
		if i > 7 {
			break
		}
		total += i
	}
	println(total)
}
```
```output
16
```

## 다음

[Chapter 4: 소유권과 메모리](ch04-ownership-and-memory.md).
