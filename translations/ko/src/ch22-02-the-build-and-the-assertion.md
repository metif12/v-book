# The Build and the Assertion

가장 큰 단일 이득은 보통 릴리스 빌드입니다:

```bash
v -prod -o bench bench.v
```

두 번째로 작은 손잡이는 `-gc`로 고르는 가비지 컬렉터입니다. 기본은 표준 모드의 Boehm이고, `v help build-c`가 변형들을 나열합니다:

| 모드 | 도움말이 말하는 것 |
|---|---|
| (기본) `-gc boehm` | 기본 가비지 컬렉터 |
| `-gc boehm_full` / `boehm_full_opt` | 전체 수집, 선택적으로 최적화 |
| `-gc boehm_incr` / `boehm_incr_opt` | 점진적/세대별, 선택적으로 최적화 |
| `-gc boehm_leak` | 디버깅을 위한 누수 탐지 모드 |
| `-gc none` | 가비지 컬렉터 전혀 없음 |

코드 한 줄을 건드리기 전에, 그 순서대로 나온 숫자를 비교하세요:

```bash
v run bench.v
v -prod -o bench bench.v
./bench
```

## 어서션을 유지하라

빠르게 틀린 답을 계산하는 벤치마크는 무가치합니다. 두 구현을 비교하는 모든 예제는 `assert`로 끝납니다:

```v
import strings

fn main() {
	mut slow := ''
	mut fast := strings.new_builder(64)
	for i in 0 .. 100 {
		slow += '${i},'
		fast.write_string('${i},')
	}
	assert slow == fast.str()
	println('both produce ${slow.len} chars')
}
```
```output
both produce 290 chars
```
