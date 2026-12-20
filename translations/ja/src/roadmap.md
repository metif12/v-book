# Vロードマップ

この本を通る道筋です。最初の`println`から、人に見せられるプログラムまで。各ステップにはそれを教える章の名前を添えてあるので、ロードマップと本を並べて読むことができます。

## V開発者が作るもの

Vは保守しやすいソフトウェアのための静的型付けコンパイル言語で、標準ライブラリはプログラムが必要とするもののほとんどをカバーしています。Cにコンパイルされるので、バイナリはCと同じくらい速く、実行時にインストールするものはありません。開発者はコマンドラインツール、Webサービス、クロスプラットフォームのユーティリティ、そしてCと対話しなければならないソフトウェア — ドライバ、カーネル、グラフィックス、組み込み — にVを使います。

役割はほぼどのコンパイル言語でも同じ仕事です：コードを書き、構造をシンプルに保ち、テストし、プロファイルし、1つのバイナリを出荷する。Vで変わるのは、意図とマシンコードの間にどれだけ少ないものが挟まるか、という点です。

## 道筋

ステージを順番に進めてください。各ステージは、実行できる何かで終わります。


```roadmap
Stage 1 — The language
  Install V and run your first program | ch01-01-installation
  Read a program out loud | ch01-02-hello-world
  Set up the workflow: v fmt and v test | ch02-building-a-project
  Learn the core concepts | ch03-common-concepts
  Model data with structs, enums and match | ch05-structs
  Split a program into modules | ch07-modules-and-packages
Stage 2 — Data and errors
  Arrays, maps and the methods that replace loops | ch08-collections
  ?T for a value that may not exist, !T for one that can fail | ch09-error-handling
  Stack, heap and the GC modes | ch04-ownership-and-memory
Stage 3 — Build something a stranger can use
  Tests first: _test.v and assert | ch16-testing
  Ship a command-line tool | ch22-io-project
  Closures, map, filter and sort with a comparator | ch11-functional-features
```


## トラックを選ぶ

上のステージはすべてのVプログラムに共通です。次に何を作るかは、Vを何に使いたいかによります。各トラックは本の別々の部分を使います。

```tracks
Web and APIs | Services, APIs and data-backed apps
  Routes, JSON, templates, middleware, static files | ch20-veb-web-framework
  Store data in SQL with the ORM | ch21-orm
  A whole web application | ch23-final-project
  Deploy it | ch18-cross-compilation-and-deployment
CLI tools and automation | Small programs that do one job well
  The toolchain: v -check, v clean, v doctor | ch17-tooling
  Cross-compile and ship one binary | ch18-cross-compilation-and-deployment
  Generics and comptime | ch12-advanced-features
Systems and performance | Memory, C and speed
  Call C, and let C call you | ch15-c-interop
  GC modes, autofree and what a profile says | ch04-ownership-and-memory
  Goroutines, channels and shared state | ch14-concurrency
  Measure: stopwatches and v -profile | ch19-performance-and-benchmarking
Games and graphics | The real-time loop, from first window to 60 fps
  Build the loop, draw, collide and keep entities | ch24-game-development
  Goroutines, channels and shared state | ch14-concurrency
  Measure: stopwatches and v -profile | ch19-performance-and-benchmarking
  Call C, and let C call you | ch15-c-interop
Compilers and metaprogramming | Generics, comptime and correctness
  Generics | ch10-generics
  Comptime, reflection and the AST | ch12-advanced-features
  What the compiler checks, and what it cannot prove | ch13-formal-verification
  The toolchain: v -check, v clean, v doctor | ch17-tooling
```

## プロジェクト（難易度順）

1. **ワードカウンタ** — ファイルを入力し、表を出力する。ステージ3。
2. **vebとSQLiteによるJSON API** — ルート、永続化、エラー処理。ステージ3。
3. **静的サイトジェネレータ** — Markdownを入力し、HTMLを出力する。その周りにCLIを付ける。この本もその1つ。
4. **チャットサーバー** — goroutine、チャネル、1つのポート。
5. **ベンチマークハーネス** — ストップウォッチ、`v -profile`、そして人に見せられるレポート。ステージ4。

## よくある質問

**Vは本番環境で使われていますか？** Vは1.0前で、言語自体は安定していますが、1.0のフリーズ前には破壊的な変更がまだ起こりますし、標準ライブラリはフリーズ後も壊さずに拡張されます。特定のバージョンに依存するならバージョンを固定し、変更履歴を読む心づもりをしてください。

**Vは実際何が得意ですか？** 小さなバイナリで速いプログラム、読みやすさを保つコード、そしてCを呼ぶこと。プロジェクトがコマンドラインツール、サービス、あるいは既存のCライブラリと対話しなければならない機構の一部なら、Vはそこで最も力を発揮します。

**Vは<何か>に使えますか？** Vで書かれたvebアプリ、ターミナルUI、グラフィックスプログラム、OSのコンポーネントがあります。まだないのは深いパッケージエコシステムです：標準ライブラリは多くをカバーし、VPMは小さいので、本来ならインストールするコードに時間を見積もっておいてください。

**この本はどれくらいかかりますか？** Vのドキュメントは週末で読めるように設計されています。この本はさらに深く、より多くの例とその背景の理由を扱います。すべての章を読み、実行するのは数時間ではなく、数晩の作業です。
