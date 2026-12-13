# Kapitel 17: Fortgeschrittene Merkmale

Das meiste von V ist gewöhnlicher Code: Werte, Funktionen, Kontrollfluss. Dieses Kapitel handelt von der Schicht darüber - den Teilen der Sprache, die laufen, während das Programm noch kompiliert wird. Attribute sagen dem Compiler etwas über eine Deklaration, `$if` und `$for` entscheiden, was das Programm enthalten wird, und Operatorüberladung und Reflexion zur Kompilierzeit lassen einen Typ sich selbst beschreiben. Gut eingesetzt entfernen sie Duplikation und kosten zur Laufzeit nichts.

## Die Grundlagen

### Attribute

Ein Attribut ist eine Compileranweisung, geschrieben in `@[...]` direkt vor einer Deklaration. Es gilt nur für diese Deklaration, und mehrere lassen sich mit `;` kombinieren.

`@[deprecated]` markiert ein Element als alt. Der Compiler warnt überall, wo es noch verwendet wird, und ein Argument ergänzt den Grund:

```v
@[deprecated]
fn old_add(a int, b int) int {
    return a + b
}

@[deprecated: 'Use old_multiply instead']
fn old_multiply(a int, b int) int {
    return a * b
}

fn main() {
    println(old_add(1, 2))
    println(old_multiply(3, 4))
}
```
```output
3
12
```

Die Warnungen sind Kompilierzeit-Meldungen auf stderr - das Programm läuft trotzdem.

`@[inline]` bittet den C-Compiler, eine kleine Funktion an ihren Aufrufstellen einzufügen, was den Aufrufaufwand auf Kosten einer größeren Binary entfernt:

```v
@[inline]
fn square(x int) int {
    return x * x
}

fn main() {
    println(square(5))
}
```
```output
25
```

`@[unsafe]` markiert eine Funktion als eine, die gefährliche Dinge tut. Aufrufer werden gewarnt, sofern sie sie nicht innerhalb eines `unsafe`-Blocks aufrufen:

```v
@[unsafe]
fn read_pointer(ptr voidptr) int {
    return unsafe { *(&int(ptr)) }
}

fn main() {
    x := 42
    println(unsafe { read_pointer(&x) })
}
```
```output
42
```

### Kompilierzeit-Bedingungen: `$if`

`$if` ist ein `if`, das der Compiler auswertet und entfernt. Der Zweig, der falsch ist, wird gar nicht kompiliert, er darf also sogar Code enthalten, den es nur auf einer anderen Plattform gibt.

```v
fn main() {
    $if debug {
        println('debug build')
    } $else {
        println('release build')
    }
    $if custom ? {
        println('custom flag set')
    } $else {
        println('no custom flag')
    }
}
```
```output
release build
no custom flag
```

`debug` ist das Flag, das `v -g` setzt. `custom ?` ist ein eigenes Flag: Das `?` bedeutet „wurde `-d custom` übergeben?", `v -d custom run main.v` kippt diesen Zweig also um. Dieselbe Form funktioniert für die eingebauten Flags - `$if windows`, `$if x64`, `$if prealloc`, `$if ownership` - und die vollständige Liste steht im Referenzabschnitt.

### Kompilierzeit-Schleifen: `$for`

`$for` rollt seinen Rumpf einmal pro Element einer Quelle aus, die der Compiler kennt. Zwei Alltagsquellen sind die Segmente eines Kompilierzeit-Strings und die Werte eines Enums:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    $for segment in 'users/:id/posts'.split('/') {
        $if !segment.starts_with(':') {
            println(segment)
        }
    }
    $for c in Color.values {
        println(c.name)
    }
}
```
```output
users
posts
red
green
blue
```

Jede Iteration ist generierter Code: `segment` ist ein String-Literal in seinem eigenen Gültigkeitsbereich, und das `$if` wird für jedes einzeln entschieden.

## Tiefer gehen

### `$if` in generischem Code

Innerhalb einer generischen Funktion ist der Typparameter `T` zur Kompilierzeit bekannt, `$if T is ...` lässt also eine Funktion pro Typ einen anderen Rumpf haben - kein Interface, keine Laufzeit-Typprüfung:

```v
fn describe[T](value T) string {
    $if T is int {
        return 'int: ${value}'
    } $else $if T is string {
        return 'string: ${value}'
    } $else {
        return 'other: ${value}'
    }
}

fn main() {
    println(describe(42))
    println(describe('hi'))
    println(describe(1.5))
}
```
```output
int: 42
string: hi
other: 1.5
```

### `-d`-Werte mit `$d` lesen

Ein `-d`-Flag kann einen Wert tragen, und `$d('name', default)` liest ihn zur Kompilierzeit. Der Typ folgt dem Standardwert:

```v
fn main() {
    level := $d('level', 1)
    println('level = ${level}')
}
```
```output
level = 1
```

`v -d level=3 run main.v` gibt `level = 3` aus; ohne das Flag wird der Standardwert verwendet.

### Attribute, die vom Build abhängen

`@[if condition]` kompiliert eine Deklaration nur, wenn die Bedingung gilt, so existiert ein Debug-Helfer in Debug-Builds und verschwindet in Release-Builds:

```v
@[if debug]
fn log_debug(msg string) {
    println('debug: ${msg}')
}

