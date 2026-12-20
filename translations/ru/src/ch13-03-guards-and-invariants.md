# Охранные условия и инварианты

`$if` выполняется во время компиляции, а `$compile_error` превращает нарушенное условие
в провал сборки - простая форма контракта для дженерик-кода:

```v
fn describe[T]() string {
	$if T is int {
		return 'integer'
	} $else $if T is string {
		return 'string'
	} $else {
		$compile_error('describe supports only int and string')
		return ''
	}
}

fn main() {
	println(describe[int]())
	println(describe[string]())
}
```
```output
integer
string
```

## Инварианты через assert

`assert` утверждает инвариант, который должен выполняться там, где он написан. Он проверяется
во время выполнения (и удаляется в сборках `-prod`), поэтому документирует и ловит баги
на границах - но не доказывает инвариант.

```v
fn average(xs []int) int {
	assert xs.len > 0
	mut total := 0
	for x in xs {
		total += x
	}
	return total / xs.len
}

fn main() {
	println(average([2, 4, 6]))
}
```
```output
4
```

## Проверка владения

`v -ownership` - включаемый по желанию статический анализ, отвергающий использование значения после
его перемещения - использование после освобождения, пойманное во время компиляции:

```v ignore
fn main() {
	s1 := 'hello'.to_owned()
	s2 := s1          // s1 is moved into s2
	println(s1)       // error: use of moved value
}
```

О режимах см. [Сборщик мусора](ch04-02-garbage-collection.md).
