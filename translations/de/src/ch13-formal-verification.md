# Kapitel 13: Formale Verifikation und V

## In diesem Kapitel

- [Die Idee](ch13-01-the-idea.md)
- [Typen und Vollständigkeit](ch13-02-types-and-exhaustiveness.md)
- [Guards und Invarianten](ch13-03-guards-and-invariants.md)
- [Für Verifikation entwerfen](ch13-04-designing-for-verification.md)

## Referenz

| Sie wollen | V gibt Ihnen |
|---|---|
| Eine Eigenschaft für alle Werte eines Enums | Erschöpfendes `match` |
| Keine Null-Abstürze | `?T` |
| Behandelte Fehler | `!T` |
| Eine Vorbedingung zur Kompilierzeit | `$if` + `$compile_error` |
| Eine Laufzeit-Invariante | `assert` |
| Einen statisch geprüften Move | `-ownership` |
| Ein beim Testen gefundenes Race | `-race` |

## Übungen

1. Schreiben Sie ein `match` über ein Enum mit drei Formen und fügen Sie eine vierte Variante hinzu - lesen Sie den Compilerfehler.
2. Schreiben Sie eine generische Funktion, deren `$else`-Zweig `$compile_error` aufruft, und versuchen Sie, sie mit `bool` zu instanziieren.
3. Fügen Sie einer Funktion, die ein Maximum berechnet, ein `assert` hinzu und erklären Sie, welche Eingabe es brechen würde.

## Weiter

[Kapitel 14: Nebenläufigkeit](ch14-concurrency.md)
