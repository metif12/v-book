# Models and a Complete Example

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
