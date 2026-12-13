# 第16章：C相互運用

VはCにコンパイルされるので、C相互運用は異例に直接的です：Cのヘッダをインクルードし、必要な関数をV側で再宣言し、呼びます。同じ扉は両方向に開きます - `@[export]`で印したVの関数はCからリンクできます。この章はCを呼ぶこと、Cから呼ばれること、そして境界が安全かどうかを決める型とメモリのルールを扱います。

できるだけ`C.`の呼び出しは`foo.c.v`という名前のファイルに置いてください：接尾辞はコンパイラ（と読者）にそのファイルがバックエンド固有だと伝え、`-Wimpure-v`が普通のコードへ逃げ込んだ相互運用を指摘できるようにします。

## 基本

### C関数を呼ぶ

```v
#flag linux -lm
#include <math.h>

fn C.sqrt(f64) f64

fn main() {
	println(C.sqrt(16.0))
}
```
```output
4.0
```

3つの行が仕事をします：

- `#include <math.h>`は生成されたCに貼り付けられ、Cコンパイラが本物の宣言を見ます。
- `fn C.sqrt(f64) f64`は呼ぶ関数だけをVの型で再宣言します。Vはヘッダをパースしないので、この行を書くまで`sqrt`について何も知りません。本体は不要です - 実装はCライブラリにあります。
- `#flag linux -lm`はLinuxのみでCリンカに`-lm`を渡します。`sqrt`はそこで数学ライブラリに住んでいるからです。Windowsではこの行は無視され、プログラムはそれでもビルドされます。

`C.`の宣言ではパラメータ名は任意です。重要なのは型だけです。

### Cの文字列リテラル

テキストを取るC関数はふつう`char*`を取ります。Vでは`c'...'`でCの文字列リテラルを書きます - これはゼロ終端のC文字列で、Vの文字列ではありません：

```v
#include <stdio.h>

fn C.puts(byteptr) int

fn main() {
	C.puts(c'Hello, World!')
}
```
```output
Hello, World!
```

`byteptr`は生のバイトへのポインタ - `puts`がC文字列引数に受け入れる型です。`c'...'`は普通のVの文字列と違い、**補間しません**：

```v
#include <stdio.h>

fn C.puts(byteptr) int

fn main() {
	name := 'V'
	println(name)
	C.puts(c'hello ${name}')
}
```
```output
V
hello ${name}
```

文字通りのテキスト`hello ${name}`を表示します。先にV側で文字列を組み立ててから、そのC表現を渡してください。

### Vの文字列をCに渡す

Vの文字列はゼロ終端で、その`str`フィールドが背後の`char*`です。パラメータを`charptr`（または`&char`）で宣言し、`s.str`を渡します：

```v
#include <string.h>

fn C.strlen(charptr) uint

fn main() {
	s := 'hello'
	println(s.len)
	println(C.strlen(charptr(s.str)))
	println(C.strlen(c'world'))
}
```
```output
5
5
5
```

戻り値には`uint`がCの`size_t`に合います。Cがそのポインタを使う間、Vの文字列は生きていなければなりません - ここでは呼び出しが`s`のスコープを外れる前に返るので保証されています。

逆方向では、`cstring_to_vstring`がC文字列をVの文字列にコピーします。ポインタが有効で終端されていることをVがチェックできないので、unsafeです：

```v
#include <stdlib.h>

fn C.getenv(&char) &char

fn main() {
	p := C.getenv(c'PATH')
	if p == unsafe { nil } {
		println('PATH is not set')
		return
	}
	s := unsafe { cstring_to_vstring(p) }
	println(s.len > 0)
}
```
```output
true
```

### 可変長引数のC関数

`printf`とその一族はフォーマットと可変個の引数を取ります。Vはそれらを`...voidptr`で宣言し、フォーマットのパラメータは`const_format &char`で宣言して`const`を失わないようにします：

```v
#include <stdio.h>

fn C.printf(const_format &char, ...voidptr) int

fn main() {
	name := 'V'
	C.printf(c'hello %s\n', name.str)
	C.printf(c'number %d\n', 42)
}
```
```output
hello V
number 42
```

Vの文字列には`name.str`、数値には値そのものを渡します。Cコンパイラはフォーマットと引数を照合できません - 間違った`%`指定子はVのエラーではなく未定義の動作です。

### コールバック

関数ポインタを取るC関数は、一致するシグネチャのVの関数を受け入れます。`atexit`が最小の例です：

```v
#include <stdio.h>
#include <stdlib.h>

fn C.atexit(fn ())

fn goodbye() {
	println('goodbye from V')
}

fn main() {
	C.atexit(goodbye)
	println('main ends')
}
```
```output
main ends
goodbye from V
```

もっと興味深いのは`qsort`で、Cが比較関数を何度も呼びます：

```v
#include <stdlib.h>

fn C.qsort(base voidptr, nmemb uint, size uint, compar fn (const_a voidptr, const_b voidptr) int)

fn compare(a voidptr, b voidptr) int {
	va := unsafe { &int(a) }
	vb := unsafe { &int(b) }
	return *va - *vb
}

fn main() {
	mut nums := [3, 1, 2]
	C.qsort(nums.data, nums.len, sizeof(int), compare)
	println(nums)
}
```
```output
[1, 2, 3]
```

コールバックは型のないポインタを受け取るので、`unsafe`の中で`&int`にキャストし直します。`nums.data`は配列のバッファ、`nums.len`は長さ、`sizeof(int)`は要素のサイズ - 3つとも`qsort`が期待するものです。

### CからVを呼ぶ

Cに見せたい関数を`@[export: 'name']`で印します：

```v no_run
@[export: 'v_add']
fn add(a int, b int) int {
	return a + b
}
```

共有ライブラリとしてビルドします：

```bash
v -shared -o libvmath.so mylib.v
```

C側ではエクスポートされたシンボルは`v_add`です：

```c
#include <stdio.h>

// V's int is 64-bit on 64-bit targets: match it with long long.
extern long long v_add(long long a, long long b);

int main() {
	printf("%lld\n", v_add(2, 3));
	return 0;
}
```

```bash
gcc main.c libvmath.so -o main
```

ライブラリで見えるのは`@[export]`の関数だけです - 普通のVの関数は見えません。C側がより大きなビルドの一部なら、VにCのソースを出させて自分でコンパイルすることもできます：

```bash
v -o out.c mylib.v
```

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

## 次へ

[第17章：高度な機能](ch17-advanced-features.md)
