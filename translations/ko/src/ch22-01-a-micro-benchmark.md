# A Micro-Benchmark

스톱워치, 루프, 그리고 타이머의 잡음이 사라질 만큼 많은 반복:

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

`time.new_stopwatch()`가 시계를 시작하고, `sw.elapsed()`는 `nanoseconds()`, `microseconds()`, `milliseconds()` 접근자를 가진 `time.Duration`을 반환합니다. 이 블록이 `v no_run`인 것은 출력이 타이밍 데이터이기 때문입니다 - 직접 여러 번 실행해 보세요.

여러 번 실행하고 평균이 아니라 최선의 숫자를 취하세요: 잡음은 시간을 더할 뿐이므로, 최솟값이 진실에 가장 가깝습니다.
