# データ型

Vは静的型付けです：すべての値には、プログラムが動く前にコンパイラが知っている型があります。型は、変数に何が入るか、演算が何を意味するか、そしてどの間違いが本番ではなくコンパイル時に捕まるかを決めます。

## プリミティブ型

| 型 | サイズ（バイト） | 範囲または意味 |
|---|---|---|
| `i8` | 1 | -128〜127 |
| `i16` | 2 | -32,768〜32,767 |
| `i32` | 4 | -2^31〜2^31-1 |
| `i64` | 8 | -2^63〜2^63-1 |
| `int` | プラットフォームのワード | 64ビットで8バイト、32ビットで4 |
| `u8` | 1 | 0〜255 |
| `u16` | 2 | 0〜65,535 |
| `u32` | 4 | 0〜2^32-1 |
| `u64` | 8 | 0〜2^64-1 |
| `f32` | 4 | 32ビット浮動小数点数 |
| `f64` | 8 | 64ビット浮動小数点数 |
| `bool` | 1 | `true`または`false` |
| `rune` | 4 | 1つのUnicodeコードポイント（`u32`） |
| `string` | ヘッダ | UTF-8テキスト |

128ビット整数には`i128`と`u128`もあります。

古いVコードは`byte`を使っていますが、削除されました。`u8`と書いてください。

## 整数

```v
fn main() {
    small := i8(127)
    big := i64(9000000000)
    unsigned := u8(255)
    println('${small} ${big} ${unsigned}')
}
```
```output
127 9000000000 255
```

リテラル単体は`int`です。別の幅が必要なときは`T(value)`で変換します：

```v
fn main() {
    n := 42
    wide := i64(n)
    narrow := u8(255)
    println('${n} ${wide} ${narrow}')
}
```
```output
42 42 255
```

## 整数の算術

整数同士の`/`は余りを捨て、`%`がそれを返します：

```v
fn main() {
    println(7 / 2)
    println(7 % 2)
}
```
```output
3
1
```

オーバーフローは静かにラップします - パニックはありません：

```v
fn main() {
    x := i64(9223372036854775807)
    println(x + 1)
}
```
```output
-9223372036854775808
```

これは`i64`の最小値です。大きくなりうる値で算術する前に、範囲を確認してください。

## 浮動小数点数

`f64`がデフォルトの浮動小数点型です。`f32`は精度と引き換えにメモリを半分にします。

```v
fn main() {
    pi := 3.14159
    radius := 2.0
    println(pi * radius * radius)
    println(f64(1) / 3)
}
```
```output
12.56636
0.3333333333333333
```

浮動小数点は近似です - 2つの浮動小数点数を決して`==`で比較しないでください。

## 真偽値

```v
fn main() {
    ready := true
    println(!ready)
    println(ready && false)
    println(ready || false)
}
```
```output
false
false
true
```

`&&`と`||`は短絡評価します：左辺だけで結果が決まるなら右辺は評価されません。

## 文字列

`string`はUTF-8のバイト列です。不変で、自分の長さを知っています：

```v
fn main() {
    s := 'héllo'
    println(s.len)      // bytes, not characters
    println(s[0])       // 104: indexing gives a byte (u8)
    println(s.runes())  // the code points
}
```
```output
6
104
[`h`, `é`, `l`, `l`, `o`]
```

`é`は1文字ですが2バイトなので、`len`は6で`runes()`は5要素です。文字を気にするときは`.runes()`を使ってください。

文字列は`+`で組み立て、変数が`mut`なら`+=`で追加します：

```v
fn main() {
    name := 'V'
    mut s := 'hello, ' + name
    s += '!'
    println(s)
    println('1 + 1 = ${1 + 1}')
}
```
```output
hello, V!
1 + 1 = 2
```

`${...}`の補間はシングルクォート文字列の中で動き、任意の式を実行します。

## Rune

`rune`は1つのUnicodeコードポイントで、バッククォートで書きます：

```v
fn main() {
    r := `A`
    println(r)
    println(int(r))
}
```
```output
A
65
```

## 変換は常に明示的

Vは決して陰で型を変換しません：

```v ignore
fn main() {
    a := 1
    b := 2.0
    println(a + b) // does not compile: int and f64 do not mix
}
```

意図する変換を書いてください：

```v
fn main() {
    println(int(3.9))   // 3: truncates
    println(f64(7) / 2) // 3.5
    println(u8(200))
}
```
```output
3
3.5
200
```

## 複合型

プリミティブ型は葉です。この先の章がコンテナを加えます：
[配列、マップ、文字列](ch08-collections.md)、[struct](ch05-structs.md)、
[enumとsum型](ch06-enums-and-sum-types.md)。

```v
fn main() {
    numbers := [1, 2, 3]
    println(numbers)
}
```
```output
[1, 2, 3]
```

## さらに深く：サイズ

`sizeof(T)`はコンパイル時の定数です。型のサイズがメモリやCとの対話で重要なときに便利です：

```v
fn main() {
    println(sizeof(int))
    println(sizeof(i64))
    println(sizeof(bool))
    println(sizeof(rune))
}
```
```output
8
8
1
4
```

`int`はプラットフォームのワードに従うので、ここでは8、32ビットビルドでは4です - 決して4と決めつけないでください。`bool`は1バイト、`rune`は`u32`なので4です。

## よくある間違い

| 間違い | なぜ | 修正 |
|---|---|---|
| `int`を32ビットだと思う | プラットフォームのワードである | ちょうど4バイト必要なときは`i32`を使う |
| `'é'.len`を1と数える | `len`はバイトを数える | 文字には`.runes()`を使う |
| `1 + 2.0` | 暗黙の変換はない | `f64(1) + 2.0` |
| 浮動小数点数を`==`で比較 | 値は近似 | 許容誤差で比較する |

## 演習

1. `sizeof`ですべての整数型のサイズを表示してください。
2. `2.99`を`int`に変換し、その結果を説明してください。
3. `'naïve'`のバイト長とruneの数を表示してください。

## 次へ

[関数](ch03-03-functions.md)
