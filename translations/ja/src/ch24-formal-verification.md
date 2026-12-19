# 第24章：形式検証とV

## In this chapter

- [The Idea](ch24-01-the-idea.md)
- [Types and Exhaustiveness](ch24-02-types-and-exhaustiveness.md)
- [Guards and Invariants](ch24-03-guards-and-invariants.md)
- [Designing for Verification](ch24-04-designing-for-verification.md)

## リファレンス

| 欲しいもの | Vが与えるもの |
|---|---|
| enumのすべての値についての性質 | 網羅的な`match` |
| nullクラッシュなし | `?T` |
| 扱われるエラー | `!T` |
| コンパイル時の事前条件 | `$if` + `$compile_error` |
| 実行時の不変条件 | `assert` |
| 静的にチェックされるmove | `-ownership` |
| テスト中に見つかるレース | `-race` |

## 演習

1. 3つの図形のenumへの`match`を書き、4つ目のバリアントを加えてください - コンパイラのエラーを読んでください。
2. `$else`の分岐で`$compile_error`を呼ぶジェネリック関数を書き、`bool`でインスタンス化しようとしてください。
3. 最大値を計算する関数に`assert`を加え、どの入力がそれを壊すか説明してください。

## 次へ

[付録A：キーワード](appendix-a-keywords.md)
