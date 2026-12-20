# Kapitel 3: Häufige Konzepte

Dies ist der Kern der Sprache: die Konzepte, die jedes V-Programm verwendet. Jeder Abschnitt ist eine ganze Seite, Sie können das Kapitel also der Reihe nach lesen oder zu einem Thema springen.

## Was Sie lernen werden

- [Variablen und Veränderbarkeit](ch03-01-variables.md) - `:=`, `mut`, Shadowing-Regeln, Konstanten.
- [Datentypen](ch03-02-data-types.md) - Ganzzahlen, Floats, Booleans, Strings, Runes, Konvertierungen.
- [Funktionen](ch03-03-functions.md) - Parameter, Rückgabewerte, Variadics, Funktionen als Werte.
- [Kommentare](ch03-04-comments.md) - Zeilen- und Blockkommentare.
- [Kontrollfluss](ch03-05-control-flow.md) - `if`, `for`, `match`.
- [Variablen und Typen](ch03-06-by-example-variables-and-types.md)
- [Kontrollfluss](ch03-07-by-example-flow-of-control.md)

## Ein Vorgeschmack

Alles in diesem Kapitel erscheint in einem kurzen Programm: eine Funktion, eine Schleife, eine Bedingung und String-Interpolation.

```v
fn classify(n int) string {
    if n < 0 {
        return 'negative'
    }
    if n == 0 {
        return 'zero'
    }
    return 'positive'
}

fn main() {
    for n in [-1, 0, 1] {
        println('${n}: ${classify(n)}')
    }
}
```
```output
-1: negative
0: zero
1: positive
```

## Wie Sie dieses Kapitel lesen

- **Neu in V:** lesen Sie die Seiten der Reihe nach. Hören Sie vor einem Abschnitt *Tiefer gehen* auf, wenn er sich schwer anfühlt, und kommen Sie später zurück.
- **Etwas nachschlagen:** jede Seite endet mit Referenztabellen und einer Fehlertabelle - springen Sie direkt dorthin.
- **Fortgeschritten:** die Abschnitte *Tiefer gehen* behandeln Compilerverhalten, Sonderfälle und Performance.

## Zusammenfassung

Nach diesem Kapitel können Sie kleine V-Programme lesen und schreiben. Das nächste Kapitel erklärt, was mit ihrem Speicher passiert.

## Weiter

[Kapitel 4: Ownership und Speicher](ch04-ownership-and-memory.md)
