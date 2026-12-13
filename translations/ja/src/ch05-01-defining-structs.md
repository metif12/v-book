# structの定義

structは関連する値を1つの名前の下にまとめます。データを運ぶ新しい型を作るVの方法であり、プログラムのデータのほとんどが取る形です。このページは宣言そのものを扱います：フィールド、リテラル、デフォルト値、更新構文、そしてstructがどう構築されどう配置されるかを変える属性。

## 基本

宣言はフィールドを`名前 型`で列挙します：

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    println(p)
    println('${p.x}, ${p.y}')
}
```
```output
Point{
    x: 1
    y: 2
}
1, 2
```

リテラルは位置による形でも書けます - 値は宣言順に従います - そして空のリテラルは省略されたすべてのフィールドをデフォルト値で埋めます：

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    q := Point{3, 4}
    empty := Point{}
    println(p)
    println(q)
    println(empty)
}
```
```output
Point{
    x: 1
    y: 2
}
Point{
    x: 3
    y: 4
}
Point{
    x: 0
    y: 0
}
```

位置リテラルは簡潔ですが、フィールドの並べ替えや挿入で静かに壊れます。2つより多いものには名前付きフィールドを使ってください。

フィールドはデフォルトで不変で、`mut`変数を通しても変わりません。フィールドに代入するには、フィールド自体が`mut:`の下（またはインラインの`mut`）で宣言されていて、変数も`mut`である必要があります：

```v
struct Counter {
mut:
    value int
}

fn main() {
    mut c := Counter{value: 1}
    c.value++
    println(c.value)
}
```
```output
2
```

## デフォルト値

フィールドのデフォルトは宣言に書き、リテラルがそのフィールドを設定しないときに常に適用されます：

```v
struct Options {
mut:
    verbose bool   = true
    retries int    = 3
    label   string = 'default'
}

fn main() {
    o := Options{}
    println('${o.verbose} ${o.retries} ${o.label}')
    custom := Options{
        retries: 0
        label:   'custom'
    }
    println('${custom.verbose} ${custom.retries} ${custom.label}')
}
```
```output
true 3 default
true 0 custom
```

デフォルトがなければ、フィールドはその型のゼロ値になります：`0`、`false`、`''`、`[]int{}`など。だから`Point{}`はどのフィールドも名指さないのにコンパイルできるのです。

## 必須フィールド

`@[required]`はその便利さを取り除きます：フィールドはすべてのリテラルで設定しなければなりません。

```v ignore
struct Request {
    id int @[required]
}

fn main() {
    r := Request{} // error: field `Request.id` must be initialized
}
```

```v
struct Request {
    id int @[required]
}

fn main() {
    r := Request{id: 1}
    println(r)
}
```
```output
Request{
    id: 1
}
```

## 入れ子のリテラル

型が別のstructであるフィールドは、別のリテラルで埋めます。内側のフィールド名を左に、値を右に書きます：

```v
struct Notes {
    count int
}

struct User {
    name  string
    notes Notes
}

fn main() {
    u := User{
        name:  'Ada'
        notes: Notes{
            count: 12
        }
    }
    println('${u.name} has ${u.notes.count} notes')
}
```
```output
Ada has 12 notes
```

`v fmt`はリテラルのフィールド名を揃えるので、例ではコロンが列に並んでいます。

## structの更新構文

`...u`は`u`のすべてのフィールドを新しいリテラルにコピーし、その後に列挙したフィールドが変更したいものを上書きします：

```v
struct User {
    name string
    age  int
}

fn birthday(u User) User {
    return User{
        ...u
        age: u.age + 1
    }
}

fn main() {
    u := User{name: 'Ada', age: 36}
    older := birthday(u)
    println(older)
}
```
```output
User{
    name: 'Ada'
    age: 37
}
```

これは任意のコンストラクタ引数の代わりにVが用意するものです：元のstructが面倒なフィールドを供給し、呼び出し側は変わるものだけを名指します。

## 末尾のstruct引数

`@[params]`で印されたstructは、名前と波括弧を省いた末尾リテラルとして渡せます：

```v
@[params]
struct ButtonConfig {
    text  string
    width int = 70
}

fn make_button(c ButtonConfig) string {
    return '${c.text}:${c.width}'
}

fn main() {
    println(make_button(text: 'OK', width: 100))
    println(make_button())
}
```
```output
OK:100
:70
```

`@[params]`がなければ、最後の呼び出しには少なくとも1つのフィールドが必要です：`make_button(text: '')`。Vが言語に名前付き引数や任意引数を加えずにそれらを得る方法がこれです。

## 参照リテラルと無名struct

`&T{...}`はstructの値を作り、それへの参照を生成します。フィールドアクセスは同じに見えます：

```v
struct Point {
    x int
    y int
}

fn main() {
    p := &Point{x: 10, y: 20}
    println(p.x)
    println(typeof(p).name)
}
```
```output
10
&Point
```

structは1回だけ使うなら名前が要りません。たとえばパラメータやフィールドの型として：

```v
fn describe(p struct {
    x int
    y int
}) string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := struct {
        x int
        y int
    }{
        x: 3
        y: 4
    }
    println(describe(p))
}
```
```output
(3, 4)
```

