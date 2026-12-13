# 부록 A: 키워드

이 48개 단어는 V 컴파일러가 예약한 것입니다 - 변수, 함수, 타입 이름으로 쓸 수 없습니다. `string`이나 `map` 같은 단어를 포함한 나머지는 모두 평범한 식별자나 내장 타입 이름입니다.

| 키워드 | 의미 |
|---|---|
| `as` | 임포트 별칭: `import os as system` |
| `asm` | 인라인 어셈블리 |
| `assert` | 런타임에 조건 검사 |
| `atomic` | 동시 접근을 위한 아토믹 변수 선언 |
| `break` | 루프나 `match` 탈출 |
| `const` | 컴파일 시점 상수 |
| `continue` | 다음 루프 반복으로 건너뛰기 |
| `defer` | 함수가 반환될 때 실행 |
| `dump` | 표현식을 그 값과 함께 출력 (디버깅) |
| `else` | 대체 분기 |
| `enum` | 열거형 선언 |
| `false` | 불리언 거짓 |
| `fn` | 함수 또는 메서드 선언 |
| `for` | 루프 |
| `global` | `__global` 필드 섹션 / 전역 접근 |
| `go` | 새 고루틴에서 함수 시작 |
| `goto` | 레이블로 점프 |
| `if` | 조건문 |
| `import` | 모듈을 파일로 가져오기 |
| `in` | 포함 여부 검사 |
| `interface` | 인터페이스 선언 |
| `is` | 타입 검사: `x is Type` |
| `isreftype` | 컴파일 시점 `$isreftype(...)` 검사 |
| `likely` | 분기 힌트: 보통 참 |
| `lock` | `shared` 객체를 쓰기 위해 잠금 |
| `match` | 패턴 매칭 |
| `module` | 모듈 선언 |
| `mut` | 변경 허용 |
| `nil` | 널 포인터 |
| `none` | 없는 옵션 값 |
| `offsetof` | 컴파일 시점 `__offsetof(Struct, field)` |
| `or` | 옵션 또는 결과 실패 처리 |
| `pub` | 모듈에서 내보내기 |
| `return` | 함수를 떠나기, 선택적으로 값과 함께 |
| `rlock` | `shared` 객체를 읽기 위해 잠금 |
| `select` | 여러 채널 연산을 기다리기 |
| `shared` | 고루틴 사이에 공유되는 데이터 |
| `sizeof` | 타입의 크기 (바이트) |
| `spawn` | 동시 작업 시작 (예전 형태; 현재는 `go`) |
| `static` | 정적 변수 - 번역된 코드나 `unsafe` 코드에서만 |
| `struct` | struct 선언 |
| `true` | 불리언 참 |
| `type` | 타입 선언 또는 별칭 |
| `typeof` | `typeof(x)` - 컴파일 시점에 값의 타입 |
| `union` | 유니온 선언 |
| `unlikely` | 분기 힌트: 드물게 참 |
| `unsafe` | 안전 검사에서 벗어나기 |
| `volatile` | 하드웨어나 다른 코드가 바꿀 수 있는 메모리 |

## 알아 둘 만한 묶음

- **가변성과 가시성:** `mut`, `pub`, `const`.
- **제어 흐름:** `if`, `else`, `for`, `match`, `break`, `continue`, `return`, `goto`, `defer`.
- **동시성:** `go`, `spawn`, `shared`, `atomic`, `lock`, `rlock`, `select`.
- **타입:** `struct`, `enum`, `union`, `interface`, `type`, `fn`, `module`, `import`, `pub`.
- **저수준 탈출구:** `unsafe`, `asm`, `volatile`, `static`, `global`.
- **컴파일 시점:** `sizeof`, `typeof`, `offsetof`, `isreftype`, `likely`, `unlikely`.

## 키워드가 아닌 것: `$` 형태

컴프타임 구성은 `$`로 시작하며 예약어가 아닙니다: `$if`, `$else`, `$for`, `$d`, `$embed_file`, `$env`, `$tmpl`, `$isreftype`, `$offsetof`. [Chapter 17: 고급 기능](ch17-advanced-features.md)에서 문서화합니다.

## 다음

[부록 B: 연산자](appendix-b-operators.md)
