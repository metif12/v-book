# クロスコンパイルとデプロイ

コンパイル言語はパイプラインの最後で元が取れます：1つのコマンドが、インストールするランタイムのないバイナリを生み出します。この章は他のOSをターゲットにすること、リリース用のバイナリをビルドすること、出来上がったものをパッケージングすることを扱います。

ここにあるすべての背後にある1つの考え：Vは*ターゲット*のためにCを生成し、Cのツールチェーンがそれをリンクします。`-os`と`-arch`がターゲットを選び、実行ファイルが得られるかどうかは、合うリンカがあるかどうかによります。

## 基本

### ホスト向けにビルドする

フラグなしでは`v file.v`はソースの隣に実行ファイルを書き、`-o`がその場所を指定します：

```bash
v main.v               # ./main next to main.v
v -o build/app main.v  # the parent directory is created if needed
v run main.v           # build, run, and delete the binary afterwards
```

`-o build/app`が`build/`を作るのは推測ではありません：Vは出力のパスを作ります。

### ターゲットを選ぶ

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

### `cross`の擬似ターゲット

`-os cross`はバイナリではなく移植可能なCを求めます：

```bash
v -os cross -o app.c main.v
```

ヘルプのテキストはそれについて正確です：Vは生成中にターゲット依存の`$if`を解決せず、すべての分岐を保ち、条件をCのプリプロセッサのガードとして出力します。効果は生成されたファイルで見られます - `-os linux`のビルドはLinuxの分岐のリテラルだけを含み、`-os cross`のビルドはそれらすべてを含みます。ガードはこの形です：

```c
#if (defined(__linux__) && !defined(__ANDROID__))
...
#else
...
#endif
```

ブートストラップの`vc/v.c`はこうやって作られます：どのプラットフォームのコンパイラでも仕上げられる1つのCファイル。

### プラットフォーム固有のコード

`$if`はコンパイル時です：ターゲットに一致する分岐だけが出力されます。

```v no_run
fn data_dir() string {
	$if windows {
		return 'C:/ProgramData/app'
	} $else $if macos {
		return '/Library/Application Support/app'
	} $else {
		return '/var/lib/app'
	}
}

fn main() {
	println(data_dir())
}
```

このブロックが`v no_run`なのは出力がプラットフォームごとに違うからですが、まさにそれが要点です：間違ったプラットフォームの分岐は決して出力されないので、クロスビルドがLinuxのレジストリ呼び出しやWindowsの`epoll`呼び出しをコンパイルする必要は決してありません。

## さらに深く

### 本番ビルド

`-prod`はVの最適化を有効にし、ほとんどの警告をエラーに変えます：

```bash
v -prod -o app main.v
```

実践で役に立つのは後半です：普通のビルドでは警告にすぎない未使用の変数が本番ビルドを止めるので、`-prod`は品質のゲートも兼ねます。警告を黙らせるのではなく直してください。

それに頼る前に知っておく価値があること：

- コンパイル時間が増えます。
- `-prod`はビルドのフラグで、実行モードではありません：先にビルドし、それからバイナリを実行してください。
- TinyCCは`-prod`のコンパイラではありません。Vは`tcc is not allowed with -prod`で止まります。
- 最適化されたCもあなたのCコンパイラを通ります。ツールチェーン自体が設定を誤っていれば、エラーはVのエラーではなくCのエラーです。

### ビルド時の設定

`-d flag=value`はコンパイル時のフラグを定義し、`$d('flag', default)`で読みます：

```v
fn version() string {
	return $d('version', 'dev')
}

fn main() {
	println('app ${version()}')
}
```
```output
app dev
```

```bash
v -d version=1.4.2 -o app main.v
```

同じ仕組みが`$if`を動かし、一部のビルドにしか存在しないフラグも含みます。`?`の接尾辞は「未定義かもしれない」を意味します：

```v
fn main() {
	$if trace ? {
		println('trace on')
	} $else {
		println('trace off')
	}
}
```
```output
trace off
```

素で実行すると`trace off`と表示し、`v -d trace run trace.v`は`trace on`と表示します。ビルドモードから来る定義済みのフラグが2つあります：`$if prod`は`-prod`ビルドで真、`$if debug`は`-g`ビルドで真です。

### デバッグビルドとプロファイル

`-g`はデバッグ情報を保ち`$if debug`を設定します。高価なチェックを置く場所です：

```v
fn main() {
	$if debug {
		println('checks enabled')
	} $else {
		println('checks disabled')
	}
}
```
```output
checks disabled
```

`v -g`は`checks enabled`と表示し、普通のビルドは`checks disabled`と表示します。`-profile file.txt`も同じ分岐で、関数ごとの時間を記録します - [第22章](ch22-performance-and-benchmarking.md)を参照。

### バックエンド

デフォルトのバックエンドは`c`です。`v help build`が他を列挙し、その成熟度はさまざまです：

- `-b native`はCなしでマシンコードにコンパイルします。amd64のホストではLinux/amd64に限られ、Windowsでは`the amd64 backend currently supports only linux/amd64`で止まります。
- `-b js`はNodeなどのJSランタイム向けのJavaScriptを出力します。あなたのビルドが何をサポートするか`v help build-js`で確認してください - バックエンドは実験的で、すべてのVの構文がその旅を生き残るわけではありません。

