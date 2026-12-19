# Types and Exhaustiveness

Перечисление плюс `match` делают пропущенный случай ошибкой компиляции:

```v
enum Color {
	red
	green
	blue
}

fn label(c Color) string {
	return match c {
		.red { 'red' }
		.green { 'green' }
		.blue { 'blue' }
	}
}

fn main() {
	println(label(.red))
}
```
```output
red
```

Добавьте четвёртый вариант, и эта функция перестанет компилироваться, пока каждый `match`
его не обработает. Это доказательство конструкцией: компилятор отвергает
неполную программу.

## Option вместо null

Система типов заставляет обработать отсутствующий случай:

```v
fn find(items []int, target int) ?int {
	for i, item in items {
		if item == target {
			return i
		}
	}
	return none
}

fn main() {
	idx := find([10, 20, 30], 20) or { -1 }
	println(idx)
	missing := find([10, 20, 30], 99) or { -1 }
	println(missing)
}
```
```output
1
-1
```

Использовать значение, не решив, что означает `none`, невозможно.
