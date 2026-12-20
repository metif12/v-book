# Struct Internals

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

## Next

[第6章：enumとsum型](ch06-enums-and-sum-types.md)
