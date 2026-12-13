# 성능과 벤치마킹

측정한 것을 최적화하고, 측정이 멈춰도 된다고 말할 때 멈추세요. 이 장은 V 프로그램을 측정하는 방법, 숫자가 보통 가리키는 것, 그리고 거의 항상 해 볼 가치가 있는 변경을 보여 줍니다.

두 가지 규칙이 장 전체를 관통합니다. 첫째, 더 빠른 프로그램도 같은 답을 계산해야 합니다 - 여기의 모든 벤치마크는 자기 어서션을 유지합니다. 둘째, 한 번의 실행에서 나온 숫자는 잡음입니다: 시간은 기계, 빌드, 날씨에 따라 달라지므로, 이 책은 구체적인 속도 향상을 약속하지 않고 여러분이 직접 찾는 방법만 약속합니다.

## 기초

### 마이크로 벤치마크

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

### 빌드가 코드보다 더 중요하다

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

### 어서션을 유지하라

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

## 더 깊이 들어가기

### 시간이 보통 가는 곳

네 가지가 V 프로그램의 느린 경로 대부분을 차지합니다:

1. **루프 안의 할당.** 모든 `s += 'x'`, 루프 안의 모든 배열 리터럴, 그리고 컴파일러가 표시하는 문자열 보간이 할당합니다.
2. **실수로 넘긴 복사본.** `&` 없이 넘긴 큰 struct는 호출마다 복사됩니다.
3. **선형이지만 조회로 바꿀 수 있는 검색.** 맵 키는 해시 조회이고, 슬라이스 스캔은 `O(n)`입니다.
4. **사용할 때마다 다시 만드는 컬렉션.** 같은 슬라이스를 두 번 정렬하기, 같은 파일 다시 파싱하기.

### 문자열: `+=` 대 `strings.Builder`

`slow += part`는 반복마다 새 버퍼를 할당하고 이전 내용을 복사할 수 있습니다. `strings.Builder`는 대신 버퍼 하나를 키웁니다:

```v no_run
import strings
import time

fn main() {
	sw := time.new_stopwatch()
	mut slow := ''
	for i in 0 .. 20000 {
		slow += '${i},'
	}
	slow_time := sw.elapsed().nanoseconds()

	sw2 := time.new_stopwatch()
	mut b := strings.new_builder(64)
	for i in 0 .. 20000 {
		b.write_string('${i},')
	}
	fast := b.str()
	fast_time := sw2.elapsed().nanoseconds()

	println('+=      ${slow_time} ns')
	println('builder ${fast_time} ns')
	assert fast.len == slow.len
}
```

`strings.new_builder(cap)`는 시작 용량을 받고, `write_string`이 덧붙이며, `str()`이 완성된 문자열을 반환합니다. 같은 모양이 배열에도 적용됩니다.

### 슬라이스와 용량

배열은 용량이 바닥나면 재할당하고 복사하며 자랍니다. 미리 예약하면 많은 작은 재할당이 하나가 됩니다:

```v
fn main() {
	mut arr := []int{cap: 4}
	println('${arr.len} ${arr.cap}')
	for i in 0 .. 4 {
		arr << i
	}
	println('${arr.len} ${arr.cap}')
	arr << 4
	println('${arr.len} ${arr.cap}')
}
```
```output
0 4
4 4
5 8
```

`len`은 저장된 원소 수이고, `cap`은 버퍼가 자라기 전에 몇 개가 들어가는지입니다. `[]T{cap: n}`은 `len`을 바꾸지 않고 예약합니다. 최종 크기를 알 때 쓰세요 - 10,000개 레코드의 목록을 만든다면 10,000을 예약해야 합니다.

### 복사 대신 참조

수십 바이트의 struct는 복사해도 싸지만, 배열이나 맵, 긴 문자열을 담은 struct는 그렇지 않습니다. 참조를 넘기면 불변성을 포기하지 않고 호출을 싸게 유지합니다:

```v
struct Report {
mut:
	lines []string
}

fn (mut r Report) add(line string) {
	r.lines << line
}

fn describe(r &Report) string {
	return '${r.lines.len} lines'
}

fn main() {
	mut r := Report{}
	for i in 0 .. 3 {
		r.add('line ${i}')
	}
	println(describe(&r))
	assert r.lines.len == 3
}
```
```output
3 lines
```

`&Report`는 읽기 전용입니다: 피호출자가 호출자의 값을 바꿀 수 없으므로, 가변성 위험 없이 복사가 사라집니다. `mut` 리시버는 나머지 절반입니다 - 역시 참조로 전달되며, 그래서 `add`가 호출마다 슬라이스를 복사하지 않습니다.

### 알고리즘이 먼저

컬렉션이 클 때 맵 조회가 선형 스캔을 대신합니다:

```v
fn find_linear(haystack []int, needle int) bool {
	for v in haystack {
		if v == needle {
			return true
		}
	}
	return false
}

fn find_map(haystack []int, needle int) bool {
	mut set := map[int]bool{}
	for v in haystack {
		set[v] = true
	}
	return needle in set
}

fn main() {
	data := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
	println(find_linear(data, 8))
	println(find_map(data, 8))
	println(find_linear(data, 99))
	println(find_map(data, 99))
}
```
```output
true
true
false
false
```

맵 버전은 맵을 한 번 만드는 비용을 내고 그 뒤 상수 시간에 답합니다; 선형 버전은 질의마다 비용을 냅니다. 조회 하나라면 스캔이 이기고, 여러 조회라면 맵이 이깁니다 - 바로 그런 결정을 감이 아니라 측정이 내려야 합니다.

