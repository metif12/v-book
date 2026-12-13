# アクセス修飾子

Vはデフォルトですべてを隠します。共有したいものだけを正確に開きます。レベルは2つ：宣言全体と、structの個々のフィールドです。

## 宣言はモジュールにプライベート

関数、struct、enum、定数、型は、`pub`で印されない限り自分のモジュールの中でだけ見えます：

```v ignore
module math

fn helper() int {          // private: math only
    return 42
}

pub fn answer() int {      // public: importers can call it
    return helper()
}
```

公開関数は非公開の型を返してもかまいません：呼び出し側は型を名指さずに値とその公開フィールドを使えます。モジュールの配置については[モジュールシステム](ch07-01-module-system.md)を参照してください。

## structのフィールド：5つの選択肢

structのフィールドはデフォルトで非公開かつ不変です。`pub`と`mut`がそれを変えます。セクションヘッダとして、または個々のフィールドの前にインラインで書きます：

```v
struct Foo {
    a int // private immutable (default)
mut:
    b int // private mutable
    c int // several fields can share one section
pub:
    d int // public immutable (readonly)
pub mut:
    e int // public and mutable
}
```

インライン修飾子は宣言順を保ちます：

```v
struct Record {
    a         int
    mut b     int
    pub c     int
    pub mut d int
}
```

インライン修飾子はそのフィールド（またはカンマ区切りのグループ）にだけ適用され、続くフィールドはセクションのルールに戻ります。

## 各組み合わせが許すもの

| フィールド修飾子 | 同じモジュール | 他のモジュール |
|---|---|---|
| （なし） | 読み取り | アクセス不可 |
| `mut` | 読み取り＋書き込み | アクセス不可 |
| `pub` | 読み取り | 読み取り |
| `pub mut` | 読み取り＋書き込み | 読み取り＋書き込み |
| `__global` | 読み取り＋書き込み | 読み取り＋書き込み |

フィールドが書き込み可能なのは、`mut`か`pub mut`（または`__global`）のときだけです：*変数*を`mut`で宣言するだけでは足りません。`pub`だけならどこでも読み取り専用で、自分のモジュールの中でも同じです。

`__global`はわざと醜い名前です - グローバル的な抜け道であり、推奨されません。

## 実例

以下はすべて1つのモジュールなので、どのフィールドにも届きます：

```v
struct User {
    name string
pub:
    age int
pub mut:
    email string
}

fn main() {
    mut u := User{name: 'Alice', age: 30, email: 'a@example.com'}
    u.email = 'b@example.com' // writable here: same module
    println('${u.name} ${u.age} ${u.email}')
}
```
```output
Alice 30 b@example.com
```

別のモジュールからは同じstructが違って読めます：

```v ignore
import app

fn main() {
    mut u := app.User{name: 'Alice', age: 30, email: 'a@example.com'}
    println(u.age)   // OK: pub
    println(u.email) // OK: pub mut is readable outside
    u.email = 'x'    // OK: pub mut is also writable outside
    // println(u.name) // error: private field
}
```

## メソッドにも可視性がある

メソッドは他の関数と同じく`pub`です：

```v
struct Account {
mut:
    balance int
}

pub fn (a Account) balance() int {
    return a.balance
}

fn (mut a Account) deposit(n int) {
    a.balance += n
}

fn main() {
    mut a := Account{}
    a.deposit(10)
    println(a.balance())
}
```
```output
10
```

## さらに深く

- 可視性はファイルごとではなくモジュールごとにチェックされます：同じモジュールの2つのファイルはアクセスを共有します。
- structの`pub`とフィールドの`pub`は別です - 公開structでも非公開のフィールドを持てます。
- 非公開フィールドはモジュールの内側からならstructリテラルで初期化できます。外側ではリテラルがそれらを名指せません。
- 最近のVはインラインフィールド修飾子（`pub mut d int`）も許し、vfmtはそれを保ちます。

## よくある間違い

| 間違い | なぜ | 修正 |
|---|---|---|
| 別のモジュールから`u.name` | 非公開フィールドはモジュール内限定 | 公開メソッドを追加する |
| structは`pub`だがフィールドは違う | フィールドは独自の可視性を持つ | フィールドも印す |
| `mut`がフィールドをエクスポートすると思う | `mut`はモジュール内プライベート | `pub mut`を使う |
| `pub`フィールドへの書き込み | `pub`はどこでも読み取り専用 | `pub mut`を使う |

## 演習

1. 残高が非公開で、`pub`メソッドの`balance()`と`deposit()`を持つ`BankAccount`を定義してください。
2. structの`pub`が何を公開し、何を公開しないか説明してください。
3. `__global`はなぜそんな名前なのでしょうか？

## 次へ

[第6章：enumとsum型](ch06-enums-and-sum-types.md)
