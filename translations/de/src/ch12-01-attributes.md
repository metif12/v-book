# Attribute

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
## Attribute, die vom Build abhängen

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

