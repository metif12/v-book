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
  Tests first: _test.v and assert | ch11-testing
  Ship a command-line tool | ch12-io-project
  Closures, map, filter and sort with a comparator | ch13-functional-features
  Goroutines, channels and shared state | ch14-concurrency
  Routes, JSON, templates, middleware, static files | ch15-veb-web-framework
  Call C, and let C call you | ch16-c-interop
  Store data in SQL with the ORM | ch23-orm
Stage 4 — Go deeper
  Generics and comptime | ch17-advanced-features
  What the compiler checks, and what it cannot prove | ch24-formal-verification
  GC modes, autofree and what a profile says | ch18-memory-management
  Measure: stopwatches and v -profile | ch22-performance-and-benchmarking
  The toolchain: v -check, v clean, v doctor | ch19-tooling
  Cross-compile and ship one binary | ch21-cross-compilation-and-deployment
  A whole application | ch20-final-project
```


## トラックを選ぶ

上のステージはすべてのVプログラムに共通です。次に何を作るかは、Vを何に使いたいかによります。各トラックは本の別々の部分を使います。

| トラック | 必要なもの | この本のどこ |
|-------|---------------|--------------------|
| CLIツール | `os`モジュール、引数、終了コード、テスト | [I/Oプロジェクト](ch12-io-project.md)、[テスト](ch11-testing.md) |
| Webサービス | veb、JSON、SQL | [Veb](ch15-veb-web-framework.md)、[ORM](ch23-orm.md) |
| システム・低レベル | メモリ、unsafe、C相互運用 | [C相互運用](ch16-c-interop.md)、[メモリ管理](ch18-memory-management.md) |
| グラフィックス・ゲーム | `gg`、`sokol`、UIモジュール | [高度な機能](ch17-advanced-features.md) |
| スクリプト・自動化 | `.vsh`、`os.exec`、`os.system` | [ツール](ch19-tooling.md) |
| コンパイラ・メタプログラミング | comptimeの`$for`、`$if`、リフレクション | [高度な機能](ch17-advanced-features.md)、[ジェネリクス](ch10-generics.md) |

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
