# A Micro-Benchmark

A stopwatch, a loop, and enough iterations that the timer's noise disappears:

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

`time.new_stopwatch()` starts a clock, and `sw.elapsed()` returns a
`time.Duration` with `nanoseconds()`, `microseconds()` and `milliseconds()`
accessors. The block is `v no_run` because its output is timing data - run it
yourself, several times.

Run it several times and take the best number rather than the average: noise
only ever adds time, so the minimum is the closest to the truth.
