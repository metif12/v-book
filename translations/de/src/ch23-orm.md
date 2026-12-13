# Kapitel 23: ORM und Datenbanken

Die meisten Programme speichern irgendwann etwas: einen Benutzer, eine Bestellung, eine Notiz. Die übliche Antwort ist eine relationale Datenbank, und V bringt ein ORM (Object-Relational Mapping) mit, mit dem Sie Abfragen in V selbst schreiben können.

Das ORM ist in einem **Alpha-Zustand**: Es funktioniert, aber rechnen Sie mit Änderungen.

## Was das ORM Ihnen gibt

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

## Ein Struct ist eine Tabelle

Jedes Feld ist eine Spalte, und der Struct-Name ist der Tabellenname:

```v
struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}
```

- Ein Feld namens `id` eines Ganzzahltyps muss das erste Feld sein; `@[primary; serial]` macht es zum automatisch hochzählenden Primärschlüssel.
- `?string` wird zu einer Spalte, die `NULL` sein kann.
- `@[table: 'customers']` über dem Struct benennt die Tabelle um (der Standard ist der Struct-Name, groß-/kleinschreibungssensitiv).

## Ein vollständiges Beispiel

```v
import db.sqlite

struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}

db := sqlite.connect(':memory:')!

sql db {
	create table Customer
}!

bob := Customer{
	name: 'Bob'
	nr_orders: 10
	country: 'uk'
}

sql db {
	insert bob into Customer
}!

println('inserted ${bob.name}')

sql db {
	update Customer set nr_orders = nr_orders + 1 where name == 'Bob'
}!

nr := sql db {
	select count from Customer
}!

println('customers: ${nr}')

uk := sql db {
	select from Customer where country == 'uk' && nr_orders > 0 order by id desc limit 10
}!

println('uk customers: ${uk.len}')

for c in uk {
	println('${c.id}: ${c.name}')
}

partial := sql db {
	select id, name from Customer
}!

println(partial)

sql db {
	delete from Customer where name == 'Bob'
}!

after := sql db {
	select from Customer
}!

println('after delete: ${after.len}')
```
```output
inserted Bob
customers: 1
uk customers: 1
1: Bob
[Customer{
    id: 1
    name: 'Bob'
    nr_orders: 0
    country: Option(none)
}]
after delete: 0
```

Jeder `sql db { ... }`-Block ist ein Ausdruck. Fügen Sie `!` hinzu, um einen Datenbankfehler weiterzureichen (oder behandeln Sie ihn mit `or { ... }`).

## Die Ergebnisse lesen

- `select from Customer` gibt `[]Customer` zurück - ein typisiertes Array, das Sie durchlaufen können.
- `select count from Customer` gibt ein `int` zurück.
- `select id, name from Customer` gibt weiterhin `[]Customer` zurück; die nicht ausgewählten Felder behalten ihre Nullwerte.
- Ein optionales Feld wird in `Option(...)` gehüllt ausgegeben - `Option('uk')` für einen gesetzten Wert.

## Abfrage-Referenz

| Anweisung | Beispiel |
|---|---|
| Eine Tabelle erzeugen | `create table Customer` |
| Eine Zeile einfügen | `insert customer into Customer` |
| Aktualisieren | `update Customer set nr_orders = nr_orders + 1 where name == 'Bob'` |
| Löschen | `delete from Customer where name == 'Bob'` |
| Alles auswählen | `select from Customer` |
| Filtern und sortieren | `select from Customer where nr_orders > 0 order by id desc limit 10` |
| Zählen | `select count from Customer` |
| Einige Spalten | `select id, name from Customer` |

Bedingungen verwenden V-Operatoren: `==`, `!=`, `<`, `>`, `&&`, `||`.

## Tiefer gehen

- Das ORM übersetzt Ihren Block zur Kompilierzeit in SQL: Ein Feldname, den es am Struct nicht gibt, ist ein Kompilierfehler, kein Laufzeitfehler.
- Die alte Funktionsaufruf-API (`orm.new_query`, `QueryBuilder`) ist veraltet und wird nach dem 2027-08-17 entfernt; verwenden Sie für neuen Code die `sql db { ... }`-Syntax.
- Die Referenz und die Treiberliste liegen in `vlib/orm/` und `vlib/db/`.

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| `insert Customer{...} into Customer` | Kompilierfehler: ORM insert requires a variable | Das Struct zuerst einer Variable zuweisen |
| Kein `id`-Feld zuerst | Die Tabelle hat keinen Primärschlüssel, den das ORM nutzen kann | Mit `id int @[primary; serial]` beginnen |
| `!` oder `or` vergessen | Kompilierfehler: Die Abfrage gibt ein Result zurück | `!` oder `or { ... }` ergänzen |
| Ein `?string` als `string` behandeln | Es ist ein Option | Mit `or { '' }` entpacken oder matchen |

## Übungen

1. Modellieren Sie ein `Book` mit Titel, Autor und Jahr, fügen Sie zwei ein und wählen Sie die nach 2000 aus.
2. Fügen Sie ein `?string`-Feld hinzu und geben Sie die Zeilen aus, in denen es `none` ist.
3. Aktualisieren Sie eine Zeile und zeigen Sie die Änderung mit einem neuen Select.

## Weiter

[Kapitel 24: Formale Verifikation und V](ch24-formal-verification.md)
