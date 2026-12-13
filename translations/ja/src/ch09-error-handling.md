# 第9章：エラー処理

多くの言語では失敗は例外です：スタックを巻き戻し、どこにでも着地します。Vでは失敗は値であり、呼び出し側がそれを扱わなければなりません。形は2つです：

- **Option** `?T` - `T`か`none`のどちらか。唯一役に立つ答えが「何もない」であるときに使います。
- **Result** `!T` - `T`かエラーのどちらか。何かがうまくいかず、呼び出し側が理由を知りたいかもしれないときに使います。

コンパイラは両方を追跡するので、失敗しうる呼び出しの値を、扱うか伝播するかせずに使うことはできません。この章は2つの型、それらを扱う`or`ブロック、自分自身のエラー型の定義の仕方を扱います。3つのセクションが各パートを詳しく掘ります。

## 基本

optionを返す関数は値か`none`を返します：

```v
struct User {
    id   int
    name string
}

fn find_user(id int) ?User {
    if id == 0 {
        return none
    }
    return User{id: id, name: 'Alice'}
}

fn main() {
    user := find_user(0) or {
        println('User not found')
        return
    }
    println(user.name)
}
```
```output
User not found
```

resultを返す関数は値かエラーを返します：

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

## 2つの形、1つの考え

| | Option `?T` | Result `!T` |
|---|---|---|
| 成功の値 | `T` | `T` |
| 失敗の値 | `none` | `IError` |
| 伝播するには | `?` | `!` |
| 扱うには | `or { }`、`if`ガード | `or { }`、`if`ガード |

扱いの構文はどちらも同じです。違うのは失敗の値です：`none`は何の情報も運びませんが、エラーはメッセージとコードを運びます。

## 失敗を扱う

`or { }`が働き者です。ブロックは失敗のときだけ走り、その最後の式がフォールバックの値です：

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

ブロックは値を生成する代わりに関数を抜けることもできます：

- `or { return }` - 戻り値のない関数で、諦める。
- `or { return none }` - `?T`関数で、失敗を`none`にする。
- `or { return err }` - `!T`関数で、失敗をそのまま転送する。
- `or { panic(err) }` - 回復できない失敗のとき、中断する。

`if`ガードは成功時に展開し、失敗には独自の分岐を与えます：

```v
import strconv

fn main() {
    if n := strconv.atoi('42') {
        println('ok ${n}')
    } else {
        println('bad: ${err.msg()}')
    }
    if n := strconv.atoi('4x') {
        println('ok ${n}')
    } else {
        println('bad: ${err.msg()}')
    }
}
```
```output
ok 42
bad: strconv.atoi: parsing "4x": invalid radix 10 character
```

## 伝播

optionを返す関数の中で、呼び出しの後の`?`は`none`を上へ返します。resultを返す関数の中では`!`がエラーを上へ返します：

```v
fn inner(n int) ?int {
    if n < 0 {
        return none
    }
    return n * 2
}

fn outer(n int) ?int {
    x := inner(n)?
    return x + 1
}

fn main() {
    println(outer(3) or { -1 })
    println(outer(-1) or { -1 })
}
```
```output
7
-1
```

```v
import strconv

fn double(s string) !int {
    n := strconv.atoi(s)!
    return n * 2
}

fn main() {
    println(double('21') or { -1 })
    println(double('x') or { -1 })
}
```
```output
42
-1
```

`?`はoptionだけを、`!`はresultだけを伝播します。コンパイラは呼び出し側が対応する型を返すことをチェックします。

## さらに深く

- **`err`にはスコープがある。** `or`ブロックの中か、`if`ガードの`else`分岐の中でだけ存在します。`msg()`と`code()`を持つ`IError`です。
- **`main`は失敗できない。** `fn main() !`はコンパイルエラー（"function `main` cannot return values"）なので、`main`の中でresultを扱ってください。
- **optionは真偽値ではない。** `x`が`?int`のとき`if x`はコンパイルエラーです。`if x != none`、`if`ガード、`or`を使ってください。
- **`match`は展開しない。** `match opt { none { } else { } }`の`else`分岐には値ではなくoptionが入ったままです。
- **チャネルは失敗を運べる。** `ch.close(error('producer stopped'))`とすると、バッファが空になった後に`<-ch or { }`がそのエラーを`err`として公開します。

扱えない失敗はプログラマの誤りで、`panic`が適切な道具です：ありえない状態、壊れた不変条件。呼び出し側が合理的に回復できるものにはすべてエラーを返してください：無いファイル、不正な入力、失敗したリクエスト。標準ライブラリのI/Oはエラーを返します。`panic`は決して起きるべきでない状態のために取っておいてください。

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| `f`が`!T`や`?T`を返すのに`x := f()` | コンパイルエラー：呼び出しには`or`ブロックか`!`/`?`が必要 | `or { ... }`を加えるか伝播する |
| 文としてresultを捨てる | 警告：`or`ブロックか`!`を持つべき | 扱う |
| `x`が`?int`なのに`if x` | コンパイルエラー：非bool型`?int`をifの条件に使った | `if x != none`か`if`ガード |
| `or { none }` | コンパイルエラー：`or`ブロックは型`T`の値を提供しなければならない | `or { return none }` |
| Resultへの`r()?` | 非推奨エラー：ResultをOptionのように伝播した | `r()!`を使う |
| Optionへの`o()!` | コンパイルエラー：Resultを伝播するには呼び出しがResultを返す必要がある | `o()?`か`or`を使う |
| `fn main() !` | コンパイルエラー：`main`は値を返せない | `main`の中でエラーを扱う |
| `or`/`else`の外で`err`を使う | 未定義の名前 | コードをブロックの中へ移す |

## リファレンス

| 形 | 意味 |
|---|---|
| `?T` | Option：`T`か`none` |
| `!T` | Result：`T`か`IError` |
| `!` | 成功値のないResult |
| `none` | 値の不在 |
| `error('message')` | メッセージ付きのエラー値 |
| `error_with_code('message', code)` | メッセージとコード付きのエラー値 |
| `x or { fallback }` | 展開するか、ブロックを実行する |
| `x?` | `none`を伝播する（呼び出し側は`?T`を返す） |
| `x!` | エラーを伝播する（呼び出し側は`!T`を返す） |
| `if x := f() { } else { }` | 成功の分岐で展開する |
| `if x != none { }` | optionをチェックし、分岐の中で展開される |
| `err` | `or`/`else`の中の失敗 |
| `err.msg()`, `err.code()` | エラーのメッセージとコード |

## 演習

1. 奇数の`n`に`none`を返す`half(n int) ?int`を書いてください。1回は`or { 0 }`で、もう1回は`or { return }`で呼んでください。
2. `os.read_file`を包む`read_text(path string) !string`を書いてください。`or { panic(err) }`とフォールバック文字列で呼んでください。
3. `?int`関数の中から`!int`関数を呼んでください。コンパイラのエラーを読み、`or { return none }`で直してください。

この章の残りは各パートを順に扱います：
[Option型](ch09-01-option-type.md)、[Result型](ch09-02-result-type.md)、
[カスタムエラー](ch09-03-custom-errors.md)。
