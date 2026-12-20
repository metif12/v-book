# 第15章：C相互運用

VはCにコンパイルされるので、C相互運用は異例に直接的です：Cのヘッダをインクルードし、必要な関数をV側で再宣言し、呼びます。同じ扉は両方向に開きます - `@[export]`で印したVの関数はCからリンクできます。この章はCを呼ぶこと、Cから呼ばれること、そして境界が安全かどうかを決める型とメモリのルールを扱います。

できるだけ`C.`の呼び出しは`foo.c.v`という名前のファイルに置いてください：接尾辞はコンパイラ（と読者）にそのファイルがバックエンド固有だと伝え、`-Wimpure-v`が普通のコードへ逃げ込んだ相互運用を指摘できるようにします。


## この章の内容

- [C を呼ぶ](ch15-01-calling-c.md)
- [コールバック](ch15-02-callbacks.md)
- [C から V を呼ぶ](ch15-03-calling-v-from-c.md)
- [インラインアセンブリ](ch15-04-inline-assembly.md)

## さらに深く

### Cのstruct

Cのstructは`struct C.Name`として再宣言します。使うフィールドだけでかまいませんが、型と順序はCの定義に一致しなければなりません。Cの`int`は32ビットなのでフィールドの型は`i32`です - V自身の`int`は64ビットターゲットでは64ビットです：

```v
#include <time.h>

struct C.tm {
	tm_sec  i32
	tm_min  i32
	tm_hour i32
	tm_mday i32
	tm_mon  i32
	tm_year i32
}

fn C.gmtime(&i64) &C.tm

fn main() {
	t := i64(0)
	tm := C.gmtime(&t)
	println('${tm.tm_year + 1900}-${tm.tm_mon + 1}-${tm.tm_mday}')
}
```
```output
1970-1-1
```

エポックは固定のタイムスタンプなので、出力は今日の日付に依存しません。`C.gmtime`はポインタを返し、Vはフィールドを自動的にデリファレンスします。

Cの型が無名structのtypedefのときは`@[typedef]`を加えます。`FILE`のような不透明なハンドルには名前だけが必要です - フィールドは不要 - Vが触れるのはポインタだけだからです：

```v ignore
#include <stdio.h>

@[typedef]
struct C.FILE {}

fn C.fopen(const_filename &char, const_mode &char) &C.FILE
fn C.fclose(stream &C.FILE) int
```

### ディレクティブとフラグ

| ディレクティブ | 効果 |
|---|---|
| `#include "file.h"` | ヘッダを生成されたCに貼り付ける |
| `#include <file.h>` | 同じ、システムヘッダの場合 |
| `#flag -lm` | Cコンパイラ／リンカにフラグを渡す |
| `#flag -I/path` | インクルードディレクトリを加える |
| `#flag -L/path` | ライブラリディレクトリを加える |
| `#flag linux -lm` | Linuxをターゲットにするときだけフラグを適用 |

各フラグはそれぞれの行に書きます。`#include`はC側にだけ影響します：呼ぶすべてについてVはまだ`fn C.`の宣言を必要とします。

### 境界を越える型

| C | V |
|---|---|
| `int`（structのフィールド） | `i32` |
| `int`（関数のシグネチャ） | `int` |
| `unsigned` / `size_t` | `uint` |
| `float` / `double` | `f32` / `f64` |
| `char*` | `charptr`または`&char` |
| `const char*` | `const_name &char` |
| `void*` | `voidptr` |
| `T*` | `&T` |
| 関数ポインタ | `fn (...) ...` |

`C.int`はVの式で使える型ではありません - `C.int(42)`は未知のC関数についてのエラーです。V自身の型を使ってください。上の対応表がC側からどう見えるかです。

### `unsafe`とメモリ

ポインタのキャストとCポインタを通した読み取りには`unsafe`が必要です：

```v ignore
raw := voidptr(0)
ip := unsafe { &int(raw) }   // treat a voidptr as &int
val := unsafe { *ip }        // read through it
```

これを健全に保つルール：

- Cに渡したポインタはCが使う間ずっと有効でなければなりません。所有するVの値をスコープ外にせず、GCがそれを動かさないようにしてください。
- Vに保存したCポインタは、それが指すCオブジェクトより長生きしてはいけません。
- 各`unsafe`ブロックを小さく保ち、なぜキャストが有効かコメントしてください。

### CをVに翻訳する

`v translate`はCのソースをVに変換します：

```bash
v translate myheader.h
```

