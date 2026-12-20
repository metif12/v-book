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
