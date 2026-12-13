# Result型

resultは失敗を運ぶかもしれない値です：`!T`は`T`かエラーのどちらかです。例外と違い、エラーは呼び出し側へ返される普通の値なので、スタックを巻き戻すものも、あなたのコードを越えて投げられるものもありません。コンパイラがそれを見ることを強制します。

## 基本

`!T`を返す関数は値かエラーを返します：

```v
import strconv

fn parse_number(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    n := parse_number('42') or {
        println('Failed to parse')
        return
    }
    println(n)
}
```
```output
42
```

`or`ブロックは失敗のときに走ります。ここでは失敗の分岐が表示してreturnするので、成功の経路は`n`を直接使えます。

## エラーの値

`or`ブロックの中では、失敗は`err`として利用でき、メッセージと数値のコードを持つ`IError`です：

```v
fn fail() !int {
    return error_with_code('quota exceeded', 429)
}

fn main() {
    fail() or {
        println('${err.code()}: ${err.msg()}')
    }
}
```
```output
429: quota exceeded
```

`error('message')`はコード0のエラーを作り、`error_with_code`は両方を設定します。標準ライブラリから来るエラーもしばしばコードを持ちます - 存在しないファイルへの`os`のエラーはコード2です。

現実的な失敗の経路を、パーサが生成したメッセージとともに：

```v
import strconv

fn parse_number(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    n := parse_number('4x') or {
        println('Failed to parse: ${err.msg()}')
        -1
    }
    println(n)
}
```
```output
Failed to parse: strconv.atoi: parsing "4x": invalid radix 10 character
-1
```

## 失敗を扱う

`or`ブロックはフォールバックの値を生成できます：

```v
import strconv

fn parse(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    println(parse('7') or { 0 })
    println(parse('x') or { -1 })
    x := parse('8') or { panic(err) }
    println(x)
}
```
```output
7
-1
8
```

関数を抜けることもできます：`or { return err }`は失敗をそのまま転送し、`or { panic(err) }`は中断します。

`if`ガードは成功時に展開し、その`else`分岐では`err`が使えます：

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn main() {
    if age := check_age(30) {
        println('ok ${age}')
    } else {
        println('bad: ${err.msg()}')
    }
    if age := check_age(-1) {
        println('ok ${age}')
    } else {
        println('bad: ${err.msg()}')
    }
}
```
```output
ok 30
bad: age cannot be negative
```

## 伝播

呼び出しの後の`!`はエラーをあなたの呼び出し側へ返します：

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn enter(age int) !string {
    a := check_age(age)!
    return 'welcome, ${a}'
}

fn main() {
    println(enter(30) or { 'denied' })
    println(enter(-1) or { 'denied' })
}
```
```output
welcome, 30
denied
```

`or { return err }`は同じことを明示的に行い、途中でコードを走らせる必要があるときの定型句です：

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn enter(age int) !string {
    a := check_age(age) or { return err }
    return 'welcome, ${a}'
}

fn main() {
    println(enter(30) or { 'denied' })
    enter(-1) or { println('top: ${err.msg()}') }
}
```
```output
welcome, 30
top: age cannot be negative
```

## さらに深く

**resultは値を運ばないこともある。** `!`だけは「失敗するかもしれない、成功時は何もない」を意味します - 検証や書き込みの形です：

```v
fn check(ok bool) ! {
    if !ok {
        return error('check failed')
    }
}

fn main() {
    check(true) or { println('unreachable') }
    check(false) or { println('caught ${err.msg()}') }
}
```
```output
caught check failed
```

**resultは複数の値を運べる。** `!(int, int)`はペアかエラーで、`or`はペアを提供します：

```v
fn pair(s string) !(int, int) {
    parts := s.split('-')
    if parts.len != 2 {
        return error('need two parts')
    }
    return parts[0].int(), parts[1].int()
}

fn main() {
    a, b := pair('3-4') or { 0, 0 }
    println('${a} ${b}')
    c, d := pair('bad') or { -1, -1 }
    println('${c} ${d}')
}
```
```output
3 4
-1 -1
```

**`main`はresultを返せない。** `fn main() !`はコンパイルエラーです：`main`は値を返せません。`main`の中で失敗を扱ってください。

**`?`と`!`は交換できない。** resultの呼び出しに`?`を使うのは非推奨です - コンパイラは「propagating a Result like an Option is deprecated, use `r(n)!`」と言います。optionの呼び出しに`!`を使うのはコンパイルエラーです（「to propagate a Result, the call must also return a Result type」）。

**チャネルはクローズ時に失敗を報告できる。** `ch.close(error('...'))`はチャネルにエラーを保存します。バッファが空になると、そこからの読み取りがそのエラーを`err`に入れて`or`ブロックを実行します：

```v
fn main() {
    ch := chan int{cap: 1}
    ch <- 7
    ch.close(error('producer stopped'))
    println(<-ch or { -1 })
    x := <-ch or {
        println('err: ${err.msg()}')
        -2
    }
    println(x)
}
```
```output
7
err: producer stopped
-2
```

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| `f`が`!T`を返すのに`x := f()` | コンパイルエラー：呼び出しには`or`ブロックか`!`が必要 | `or { ... }`か`!`を加える |
| 文としてresultを捨てる | 警告：`or`ブロックか`!`を持つべき | 扱う |
| Resultへの`r()?` | 非推奨エラー | `r()!` |
| Optionへの`o()!` | コンパイルエラー：呼び出しはResultを返さなければならない | `o()?`か`or` |
| `fn main() !` | コンパイルエラー：`main`は値を返せない | `main`の中でエラーを扱う |
| `or`/`else`の外で`err`を使う | 未定義の名前 | コードをブロックの中へ移す |
| `!T`の呼び出しに対する値のない`or`ブロック | コンパイルエラー：ブロックは`T`を提供しなければならない | 値を返すか、`return`/`panic`する |

## リファレンス

| 形 | 意味 |
|---|---|
| `!T` | `T`か`IError` |
| `!` | 失敗しうる、成功値なし |
| `error('message')` | コード0のエラー |
| `error_with_code('message', code)` | コード付きのエラー |
| `x or { fallback }` | 展開するか、フォールバックを使う |
| `x or { return err }` | 展開するか、伝播する |
| `x or { panic(err) }` | 展開するか、中断する |
| `x!` | エラーを伝播する（呼び出し側は`!T`を返す） |
| `if x := f() { } else { }` | 展開する。`else`で`err`が使える |
| `err.msg()`, `err.code()` | エラーのメッセージとコード |
| `!(A, B)` | 複数の値を持つresult |

## 演習

1. `b == 0`のとき`error('division by zero')`を返す`safe_div(a int, b int) !int`を書いてください。
   1回はデフォルトで、1回は`return err`で扱ってください。
2. `!(int, int)`関数を書き、`or`ブロックで分解してください。
3. チャネルを開き、`error('stopped')`で閉じ、受信の`or`ブロックからメッセージを表示してください。

## 次へ

[カスタムエラー](ch09-03-custom-errors.md)
