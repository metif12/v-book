# Collections

Arrays, feste Arrays, Maps und Strings. Die Kapitel sind
[Collections](ch08-collections.md) und [Strings](ch08-03-strings.md).

## Arrays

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

`<<` hängt an, `[a..b]` erzeugt einen Ausschnitt, und `sort()` sortiert an Ort
und Stelle.

## Arrays fester Größe

Ein `[N]T` trägt seine Länge im Typ und ist ein Wert, keine Referenz:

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

## Maps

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

Die Iterationsreihenfolge einer Map ist nicht stabil, deshalb sollten Sie eine
Map nicht selbst ausgeben.

## Strings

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

## Einen String bauen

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

## Weiter

[Kapitel 9: Fehlerbehandlung](ch09-error-handling.md).
