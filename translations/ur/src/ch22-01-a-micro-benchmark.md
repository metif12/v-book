# مائیکرو بینچ مارک

ایک اسٹاپ واچ، ایک لوپ، اور اتنی تکرار کہ ٹائمر کا شور غائب ہو جائے:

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

`time.new_stopwatch()` گھڑی شروع کرتا ہے، اور `sw.elapsed()` ایک
`time.Duration` واپس کرتا ہے جس میں `nanoseconds()`، `microseconds()` اور `milliseconds()` ایکسسز ہیں۔ یہ بلاک `v no_run` ہے کیونکہ اس کا آؤٹ پٹ وقت کا ڈیٹا ہے - اسے خود چلائیں، کئی بار۔

اسے کئی بار چلائیں اور اوسط کے بجائے بہترین عدد لیں: شور صرف وقت جوڑتا ہے، اس لیے کم سے کم عدد سچ کے سب سے قریب ہے۔
