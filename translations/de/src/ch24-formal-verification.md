# Kapitel 24: Formale Verifikation und V

## In this chapter

- [The Idea](ch24-01-the-idea.md)
- [Types and Exhaustiveness](ch24-02-types-and-exhaustiveness.md)
- [Guards and Invariants](ch24-03-guards-and-invariants.md)
- [Designing for Verification](ch24-04-designing-for-verification.md)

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

[Anhang A: Schlüsselwörter](appendix-a-keywords.md)
