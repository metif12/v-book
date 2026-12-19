# Channels

Un canal es una tubería tipada entre goroutines. El envío usa `<-` a la izquierda, la recepción lo usa a la derecha:

```v
fn main() {
	ch := chan int{cap: 2}
	ch <- 1
	ch <- 2
	println(<-ch)
	println(<-ch)
}
```
```output
1
2
```

`chan int{}` no tiene buffer: un envío bloquea hasta que alguien recibe. `chan int{cap: 2}` tiene sitio para dos valores, así que los envíos de arriba no bloquean. Esta es la forma clásica de entregar trabajo a otra goroutine:

```v
fn main() {
	ch := chan int{}
	go fn (ch chan int) {
		ch <- 42
	}(ch)
	println(<-ch)
}
```

La goroutine principal bloquea en `<-ch` hasta que el emisor pone 42.

## Cerrar un canal

`close()` dice que no se enviarán más valores. Una recepción de un canal cerrado devuelve el valor cero del elemento, y la rama `or` te dice que el canal se cerró en lugar de llegar un valor real:

```v
fn main() {
	ch := chan int{cap: 2}
	ch <- 1
	ch <- 2
	ch.close()
	for {
		x := <-ch or { break }
		println(x)
	}
	println('channel closed')
}
```
```output
1
2
channel closed
```

Este patrón `for` + `or { break }` es la forma de drenar un canal en V: no hay forma `for x in ch`.

## Envíos y recepciones no bloqueantes

`try_push` y `try_pop` nunca bloquean. Devuelven un enum: `.success` cuando la operación ocurrió, `.not_ready` cuando el canal no podía aceptar o suministrar un valor en ese momento:

```v
fn main() {
	ch := chan int{cap: 1}
	println(ch.try_push(7))
	println(ch.try_push(8))
	mut out := 0
	println(ch.try_pop(mut out))
	println(out)
}
```
```output
success
not_ready
success
7
```
