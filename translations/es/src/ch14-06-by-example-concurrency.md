# Concurrencia

Goroutines, canales y estado compartido. [Concurrencia](ch14-concurrency.md) tiene la explicación completa y las trampas.

## Una goroutine y un canal

Un canal sincroniza a los dos, así que la salida es determinista:

```v
fn worker(done chan bool) {
	println('worker done')
	done <- true
}

fn main() {
	done := chan bool{}
	go worker(done)
	_ := <-done
}
```
```output
worker done
```

## spawn y wait

`spawn` conserva el valor de retorno; `wait()` lo recoge:

```v
fn square(n int) int {
	return n * n
}

fn main() {
	t := spawn square(7)
	println(t.wait())
}
```
```output
49
```

## Un canal con buffer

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

## Estado compartido y lock

```v
fn main() {
	shared total := 0
	lock total {
		total += 1
	}
	rlock total {
		println(total)
	}
}
```
```output
1
```

`lock` toma un bloqueo de escritura y `rlock` uno de lectura; el compilador rechaza tocar un valor `shared` fuera de uno.

## Siguiente

Vuelve a [Capítulo 15: Interoperabilidad con C](ch15-c-interop.md), o profundiza en [Capítulo 14: Concurrencia](ch14-concurrency.md).
