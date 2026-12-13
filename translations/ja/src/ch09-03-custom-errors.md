# カスタムエラー

Vのエラー型はインターフェース`IError`です：`msg() string`と`code() int`を持つものはすべてエラーです。ライブラリは文章の代わりにデータを運ぶ構造化されたエラーを返せ、呼び出し側はメッセージを照合せずに特定の失敗が何を意味するか決められます。

## 基本

両方のメソッドを実装する任意の型がエラーです：

```v
struct ValidationError {
    field   string
    message string
}

fn (e ValidationError) msg() string {
    return 'invalid ${e.field}: ${e.message}'
}

fn (e ValidationError) code() int {
    return 100
}

fn validate_age(age int) ! {
    if age < 0 {
        return ValidationError{
            field:   'age'
            message: 'must not be negative'
        }
    }
}

fn main() {
    validate_age(-1) or {
        println('${err.code()}: ${err.msg()}')
    }
}
```
```output
100: invalid age: must not be negative
```

失敗しうる関数はresultを返します：成功値のないresultには`!`、成功値を運ぶresultには`!T`です。

## エラーのデータを読む

カスタムエラーは`!`関数から返される普通のstructの値です。structなので、呼び出し側は型チェックの後にそのフィールドを読めます：

```v
struct RangeError {
    value int
    max   int
}

fn (e RangeError) msg() string {
    return '${e.value} is above ${e.max}'
}

fn (e RangeError) code() int {
    return 422
}

fn check(n int) !int {
    if n > 10 {
        return RangeError{
            value: n
            max:   10
        }
    }
    return n
}

fn main() {
    check(12) or {
        if err is RangeError {
            println('bad value: ${err.value}, max ${err.max}')
        }
    }
}
```
```output
bad value: 12, max 10
```

`err is RangeError`は動的な型をチェックし、分岐の中で`err`をその型に展開します。

## エラー型に対するmatch

`match`は`is`の多方向版です：

```v
struct NotFoundError {
    key string
}

fn (e NotFoundError) msg() string {
    return 'missing ${e.key}'
}

fn (e NotFoundError) code() int {
    return 300
}

struct LockedError {
    until i64
}

fn (e LockedError) msg() string {
    return 'locked until ${e.until}'
}

fn (e LockedError) code() int {
    return 301
}

fn lookup(k string) !string {
    if k == 'locked' {
        return LockedError{until: 5}
    }
    return NotFoundError{
        key: k
    }
}

fn main() {
    lookup('cache') or {
        match err {
            NotFoundError {
                println('missing ${err.key}')
            }
            LockedError {
                println('locked until ${err.until}')
            }
            else {
                println(err.msg())
            }
        }
    }
}
```
```output
missing cache
```

sum型への`match`と違い、コンパイラは関数が返しうるすべてのエラー型を知りません - `err`は`IError`インターフェースです。`else`のない`match`は、合わなかったエラーに対して静かに何もしないので、常に`else`を書いてください：

```v
struct AError {
    x int
}

fn (e AError) msg() string {
    return 'A'
}

fn (e AError) code() int {
    return 1
}

struct BError {
    y string
}

fn (e BError) msg() string {
    return 'B'
}

fn (e BError) code() int {
    return 2
}

fn make(n int) !int {
    if n == 0 {
        return AError{x: 1}
    }
    return BError{y: 'b'}
}

fn main() {
    make(1) or {
        match err {
            AError {
                println('A ${err.x}')
            }
        }
        println('after match')
    }
}
```
```output
after match
```

表示されるのは`after match`だけです：`BError`はどの腕にも合わず、エラーも報告されませんでした。

## カスタムエラーを伝播する

`or { return err }`はエラーを型ごとそのまま転送します：

```v
struct MenuError {
    missing string
}

fn (e MenuError) msg() string {
    return 'no such dish: ${e.missing}'
}

fn (e MenuError) code() int {
    return 200
}

fn order(dish string) !string {
    if dish == 'pizza' {
        return 'one pizza'
    }
    return MenuError{
        missing: dish
    }
}

fn order_for_table(table string, dish string) !string {
    ordered := order(dish) or { return err }
    return 'table ${table}: ${ordered}'
}

fn main() {
    ok := order_for_table('4', 'pizza') or { 'failed' }
    bad := order_for_table('4', 'soup') or { err.msg() }
    println('${ok} / ${bad}')
}
```
```output
table 4: one pizza / no such dish: soup
```

