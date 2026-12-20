# 第12章：高度な機能

Vのほとんどは普通のコードです：値、関数、制御フロー。この章はその上の層 - プログラムがまだコンパイルされている間に走る言語の部分 - についてです。属性は宣言についてコンパイラに何かを伝え、`$if`と`$for`はプログラムが何を含むかを決め、演算子のオーバーロードとコンパイル時リフレクションは型が自分自身を記述できるようにします。うまく使えば、重複を取り除き、実行時のコストはゼロです。


## この章の内容

- [アトリビュート](ch12-01-attributes.md)
- [コンパイル時条件](ch12-02-compile-time-conditions.md)
- [コンパイル時ループ](ch12-03-compile-time-loops.md)
- [Operator Overloading](ch12-04-operator-overloading.md)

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
| `@[heap]` | structを常にヒープに割り当てる（[第4章](ch04-ownership-and-memory.md)を参照） |
| `@[packed]` | パディングなしでstructのフィールドを詰める（[第4章](ch04-ownership-and-memory.md)を参照） |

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

[第13章：形式検証とV](ch13-formal-verification.md)
