# Compile-time-Bedingungen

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
## `$if` in generischem Code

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

## `-d`-Werte mit `$d` lesen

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

