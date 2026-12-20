# 컴파일 타임 루프

`$for`는 컴파일러가 아는 소스의 항목마다 본문을 펼칩니다. 일상적인 두 소스는 컴파일 시점 문자열의 조각과 enum의 값입니다:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    $for segment in 'users/:id/posts'.split('/') {
        $if !segment.starts_with(':') {
            println(segment)
        }
    }
    $for c in Color.values {
        println(c.name)
    }
}
```
```output
users
posts
red
green
blue
```

각 반복은 생성된 코드입니다: `segment`는 자기 스코프의 문자열 리터럴이고, `$if`는 각각에 대해 따로 결정됩니다.
## 컴파일 시점 리플렉션

모든 struct는 컴파일러가 읽을 수 있는 메타데이터를 가집니다: 필드의 이름과 타입, 그리고 그것들에 쓰인 어트리뷰트. `$for field in T.fields`가 그 메타데이터를 순회하고, `$if field.typ is ...`가 그것을 좁힙니다.

```v
struct User {
    id    int    @[json: 'userId'; required]
    name  string
    email string
}

fn main() {
    u := User{id: 1, name: 'Alice', email: 'alice@example.com'}
    $for field in User.fields {
        $if field.typ is string {
            value := u.$(field.name)
            println('${field.name} = ${value}')
        }
        for attr in field.attrs {
            println('  ${field.name} attr: ${attr}')
        }
    }
}
```
```output
id attr: json: 'userId'
  id attr: required
name = Alice
email = alice@example.com
```

`u.$(field.name)`은 컴파일 시점 이름으로 필드에 접근하는 것입니다. 문자열 보간 밖에서만 동작합니다 - 먼저 지역 변수에 대입하세요.

같은 기계가 모든 필드에 대해 한 번 검증 코드를 작성합니다:

```v
struct Config {
    host    string
    port    int
    timeout f64
}

fn validate_config(c Config) ! {
    $for field in Config.fields {
        $if field.typ is string {
            if c.$(field.name).len == 0 {
                return error('${field.name} must not be empty')
            }
        } $else $if field.typ is int {
            if c.$(field.name) <= 0 {
                return error('${field.name} must be positive')
            }
        }
    }
}

fn main() {
    cfg := Config{
        host: 'localhost'
        port: 8080
        timeout: 30.0
    }
    validate_config(cfg) or {
        println('Config invalid: ${err}')
        return
    }
    println('Config is valid')
}
```
```output
Config is valid
```

루프는 컴파일 시점에 사라집니다: 완성된 프로그램에는 세 필드에 대해 펼쳐진 검사가 들어 있고, 런타임에 메타데이터를 들여다보는 것은 없습니다.

sum type도 같은 방식으로 변형을 노출합니다:

```v
type Value = int | string

fn main() {
    $for v in Value.variants {
        $if v.typ is int {
            println('int variant')
        } $else {
            println('string variant')
        }
    }
}
```
```output
int variant
string variant
```

메서드도 리플렉션할 수 있습니다. `$method()`는 루프가 현재 보고 있는 메서드를 호출합니다:

```v
struct Calc {}

fn (c Calc) double(n int) int {
    return n * 2
}

fn (c Calc) triple(n int) int {
    return n * 3
}

fn main() {
    c := Calc{}
    $for m in Calc.methods {
        $if m.return_type is int {
            result := c.$method(5)
            println('${m.name}: ${result}')
        }
    }
}
```
```output
double: 10
triple: 15
```

