# মাইক্রো-বেঞ্চমার্ক

একটি স্টপওয়াচ, একটি লুপ, আর যথেষ্ট ইটারেশন যাতে টাইমারের শব্দ হারিয়ে যায়:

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

`time.new_stopwatch()` ঘড়ি শুরু করে, আর `sw.elapsed()` একটি `time.Duration` দেয়, `nanoseconds()`, `microseconds()` আর `milliseconds()` অ্যাক্সেসরসহ। ব্লকটি `v no_run` কারণ এর আউটপুট টাইমিং ডেটা - নিজে চালান, কয়েকবার।

কয়েকবার চালিয়ে গড়ের বদলে সেরা সংখ্যাটি নিন: শব্দ কেবল সময় যোগ করে, তাই সর্বনিম্নটিই সত্যের সবচেয়ে কাছাকাছি।
