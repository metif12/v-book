# Getting Started

- 複数のSQLデータベースのための1つの構文 - 現在はSQLite、MySQL、Postgres。
- Vで書かれ、コンパイラにチェックされるクエリ。
- パラメータ化されたクエリ。ユーザーの入力がSQLを注入できません。
- 型付きのstructとしての結果 - 手で行をパースする必要はありません。

## 接続する

```v ignore
import db.sqlite

db := sqlite.connect(':memory:')!   // a database in memory
db2 := sqlite.connect('app.db')!    // or a file
```

`:memory:`は例とテストに最適です：プログラムが終わるとデータベースは消えます。実際のアプリケーションはファイルを使います。
