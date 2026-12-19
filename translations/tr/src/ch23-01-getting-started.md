# Getting Started

- Birkaç SQL veritabanı için tek sözdizimi - bugün SQLite, MySQL ve Postgres.
- V ile yazılmış, derleyici tarafından kontrol edilen sorgular.
- Parametreli sorgular, böylece kullanıcı girdisi SQL enjekte edemez.
- Tipli struct'lar olarak sonuçlar - elle satır ayrıştırma yok.

## Bağlanma

```v ignore
import db.sqlite

db := sqlite.connect(':memory:')!   // a database in memory
db2 := sqlite.connect('app.db')!    // or a file
```

`:memory:` örnekler ve testler için mükemmeldir: program bitince veritabanı kaybolur. Gerçek bir uygulama bir dosya kullanır.
