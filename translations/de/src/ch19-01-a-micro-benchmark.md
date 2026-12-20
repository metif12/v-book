# Ein Mikro-Benchmark

Eine Stoppuhr, eine Schleife und genug Iterationen, dass das Rauschen des Timers verschwindet:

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

`time.new_stopwatch()` startet eine Uhr, und `sw.elapsed()` gibt eine `time.Duration` mit den Zugriffsmethoden `nanoseconds()`, `microseconds()` und `milliseconds()` zurück. Der Block ist `v no_run`, weil seine Ausgabe Timing-Daten sind - führen Sie ihn selbst aus, mehrmals.

Führen Sie ihn mehrmals aus und nehmen Sie die beste Zahl statt des Durchschnitts: Rauschen fügt nur Zeit hinzu, das Minimum ist also am nächsten an der Wahrheit.
