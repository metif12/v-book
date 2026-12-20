# Um micro-benchmark

Um cronômetro, um laço, e iterações suficientes para o ruído do timer desaparecer:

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

`time.new_stopwatch()` inicia um relógio, e `sw.elapsed()` retorna um
`time.Duration` com acessores `nanoseconds()`, `microseconds()` e `milliseconds()`.
O bloco é `v no_run` porque sua saída são dados de tempo - rode-o
você mesmo, várias vezes.

Rode-o várias vezes e pegue o melhor número em vez da média: o ruído
só adiciona tempo, então o mínimo é o mais próximo da verdade.
