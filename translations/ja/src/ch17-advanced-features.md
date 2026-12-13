# 第17章：高度な機能

Vのほとんどは普通のコードです：値、関数、制御フロー。この章はその上の層 - プログラムがまだコンパイルされている間に走る言語の部分 - についてです。属性は宣言についてコンパイラに何かを伝え、`$if`と`$for`はプログラムが何を含むかを決め、演算子のオーバーロードとコンパイル時リフレクションは型が自分自身を記述できるようにします。うまく使えば、重複を取り除き、実行時のコストはゼロです。

## 基本

### 属性

属性は宣言の直前に`@[...]`で書くコンパイラへの指示です。その宣言にだけ適用され、いくつかは`;`で組み合わせられます。

`@[deprecated]`は項目を古いものとして印します。まだ使われている場所ではどこでもコンパイラが警告し、引数が理由を加えます：

```v
@[deprecated]
fn old_add(a int, b int) int {
    return a + b
}

@[deprecated: 'Use old_multiply instead']
fn old_multiply(a int, b int) int {
    return a * b
}

fn main() {
    println(old_add(1, 2))
    println(old_multiply(3, 4))
}
```
```output
3
12
```

警告はstderrへのコンパイル時のメッセージです - プログラムはそれでも実行されます。

`@[inline]`は小さな関数をその呼び出し地点に貼り付けるようCコンパイラに頼み、バイナリが大きくなる代わりに呼び出しのオーバーヘッドを取り除きます：

```v
@[inline]
fn square(x int) int {
    return x * x
}

fn main() {
    println(square(5))
}
```
```output
25
```

`@[unsafe]`は危険なことをする関数として印します。呼び出し側が`unsafe`ブロックの中で呼ばない限り警告されます：

```v
@[unsafe]
fn read_pointer(ptr voidptr) int {
    return unsafe { *(&int(ptr)) }
}

fn main() {
    x := 42
    println(unsafe { read_pointer(&x) })
}
```
```output
42
```

### コンパイル時の条件：`$if`

`$if`はコンパイラが評価して取り除く`if`です。偽の分岐はまったくコンパイルされないので、別のプラットフォームにしか存在しないコードを含んでもかまいません。

```v
fn main() {
    $if debug {
        println('debug build')
    } $else {
        println('release build')
    }
    $if custom ? {
        println('custom flag set')
    } $else {
        println('no custom flag')
    }
}
```
```output
release build
no custom flag
```

`debug`は`v -g`が設定するフラグです。`custom ?`は自分自身のフラグです：`?`は「`-d custom`が渡されたか？」を意味するので、`v -d custom run main.v`でその分岐が切り替わります。同じ形は組み込みのフラグ - `$if windows`、`$if x64`、`$if prealloc`、`$if ownership` - にも働き、完全なリストはリファレンスの節にあります。

### コンパイル時のループ：`$for`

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

## さらに深く

### ジェネリックコードでの`$if`

ジェネリック関数の中では型パラメータ`T`がコンパイル時に分かるので、`$if T is ...`で1つの関数が型ごとに異なる本体を持てます - インターフェースも、実行時の型チェックもなし：

```v
fn describe[T](value T) string {
    $if T is int {
        return 'int: ${value}'
    } $else $if T is string {
        return 'string: ${value}'
    } $else {
        return 'other: ${value}'
    }
}

fn main() {
    println(describe(42))
    println(describe('hi'))
    println(describe(1.5))
}
```
```output
int: 42
string: hi
other: 1.5
```

### `$d`で`-d`の値を読む

`-d`フラグは値を運べ、`$d('name', default)`がコンパイル時にそれを読みます。型はデフォルトに従います：

```v
fn main() {
    level := $d('level', 1)
    println('level = ${level}')
}
```
```output
level = 1
```

`v -d level=3 run main.v`は`level = 3`と表示し、フラグがなければデフォルトが使われます。

### ビルドに依存する属性

`@[if condition]`は条件が成り立つときだけ宣言をコンパイルし、デバッグ専用のヘルパーがデバッグビルドに存在しリリースビルドで消える仕組みになります：

```v
@[if debug]
fn log_debug(msg string) {
    println('debug: ${msg}')
}

fn main() {
    $if debug {
        log_debug('starting')
    }
    println('done')
}
```
```output
done
```

`@[if]`を付けられるのは何も返さない関数だけです。存在しないかもしれない値を呼び出し側が使えないからです。

### コンパイル時リフレクション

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

### 演算子のオーバーロード

Vは演算子のオーバーロードについて意図的に慎重ですが、ユーザー定義型の短い演算子リストには許します。演算子はその名前が演算子であるメソッドです：

```v
struct Vec2 {
    x int
    y int
}

fn (a Vec2) + (b Vec2) Vec2 {
    return Vec2{x: a.x + b.x, y: a.y + b.y}
}

fn (a Vec2) - (b Vec2) Vec2 {
    return Vec2{x: a.x - b.x, y: a.y - b.y}
}

fn (a Vec2) * (b Vec2) Vec2 {
    return Vec2{x: a.x * b.x, y: a.y * b.y}
}

fn (a Vec2) str() string {
    return '(${a.x}, ${a.y})'
}

fn main() {
    a := Vec2{x: 10, y: 20}
    b := Vec2{x: 2, y: 4}
    println(a + b)
    println(a - b)
    println(a * b)
    mut c := a
    c += b
    println(c)
}
```
```output
(12, 24)
(8, 16)
(20, 80)
(12, 24)
```

`+`を定義すると`+=`も生成され、`==`と`<`を定義すると`!=`、`>`、`<=`、`>=`が生成されます - だからその4つは自分で書けません：

