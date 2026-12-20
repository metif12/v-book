# Bir mikro benchmark

Bir kronometre, bir döngü ve zamanlayıcının gürültüsünün kaybolacağı kadar yineleme:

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

`time.new_stopwatch()` bir saat başlatır ve `sw.elapsed()` `nanoseconds()`, `microseconds()` ve `milliseconds()` erişimcileri olan bir `time.Duration` döndürür. Blok `v no_run`'dur çünkü çıktısı zamanlama verisidir - onu kendiniz, birkaç kez çalıştırın.

Birkaç kez çalıştırın ve ortalama yerine en iyi sayıyı alın: gürültü yalnızca süre ekler, yani minimum gerçeğe en yakın olanıdır.
