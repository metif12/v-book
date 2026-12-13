# Chapter 20: 최종 프로젝트: 웹 애플리케이션

이 장은 작은 웹 애플리케이션을 처음부터 끝까지 만듭니다:
[Veb](ch15-veb-web-framework.md)가 서빙하고 SQLite가 뒷받침하는 사용자 디렉터리입니다. 라우팅, JSON, 폼, 데이터베이스, 에러 처리가 한 프로그램에서 만나는 프로젝트이고 - 책의 나머지에서 온 습관들이 결과가 얼마나 즐거운지를 결정하는 프로젝트입니다.

앱에는 네 개의 라우트가 있습니다:

- `GET /` - 환영 페이지
- `GET /hello/:name` - 경로 매개변수
- `GET /users` - JSON으로 된 사용자 목록
- `POST /users` - 폼 필드로 사용자 생성

데이터베이스는 단일 파일 `app.db`이고 첫 실행 때 만들어집니다.

## 프로젝트 설정

```bash
mkdir myapp
cd myapp
v init
```

`veb`와 `db.sqlite` 모두 V와 함께 배포되므로 설치할 것이 없습니다. 생성된 `v.mod`는 남겨 두고 `main.v`를 교체하세요.

## 데이터베이스 계층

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

## 웹 계층

Veb는 [Chapter 15](ch15-veb-web-framework.md)에서 다룹니다; 짧게 말하면 `veb.Context`를 임베드한 `Context` struct, 공유 상태를 담은 `App` struct, 그리고 라우트 어트리뷰트가 달린 메서드입니다:

```v no_run
import veb

struct Context {
	veb.Context
}

struct App {}

@['/']
fn (mut app App) index(mut ctx Context) veb.Result {
	return ctx.text('Welcome!')
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

`veb.run`은 서버를 시작하고 절대 반환하지 않으므로, 이 블록들은 `v no_run`으로 표시했습니다: `v -check`는 여전히 컴파일하지만, 실행하면 영원히 블록할 것입니다.

컨텍스트 인자는 `mut`이어야 하고 - 응답 메서드가 그것을 통해 씁니다 - 핸들러는 `veb.Result`를 반환하며, `ctx.text`, `ctx.json` 등이 만드는 것이 그것입니다.

## 합치기

`App`이 데이터베이스 핸들을 소유하므로 모든 핸들러가 그것을 쓸 수 있습니다:

```v no_run
import veb
import db.sqlite

pub struct Context {
	veb.Context
}

pub struct App {
mut:
	db sqlite.DB
}

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}

@['/']
fn (mut app App) index(mut ctx Context) veb.Result {
	return ctx.text('Welcome!')
}

@['/hello/:name']
fn (mut app App) hello(mut ctx Context, name string) veb.Result {
	return ctx.text('Hello, ${name}!')
}

@['/users']
fn (mut app App) users(mut ctx Context) veb.Result {
	users := sql app.db {
		select from User
	} or { []User{} }
	return ctx.json(users)
}

@['/users'; post]
fn (mut app App) create_user(mut ctx Context) veb.Result {
	name := ctx.form['name']
	if name == '' {
		return ctx.request_error('name is required')
	}
	user := User{ name: name }
	sql app.db {
		insert user into User
	} or { return ctx.server_error(err.msg()) }
	return ctx.redirect('/users', typ: .see_other)
}

fn main() {
	mut app := &App{
		db: sqlite.connect('app.db')!
	}
	sql app.db {
		create table User
	} or { panic(err) }
	veb.run[App, Context](mut app, 8080)
}
```

조각들을 순서대로 읽어 보세요:

- `db: sqlite.connect('app.db')!`는 파일을 열고, 필요하면 만듭니다. `main`에서는 에러가 치명적이므로 `!`가 허용됩니다; 핸들러 안에서는 아닙니다.
- `create table User`는 시작 시 한 번 실행됩니다; 이미 있는 데이터베이스에 다시 실행해도 안전하므로, 재시작에 새 파일이 필요 없습니다. 실제 앱은 여기서 마이그레이션 단계로 자라지만, 이 프로젝트에는 충분합니다.
- 경로 매개변수는 평범한 함수 인자로 도착합니다: `:name`이 `name string`이 됩니다.
- `ctx.form['name']`은 POST 본문 필드를 읽습니다. 빈 값은 데이터베이스 행 대신 `ctx.request_error`의 400 응답을 받습니다.
- `ctx.redirect('/users', typ: .see_other)`는 303으로 답하므로, 브라우저가 POST를 목록의 GET으로 바꿉니다.

서버가 실행 중일 때 라우트는 이렇게 답합니다:

```console
GET /hello/V
Hello, V!

GET /users
[]

POST /users   (form field name=Alice)