外部のC2Vツールに頼り、Vは初回使用時にそれを`~/.vmodules/c2v`へダウンロードします。結果は出発点です：翻訳されたコードはしばしば手直しが必要で、V固有の型（`char*`の代わりに`string`）は手で取り入れなければなりません。

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| `C.int(42)` | コンパイルエラー：未知のC関数 | `i32(42)`か`int(42)`を使う |
| `c'hello ${name}'` | テキストが文字通りに取られる | Vの文字列を組み立てて`.str`を渡す |
| `fn C.`宣言がない | コンパイルエラー：未知の関数 | Cの関数をVの型で宣言する |
| `#include`がない | VのエラーではなくCコンパイラのエラー | ヘッダを加える |
| Linuxで`-lm`がない | `sqrt`、`sin`などへのリンカエラー | `#flag linux -lm` |
| 再宣言したCのstructに`int`フィールド | 64ビットでサイズと配置が狂う | `i32`を使う |
| 所有者が死んだ後のCポインタを読む | 未定義の動作 | 所有者を生かしておく |
| `unsafe`の外での`cstring_to_vstring(p)` | 安全でない呼び出しへのコンパイラ警告 | `unsafe { }`で包む |

## リファレンス

| 形 | 意味 |
|---|---|
| `#include <x.h>` | Cのヘッダをインクルード |
| `#flag -lm` | コンパイラ／リンカのフラグを渡す |
| `fn C.name(args) ret` | C関数を宣言 |
| `c'text'` | Cの文字列リテラル（補間なし） |
| `s.str` | Vの文字列の背後の`char*` |
| `unsafe { cstring_to_vstring(p) }` | C文字列をVの文字列へコピー |
| `struct C.Name { ... }` | Cのstructを再宣言 |
| `@[typedef] struct C.Name {}` | typedefされたCのstructを再宣言 |
| `@[export: 'name']` | Vの関数をCへエクスポート |
| `voidptr` / `byteptr` / `charptr` | 型なし／バイト／テキストのポインタ |
| `v -shared -o lib.so file.v` | 共有ライブラリをビルド |
| `v -o out.c file.v` | コンパイルせずCを出力 |
| `v translate file.c` | CをVへ翻訳（C2Vが必要） |

## 演習

1. `<stdlib.h>`のCの`abs`を`int`に対して宣言して呼び、それから`<math.h>`のCの`fabs`を`f64`に対して呼んでください。
2. Vの関数`fn clamp(x int, lo int, hi int) int`を書き、`v_clamp`としてエクスポートし、共有ライブラリとしてビルドしてください。シンボルを`objdump -p lib.dll | findstr v_clamp`（Unixでは`nm`）で確認してください。
3. Cの`qsort`とVのコールバックで文字列の配列をソートしてください。ヒント：要素は`&char`ポインタで、コールバックは2つの`&&char`の値を`C.strcmp`で比較します。

## ヘッダのインクルードとフラグの受け渡し

```v ignore
#include "myheader.h"
#flag -lm
#flag -I/path/to/include
#flag -L/path/to/lib
```

`#include`はCのヘッダを生成されたCに貼り付けます。`#flag`はこのモジュールのためにCコンパイラへ1つのフラグを渡します - ライブラリ（`-l`）、インクルードパス（`-I`）、ライブラリパス（`-L`）。

## C関数の宣言

Cの関数は、名前に`C.`を持ち本体のないVの関数として宣言します：

```v ignore
fn C.my_c_function(int) int
fn C.sqrt(f64) f64
```

動くものの例：

```v
#flag -lm
#include "math.h"

fn C.sqrt(f64) f64

fn main() {
    println(C.sqrt(16.0))
}
```
```output
4.0
```

## 境界を越える型

| C | V |
|---|---|
| `int` | `int` |
| `float` | `f32` |
| `double` | `f64` |
| `void*` | `voidptr` |
| `T*` | `&T` |

Cの文字列リテラルは`c'text'`と書きます。

## Vの関数をCへエクスポートする

```v ignore
@[export: 'my_v_function']
fn my_v_function(x int) int {
	return x * 2
}
```

C側には`my_v_function`という名前の関数が見えます。

## メモリのルール

- Cへ渡したVのポインタは、Cが持っている間は解放したり動かしたりしてはいけません。
- Vのオブジェクトがスコープを外れた後、Cはそのポインタを保持してはいけません。
- 各`unsafe`ブロックは可能な限り小さく保ち、なぜ健全かを説明するコメントを添えてください。

## ビルド

```bash
v main.v                      # default C backend
v -cc gcc main.v              # choose the C compiler
v -cflags "-O2" main.v        # extra C compiler flags
v -shared -o libmylib.so mylib.v   # build a shared library
```

## リファレンス

| 形 | 意味 |
|---|---|
| `#include "x.h"` | Cのヘッダをインクルード |
| `#flag -lm` | Cコンパイラへフラグを渡す |
| `fn C.f(int) int` | C関数を宣言 |
| `c'text'` | Cの文字列リテラル |
| `@[export: 'name']` | Vの関数をCの名前でエクスポート |
| `voidptr` | 型なしのCポインタ |
| `unsafe { ... }` | コンパイラがチェックできないポインタ操作 |

## 次へ

[第16章：テスト](ch16-testing.md)
