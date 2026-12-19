# Chapter 24: 형식 검증과 V

## In this chapter

- [The Idea](ch24-01-the-idea.md)
- [Types and Exhaustiveness](ch24-02-types-and-exhaustiveness.md)
- [Guards and Invariants](ch24-03-guards-and-invariants.md)
- [Designing for Verification](ch24-04-designing-for-verification.md)

## 레퍼런스

| 원하는 것 | V가 주는 것 |
|---|---|
| enum의 모든 값에 대한 성질 | 빠짐없는 `match` |
| null 크래시 없음 | `?T` |
| 처리된 에러 | `!T` |
| 컴파일 시점 사전 조건 | `$if` + `$compile_error` |
| 런타임 불변식 | `assert` |
| 정적으로 검사된 이동 | `-ownership` |
| 테스트 중 발견된 레이스 | `-race` |

## 연습 문제

1. 세 가지 도형의 enum에 대한 `match`를 작성하고 네 번째 변형을 추가해 보세요 - 컴파일러 에러를 읽어 보세요.
2. `$else` 분기에서 `$compile_error`를 호출하는 제네릭 함수를 작성하고 `bool`로 구체화해 보세요.
3. 최댓값을 계산하는 함수에 `assert`를 추가하고, 어떤 입력이 그것을 깨뜨릴지 설명해 보세요.

## 다음

[부록 A: 키워드](appendix-a-keywords.md)
