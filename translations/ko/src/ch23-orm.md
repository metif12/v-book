# Chapter 23: ORM과 데이터베이스

대부분의 프로그램은 결국 무언가를 저장합니다: 사용자, 주문, 메모. 흔한 답은 관계형 데이터베이스이고, V는 V 자체로 쿼리를 작성하게 해 주는 ORM(object-relational mapping)을 함께 배포합니다.

ORM은 **알파 상태**입니다: 동작하지만, 바뀔 것을 각오하세요.

## ORM이 주는 것

- 여러 SQL 데이터베이스를 위한 하나의 문법 - 현재 SQLite, MySQL, Postgres.
- V로 작성되고 컴파일러가 검사하는 쿼리.
- 매개변수화된 쿼리, 그래서 사용자 입력이 SQL을 주입할 수 없습니다.
- 타입 있는 struct로 된 결과 - 수동 행 파싱이 없습니다.

## 연결하기

```v ignore
import db.sqlite

db := sqlite.connect(':memory:')!   // a database in memory
db2 := sqlite.connect('app.db')!    // or a file
```

`:memory:`는 예제와 테스트에 완벽합니다: 프로그램이 끝나면 데이터베이스도 사라집니다. 실제 애플리케이션은 파일을 씁니다.

## struct가 곧 테이블

각 필드는 컬럼이고, struct 이름이 테이블 이름입니다:

```v
struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}
```

- 정수 타입의 `id` 필드는 첫 필드여야 합니다; `@[primary; serial]`이 그것을 자동 증가 기본 키로 만듭니다.
- `?string`은 `NULL`일 수 있는 컬럼이 됩니다.
- struct 위의 `@[table: 'customers']`는 테이블 이름을 바꿉니다 (기본은 struct 이름, 대소문자 구분).

## 완전한 예제

```v
import db.sqlite

struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}

db := sqlite.connect(':memory:')!

sql db {
	create table Customer
}!

bob := Customer{
	name: 'Bob'
	nr_orders: 10
	country: 'uk'
}

sql db {
	insert bob into Customer
}!

println('inserted ${bob.name}')

sql db {
	update Customer set nr_orders = nr_orders + 1 where name == 'Bob'
}!

nr := sql db {
	select count from Customer
}!

println('customers: ${nr}')

uk := sql db {
	select from Customer where country == 'uk' && nr_orders > 0 order by id desc limit 10
}!

println('uk customers: ${uk.len}')

for c in uk {
	println('${c.id}: ${c.name}')
}

partial := sql db {
	select id, name from Customer
}!

println(partial)

sql db {
	delete from Customer where name == 'Bob'
}!

after := sql db {
	select from Customer
}!

println('after delete: ${after.len}')
```
```output
inserted Bob
customers: 1
uk customers: 1
1: Bob
[Customer{
    id: 1
    name: 'Bob'
    nr_orders: 0
    country: Option(none)
}]
after delete: 0
```

모든 `sql db { ... }` 블록은 표현식입니다. 데이터베이스 에러를 전파하려면 `!`를 (또는 `or { ... }`로 처리하려면 그것을) 붙이세요.

## 결과 읽기

- `select from Customer`는 `[]Customer`를 반환합니다 - 반복할 수 있는 타입 있는 배열.
- `select count from Customer`는 `int`를 반환합니다.
- `select id, name from Customer`도 여전히 `[]Customer`를 반환합니다; 선택하지 않은 필드는 영값을 유지합니다.
- 옵셔널 필드는 `Option(...)`으로 감싸 출력됩니다 - 설정된 값이면 `Option('uk')`.

## 쿼리 레퍼런스

| 문 | 예제 |
|---|---|
| 테이블 생성 | `create table Customer` |
| 행 삽입 | `insert customer into Customer` |
| 갱신 | `update Customer set nr_orders = nr_orders + 1 where name == 'Bob'` |
| 삭제 | `delete from Customer where name == 'Bob'` |
| 전체 선택 | `select from Customer` |
| 필터와 정렬 | `select from Customer where nr_orders > 0 order by id desc limit 10` |
| 개수 | `select count from Customer` |
| 일부 컬럼 | `select id, name from Customer` |

조건은 V 연산자를 씁니다: `==`, `!=`, `<`, `>`, `&&`, `||`.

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
