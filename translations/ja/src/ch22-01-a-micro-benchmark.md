# A Micro-Benchmark

ストップウォッチ、ループ、そしてタイマーのノイズが消えるだけの反復：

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

`time.new_stopwatch()`が時計を始め、`sw.elapsed()`は`nanoseconds()`、`microseconds()`、`milliseconds()`のアクセサを持つ`time.Duration`を返します。このブロックが`v no_run`なのは出力が時間のデータだからです - 自分で何度か実行してください。

何度か実行し、平均ではなく最良の数値を取ってください：ノイズは時間を足すことしかないので、最小値が真実に最も近いのです。
