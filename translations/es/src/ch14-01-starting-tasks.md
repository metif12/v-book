# Iniciar tareas

Pon `go` delante de una llamada a función y la llamada se ejecuta concurrentemente con el resto del programa:

```v
fn worker(id int) {
	println('worker ${id}')
}

fn main() {
	for i in 0 .. 3 {
		go worker(i)
	}
	println('main done')
}
```

`go` retorna inmediatamente. El orden de las líneas de arriba no es fijo, y el programa puede incluso terminar antes de que un worker imprima algo. Ese es el punto de una goroutine: es trabajo independiente, no una llamada a función con la que puedas contar.

Una llamada `go` descarta cualquier valor de retorno. Si necesitas el resultado, usa `spawn`.

## Unir una sola tarea con `spawn`

`spawn` también inicia la función, pero devuelve un handle de hilo. Llamar `wait()` sobre el handle bloquea hasta que la función termina y te da su valor de retorno:

```v
fn square(n int) int {
	return n * n
}

fn main() {
	t := spawn square(6)
	println(t.wait())
}
```
```output
36
```

`wait()` solo se puede llamar una vez por handle (una segunda llamada falla en tiempo de ejecución), y es lo que convierte una tarea en segundo plano en una tarea unida. Una closure también funciona:

```v
fn main() {
	t := spawn fn () int {
		return 6 * 7
	}()
	println(t.wait())
}
```
```output
42
```

## Esperar a un grupo con `sync.WaitGroup`

Cuando varias goroutines deben terminar todas antes de que el programa continúe, usa un `sync.WaitGroup`. Añade uno al contador antes de iniciar cada tarea, márcala como hecha cuando la tarea termina, y espera a que el contador llegue a cero:

```v
import sync

fn worker(id int, mut wg sync.WaitGroup) {
	defer {
		wg.done()
	}
	println('worker ${id} done')
}

fn main() {
	mut wg := sync.new_waitgroup()
	for i in 0 .. 3 {
		wg.add(1)
		go worker(i, mut wg)
	}
	wg.wait()
	println('all workers finished')
}
```

El `defer` garantiza `done()` incluso si el worker retorna antes de tiempo con un `return`. Llamar `add` después de que `wait` haya empezado es un bug: la espera puede retornar mientras la nueva tarea sigue ejecutándose.
