# Chapter 11: 함수형 기능

V는 함수형 언어가 아니지만, 코드를 짧게 만드는 부분들은 빌려 왔습니다: 함수는 값이고, 다른 함수에 넘길 수 있으며, 자신이 작성된 스코프의 변수를 실을 수 있습니다.

## 이 장의 내용

- [값으로서의 함수](ch11-01-functions-as-values.md)
- [클로저](ch11-02-closures.md)
- [배열 메서드와 정렬](ch11-03-array-methods-and-sorting.md)
- [함수 타입](ch11-04-function-types.md)
- [함수와 클로저](ch11-05-by-example-functions-and-closures.md)

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| 바깥 변수를 나열하지 않고 사용 | 컴파일 에러: 상속 변수로 명시적으로 나열해야 함 | `fn [x] () { ... }` 작성 |
| 캡처가 다시 써 주기를 기대 | 바깥 변수는 그대로 | 값을 반환하거나 공유 컨테이너를 캡처 |
| `nums.reduce(...)` 호출 | 알 수 없는 함수 | 루프 사용 |
| 비교자가 `&int` 대신 `int`를 받음 | 타입 불일치 | `fn (a &int, b &int) int` 사용 |

## 레퍼런스

| 형태 | 의미 |
|---|---|
| `fn (int) int` | 함수 타입 |
| `fn (x int) int { ... }` | 익명 함수 |
| `fn [x, mut y] () { ... }` | 캡처가 있는 클로저 |
| `arr.map(fn (x T) U { ... })` | 각 원소 변환 |
| `arr.filter(fn (x T) bool { ... })` | 맞는 원소 유지 |
| `arr.any(...)` / `arr.all(...)` | 하나라도 / 모두 맞는가 |
| `arr.sort_with_compare(fn (a &T, b &T) int)` | 커스텀 정렬 |

## 연습 문제

1. `f`를 배열 위에 매핑하는 `fn apply_all(xs []int, f fn (int) int) []int`를 작성해 보세요.
2. 카운터 클로저를 만들고 바깥 변수가 바뀌지 않는 이유를 설명해 보세요.
3. `sort_with_compare`로 문자열 배열을 길이순으로 정렬해 보세요.

## 다음

[Chapter 12: 고급 기능](ch12-advanced-features.md)
