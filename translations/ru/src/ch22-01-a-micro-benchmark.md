# A Micro-Benchmark

Секундомер, цикл и достаточно итераций, чтобы шум таймера исчез:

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

`time.new_stopwatch()` запускает часы, а `sw.elapsed()` возвращает
`time.Duration` с аксессорами `nanoseconds()`, `microseconds()` и
`milliseconds()`. Блок помечен `v no_run`, потому что его вывод - данные о времени;
запустите его сами, несколько раз.

Запускайте несколько раз и берите лучшее число, а не среднее: шум
только добавляет время, поэтому минимум ближе всего к истине.
