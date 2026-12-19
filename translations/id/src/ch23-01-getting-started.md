# Getting Started

- Satu sintaks untuk beberapa database SQL - SQLite, MySQL dan Postgres saat ini.
- Query ditulis dalam V, diperiksa kompiler.
- Query terparameterisasi, sehingga input pengguna tidak bisa menyuntikkan SQL.
- Hasil sebagai struct bertipe - tanpa parsing baris manual.

## Menghubungkan

```v ignore
import db.sqlite

db := sqlite.connect(':memory:')!   // a database in memory
db2 := sqlite.connect('app.db')!    // or a file
```

`:memory:` sempurna untuk contoh dan test: database-nya hilang saat program berakhir. Aplikasi sungguhan memakai file.
