# A Micro-Benchmark

一个秒表、一个循环，以及足够多的迭代次数，让计时器的噪声消失：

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

`time.new_stopwatch()` 启动一个时钟，`sw.elapsed()` 返回带
`nanoseconds()`、`microseconds()` 和 `milliseconds()` 访问器的
`time.Duration`。该块是 `v no_run`，因为它的输出是计时数据——
请自己运行它，多运行几次。

多次运行并取最好的数字而不是平均值：噪声只会增加
时间，所以最小值最接近真相。