fn main() {
    $if debug {
        log_debug('starting')
    }
    println('done')
}
```
```output
done
```

Nur Funktionen, die nichts zurückgeben, dürfen `@[if]` tragen, weil ein Aufrufer keinen Wert verwenden kann, der vielleicht nicht existiert.

### Reflexion zur Kompilierzeit

Jedes Struct trägt Metadaten, die der Compiler lesen kann: die Namen und Typen seiner Felder und die darauf geschriebenen Attribute. `$for field in T.fields` läuft über diese Metadaten, und `$if field.typ is ...` engt sie ein.

```v
struct User {
    id    int    @[json: 'userId'; required]
    name  string
    email string
}

fn main() {
    u := User{id: 1, name: 'Alice', email: 'alice@example.com'}
    $for field in User.fields {
        $if field.typ is string {
            value := u.$(field.name)
            println('${field.name} = ${value}')
        }
        for attr in field.attrs {
            println('  ${field.name} attr: ${attr}')
        }
    }
}
```
```output
id attr: json: 'userId'
  id attr: required
name = Alice
email = alice@example.com
```

`u.$(field.name)` ist Feldzugriff über einen Kompilierzeit-Namen. Es funktioniert nur außerhalb von String-Interpolation - weisen Sie es zuerst einer lokalen Variablen zu.

Dieselbe Maschinerie schreibt Validierungscode einmal für jedes Feld:

```v
struct Config {
    host    string
    port    int
    timeout f64
}

fn validate_config(c Config) ! {
    $for field in Config.fields {
        $if field.typ is string {
            if c.$(field.name).len == 0 {
                return error('${field.name} must not be empty')
            }
        } $else $if field.typ is int {
            if c.$(field.name) <= 0 {
                return error('${field.name} must be positive')
            }
        }
    }
}

fn main() {
    cfg := Config{
        host: 'localhost'
        port: 8080
        timeout: 30.0
    }
    validate_config(cfg) or {
        println('Config invalid: ${err}')
        return
    }
    println('Config is valid')
}
```
```output
Config is valid
```

Die Schleife verschwindet zur Kompilierzeit: Das fertige Programm enthält die Prüfungen für die drei Felder ausgerollt, und nichts, das zur Laufzeit Metadaten ansieht.

Sum Types legen ihre Varianten genauso offen:

```v
type Value = int | string

fn main() {
    $for v in Value.variants {
        $if v.typ is int {
            println('int variant')
        } $else {
            println('string variant')
        }
    }
}
```
```output
int variant
string variant
```

Auch Methoden lassen sich reflektieren. `$method()` ruft die Methode auf, die die Schleife gerade betrachtet:

```v
struct Calc {}

fn (c Calc) double(n int) int {
    return n * 2
}

fn (c Calc) triple(n int) int {
    return n * 3
}

fn main() {
    c := Calc{}
    $for m in Calc.methods {
        $if m.return_type is int {
            result := c.$method(5)
            println('${m.name}: ${result}')
        }
    }
}
```
```output
double: 10
triple: 15
```

### Operatorüberladung

V ist bei Operatorüberladung bewusst konservativ, erlaubt sie aber für eine kurze Liste von Operatoren auf benutzerdefinierten Typen. Ein Operator ist eine Methode, deren Name der Operator ist:

```v
struct Vec2 {
    x int
    y int
}

fn (a Vec2) + (b Vec2) Vec2 {
    return Vec2{x: a.x + b.x, y: a.y + b.y}
}

fn (a Vec2) - (b Vec2) Vec2 {
    return Vec2{x: a.x - b.x, y: a.y - b.y}
}

fn (a Vec2) * (b Vec2) Vec2 {
    return Vec2{x: a.x * b.x, y: a.y * b.y}
}

fn (a Vec2) str() string {
    return '(${a.x}, ${a.y})'
}

fn main() {
    a := Vec2{x: 10, y: 20}
    b := Vec2{x: 2, y: 4}
    println(a + b)
    println(a - b)
    println(a * b)
    mut c := a
    c += b
    println(c)
}
```
```output
(12, 24)
(8, 16)
(20, 80)
(12, 24)
```

`+` zu definieren erzeugt auch `+=`, und `==` und `<` zu definieren erzeugt `!=`, `>`, `<=` und `>=` - deshalb können diese vier nicht selbst geschrieben werden:

```v
struct Version {
    major int
    minor int
}

fn (a Version) == (b Version) bool {
    return a.major == b.major && a.minor == b.minor
}

fn (a Version) < (b Version) bool {
    if a.major != b.major {
        return a.major < b.major
    }
    return a.minor < b.minor
}

fn main() {
    a := Version{major: 1, minor: 2}
    b := Version{major: 2, minor: 0}
    println(a == b)
    println(a != b)
    println(a < b)
    println(a > b)
    println(a <= b)
    println(a >= b)
}
```
```output
false
true
true
false
true
false
```

Indizierung wird mit `[]` überladen, und Zuweisung über einen Index mit `[]=`:

```v
struct Grid {
mut:
    data [][]int
}

fn (g Grid) [] (row int) []int {
    return g.data[row]
}

fn (mut g Grid) []= (row int, value []int) {
    g.data[row] = value
}

fn main() {
    mut g := Grid{
        data: [[1, 2, 3], [4, 5, 6]]
    }
    println(g[1])
    g[0] = [7, 8, 9]
    println(g[0])
}
```
```output
[4, 5, 6]
[7, 8, 9]
```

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
| `@[heap]` | Das Struct immer auf dem Heap allokieren (siehe [Kapitel 18](ch18-memory-management.md)) |
| `@[packed]` | Struct-Felder ohne Auffüllung packen (siehe [Kapitel 18](ch18-memory-management.md)) |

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

[Kapitel 18: Speicherverwaltung](ch18-memory-management.md)
