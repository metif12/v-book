# Getting Started

- Eine Syntax für mehrere SQL-Datenbanken - heute SQLite, MySQL und Postgres.
- In V geschriebene Abfragen, vom Compiler geprüft.
- Parametrisierte Abfragen, sodass Benutzereingabe kein SQL einschleusen kann.
- Ergebnisse als typisierte Structs - kein manuelles Zeilen-Parsen.

## Verbinden

```v ignore
import db.sqlite

db := sqlite.connect(':memory:')!   // a database in memory
db2 := sqlite.connect('app.db')!    // or a file
```

`:memory:` ist perfekt für Beispiele und Tests: Die Datenbank verschwindet, wenn das Programm endet. Eine echte Anwendung verwendet eine Datei.
