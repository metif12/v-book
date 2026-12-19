# Types and Exhaustiveness

Un enum más `match` hacen que un caso faltante sea un error de compilación:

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

Añade una cuarta variante y esta función deja de compilar hasta que cada `match` la maneje. Eso es una demostración por construcción: el compilador rechaza el programa incompleto.

## Options en lugar de null

El sistema de tipos obliga a manejar el caso ausente:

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

No hay forma de usar el valor sin decidir qué significa `none`.
