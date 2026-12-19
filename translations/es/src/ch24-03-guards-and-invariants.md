# Guards and Invariants

`$if` se ejecuta mientras se compila, y `$compile_error` convierte una condición violada en un fallo de compilación - una forma simple de contrato sobre código genérico:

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

## Invariantes con assert

`assert` enuncia un invariante que debe cumplirse donde se escribe. Se comprueba en tiempo de ejecución (y se elimina en compilaciones `-prod`), así que documenta y atrapa bugs en las fronteras - no demuestra el invariante.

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

## Comprobación de propiedad

`v -ownership` es un análisis estático opcional que rechaza usar un valor después de haber sido movido - un use-after-free atrapado en tiempo de compilación:

```v ignore
fn main() {
	s1 := 'hello'.to_owned()
	s2 := s1          // s1 is moved into s2
	println(s1)       // error: use of moved value
}
```

Consulta [Recolección de Basura](ch04-02-garbage-collection.md) para los modos.
