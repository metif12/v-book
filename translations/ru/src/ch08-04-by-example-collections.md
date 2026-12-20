# Коллекции

Массивы, массивы фиксированного размера, словари и строки. Соответствующие главы -
[Коллекции](ch08-collections.md) и [Строки](ch08-03-strings.md).

## Массивы

```v
fn main() {
	mut nums := [3, 1, 2]
	nums << 4
	nums.sort()
	println(nums)
	println(nums.len)
	println(nums[0])
	println(nums[1..3])
}
```
```output
[1, 2, 3, 4]
4
1
[2, 3]
```

`<<` добавляет в конец, `[a..b]` берёт срез, а `sort()` сортирует на месте.

## Массивы фиксированного размера

У `[N]T` длина входит в тип, и это значение, а не ссылка:

```v
fn main() {
	grid := [3]int{}
	println(grid.len)
	println(grid)
}
```
```output
3
[0, 0, 0]
```

## Словари

```v
fn main() {
	mut ages := map[string]int{}
	ages['ada'] = 36
	ages['linus'] = 56
	println(ages['ada'])
	println('linus' in ages)
	ages.delete('linus')
	println(ages.len)
}
```
```output
36
true
1
```

Порядок перебора словаря нестабилен, поэтому избегайте печати самого словаря.

## Строки

```v
fn main() {
	s := 'Hello, V'
	println(s.len)
	println(s.to_upper())
	println(s.contains('V'))
	println(s.split(', '))
	println(s.replace('V', 'World'))
}
```
```output
8
HELLO, V
true
['Hello', 'V']
Hello, World
```

## Построение строки

```v
import strings

fn main() {
	mut sb := strings.new_builder(16)
	for word in ['V', 'is', 'fast'] {
		sb.write_string(word)
		sb.write_string(' ')
	}
	println(sb.str().trim_space())
}
```
```output
V is fast
```

## Далее

[Глава 9: Обработка ошибок](ch09-error-handling.md).
