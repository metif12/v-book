# コンパイル時ループ

`$for`はコンパイラが知っている源の項目ごとに本体を展開します。日常的な源はコンパイル時の文字列のセグメントと、enumの値です：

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

各反復は生成コードです：`segment`はそれぞれのスコープの文字列リテラルで、`$if`はそれぞれについて別々に判定されます。
## コンパイル時リフレクション

すべてのstructはコンパイラが読めるメタデータを持ちます：フィールドの名前と型、そしてそれらに書かれた属性。`$for field in T.fields`がそのメタデータを歩き、`$if field.typ is ...`がそれを絞り込みます。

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

`u.$(field.name)`はコンパイル時の名前によるフィールドアクセスです。文字列補間の外でしか動きません - 先にローカルに代入してください。

同じ仕組みで、すべてのフィールドに対して一度だけ検証コードを書けます：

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

ループはコンパイル時に消えます：完成したプログラムには3つのフィールドについて展開されたチェックが含まれ、実行時にメタデータを見るものは何もありません。

sum型も同じようにバリアントを公開します：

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

メソッドもリフレクションできます。`$method()`はループが今見ているメソッドを呼びます：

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