```v
struct Version {
    major int
    minor int
}

fn (a Version) == (b Version) bool {
    return a.major == b.major && a.minor == b.minor
}

fn (a Version) < (b Version) bool {
    if a.major != b.major {
        return a.major < b.major
    }
    return a.minor < b.minor
}

fn main() {
    a := Version{major: 1, minor: 2}
    b := Version{major: 2, minor: 0}
    println(a == b)
    println(a != b)
    println(a < b)
    println(a > b)
    println(a <= b)
    println(a >= b)
}
```
```output
false
true
true
false
true
false
```

インデックスは`[]`で、インデックスを通した代入は`[]=`でオーバーロードされます：

```v
struct Grid {
mut:
    data [][]int
}

fn (g Grid) [] (row int) []int {
    return g.data[row]
}

fn (mut g Grid) []= (row int, value []int) {
    g.data[row] = value
}

fn main() {
    mut g := Grid{
        data: [[1, 2, 3], [4, 5, 6]]
    }
    println(g[1])
    g[0] = [7, 8, 9]
    println(g[0])
}
```
```output
[4, 5, 6]
[7, 8, 9]
```

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| 値を返す関数への`@[if debug]` | コンパイルエラー：値を返さない関数だけが`@[if debug]`タグを持てる | パラメータ経由で返すか、`$if`を本体へ移す |
| `$for x in some_array` | 本体が静かに一度も走らない - `$for`は実行時のループではない | 配列には普通の`for`を使う |
| `println('${u.$(field.name)}')` | パースエラー：予期しないトークン`${`、名前を期待 | ローカルへ読む：`value := u.$(field.name)` |
| `>`や`!=`を定義 | コンパイルエラー：`==`と`<`から自動生成される | 代わりに`==`と`<`を定義 |
| `unsafe`の外で`@[unsafe]`関数を呼ぶ | 警告：`unsafe`ブロックから呼ばなければならない | 呼び出しを`unsafe { }`で包む |
| `$if sizeof(int) == 1` | コンパイルエラー：条件をコンパイル時に評価できない | 実行時の`if`を使うか、サポートされた`$if`の中で`$compile_error`を使う |

## リファレンス

### 属性

| 属性 | 効果 |
|---|---|
| `@[deprecated]` | 宣言が使われた場所で警告 |
| `@[deprecated: 'reason']` | 同じ、警告に理由付き |
| `@[inline]` / `@[noinline]` | 関数をインラインする（しない）ようCコンパイラに頼む |
| `@[unsafe]` | 関数をunsafeとして印す。`unsafe`の外の呼び出し側は警告される |
| `@[if flag]` | `flag`が成り立つときだけ宣言をコンパイル。関数は何も返してはならない |
| `@[direct_array_access]` | 関数内のプログラマの配列インデックスを信頼し、境界チェックを飛ばす |
| `@[heap]` | structを常にヒープに割り当てる（[第18章](ch18-memory-management.md)を参照） |
| `@[packed]` | パディングなしでstructのフィールドを詰める（[第18章](ch18-memory-management.md)を参照） |

### コンパイル時の形

| 形 | 意味 |
|---|---|
| `$if cond { } $else { }` | 一致する分岐だけをコンパイル |
| `$if flag ? { }` | `-d flag`で分岐 |
| `$if cond { a } $else { b }` | 同じ、式として |
| `$for field in T.fields` | structのフィールドで展開 |
| `$for e in T.values` | enumの値で展開 |
| `$for v in T.variants` | sum型のバリアントで展開 |
| `$for m in T.methods` | メソッドで展開 |
| `$for a in T.attributes` | 宣言の属性で展開 |
| `$for part in 'a/b'.split('/')` | コンパイル時の文字列分割で展開 |
| `$d('name', default)` | `-d name=value`の値を読む |
| `$(field.name)` | リフレクション名でフィールドにアクセス |
| `$method(args)` | リフレクション名でメソッドを呼ぶ |
| `$embed_file(path)` | コンパイル時にファイルを実行ファイルへ埋め込む |
| `$compile_error('msg')` / `$compile_warn('msg')` | コンパイルを止める／警告する |

### `$if`の条件

| 条件 | 真になるのは |
|---|---|
| `windows`, `linux`, `macos` | そのOS向けにビルドするとき |
| `x64` | 64ビットターゲット向けにビルドするとき |
| `debug` | `-g`でビルドしたとき |
| `test` | `v test`でビルドしたとき |
| `prealloc` | `-prealloc`でビルドしたとき |
| `autofree` | `-autofree`でビルドしたとき |
| `ownership` | `-ownership`でビルドしたとき |
| `gcboehm` | Boehmコレクタを使うとき |
| `vgc` | V自身のコレクタを使うとき |
| `myflag ?` | `-d myflag`でビルドしたとき |

### オーバーロードできる演算子

| 演算子 | メソッドの形 | 備考 |
|---|---|---|
| `+ - * / %` | `fn (a T) + (b T) T` | 複合代入が生成される |
| `< ==` | `fn (a T) < (b T) bool` | `> <= >=`と`!=`を生成する |
| `[]` | `fn (a T) [] (i int) E` | インデックスの読み取り |
| `[]=` | `fn (mut a T) []= (i int, v E)` | インデックスの書き込み |

## 演習

1. 関数の周りに`@[deprecated: 'use area2']`のラッパーを書き、呼び出して警告を読んでください。
2. `$if T is int { ... } $else $if T is f64 { ... }`を使って数値の`T`でだけコンパイルされる`fn sum[T](values []T) T`を書いてください。
3. `$for field in Config.fields`を使って空の文字列を拒否する`validate`メソッドと、ループが表示する`@[json: 'name']`属性を1つのフィールドに加えてください。

## 次へ

[第18章：メモリ管理](ch18-memory-management.md)