デプロイには安全なデフォルトはCバックエンドのままです：Vがサポートするすべてのプラットフォームに届き、バイナリは普通のネイティブ実行ファイルです。

### バイナリを出荷する

小さなCLIのリリースパイプライン：

```bash
set -e
v fmt -verify .
v vet .
v -prod -o dist/app-linux-amd64 -os linux -arch amd64 main.v
v -prod -o dist/app-windows-amd64.exe -os windows -arch amd64 main.v
```

`v fmt -verify`はファイルがフォーマットを必要とするとき失敗し、`v vet`は疑わしい構文を報告します - どちらも良いゲートになります。各バイナリをチェックサムとともにアーカイブし、READMEなしでもユーザーがインストールできる名前を付けてください。

本番のVバイナリはVのランタイムを内部に持ちますが、まだリンクするのはOSのCライブラリです。静的リンクはその依存も取り除き、Cツールチェーンの仕事で、Vがそれを通します：

```bash
v -cflags "-static" -o app main.v
```

`-cflags`と`-ldflags`はCコンパイラへそのまま渡されます。muslベースのLinuxでは`-musl`でlibcを固定でき、ライブラリのコードの`$if musl ?`分岐はそれをチェックします。

### コンテナイメージ

リリースのバイナリは自己完結なので、ランタイムのステージは些細です。マルチステージビルドはコンパイラを最終イメージの外に保ちます：

```dockerfile ignore
FROM vlang/v:latest AS build
WORKDIR /src
COPY . .
RUN v -prod -o /out/server main.v

FROM alpine:3.20
COPY --from=build /out/server /usr/local/bin/server
CMD ["server"]
```

### アセットを埋め込む

CSSファイルとfaviconを必要とするサーバーは、それらがバイナリの中に住んでいると出荷が楽です。`v bin2v`がファイルをVのソースに変えます：

```bash
v bin2v -m main -w assets.v static/style.css static/logo.png
```

生成されたファイルは各ファイルを定数として保持します：

```v ignore
const style_css = [u8(104), 101, ...]!

fn main() {
	println(style_css.bytestr()) // the original bytes as a string
}
```

`bytestr()`はバイト配列を`string`に戻します。生成された定数はモジュールに非公開なので、それらを使うモジュールへ生成してください - 上の例のように、たいていは`main`です。するとバイナリには作業ディレクトリの驚きはありません：アセットは常にそこにあります。

### ツールチェーンを更新する

`v up`はVリポジトリから最新版にコンパイラを更新し、ついでに同梱のTinyCCも確認します：

```bash
v up
```

リリースの合間に実行し、リリースの最中には実行しないでください - 新しいコンパイラは`-prod`ビルドがエラーにする警告を加えることがあります。

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| ターゲットのツールチェーンなしで別のOSへクロスリンク | `linking target linux/amd64 from host windows/amd64 is not supported by the default C compiler` | `-o app.c`でCを出し、ターゲットのツールチェーンでビルドするか、ターゲット上でビルドする |
| Windowsホストから`-os linux -arch arm64` | 同梱のsysrootはx86_64のランタイムファイルしか持たない | ターゲットかCIでarm64向けにビルドする |
| `-os`がバイナリを実行すると思う | クロスビルドはホストで実行できないファイルを生む | ターゲット（かエミュレータ）で実行する |
| デフォルトのTinyCCで`-prod` | `tcc is not allowed with -prod` | gccかclangを使う |
| テストでプラットフォーム依存の出力 | OSごとに期待する出力が違う | `$if`でプラットフォームごとの分岐をテストし、分岐ごとにアサートする |
| フォーマット前にコミット | `v fmt -verify`がパイプラインを失敗させる | `v fmt -w .`を実行する |

## リファレンス

| フラグ／コマンド | 意味 |
|---|---|
| `-o path` | 出力のパス。親ディレクトリは作られる |
| `-os <os>` | ターゲットのOS |
| `-os cross` | 移植可能なC、すべての`$if`分岐はガードとして保たれる |
| `-arch <arch>` | ターゲットのCPUアーキテクチャ |
| `-cc <compiler>` | 使用するCコンパイラ |
| `-prod` | 最適化されたビルド。ほとんどの警告がエラーになる |
| `-g` | デバッグビルド。`$if debug`を設定する |
| `-d flag[=value]` | コンパイル時の定義、`$d`で読む |
| `-gc <mode>` | ガベージコレクタの選択。`-gc none`で無効化 |
| `-cflags <flag>` | Cコンパイラへフラグを渡す |
| `-ldflags <flag>` | リンカへフラグを渡す |
| `-musl` / `-glibc` | ターゲットのlibcを固定する |
| `-b <backend>` | `c`（デフォルト）、`native`、`js`、... |
| `v bin2v` | ファイルをVのソースとして埋め込む |
| `v up` | Vコンパイラを更新する |
| `v fmt -verify .` / `v vet .` | フォーマットとlintのゲート |

## 演習

1. 自分のマシンからWindows向けに「hello, world」をクロスコンパイルし、`file app.exe`でバイナリの種類を確認してください。
2. プログラムに`-d version=`の定義を加え、`$d`から表示してください。
3. *コンパイル*したOSを表示するプログラムを書き、2つのターゲット向けに`.c`出力へビルドし、それぞれの生成ファイルで選ばれた分岐を見つけてください。
