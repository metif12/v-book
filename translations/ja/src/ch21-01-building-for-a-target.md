# Building for a Target

フラグなしでは`v file.v`はソースの隣に実行ファイルを書き、`-o`がその場所を指定します：

```bash
v main.v               # ./main next to main.v
v -o build/app main.v  # the parent directory is created if needed
v run main.v           # build, run, and delete the binary afterwards
```

`-o build/app`が`build/`を作るのは推測ではありません：Vは出力のパスを作ります。

## ターゲットを選ぶ

`-os`はOSを、`-arch`はCPUアーキテクチャを選びます：

```bash
v -os windows -arch amd64 -o app.exe main.v
v -os linux   -arch amd64 -o app-linux main.v
v -os macos   -arch arm64 -o app-macos main.v
```

継続的にテストされているターゲットは`windows`、`linux`、`macos`です。`v help build-c`が残り - `freebsd`、`openbsd`、`android`、`ios`、`haiku`、`wasm32`など - を列挙しますが、それらへのサポートは時とともに変わるので、あなたの`v`のヘルプ出力が権威です。

V自身のリリースにはネイティブのWindows ARM64バイナリが含まれるので、コンパイラはそのプラットフォームでもネイティブに動きます。アーキテクチャへ*クロス*コンパイルする場合は、やはり下のホストのツールチェーンのルールに従います。

実際に何が起きるかはホストによります。純粋なVだけを使うプログラムはコードを*生成する*のにターゲットのライブラリを必要としませんが、最終的なリンクはやはりターゲット用のCコンパイラを実行します。デフォルトのコンパイラを使うWindowsホストでは、Linuxターゲットはリンクで止まります：

```text
linking target linux/amd64 from host windows/amd64 is not supported by the
default C compiler; use -o file.c and compile it with a target toolchain
```

そのメッセージが指示です。Cを生成し、ターゲットを知っているツールチェーンに渡してください：

```bash
v -os linux -o app.c main.v
```

合うクロスコンパイラがインストールされたホストでは同じコマンドが直接リンクできます。`-cc`はCコンパイラを選び、`VCROSS_COMPILER_NAME`環境変数がセッションの間デフォルトのクロスコンパイラを上書きします（ヘルプはWindowsターゲットには`x86_64-w64-mingw32-gcc`、Linuxターゲットには`clang`を挙げています）。
