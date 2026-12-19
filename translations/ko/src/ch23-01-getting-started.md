# Getting Started

- 여러 SQL 데이터베이스를 위한 하나의 문법 - 현재 SQLite, MySQL, Postgres.
- V로 작성되고 컴파일러가 검사하는 쿼리.
- 매개변수화된 쿼리, 그래서 사용자 입력이 SQL을 주입할 수 없습니다.
- 타입 있는 struct로 된 결과 - 수동 행 파싱이 없습니다.

## 연결하기

```v ignore
import db.sqlite

db := sqlite.connect(':memory:')!   // a database in memory
db2 := sqlite.connect('app.db')!    // or a file
```

`:memory:`는 예제와 테스트에 완벽합니다: 프로그램이 끝나면 데이터베이스도 사라집니다. 실제 애플리케이션은 파일을 씁니다.
