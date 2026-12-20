# 文字列

Vの文字列は不変のバイト列で、UTF-8テキストを保持することが期待されています。不変とは、文字列をその場で編集しないということです：スライスするか、新しいものを組み立てるか、ビルダを使います。UTF-8とは、バイト数と文字数が同じではないということです - このページが繰り返し立ち返る区別です。

## 基本

```v
fn main() {
    s := 'Hello'
    println(s.len)
    b := s[0]
    println(b)
    println(typeof(b).name)
    println(s[1..4])
    println(s#[-3..])
    println(s#[..-3])
}
```
```output
5
72
u8
ell
llo
He
```

気づくべき3つのこと：

- `.len`は**バイト**数で、文字数ではありません。
- `s[0]`は`u8`のバイトで、1文字の文字列ではありません。
- スライスは配列と同じ範囲構文を使い、`#`が末尾からのインデックスを有効にします：`s#[-3..]`は最後の3バイト、`s#[..-3]`は最後の3バイトを捨てます。

文字列は`+`で連結し、通常の演算子で比較し、`${}`で補間します：

```v
fn main() {
    mut s := 'abc'
    s += 'def'
    println('joined: ${s}')
    println('abc' < 'abd')
    name := 'V'
    n := 3
    println('hello ${name} ${n + 1}')
}
```
```output
joined: abcdef
true
hello V 4
```

`${...}`は別の文字列リテラルも含め、任意の式を取れ、`+`で断片をつなぐより読みやすい代替です。

### バイトとrune

`'héllo'`は5文字に見えますが、`é`はUTF-8で2バイトです：

```v
fn main() {
    s := 'héllo'
    println(s.len)
    println(s.runes().len)
    println(s.runes())
    println(s.to_upper())
}
```
```output
6
5
[`h`, `é`, `l`, `l`, `o`]
HÉLLO
```

`runes()`はテキストを`[]rune`にデコードするので、その長さは文字数です。`to_upper()`もruneを意識しています。インデックスとスライスは違います：生のバイトに対して働き、間違った境界を与えればマルチバイト文字を平気で分割します。

### よく使うメソッド

```v
fn main() {
    s := 'a,b,c'
    println(s.split(','))
    println(s.split_nth(',', 2))
    println(s.index('b') or { -1 })
    println(s.index('z') or { -1 })
    println(s.contains('b'))
    println(s.count(','))
    println(s.replace(',', '-'))
    println(s.repeat(2))
    println('  hi  '.trim_space())
    println('abc'.reverse())
    println(['a', 'b'].join('-'))
}
```
```output
['a', 'b', 'c']
['a', 'b,c']
2
-1
true
2
a-b-c
a,b,ca,b,c
hi
cba
a-b
```

`index`はoptionを返すので`or`と一緒に使います（または`if`で確認します）。`join`は文字列ではなく`[]string`のメソッドです。`reverse()`はバイトを逆順にします - ASCIIなら問題なく、マルチバイト文字を含むテキストでは間違っています。

### エスケープ、生文字列、複数行

```v
fn main() {
    println('a\tb')
    println('line1\nline2')
    println(r'raw\n stays')
    println('\x41')
    s := 'multi
line'
    println(s.len)
}
```
```output
a	b
line1
line2
raw\n stays
A
10
```

シングルクォートの文字列はエスケープ（`\n`、`\t`、`\\`、`\'`、`\xNN`、`\uNNNN`）を処理します。先頭の`r`はバックスラッシュが文字通りの生文字列にします。文字列リテラルは複数行にまたがれます。改行は文字列の一部です。

### 変換

```v
fn main() {
    println('42'.int())
    println('3.5'.f64())
    println('true'.bool())
    println('nope'.int())
}
```
```output
42
3.5
true
0
```

変換は文字列のメソッドで、パースできない文字列はエラーではなくゼロ値（`0`、`false`、`0.0`）を生みます。不正な値を拒否しなければならないときは、先に入力を検証してください。

## 文字列の組み立て

`s += piece`の繰り返しも動きますが、ループの中で文字列を組み立てるために意図された道具はビルダです：

```v
import strings

fn main() {
    mut b := strings.new_builder(10)
    b.write_string('Hello')
    b.write_u8(` `)
    b.write_string('builder')
    println(b.str())
}
```
```output
Hello builder
```

