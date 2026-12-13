# Comentarios

El código se explica una vez, a quien lo escribe. Los comentarios lo explican de nuevo más tarde, a alguien que lo lee en frío. La sintaxis de comentarios de V es mínima, y las convenciones de abajo son las que sigue la biblioteca estándar.

## Comentarios de línea

`//` inicia un comentario que llega hasta el final de la línea:

```v
fn main() {
	// The discount applies to orders over the threshold.
	threshold := 100
	order := 120
	if order > threshold {
		println('Discount applies')
	}
}
```
```output
Discount applies
```

V no tiene comentario de bloque. Un comentario que ocuparía cuatro líneas es una pista de que el código necesita renombrarse, o de que la explicación pertenece al README.

## Comentarios de documentación

Un comentario `//` colocado justo encima de una declaración es su documentación. `v doc` y `v missdoc` lo leen, y es lo que muestran los editores al pasar el cursor:

```v
// norm returns the Euclidean length of a point.
fn norm(x f64, y f64) f64 {
	return (x * x + y * y) ** 0.5
}

fn main() {
	println(norm(3, 4))
	assert norm(3, 4) == 5.0
}
```
```output
5.0
```

Los comentarios de documentación empiezan con el nombre de lo que documentan, en tercera persona del presente: "returns", no "Return". Describen lo que recibe el llamador, no cómo funciona la función por dentro.

Un módulo tiene un comentario de documentación, al principio del archivo, después de la línea `module`:

```v
// Package shapes is this chapter's example, and it computes areas.
module main

// area returns the area of a circle of radius r.
fn area(r f64) f64 {
	return 3.14159 * r * r
}

fn main() {
	println('${area(2):.2f}')
}
```
```output
12.57
```

El comentario del módulo va entre la línea `module` y la primera declaración, y describe el módulo entero en vez de una función concreta.

> **Nota**
> En un archivo `module main`, el comentario de documentación sobre `fn main` es la descripción del propio programa, así que mantenlo en una sola frase.

## Marcar trabajo sin terminar

Un comentario `TODO` o `FIXME` es una nota para el siguiente lector, y los editores la subrayan:

```v
fn main() {
	// TODO: move this constant into the config module.
	limit := 50
	// FIXME: overflow for very large batches.
	mut total := 0
	for i in 1 .. limit {
		total += i
	}
	println(total)
}
```
```output
1225
```

Mantenlos junto a la línea que describen, e incluye un motivo — "TODO: support negative widths (#42)" es una tarea, "TODO" es un adorno.

## Comentarios que se ganan su lugar

El comentario útil dice por qué, porque el código ya dice qué:

```v
fn main() {
	// A retry delay that grows with the attempt keeps the service from
	// hammering a dependency that is already struggling.
	for attempt in 1 .. 5 {
		delay_ms := 100 * (1 << (attempt - 1))
		println('attempt ${attempt} waits ${delay_ms} ms')
	}
}
```
```output
attempt 1 waits 100 ms
attempt 2 waits 200 ms
attempt 3 waits 400 ms
attempt 4 waits 800 ms
```

El siguiente lector puede ver que la espera se duplica. No puede ver que eso sea deliberado.

## Ejercicios

1. Toma un comentario que repita el código (`i++ // increment i`) y bórralo. Repite hasta que nada repita el código.
2. Escribe un comentario de documentación para una función que escribiste antes, en el estilo que espera `v doc`.
3. Ejecuta `v doc` sobre un módulo tuyo y comprueba que cada declaración exportada tiene un comentario.