## さらに深く

**`code()`は必須。** `msg()`だけのstructはエラーではありません。`IError`にキャストすると正確なメッセージ - 「`M` doesn't implement method `code` of interface `IError`」 - が出る一方、`!T`関数から返してもresultの型として使えないと言われるだけです。空の`Error` structを埋め込むとコード0の`code()`が供給されます：

```v
struct ParseError {
    Error
    text string
}

fn (e ParseError) msg() string {
    return 'cannot parse "${e.text}"'
}

fn parse(s string) !int {
    if s == '' {
        return ParseError{text: s}
    }
    return s.int()
}

fn main() {
    parse('') or {
        println('${err.msg()} code=${err.code()}')
    }
}
```
```output
cannot parse "" code=0
```

**`str()`は`msg()`ではない。** `IError.str()`はメッセージを返し、コードが正のときはそれを付け加えます：

```v
struct QuotaError {
    used int
}

fn (e QuotaError) msg() string {
    return 'quota exceeded'
}

fn (e QuotaError) code() int {
    return 429
}

fn upload() !int {
    return QuotaError{
        used: 10
    }
}

fn main() {
    upload() or {
        println('msg: ${err.msg()}')
        println('str: ${err.str()}')
    }
}
```
```output
msg: quota exceeded
str: quota exceeded; code: 429
```

**`error()`は空の`Error`ではなく`MessageError`を返す。** `error('plain')`はコード0で、それに対して`err is Error`はfalseです：

```v
fn main() {
    e := error('plain')
    println(e.msg())
    println(e.code())
    println(e is Error)
}
```
```output
plain
0
false
```

**エラーはenumを運べる。** コードをフィールドから導出でき、数値のコードと構造化されたデータが同期します：

```v
enum Stage {
    parse
    validate
}

struct PipelineError {
    stage Stage
    text  string
}

fn (e PipelineError) msg() string {
    return '${e.stage}: ${e.text}'
}

fn (e PipelineError) code() int {
    return int(e.stage) + 1
}

fn run(s string) !int {
    if s == '' {
        return PipelineError{
            stage: .parse
            text:  'empty input'
        }
    }
    return 1
}

fn main() {
    run('') or {
        println('${err.code()}: ${err.msg()}')
        if err is PipelineError {
            println('stage=${err.stage}')
        }
    }
}
```
```output
1: parse: empty input
stage=parse
```

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| `msg()`だけのstruct | コンパイルエラー：`code()`を実装していない | `code()`を加えるか、`Error`を埋め込む |
| `else`のない`match err` | 合わなかったエラーが静かに無視される | 常に`else`を加える |
| `err`を具体的な型として扱う | それは`IError` | `err is T`か`match`を使う |
| データを`error('...')`に平坦化 | 構造が失われる | structを返す |
| `str()`が`msg()`と同じだと思う | `str()`はコードを付け加える | `msg()`を使う |

## リファレンス

| 形 | 意味 |
|---|---|
| `IError` | エラーのインターフェース：`msg() string`、`code() int` |
| `error('message')` | コード0の`MessageError` |
| `error_with_code('message', code)` | コード付きの`MessageError` |
| `err.msg()`, `err.code()`, `err.str()` | エラーのメッセージ、コード、表示形 |
| `err is T` | 型テスト。分岐の中では`err`は`T` |
| `match err { T { } else { } }` | エラー型でディスパッチ |
| `struct E { Error }` | デフォルトの`code()`を継承 |

## 演習

1. 存在しない設定ファイルのパスを運ぶ`ConfigError`を書き、`load_config(path string) !`関数から返してください。
2. `fn safe_div(a int, b int) ?int`と2つの呼び出し側を書いてください：1つは伝播し、1つはデフォルトで置き換えます。
3. `!string`関数を`?string`に変えて、各呼び出し側で何が変わるか注目してください。