`strings.Builder`は`write_string`、`write_u8`、`write_rune`などを持つ成長可能なバイトバッファで、`str()`が最終的な文字列を生成します。初期サイズはヒントにすぎません。

## さらに深く

- **文字列は不変。** `s[0] = \`x\``は二重に拒否されます：`s`は不変で、しかも
  `cannot assign to s[i] since V strings are immutable`。テキストを変えるには新しい
  文字列を組み立てます - スライス、`replace`、ビルダのいずれか。
- **スライスは同じテキストへの眺め。** `s[1..3]`は`s`を変えず、どちらの値も有効なままです：
  文字列をその場で変更できるものがないので、変数間で共有するのは常に安全です。
- **スライスはUTF-8を検証しない。** `'é'[0..1]`は2バイト文字の1バイトです：コンパイルは
  通り、ゴミを表示し、不正な文字列を残します。テキストが重要なときはruneの境界で
  スライスしてください。
- **`#`は文字列のスライスもクランプする。** 短い文字列への`s#[..-3]`は、配列と同じく
  パニックせず空文字列を返します。
- **runeリテラルはバッククォート。** `` `a` ``は`rune`で、`'a'`は文字列です。
  `for c in s.runes() { if c == `x` { ... } }`のような比較は両方を混ぜます。
- **`byte`は廃止。** 古いVコードは`byte`と言いますが、現在のVは`u8`を使い、`s[i]`が
  返すのもそれです。
- **`split`は空のフィールドを保つ。** `'a,,b'.split(',')`は空のものを含めて3要素です。
  「空を飛ばす」つもりなら`split_any`かフィルタを使ってください。

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| `s.len`を文字数として扱う | 非ASCIIテキストで数が狂う | `s.runes().len` |
| `s[i]`を文字として扱う | `u8`が得られる | `s.runes()`を使うか、runeのバイトでスライスする |
| `s[0] = \`x\`` | `V strings are immutable` | 新しい文字列を組み立てる |
| Unicodeテキストへの`.reverse()` | UTF-8が壊れた出力 | `s.runes()`を逆順にしてjoinする |
| runeの途中でスライス | 不正なUTF-8、ゴミの出力 | runeの境界でスライスする |
| `index()`をintとして使う | optionである | `s.index(x) or { -1 }` |
| 文字列に数値を足す | `cannot use int literal as string` | 補間する：`'${n}'` |
| 検証せずにパース | 不正な入力が`0`／`false`になる | 検証するか`strconv`を使う |

## リファレンス

| 形 | 意味 |
|---|---|
| `'text'`, `r'raw'` | 解釈される／生のリテラル |
| `\n`, `\t`, `\\`, `\'`, `\xNN`, `\uNNNN` | エスケープ |
| `` `a` `` | runeリテラル |
| `s.len` | バイト長 |
| `s[i]` | `i`のバイト（`u8`） |
| `s[a..b]`, `s#[-3..]` | バイトスライス、末尾からの形付き |
| `s + t`, `s += t` | 連結 |
| `'${expr}'` | 補間 |
| `s.runes()`, `s.bytes()` | `[]rune`／`[]u8`の眺め |
| `s.contains(t)`, `s.starts_with(t)`, `s.ends_with(t)` | テスト |
| `s.index(t)`, `s.last_index(t)` | optionの位置 |
| `s.split(d)`, `s.split_nth(d, n)`, `s.rsplit(d)` | 分割 |
| `s.trim_space()`, `s.trim(cutset)` | トリム |
| `s.to_upper()`, `s.to_lower()`, `s.capitalize()` | 大小文字 |
| `s.replace(a, b)`, `s.replace_once(a, b)` | 置換 |
| `s.repeat(n)`, `s.reverse()` | 繰り返し／バイトの逆順 |
| `s.int()`, `s.f64()`, `s.bool()` | 失敗時ゼロへの変換 |
| `[]string.join(sep)` | 文字列の配列をjoin |

## 演習

1. 自分の名前の文字数とバイト数を表示し、その違いを説明してください。
2. Unicodeテキストに対して正しく文字列を逆順にする関数を書いてください。
3. `strings.Builder`を使って、ループからカンマ区切りの文字列`1,2,3,4,5`を組み立ててください。

## 次へ

[コレクション](ch08-04-by-example-collections.md)
