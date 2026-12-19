# 概要

[まえがき](preface.md)

[はじめに](ch00-introduction.md)

[Vの哲学と目標](v-philosophy.md)

[Vロードマップ](roadmap.md)

# 第I部：はじめに

- [第1章：はじめに](ch01-getting-started.md)
  - [インストール](ch01-01-installation.md)
  - [Hello, World!](ch01-02-hello-world.md)
  - [Hello, V!](ch01-03-hello-v.md)
- [第2章：プロジェクトの構築](ch02-building-a-project.md)
  - [プロジェクト構造](ch02-01-project-structure.md)
  - [v.mod](ch02-02-vmod.md)
  - [v fmtによるフォーマット](ch02-03-formatting.md)
  - [v testによるテスト](ch02-04-testing.md)

# 第II部：一般的なプログラミング概念

- [第3章：共通概念](ch03-common-concepts.md)
  - [変数と可変性](ch03-01-variables.md)
  - [データ型](ch03-02-data-types.md)
  - [関数](ch03-03-functions.md)
  - [コメント](ch03-04-comments.md)
  - [制御フロー](ch03-05-control-flow.md)
- [第4章：所有権とメモリ](ch04-ownership-and-memory.md)
  - [スタックとヒープ](ch04-01-stack-and-heap.md)
  - [ガベージコレクション](ch04-02-garbage-collection.md)
  - [Autofree](ch04-03-autofree.md)
  - [参照](ch04-04-references.md)
- [第5章：struct](ch05-structs.md)
  - [structの定義](ch05-01-defining-structs.md)
  - [メソッド](ch05-02-methods.md)
  - [埋め込みstruct](ch05-03-embedded-structs.md)
  - [アクセス修飾子](ch05-04-access-modifiers.md)
  - [Interfaces](ch05-05-interfaces.md)
- [第6章：enumとsum型](ch06-enums-and-sum-types.md)
  - [enum](ch06-01-enums.md)
  - [sum型](ch06-02-sum-types.md)
  - [パターンマッチング](ch06-03-pattern-matching.md)
- [第7章：モジュールとパッケージ](ch07-modules-and-packages.md)
  - [モジュールシステム](ch07-01-module-system.md)
  - [可視性](ch07-02-visibility.md)
  - [VPM](ch07-03-vpm.md)
- [第8章：コレクション](ch08-collections.md)
  - [配列](ch08-01-arrays.md)
  - [マップ](ch08-02-maps.md)
  - [文字列](ch08-03-strings.md)
- [第9章：エラー処理](ch09-error-handling.md)
  - [Option型](ch09-01-option-type.md)
  - [Result型](ch09-02-result-type.md)
  - [カスタムエラー](ch09-03-custom-errors.md)

# 第III部：中級V

- [第10章：ジェネリクス](ch10-generics.md)
- [第11章：テスト](ch11-testing.md)
- [第12章：I/Oプロジェクト：CLIツールの構築](ch12-io-project.md)
- [第13章：関数型機能](ch13-functional-features.md)
- [第14章：並行性](ch14-concurrency.md)
- [第15章：Veb Webフレームワーク](ch15-veb-web-framework.md)
- [第16章：C相互運用](ch16-c-interop.md)
- [第17章：高度な機能](ch17-advanced-features.md)
- [第18章：メモリ管理の詳細](ch18-memory-management.md)
- [第19章：ツール](ch19-tooling.md)
- [第20章：最終プロジェクト：Webアプリケーション](ch20-final-project.md)
- [第21章：クロスコンパイルとデプロイ](ch21-cross-compilation-and-deployment.md)
- [第22章：パフォーマンスとベンチマーク](ch22-performance-and-benchmarking.md)
- [第23章：ORMとデータベース](ch23-orm.md)
- [第24章：形式検証とV](ch24-formal-verification.md)
- [Chapter 25: Games and Graphics](ch25-game-development.md)
- [Chapter 26: JSON and Data Formats](ch26-json-and-data-formats.md)

# 第IV部：例で学ぶV

- [Hello World](by-example-01-hello-world.md)
- [変数と型](by-example-02-variables-and-types.md)
- [制御フロー](by-example-03-flow-of-control.md)
- [関数とクロージャ](by-example-04-functions-and-closures.md)
- [struct、enum、match](by-example-05-structs-and-enums.md)
- [コレクション](by-example-06-collections.md)
- [エラー：OptionとResult](by-example-07-errors.md)
- [ジェネリクスとコンパイル時](by-example-08-generics-and-comptime.md)
- [並行性](by-example-09-concurrency.md)

# 付録

- [付録A：キーワード](appendix-a-keywords.md)
- [付録B：演算子](appendix-b-operators.md)
- [付録C：V構文リファレンス](appendix-c-syntax-reference.md)
- [付録D：標準ライブラリ概要](appendix-d-stdlib-overview.md)
- [付録E：VとCの相互運用リファレンス](appendix-e-c-interop-reference.md)
- [付録F：翻訳](appendix-f-translations.md)
- [付録G：Vの作られ方](appendix-g-how-v-is-made.md)
- [付録H：演習](appendix-h-exercises.md)
- [付録I：Vの歴史](appendix-i-history.md)
- [付録J：この本の作られ方](appendix-j-how-this-book-is-made.md)
- [Appendix K: Contributing to V](appendix-k-contributing-to-v.md)
