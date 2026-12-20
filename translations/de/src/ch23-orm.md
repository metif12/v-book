# Kapitel 23: ORM und Datenbanken

Die meisten Programme speichern irgendwann etwas: einen Benutzer, eine Bestellung, eine Notiz. Die übliche Antwort ist eine relationale Datenbank, und V bringt ein ORM (Object-Relational Mapping) mit, mit dem Sie Abfragen in V selbst schreiben können.

Das ORM ist in einem **Alpha-Zustand**: Es funktioniert, aber rechnen Sie mit Änderungen.

## In diesem Kapitel

- [Erste Schritte](ch23-01-getting-started.md)
- [Modelle und ein vollständiges Beispiel](ch23-02-models-and-a-complete-example.md)
- [Ergebnisse lesen und Queries](ch23-03-reading-results-and-queries.md)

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
