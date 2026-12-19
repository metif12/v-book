# A Micro-Benchmark

Stopwatch, loop, dan iterasi cukup banyak agar noise timer hilang:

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

`time.new_stopwatch()` memulai jam, dan `sw.elapsed()` mengembalikan `time.Duration` dengan aksesor `nanoseconds()`, `microseconds()` dan `milliseconds()`. Blok ini `v no_run` karena outputnya data waktu - jalankan sendiri, beberapa kali.

Jalankan beberapa kali dan ambil angka terbaik alih-alih rata-rata: noise hanya menambah waktu, jadi minimum adalah yang paling dekat dengan kebenaran.
