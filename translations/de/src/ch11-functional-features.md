# Kapitel 11: Funktionale Merkmale

V ist keine funktionale Sprache, aber es borgt sich die Teile, die Code kürzer machen: Funktionen sind Werte, sie können an andere Funktionen übergeben werden, und sie können Variablen aus dem Gültigkeitsbereich mitführen, in dem sie geschrieben wurden.

## In diesem Kapitel

- [Funktionen als Werte](ch11-01-functions-as-values.md)
- [Closures](ch11-02-closures.md)
- [Array-Methoden und Sortieren](ch11-03-array-methods-and-sorting.md)
- [Funktionstypen](ch11-04-function-types.md)
- [Funktionen und Closures](ch11-05-by-example-functions-and-closures.md)

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| Eine äußere Variable verwenden, ohne sie aufzuführen | Kompilierfehler: must be explicitly listed as inherited variable | `fn [x] () { ... }` schreiben |
| Erwarten, dass eine Erfassung zurückschreibt | Die äußere Variable bleibt unverändert | Den Wert zurückgeben oder einen geteilten Container erfassen |
| `nums.reduce(...)` aufrufen | Unbekannte Funktion | Eine Schleife verwenden |
| Comparator nimmt `int` statt `&int` | Typkonflikt | `fn (a &int, b &int) int` verwenden |

## Referenz

| Form | Bedeutung |
|---|---|
| `fn (int) int` | Ein Funktionstyp |
| `fn (x int) int { ... }` | Eine anonyme Funktion |
| `fn [x, mut y] () { ... }` | Eine Closure mit Erfassungen |
| `arr.map(fn (x T) U { ... })` | Jedes Element transformieren |
| `arr.filter(fn (x T) bool { ... })` | Passende Elemente behalten |
| `arr.any(...)` / `arr.all(...)` | Trifft eines / treffen alle zu |
| `arr.sort_with_compare(fn (a &T, b &T) int)` | Eigene Reihenfolge |

## Übungen

1. Schreiben Sie `fn apply_all(xs []int, f fn (int) int) []int`, das `f` über das Array mappt.
2. Bauen Sie eine Zähler-Closure und erklären Sie, warum sich die äußere Variable nicht ändert.
3. Sortieren Sie ein Array von Strings nach Länge mit `sort_with_compare`.

## Weiter

[Kapitel 12: Fortgeschrittene Merkmale](ch12-advanced-features.md)
