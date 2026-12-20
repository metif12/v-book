# Kapitel 12: Fortgeschrittene Merkmale

Das meiste von V ist gewöhnlicher Code: Werte, Funktionen, Kontrollfluss. Dieses Kapitel handelt von der Schicht darüber - den Teilen der Sprache, die laufen, während das Programm noch kompiliert wird. Attribute sagen dem Compiler etwas über eine Deklaration, `$if` und `$for` entscheiden, was das Programm enthalten wird, und Operatorüberladung und Reflexion zur Kompilierzeit lassen einen Typ sich selbst beschreiben. Gut eingesetzt entfernen sie Duplikation und kosten zur Laufzeit nichts.


## In diesem Kapitel

- [Attribute](ch12-01-attributes.md)
- [Compile-time-Bedingungen](ch12-02-compile-time-conditions.md)
- [Compile-time-Schleifen](ch12-03-compile-time-loops.md)
- [Operator Overloading](ch12-04-operator-overloading.md)

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| `@[if debug]` an einer Funktion, die einen Wert zurückgibt | Kompilierfehler: only functions that do NOT return values can have `@[if debug]` tags | Über einen Parameter zurückgeben oder `$if` in den Rumpf verschieben |
| `$for x in some_array` | Der Rumpf läuft stillschweigend nie - `$for` ist keine Laufzeitschleife | Für Arrays eine normale `for` verwenden |
| `println('${u.$(field.name)}')` | Parse-Fehler: unexpected token `${`, expecting name | In eine lokale Variable lesen: `value := u.$(field.name)` |
| `>` oder `!=` definieren | Kompilierfehler: they are auto generated from `==` and `<` | Stattdessen `==` und `<` definieren |
| Eine `@[unsafe]`-Funktion außerhalb von `unsafe` aufrufen | Warnung: must be called from an `unsafe` block | Den Aufruf in `unsafe { }` hüllen |
| `$if sizeof(int) == 1` | Kompilierfehler: cannot evaluate the condition at compile time | Ein Laufzeit-`if` verwenden, oder `$compile_error` in einem unterstützten `$if` |

## Referenz

### Attribute

| Attribut | Wirkung |
|---|---|
| `@[deprecated]` | Warnen, wo die Deklaration verwendet wird |
| `@[deprecated: 'reason']` | Dasselbe, mit dem Grund in der Warnung |
| `@[inline]` / `@[noinline]` | Den C-Compiler bitten, eine Funktion zu inlinen (oder nicht) |
| `@[unsafe]` | Eine Funktion als unsicher markieren; Aufrufer werden außerhalb von `unsafe` gewarnt |
| `@[if flag]` | Die Deklaration nur kompilieren, wenn `flag` gilt; Funktionen müssen nichts zurückgeben |
| `@[direct_array_access]` | Den Array-Indizes des Programmierers in der Funktion vertrauen, Bereichsprüfungen überspringen |
| `@[heap]` | Das Struct immer auf dem Heap allokieren (siehe [Kapitel 4](ch04-ownership-and-memory.md)) |
| `@[packed]` | Struct-Felder ohne Auffüllung packen (siehe [Kapitel 4](ch04-ownership-and-memory.md)) |

### Kompilierzeit-Formen

| Form | Bedeutung |
|---|---|
| `$if cond { } $else { }` | Nur den passenden Zweig kompilieren |
| `$if flag ? { }` | Auf ein `-d flag` verzweigen |
| `$if cond { a } $else { b }` | Dasselbe, als Ausdruck |
| `$for field in T.fields` | Über Struct-Felder ausrollen |
| `$for e in T.values` | Über Enum-Werte ausrollen |
| `$for v in T.variants` | Über Sum-Type-Varianten ausrollen |
| `$for m in T.methods` | Über Methoden ausrollen |
| `$for a in T.attributes` | Über Deklarationsattribute ausrollen |
| `$for part in 'a/b'.split('/')` | Über einen Kompilierzeit-String-Split ausrollen |
| `$d('name', default)` | Den Wert von `-d name=value` lesen |
| `$(field.name)` | Auf ein Feld über seinen reflektierten Namen zugreifen |
| `$method(args)` | Eine Methode über ihren reflektierten Namen aufrufen |
| `$embed_file(path)` | Eine Datei zur Kompilierzeit in die Executable einbetten |
| `$compile_error('msg')` / `$compile_warn('msg')` | Die Kompilierung stoppen / warnen |

### `$if`-Bedingungen

| Bedingung | Wahr, wenn |
|---|---|
| `windows`, `linux`, `macos` | Für dieses OS gebaut wird |
| `x64` | Für ein 64-Bit-Ziel gebaut wird |
| `debug` | Mit `-g` gebaut |
| `test` | Von `v test` gebaut |
| `prealloc` | Mit `-prealloc` gebaut |
| `autofree` | Mit `-autofree` gebaut |
| `ownership` | Mit `-ownership` gebaut |
| `gcboehm` | Der Boehm-Collector verwendet wird |
| `vgc` | Vs eigener Collector verwendet wird |
| `myflag ?` | Mit `-d myflag` gebaut |

### Operatoren, die Sie überladen können

| Operator | Methodenform | Hinweise |
|---|---|---|
| `+ - * / %` | `fn (a T) + (b T) T` | Zusammengesetzte Zuweisung wird erzeugt |
| `< ==` | `fn (a T) < (b T) bool` | Erzeugen `> <= >=` und `!=` |
| `[]` | `fn (a T) [] (i int) E` | Index-Lesen |
| `[]=` | `fn (mut a T) []= (i int, v E)` | Index-Schreiben |

## Übungen

1. Schreiben Sie einen `@[deprecated: 'use area2']`-Wrapper um eine Funktion, rufen Sie ihn auf und lesen Sie die Warnung.
2. Schreiben Sie `fn sum[T](values []T) T`, das nur für numerische `T` kompiliert, mit `$if T is int { ... } $else $if T is f64 { ... }`.
3. Fügen Sie eine `validate`-Methode hinzu, die `$for field in Config.fields` verwendet, um leere Strings abzulehnen, und ein `@[json: 'name']`-Attribut an einem Feld, das die Schleife ausgibt.

## Weiter

[Chapter 13: Formal Verification and V](ch13-formal-verification.md)
