# 付録E：VとCの相互運用リファレンス

VはCを経由してコンパイルするので、Cと話すのは直接的です：ヘッダをインクルードし、関数を宣言し、Vが呼び出しを生成します。この付録はクイックリファレンスで、丁寧な解説は[第16章：C相互運用](ch16-c-interop.md)です。

初日から従う価値のある習慣：`C.`の呼び出しは`foo.c.v`という名前のファイルに（`JS.`の呼び出しは`foo.js.v`に）置いてください。そうすればコンパイラはどのコードがバックエンド固有か分かり、`-Wimpure-v`が普通のコードへ逃げ込んだ相互運用の呼び出しを指摘できます。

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

[付録F：翻訳](appendix-f-translations.md)
