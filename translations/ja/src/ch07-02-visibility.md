# 可視性

モジュールは境界であり、可視性は何がそれを越えるかを決めます。Vはデフォルトですべてを隠します：宣言は`pub`で印されるまで自分のモジュールの中でだけ使えます。このデフォルトは意図的です - 作者が開かない限りモジュールの表面は小さく保たれます - そしてコンパイラはすべての使用箇所でそれを強制します。

## 基本

小さなライブラリモジュールと、それをインポートするプログラムから始めましょう：

```v ignore
// lib/lib.v
module lib

pub const version = '1.0'

pub fn answer() int {
    return helper()
}

fn helper() int {
    return 42
}
```

```v ignore
// main.v
import lib

fn main() {
    println(lib.answer())   // OK: answer is pub
    println(lib.version)    // OK: version is pub
    // println(lib.helper()) // error: function `lib.helper` is private
}
```

`helper`は今も走ります - `answer`がモジュールの内側でそれを呼ぶからです - が、`lib`の外のコードはそれを名指せません。

### 型にも可視性がある

```v ignore
// lib/lib.v
module lib

pub struct User {
pub:
    name string
}

struct Session {
    token string
}

pub enum Role {
    admin
    guest
}

enum Secret {
    one
}
```

`main`からは`lib.User`と`lib.Role`が使えますが、`lib.Session`と`lib.Secret`は使えません：

```v ignore
import lib

fn main() {
    u := lib.User{name: 'Ada'}
    println(u.name)
    println(lib.Role.admin)
    // s := lib.Session{}  // error: struct `lib.Session` was declared as private
    // println(lib.Secret.one) // error: enum `lib.Secret` is private
}
```

### メソッド

メソッドはレシーバ付きの関数なので、他のものと同じく`pub`を取ります：

```v ignore
module lib

pub struct Counter {
mut:
    n int
}

pub fn (mut c Counter) inc() {
    c.n++
}

fn (c Counter) reset() {
    // private: only lib can call this
}
```

別のモジュールからは`inc`は呼べますが`reset`は呼べません（`method 'lib.Counter.reset' is private`）。

### フィールド

structのフィールドはstructとは独立した独自の可視性を持ちます。修飾子はセクションヘッダかインラインの接頭辞です：

```v
struct Account {
mut:
    balance int
pub:
    owner string
pub mut:
    note string
}

fn main() {
    mut a := Account{
        balance: 10
        owner:   'Ada'
        note:    'first'
    }
    a.balance += 5
    a.note = 'second'
    println('${a.owner} ${a.balance} ${a.note}')
}
```
```output
Ada 15 second
```

所有するモジュールの内側ではすべてのフィールドに届きます。別のモジュールからは同じstructがまったく違って読めます：

| フィールド修飾子 | 同じモジュール | 他のモジュール |
|---|---|---|
| （なし） | 読み取り＋書き込み | アクセス不可 |
| `mut` | 読み取り＋書き込み | アクセス不可 |
| `pub` | 読み取り＋書き込み | 読み取り |
| `pub mut` | 読み取り＋書き込み | 読み取り＋書き込み |

2つの行が人を驚かせます：

- `pub`は公開ですが、モジュールの外では**読み取り専用**です。それに代入すると
  `field 'b' of struct 'lib.Mixed' is immutable`で失敗します。
- `pub mut`は公開で、モジュールの外でも**書き込み可能**です。「親モジュールでのみ
  可変」ではありません。

structリテラルも同じルールに従います。別のモジュールからは`pub`と`pub mut`のフィールドを設定できますが、非公開のフィールドを名指すと`cannot access private field 'a' on 'lib.Mixed'`で失敗します。

## さらに深く

- **可視性はファイルごとではなくモジュールごと。** `lib/`の2つのファイルはアクセスを共有します。
  `lib.v`の非公開関数は同じディレクトリの`other.v`から呼べます。
- **`v doc`はAPIの眺め。** `v doc lib`はエクスポートされた宣言だけを表示します：公開定数、
  関数、型、フィールド、メソッド。その出力に欠けているものは、他のモジュールが使えません。
- **エラーはモジュールパスを名指す。** メッセージは`function 'modC.lib.priv_fn' is private`
  のようにフルパスを含み、正確ですが冗長です。
- **型の`pub`とそのフィールドの`pub`は別。** 非公開フィールドを持つ公開structは普通です：
  呼び出し側はそれを持ち運べますが、隠された状態を読んだり書いたりできるのはあなたの
  モジュールだけです。
- **型エイリアスは透明。** 0.5.3ではエクスポートされていない`type Alias = string`も
  別のモジュールから解決できます。エイリアスが基底の型に置き換えられるからです。
  それでも`pub`で印してください：`v doc`は非公開のエイリアスを省くので、それは
  ドキュメント化されたAPIの一部ではありません。
- **`pub mut`フィールドよりメソッドを。** 公開の可変フィールドは、どんなインポータでも
  あなたの不変条件を壊せるようにします。非公開フィールドと`pub fn`メソッドなら、
  チェックが1か所にまとまります。

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| 別のモジュールから非公開関数を呼ぶ | `function 'lib.priv_fn' is private` | `pub`で印すか、公開ラッパーを公開する |
| 非公開定数を読む | `constant 'lib.priv_c' is private` | `pub`を加える |
| 非公開structを使う | `struct 'lib.PrivStruct' was declared as private to module 'lib'` | `pub struct`で宣言する |
| 非公開フィールドを読む | `field 'lib.Mixed.a' is not public` | フィールドを`pub`で印す |
| `pub`フィールドへの書き込み | `field 'b' of struct 'lib.Mixed' is immutable` | `pub mut`かセッターメソッドを使う |
| `mut`がフィールドをエクスポートすると思う | 他のモジュールにはやはり見えない | `pub mut`を使う |
| リテラルで非公開フィールドを名指す | `cannot access private field 'a' on 'lib.Mixed'` | コンストラクタ関数を使う |
| 非公開メソッドを呼ぶ | `method 'lib.PubStruct.priv_method' is private` | メソッドに`pub`を付ける |

## リファレンス

| 宣言 | モジュールの外から見える？ |
|---|---|
| `fn f()` | いいえ |
| `pub fn f()` | はい |
| `const c = 1` | いいえ |
| `pub const c = 1` | はい |
| `struct S {}` | いいえ |
| `pub struct S {}` | はい |
| `enum E {}` / `pub enum E {}` | いいえ／はい |
| `type A = int` / `pub type A = int` | エイリアスはどちらでも解決する。`pub`はそれをドキュメント化する |
| `fn (s S) m()` | いいえ |
| `pub fn (s S) m()` | はい |

## 演習

1. 非公開の`balance`フィールドと公開の`balance()`・`deposit()`メソッドを持つ`bank`
   モジュールを作ってください。`main`から残高を変えようとして、エラーを読んでください。
2. 同じstructに`pub`フィールドと`pub mut`フィールドを加えてください。別のモジュールから、
   どちらに代入できてどちらにできないかを見つけてください。
3. 自分のモジュールに`v doc`を実行し、その出力をソースと比較してください。どの宣言が
   消えましたか？

## 次へ

[VPM](ch07-03-vpm.md)
