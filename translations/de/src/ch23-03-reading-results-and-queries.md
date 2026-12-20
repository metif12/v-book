# Ergebnisse lesen und Queries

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
