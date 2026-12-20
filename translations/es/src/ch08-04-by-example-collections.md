# Colecciones

Arrays, arrays fijos, maps y strings. Los capítulos son [Colecciones](ch08-collections.md) y [Strings](ch08-03-strings.md).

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

`<<` añade, `[a..b]` hace un slice, y `sort()` ordena in situ.

## Arrays de tamaño fijo

Un `[N]T` lleva su longitud en el tipo y es un valor, no una referencia:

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

El orden de iteración de un map no es estable, así que evita imprimir un map directamente.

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

## Construir un string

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

## Siguiente

[Capítulo 9: Manejo de Errores](ch09-error-handling.md).
