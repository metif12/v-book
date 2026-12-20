# デバッグとスクリプト

V ships a small debugger. Put `$dbg` where you want to stop, run the program, and a REPL opens with the scope ready:

```v no_run
fn main() {
	for i in 0 .. 3 {
		$dbg
		println(i)
	}
}
```

Commands include `scope`, `p <var>`, `w`/`u` to watch and unwatch, `l` to list source, `bt` for a backtrace, `c` to continue and `q` to quit. For C-level debugging, build with `-g` (V source locations) or `-cg` (C locations) and open the binary in `gdb` or `lldb`.

## Vsh scripts

A `.vsh` file is a V script: it runs without a separate compile step, and `os` is imported for you, so `mkdir()` works unqualified:

```bash
#!/usr/bin/env -S v
mkdir('build')!
execute('ls')
```

`v script.vsh` runs it, and on Unix-like systems `chmod +x` plus the shebang makes it directly executable. The book's own `tools/*.vsh` gates are written this way.

#### 診断：v doctorとv env

`v doctor`はバグレポートが必要とする詳細を表示します：コンパイラのバージョン、gitの状態、環境、見つけたCツールチェーン。`v`実行ファイルに属さない`vlib`や、Vがビルドされたコミットにないチェックアウトも指摘します。

```bash
v doctor
```

`v env`はコンパイラが使う設定を1行に1つ表示し、変数が設定されていないときにVがフォールバックする値も添えます - `VEXE`、`VROOT`、`VOS`、`VARCH`、`VMODULES`、`VTMP`。名前を1つだけ渡すとその値だけが得られ、シェルの置換が欲しがるのはそれです。`-json`はすべてを1つのオブジェクトで与えます：

```bash
v env
v env VMODULES
v env -json
```

## Watching a program

`v watch run main.v` rebuilds and restarts the program whenever a `.v` file changes. With veb, `v watch -d veb_livereload run .` also refreshes the browser: stylesheet changes apply in place, and page edits keep scroll position, focus and typed form values.
## カバレッジ

カバレッジは2段階のプロセスです：`-coverage`でコンパイルし、実行し、カウンタを読みます。

```bash
v -coverage vcov/ test .    # record what the run entered
v cover vcov/               # a report per file
v cover vcov/ -H            # the hottest lines
v cover vcov/ --uncovered   # functions no run entered
v cover vcov/ --lcov out.info   # the format CI tools read
```

実行の間にカバレッジのディレクトリを削除してください：カウンタは追記されるので、古いものはもう存在しないカバレッジを報告します。リフレクションを通してしか到達できない関数をコンパイルさせて数えたいときは、`-no-skip-unused`が時々必要です。

## コンパイラのエラーを小さくする

`v reduce`は失敗するプログラムを、まだエラーを再現する最小のソースへ最小化します：

```bash
v reduce -m 'unknown function' bad.v
```

`-m`がなければCコンパイルのエラーだけを探すので、チェッカのエラーにはそのテキストを渡す必要があります。結果はカレントフォルダの`rpdc_<file>.v`に置かれます。`v bug`と組み合わせるとGitHubに見込み済みのissueが開かれ、レポートは編集中のファイルではなく最小の再現器を運びます。

## 計測と繰り返し

```bash
v time CMD              # how long CMD took, and its exit code
v repeat -r 5 "v version"   # repeat and collect statistics
v retry CMD             # rerun until it succeeds (10 retries, 15 minutes)
```

2つのコマンドのどちらが実際に安いか気になったときの答えが`v time`です。`v repeat`はコマンドを数回実行し、平均とばらつきを報告します。`-w`はウォームアップの実行、`-s`はシリーズ、`-m`/`-f`はCIのための回帰の上限です。`v retry`は不安定なネットワーク呼び出しや塞がったポートのためで、`-r`と`-t`が上限を変え、コマンドの前の`--`がコマンド自身のフラグをVのパーサから守ります。

## プロファイリング

プロファイリングはコマンドではなくビルドのフラグです。`-profile`はプログラムを計測し、終了時にプロファイルを書き、`-prof`は短い綴りです：

```bash
v -profile profile.txt run main.v   # write the report to profile.txt
v -prof run main.v                  # print the report to standard output
```

レポートには5つの列があります：呼び出し回数、合計時間、排他時間、平均時間、関数名。プログラムが実際にどこで時間を使うかを示すのは排他時間の列で、並べ替えるならこれです：

```bash
sort -n -k3 profile.txt | tail
```

便利な相棒：

```bash
v -profile-fns println,main -profile run main.v   # only these functions and what they call
v -profile-no-inline -profile profile.txt run main.v   # leave @[inline] out of the report
v -d no_profile_startup -profile - run main.v     # leave module init out of the report
```

素早い計測にはプログラム内のストップウォッチでしばしば十分です -
[パフォーマンスとベンチマーク](ch19-performance-and-benchmarking.md)にそのパターンがあります。

