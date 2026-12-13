# Ejercicios

Cada ejercicio nombra el capítulo al que pertenece. Intenta el problema antes de leer la solución — la solución está escrita como se escribiría en ese capítulo, y comparar las dos es el punto.

## Primeros pasos

**1. Hola con un giro.** Escribe un programa que imprima el primer argumento de línea de comandos, o `hello` cuando no haya ninguno. *(Capítulo 1)*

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

**2. Un rectángulo.** Escribe un struct `Rect` con `w` y `h`, y los métodos `area() int` e `is_square() bool`. *(Capítulo 5)*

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

## Conceptos comunes

**3. FizzBuzz, una vez.** Imprime los números del 1 al 15, reemplazando los múltiplos de 3 por `fizz`, los múltiplos de 5 por `buzz`, y los múltiplos de ambos por `fizzbuzz`. *(Capítulo 3)*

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

**4. Contar palabras.** Escribe una función que reciba una frase y devuelva un map de palabra a conteo, ignorando mayúsculas. *(Capítulo 8)*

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

## Memoria

**9. ¿Copiar o compartir?** Predice cada línea antes de ejecutarla: ¿cambiar la copia cambia el original? *(Capítulo 4)*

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

Un struct es un valor: `q` es una copia. Una variable de array es una cabecera que apunta a datos compartidos: `other[0] = 99` también se ve a través de `arr`.

## Módulos y tipos

**5. Un semáforo.** Modela un semáforo como enum con un método que devuelva el siguiente estado, y un método que diga si es seguro cruzar. *(Capítulo 6)*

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

**6. Un option enlazado.** Escribe una función `?int` que devuelva `none` para un string no numérico, y llámala con un valor por defecto. *(Capítulo 9)*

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

**10. Un stack genérico.** Escribe `Stack[T]` con `push(item T)` y `pop() ?T`, luego úsalo para `int` y `string`. *(Capítulo 10)*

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

`pop` devuelve `?T`, así que un stack vacío es `none` - y el bloque `or` en el lugar de la llamada decide qué significa eso.

**11. Nombres de campos en tiempo de compilación.** Escribe una función genérica que devuelva los nombres de los campos de un struct, usando `$for`. *(Capítulo 17)*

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

`$for` se ejecuta mientras se compila, una vez por campo, y desaparece del programa en ejecución.

## Concurrencia

**7. Suma paralela.** Suma las dos mitades de un array en hilos separados, luego combina los resultados con un canal. *(Capítulo 14)*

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

## Un programa entero

**8. El contador de palabras de línea de comandos.** Escribe una herramienta que reciba un nombre de archivo, cuente las líneas, palabras y caracteres que contiene, e imprima una tabla. Tiene que manejar un archivo ausente sin entrar en pánico. *(Capítulos 12 y 20)*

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

## Dónde ir después

Los ejercicios de arriba son deliberadamente pequeños; un capítulo del libro termina con tres más, dimensionados al tema. Cuando te resulten fáciles, el siguiente paso es un proyecto propio: una herramienta que quieres que exista, un servidor que responde una pregunta, o un port de un programa pequeño desde otro lenguaje.
