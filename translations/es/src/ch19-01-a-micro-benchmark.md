# Un micro-benchmark

Un cronómetro, un bucle, y suficientes iteraciones para que el ruido del temporizador desaparezca:

```v no_run
import time

fn sum_slice(s []int) int {
	mut total := 0
	for v in s {
		total += v
	}
	return total
}

fn bench(iters int) (i64, int) {
	data := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
	mut sw := time.new_stopwatch()
	mut last := 0
	for _ in 0 .. iters {
		last = sum_slice(data)
	}
	elapsed := sw.elapsed().nanoseconds()
	return elapsed, last
}

fn main() {
	iters := 200000
	elapsed_ns, last := bench(iters)
	println('${iters} iterations in ${elapsed_ns} ns')
	println('${f64(elapsed_ns) / 200000.0:.1f} ns per call, result ${last}')
}
```

`time.new_stopwatch()` inicia un reloj, y `sw.elapsed()` devuelve un `time.Duration` con accesores `nanoseconds()`, `microseconds()` y `milliseconds()`. El bloque es `v no_run` porque su salida son datos de tiempo - ejecútalo tú mismo, varias veces.

Ejecútalo varias veces y toma el mejor número en lugar del promedio: el ruido solo añade tiempo, así que el mínimo es lo más cercano a la verdad.
