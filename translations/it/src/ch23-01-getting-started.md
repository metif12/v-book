# Getting Started

- Una sintassi per diversi database SQL - SQLite, MySQL e Postgres oggi.
- Query scritte in V, controllate dal compilatore.
- Query parametrizzate, così l'input utente non può iniettare SQL.
- Risultati come struct tipizzate - nessun parsing manuale delle righe.

## Connessione

```v ignore
import db.sqlite

db := sqlite.connect(':memory:')!   // a database in memory
db2 := sqlite.connect('app.db')!    // or a file
```

`:memory:` è perfetto per esempi e test: il database sparisce quando il
programma finisce. Una vera applicazione usa un file.
