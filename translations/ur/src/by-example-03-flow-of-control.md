# کنٹرول فلو

`if`، `match` اور `for`۔ کوئی `while` نہیں ہے - شرط کے ساتھ `for` ہی وہ ہے۔
نثر کے لیے [کنٹرول فلو](ch03-05-control-flow.md) دیکھیں۔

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

`if` ایک اظہار بھی ہے:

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

## for: واحد لوپ

رینج کی شکل، شرط کی شکل اور انڈیکس/قدر کی شکل:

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

## break اور continue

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

## اگلا

[فنکشنز اور کلوزرز](by-example-04-functions-and-closures.md)۔