GET /users
[{"id":1,"name":"Alice","email":""}]
```

## 더 깊이 들어가기

**JSON은 struct입니다.** `ctx.json(users)`는 `[]User` 슬라이스를 필드 이름을 키로 삼아 직렬화하므로, API를 위해 만든 struct가 곧 API 문서입니다.

**쿼리 문자열은 맵입니다.** `ctx.query`는 URL 매개변수를 담고 - `/search?q=v`는 `ctx.query['q'] == 'v'`입니다 - `ctx.form`은 요청 본문을 담습니다. GET에서 `form`을 찾지 마세요.

**에러는 응답입니다.** `ctx.request_error(msg)`는 400을, `ctx.server_error(msg)`는 500을 보내고, 둘 다 `veb.Result`를 반환하므로 핸들러가 그것들을 `return`할 수 있습니다. `ctx.text`를 반환하는 핸들러는 기본적으로 200으로 답합니다.

**하나의 연결, 많은 요청.** `App`은 모든 요청이 공유하고, `sqlite.DB`는 핸들입니다. 요청마다가 아니라 `main`에서 한 번 여세요, 그리고 쓰기는 짧게 유지하세요 - SQLite는 한 번에 한 작성자만 허용합니다.

**원시 SQL은 날카로운 도구입니다.** ORM은 값을 매개변수화합니다. 사용자 입력으로 쿼리를 문자열로 만드는 것 - `db.exec("select * from User where name = '${name}'")` - 이 SQL 인젝션이 일어나는 방식입니다; 사용자 데이터를 SQL 텍스트 밖에 두세요.

**HTML과 파일 서빙.** `ctx.html('<h1>Users</h1>')`는 HTML을 직접 보냅니다. 실제 페이지에는 Veb가 `$tmpl`로 V 템플릿을 지원하며, Chapter 15에서 다룹니다. CSS와 이미지 디렉터리는 `app.mount_static_folder_at(dir, '/assets')`로 마운트할 수 있습니다.

**배포하기.** V 웹 서버는 단일 바이너리입니다. `-prod`로 빌드하고, `app.db`를 영속 볼륨에 두고, 컨테이너와 크로스 빌드는 [Chapter 21](ch21-cross-compilation-and-deployment.md)을 읽으세요.

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| `fn (mut app App) index(ctx Context)` | 컴파일 에러: `veb app method index must declare context parameter ctx as mutable` | `mut ctx Context` |
| `insert User{...} into User` | 컴파일 에러: `ORM insert requires a variable; assign the struct literal to a variable first` | `u := User{...}` 후 `insert u into User` |
| `sqlite` 결과 무시 | 컴파일 에러: 호출이 결과를 반환하므로 처리해야 함 | `!` 또는 `or { ... }` 추가 |
| `create table` 빠뜨리기 | V 패닉: `no such table: user` | 시작 시 스키마 생성 |
| GET에서 `ctx.form` 읽기 | 폼 데이터가 설정되지 않음 | URL에는 `ctx.query` 사용 |
| 요청마다 DB 열기 | 요청마다 연결, 공유 상태 없음 | `App`에 `sqlite.DB` 하나 |
| 사용자 입력으로 SQL 만들기 | SQL 인젝션 | ORM 또는 매개변수 사용 |

## 레퍼런스

| 조각 | 형태 |
|---|---|
| 라우트 | 메서드 위의 `@['/path']` |
| 메서드가 있는 라우트 | `@['/path'; post]` |
| 경로 매개변수 | `@['/users/:id']`, 핸들러 인자 `id string` |
| 앱 | `veb.run[App, Context](mut app, port)` |
| 텍스트 / HTML / JSON | `ctx.text(s)`, `ctx.html(s)`, `ctx.json(v)` |
| 에러 | `ctx.request_error(msg)`, `ctx.server_error(msg)` |
| 리다이렉트 | `ctx.redirect(url, typ: .see_other)` |
| 폼 / 쿼리 | `ctx.form['name']`, `ctx.query['q']` |
| 테이블 | `struct User { id int @[primary; sql: serial] ... }` |
| SQL 블록 | `sql db { select from User where id == 1 }!` |
| 원시 SQL | `db.exec(sql)!`, `db.q_int(sql)!` |

## 연습 문제

1. 사용자 하나를 JSON으로 반환하고 id가 없으면 404로 답하는
   `GET /users/:id`를 추가해 보세요.
2. 생성 라우트에 `email` 폼 필드를 추가하고, `@`가 없는 주소를
   `ctx.request_error`로 거부해 보세요.
3. 사용자 목록을 `ctx.html`로 HTML 표로 렌더링하고, 페이지에서 JSON
   엔드포인트로 링크해 보세요.

이제 진짜 풀스택 V 프로그램을 만들었습니다: 타입 있는 데이터베이스 계층, 웹 서버, API. 다음 두 장이 그것을 나머지까지 끌고 갑니다 - 다른 기계를 위한 바이너리 빌드, 그리고 빠르게 만들기.
