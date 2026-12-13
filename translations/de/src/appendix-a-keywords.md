# Anhang A: Schlüsselwörter

Diese 48 Wörter sind vom V-Compiler reserviert - Sie können sie nicht als Variablen-, Funktions- oder Typnamen verwenden. Alles andere, auch Wörter wie `string` und `map`, ist ein gewöhnlicher Bezeichner oder der Name eines eingebauten Typs.

| Schlüsselwort | Bedeutung |
|---|---|
| `as` | Import-Alias: `import os as system` |
| `asm` | Inline-Assembler |
| `assert` | Eine Bedingung zur Laufzeit prüfen |
| `atomic` | Eine atomare Variable für nebenläufigen Zugriff deklarieren |
| `break` | Eine Schleife oder `match` verlassen |
| `const` | Kompilierzeit-Konstante |
| `continue` | Zur nächsten Schleifeniteration springen |
| `defer` | Ausführen, wenn die Funktion zurückkehrt |
| `dump` | Einen Ausdruck zusammen mit seinem Wert ausgeben (Debugging) |
| `else` | Alternativer Zweig |
| `enum` | Enum-Deklaration |
| `false` | Boolesches falsch |
| `fn` | Funktions- oder Methodendeklaration |
| `for` | Schleife |
| `global` | Die `__global`-Feldsektion / globaler Zugriff |
| `go` | Eine Funktion in einer neuen Goroutine starten |
| `goto` | Zu einem Label springen |
| `if` | Bedingung |
| `import` | Ein Modul in die Datei bringen |
| `in` | Zugehörigkeitstest |
| `interface` | Interface-Deklaration |
| `is` | Typprüfung: `x is Type` |
| `isreftype` | Kompilierzeit-Prüfung `$isreftype(...)` |
| `likely` | Zweighinweis: meist wahr |
| `lock` | Ein `shared`-Objekt zum Schreiben sperren |
| `match` | Pattern Matching |
| `module` | Moduldeklaration |
| `mut` | Veränderung erlauben |
| `nil` | Der Null-Pointer |
| `none` | Der abwesende Option-Wert |
| `offsetof` | Kompilierzeit `__offsetof(Struct, field)` |
| `or` | Einen Option- oder Result-Fehlschlag behandeln |
| `pub` | Aus dem Modul exportieren |
| `return` | Die Funktion verlassen, optional mit einem Wert |
| `rlock` | Ein `shared`-Objekt zum Lesen sperren |
| `select` | Auf mehrere Channel-Operationen warten |
| `shared` | Zwischen Goroutines geteilte Daten |
| `sizeof` | Die Größe eines Typs in Bytes |
| `spawn` | Nebenläufige Arbeit starten (ältere Form; `go` ist aktuell) |
| `static` | Statische Variable - nur in übersetztem oder `unsafe`-Code |
| `struct` | Struct-Deklaration |
| `true` | Boolesches wahr |
| `type` | Typdeklaration oder -alias |
| `typeof` | `typeof(x)` - der Typ eines Werts zur Kompilierzeit |
| `union` | Union-Deklaration |
| `unlikely` | Zweighinweis: selten wahr |
| `unsafe` | Die Sicherheitsprüfungen abwählen |
| `volatile` | Speicher, den Hardware oder anderer Code ändern kann |

## Gruppen, die man kennen sollte

- **Veränderbarkeit und Sichtbarkeit:** `mut`, `pub`, `const`.
- **Kontrollfluss:** `if`, `else`, `for`, `match`, `break`, `continue`, `return`, `goto`, `defer`.
- **Nebenläufigkeit:** `go`, `spawn`, `shared`, `atomic`, `lock`, `rlock`, `select`.
- **Typen:** `struct`, `enum`, `union`, `interface`, `type`, `fn`, `module`, `import`, `pub`.
- **Low-Level-Notausgänge:** `unsafe`, `asm`, `volatile`, `static`, `global`.
- **Kompilierzeit:** `sizeof`, `typeof`, `offsetof`, `isreftype`, `likely`, `unlikely`.

## Keine Schlüsselwörter: die `$`-Formen

Comptime-Konstrukte beginnen mit `$` und sind keine reservierten Wörter: `$if`, `$else`, `$for`, `$d`, `$embed_file`, `$env`, `$tmpl`, `$isreftype`, `$offsetof`. Sie sind in [Kapitel 17: Fortgeschrittene Merkmale](ch17-advanced-features.md) dokumentiert.

## Weiter

[Anhang B: Operatoren](appendix-b-operators.md)