### 컴파일러의 도움을 받기

`-warn-about-allocs`는 소스에 보이지 않는 할당을 경고합니다: 배열 초기화, 문자열 보간, 문자열 연결, 인터페이스로의 캐스트, 주소가 도피해서 힙으로 옮겨진 지역 변수:

```bash
v -warn-about-allocs main.v
```

릴리스 전에 목록을 한 번 읽으세요; 각 경고는 줄과 종류(`allocation (array initialization)`, `allocation (string interpolation)`)를 알려 주고, 대부분은 무해합니다. 핵심은 루프 안에 있는 것들을 보는 것입니다.

`-profile file.txt`는 프로그램 실행 후 함수별 프로파일을 씁니다. 각 줄은 호출 횟수, 총 시간, 호출당 평균, 함수 이름을 담고, 이름순으로 정렬됩니다:

```bash
v -profile profile.txt main.v
```

평균이 아니라 총 시간으로 읽으세요: 전체적으로 가장 많은 시간을 소비한 함수가 작업할 가치가 있는 함수입니다. 프로파일러는 스레드 안전하지 않으므로, 동시적 프로그램의 프로파일은 의심하며 읽으세요. `-profile -`은 stdout에 쓰고, `-profile-fns a,b`는 보고서를 선택한 함수와 그 피호출 함수로 제한합니다.

### 도움이 되는 어트리뷰트 - 신중하게

두 어트리뷰트를 알아 둘 만합니다:

```v
@[inline]
fn add(a int, b int) int {
	return a + b
}

@[direct_array_access]
fn third(arr []int) int {
	return arr[2]
}
```

`@[inline]`은 작은 함수를 인라인하라고 컴파일러에 요청합니다.
`@[direct_array_access]`는 그 함수 안의 경계 검사를 끄므로, 범위 안에 머문다고 증명할 수 있는 코드만 담아야 합니다. 컴파일러의 `-no-bounds-checking` 플래그가 전역으로 같은 일을 하고, 도움말은 경계 검사의 성능 영향이 보통 3% 미만이라고 적습니다 - 그러니 이것은 프로파일링 후의 최후 수단이지 첫 수가 아닙니다.

### 정직하게 벤치마킹하기

- 워밍업한 뒤 측정하세요: 첫 반복들은 캐시와 지연 초기화 비용을 냅니다.
- 입력을 고정하세요: 실행 사이에 데이터가 바뀌는 벤치마크는 데이터를 측정합니다.
- 준비가 아니라 작업을 재세요: 입력을 만든 뒤 스톱워치를 시작하세요.
- 같은 빌드 모드와 같은 기계를 비교하세요.
- 타이밍 대상 프로그램에 어서션을 유지하세요.
- 변경이 잡음 밖에서 보이지 않으면, 일어나지 않은 것입니다.

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| 디버그 빌드로 시간 재기 | 숫자가 잘못된 바이너리를 설명함 | `-prod` 빌드를 비교 |
| 한 번 실행, 숫자 하나 | 잡음이 "승자"를 결정 | 여러 번 실행하고 최선을 취하기 |
| 준비 단계를 타이밍 구간에 포함 | 파싱이 테스트 대상 코드를 압도 | 준비 후 스톱워치 시작 |
| 어서션 없는 벤치마크 | 빠르지만 틀린 답 | 결과를 `assert` |
| `arr.len`을 용량으로 사용 | 예상치 못한 재할당 | `[]T{cap: n}`으로 예약 |
| 프로파일링 전에 최적화 | 차가운 코드에 시간을 씀 | `-profile` 후 상위를 작업 |
| TinyCC로 `-prod` | `tcc is not allowed with -prod` | gcc 또는 clang 사용 |
| 안전하지 않은 코드에 `@[direct_array_access]` | 범위 밖 접근이 더 이상 잡히지 않음 | 인덱스를 직접 검증 |

## 레퍼런스

| 항목 | 의미 |
|---|---|
| `time.new_stopwatch()` | 타이머 시작 |
| `sw.elapsed()` | `time.Duration` |
| `d.nanoseconds()` / `milliseconds()` | 기간 접근자 |
| `strings.new_builder(cap)` | 자랄 수 있는 문자열 버퍼 |
| `b.write_string(s)` / `b.str()` | 덧붙이기 / 마무리 |
| `[]T{cap: n}` | 용량을 예약한 배열 |
| `-prod` | 릴리스 빌드 |
| `-gc none` | 가비지 컬렉터 없음 |
| `-profile file.txt` | 함수별 프로파일 |
| `-profile-fns a,b` | 함수로 프로파일링 제한 |
| `-warn-about-allocs` | 코드가 할당하는 곳 경고 |
| `-no-bounds-checking` | 전역으로 경계 검사 비활성화 |
| `@[inline]` | 인라인 제안 |
| `@[direct_array_access]` | 그 함수에서 경계 검사 없음 |

## 연습 문제

1. 선형 슬라이스 검색을 벤치마크한 뒤, 같은 작업을 맵으로 하고 비교해 보세요 - 입력이 얼마나 커지면 맵이 이기나요?
2. `s += part` 루프를 `strings.Builder`로 다시 쓰고 `assert`로 결과가 동일한지 확인해 보세요.
3. 자신의 프로그램에 `v -profile out.txt`를 실행하고 총 시간이 가장 큰 함수 세 개를 이름 지어 보세요.
