# The Idea

Testen zeigt, dass eine Eigenschaft für die Fälle gilt, die Sie ausprobiert haben. Formale Verifikation zeigt, dass sie für **jede** Ausführung gilt, indem sie das Programm als mathematisches Objekt betrachtet. Die üblichen Zutaten sind eine Spezifikation (Vorbedingungen, Nachbedingungen, Invarianten), ein Modell der Semantik des Programms und ein Werkzeug, das beweist, dass die Spezifikation folgt - ein Typechecker, ein Model Checker, ein SMT-Solver oder ein Proof Assistant.

## Wo V steht

V hat **keinen formalen Verifier**: keine `requires`/`ensures`-Verträge, keine Schleifeninvarianten, keine SMT-Integration, keinen Proof Assistant. Was es hat, ist eine Reihe von Prüfungen, die ganze Fehlerklassen zur Kompilierzeit eliminieren - leichte Verifikation, die Sie bekommen, ohne einen Beweis zu schreiben:

| Garantie | Mechanismus |
|---|---|
| Jeder Wert hat einen Typ | Statische Typisierung, keine impliziten Konvertierungen |
| Keine Null-Dereferenzierung | `?T`-Options |
| Fehlschläge werden behandelt | `!T`-Results |
| Geschlossene Mengen werden behandelt | Sum Types und erschöpfendes `match` |
| Keine Verwendung nach dem Move (opt-in) | `-ownership` |
| Typspezifischer Code ist gültig | `$if` mit `$compile_error` |
| Invarianten an Grenzen | `assert` und Tests |
