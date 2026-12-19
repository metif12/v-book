# The Database Layer

V ORM은 struct를 테이블로 바꿉니다. `@[primary; sql: serial]`은 `id`를 자동 증가 기본 키로 만듭니다:

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}
```

테이블을 만들고, 삽입하고, 선택하고, 갱신하고, 삭제하는 완전한 프로그램 - `:memory:`는 파일 시스템에 남기지 않습니다:

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}

fn main() {
	mut db := sqlite.connect(':memory:')!
	sql db {
		create table User
	}!
	alice := User{ name: 'Alice', email: 'alice@example.com' }
	bob := User{ name: 'Bob', email: 'bob@example.com' }
	sql db {
		insert alice into User
	}!
	sql db {
		insert bob into User
	}!

	for u in sql db {
		select from User
	}! {
		println('${u.id} ${u.name} ${u.email}')
	}

	sql db {
		update User set name = 'Alicia' where id == 1
	}!
	one := sql db {
		select from User where id == 1
	}!
	println(one[0].name)

	sql db {
		delete from User where id == 2
	}!
	println(db.q_int('select count(*) from User')!)
}
```
```output
1 Alice alice@example.com
2 Bob bob@example.com
Alicia
1
```

새겨 둘 세 가지 규칙:

- `sql db { ... }` 표현식은 결과를 반환합니다; `!`는 에러를 전파하고, `or { ... }`는 처리합니다.
- `insert`는 struct 리터럴이 아니라 변수를 받습니다. 먼저 대입하세요.
- `db.q_int('select ...')`는 ORM으로 충분하지 않을 때 원시 SQL 탈출구에 닿습니다. 이것도 결과를 반환합니다.
