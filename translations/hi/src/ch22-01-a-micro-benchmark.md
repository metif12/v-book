# एक माइक्रो-बेंचमार्क

एक स्टॉपवॉच, एक लूप, और इतने इटरेशन कि टाइमर का शोर गायब हो जाए:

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

`time.new_stopwatch()` एक घड़ी शुरू करता है, और `sw.elapsed()` एक
`time.Duration` लौटाता है जिसमें `nanoseconds()`, `microseconds()` और `milliseconds()` एक्सेसर हैं। ब्लॉक `v no_run` है क्योंकि इसका आउटपुट टाइमिंग डेटा है - इसे खुद कई बार चलाएँ।

कई बार चलाएँ और औसत के बजाय सबसे अच्छा नंबर लें: शोर सिर्फ़ समय जोड़ता है, इसलिए न्यूनतम सच के सबसे करीब है।
