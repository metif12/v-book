# Chapter 23: ORM과 데이터베이스

대부분의 프로그램은 결국 무언가를 저장합니다: 사용자, 주문, 메모. 흔한 답은 관계형 데이터베이스이고, V는 V 자체로 쿼리를 작성하게 해 주는 ORM(object-relational mapping)을 함께 배포합니다.

ORM은 **알파 상태**입니다: 동작하지만, 바뀔 것을 각오하세요.

## In this chapter

- [Getting Started](ch23-01-getting-started.md)
- [Models and a Complete Example](ch23-02-models-and-a-complete-example.md)
- [Reading Results and Queries](ch23-03-reading-results-and-queries.md)

## 더 깊이 들어가기

- ORM은 여러분의 블록을 컴파일 시점에 SQL로 번역합니다: struct에 없는 필드 이름은 런타임이 아니라 컴파일 에러입니다.
- 예전 함수 호출 API(`orm.new_query`, `QueryBuilder`)는 폐기 예정이고 2027-08-17 이후 제거됩니다; 새 코드에는 `sql db { ... }` 문법을 쓰세요.
- 레퍼런스와 드라이버 목록은 `vlib/orm/`과 `vlib/db/`에 있습니다.

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| `insert Customer{...} into Customer` | 컴파일 에러: ORM insert는 변수를 필요로 함 | struct를 먼저 변수에 대입 |
| `id` 필드가 첫 번째가 아님 | ORM이 쓸 수 있는 기본 키가 테이블에 없음 | `id int @[primary; serial]`로 시작 |
| `!`나 `or` 빠뜨리기 | 컴파일 에러: 쿼리가 결과를 반환 | `!` 또는 `or { ... }` 추가 |
| `?string`을 `string`으로 취급 | 옵션임 | `or { '' }`로 풀거나 match |

## 연습 문제

1. title, author, year를 가진 `Book`을 모델링하고, 두 권을 삽입한 뒤 2000년 이후 것들을 선택해 보세요.
2. `?string` 필드를 추가하고 그것이 `none`인 행들을 출력해 보세요.
3. 행 하나를 갱신하고 새 select로 변경을 보여 주세요.

## 다음

[Chapter 24: 형식 검증과 V](ch24-formal-verification.md)
