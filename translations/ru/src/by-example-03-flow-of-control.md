# Управляющие конструкции

`if`, `match` и `for`. Цикла `while` нет - его заменяет `for` с условием.
Объяснение словами - в [Управляющих конструкциях](ch03-05-control-flow.md).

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

`if` также является выражением:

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

## for: единственный цикл

Форма диапазона, форма с условием и форма с индексом и значением:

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

## break и continue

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

## Далее

[Функции и замыкания](by-example-04-functions-and-closures.md).
