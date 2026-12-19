# A Micro-Benchmark

ساعة إيقاف، وحلقة، وتكرارات كافية لتختفي ضوضاء المؤقت:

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

`time.new_stopwatch()` تبدأ ساعة، و`sw.elapsed()` تعيد
`time.Duration` فيها `nanoseconds()` و `microseconds()` و `milliseconds()`.
الكتلة `v no_run` لأن مخرجاتها بيانات توقيت - شغّلها
بنفسك، عدة مرات.

شغّلها عدة مرات وخذ أفضل رقم بدلاً من المتوسط: الضجيج
يزيد الوقت فقط، فالأدنى أقرب إلى الحقيقة.