1回限りの形には便利です。形が再利用されるようになったら名前を付けてください。

## 表示と比較

`println`はstructをフィールドごとに表示し、同じ型の2つのstructは`==`で比較できます：

```v
struct Point {
    x int
    y int
}

fn main() {
    a := Point{x: 1, y: 2}
    b := Point{x: 1, y: 2}
    println(a)
    println(a == b)
    println(a == Point{x: 1, y: 3})
}
```
```output
Point{
    x: 1
    y: 2
}
true
false
```

`str()`メソッドを持つstructは代わりにそれを通して表示されます - [メソッド](ch05-02-methods.md)を参照。

## さらに深く

### structの代入はフィールドをコピーし、その背後のデータはコピーしない

structは値型です：`b := a`はすべてのフィールドをコピーします。スカラーのフィールドではそれが完全なコピーですが、配列、マップ、文字列のフィールドは共有データを指すヘッダなので、コピーは同じバッファを別名で参照します：

```v
struct Inner {
mut:
    n int
}

struct Holder {
mut:
    inner Inner
    items []int
}

fn main() {
    mut h := Holder{
        inner: Inner{n: 1}
        items: [1, 2]
    }
    mut h2 := h
    h2.inner.n = 99
    h2.items[0] = 99
    println(h.inner.n)
    println(h.items)
    println(h2.inner.n)
    println(h2.items)
}
```
```output
1
[99, 2]
99
[99, 2]
```

`h.inner.n`は`1`のままですが、`h.items`も変わります。コピーが独立している必要があるときは配列のフィールドをクローンしてください：`h2.items = h.items.clone()`。

### 配置と属性

structのフィールドは整列のためにパディングされます。ふつうは望ましいことで、structがCへ渡るときには避けなければならないこともあります：

```v
@[packed]
struct Packed {
    a u8
    b u32
}

struct Unpacked {
    a u8
    b u32
}

fn main() {
    println(sizeof(Packed))
    println(sizeof(Unpacked))
}
```
```output
5
8
```

`@[packed]`はパディングを取り除きます（ここでは`8`ではなく`5`バイト）。バイナリ形式やC相互運用、配置が契約の一部である場面で使ってください。

1バイトのフィールドは`u8`と書きます：`byte`は現在のVの型ではないので、`b byte`は未知の型エラーで失敗します。

フィールド名は`type`のようなキーワードでもかまいません - フィールドの位置では受け入れられます：

```v
struct Employee {
    type string
    name string
}

fn main() {
    e := Employee{
        type: 'FTE'
        name: 'John'
    }
    println(e.type)
}
```
```output
FTE
```

### `@[noinit]`

structの`@[noinit]`はモジュールの外からのすべてのリテラルを塞ぐので、値を得る唯一の方法はファクトリ関数になります。ライブラリが構築時の不変条件を強制する方法です：

```v ignore
// in module sample
@[noinit]
pub struct Info {
pub:
    data string
}

pub fn new_info(data string) Info {
    return Info{data: data}
}

// in another module
import sample

fn main() {
    // info := sample.Info{data: 'x'} // error: declared with @[noinit]
    info := sample.new_info('x')
    println(info.data)
}
```

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| `x int`と宣言されたフィールドに`p.x = 5` | `` field `x` of struct `Point` is immutable `` | フィールドを`mut:`の下で宣言し、変数も`mut`にする |
| `@[required]`のフィールドを省略 | `` field `Request.id` must be initialized `` | リテラルで設定する |
| フィールドを並べ替えた後の位置リテラル | 値が間違ったフィールドに入る、または型エラー | 名前付きフィールドを使う |
| structのコピーが配列を深くコピーすると思う | 両方のコピーが配列のバッファを共有する | フィールドを明示的にクローンする |
| フィールドなしで`@[params]`関数を呼ぶ | `@[params]`のときだけ動く。そうでなければ `` expected 1 argument, but got 0 `` | 属性を追加するか、フィールドを1つ渡す |
| `@[packed]`が無料だと思う | 配置はフィールドのサイズそのままで、整列のパディングはない | 配置に敏感なデータにだけ使う |

## リファレンス

| 形 | 意味 |
|---|---|
| `T{field: value}` | 名前付きリテラル |
| `T{value1, value2}` | 位置リテラル、宣言順 |
| `T{}` | すべてのフィールドがデフォルトかゼロ値 |
| `&T{...}` | structの値への参照。式の型は`&T` |
| `...other` | `other`のすべてのフィールドをコピーしてから上書き |
| `@[required]` | フィールドをすべてのリテラルで設定しなければならない |
| `@[params]` | 末尾のstruct引数を省略できる |
| `@[noinit]` | 宣言したモジュールの外でリテラル不可 |
| `@[packed]` | フィールド間にパディングなし |
| `struct { ... }` | 無名struct型 |

## 演習

1. `width`と`height`を持つ矩形をモデル化し、デフォルトを`1`にして、1つのフィールドだけが違う2つのインスタンスを表示してください。
2. 更新構文を使って`fn birthday(u User) User`を書き、古いユーザーと新しいユーザーを表示してください。
3. フィールドを`@[required]`で印し、空のリテラルが失敗することを確認してから、有効なものを作ってください。

## 次へ

[メソッド](ch05-02-methods.md)
