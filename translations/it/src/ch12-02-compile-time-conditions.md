# Condizioni in fase di compilazione

`$if` è un `if` che il compilatore valuta e rimuove. Il ramo falso non viene proprio
compilato, quindi può persino contenere codice che esiste solo su
un'altra piattaforma.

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

`debug` è il flag che imposta `v -g`. `custom ?` è un flag tuo: il `?` significa
"è stato passato `-d custom`?", quindi `v -d custom run main.v` ribalta quel ramo. La
stessa forma funziona per i flag integrati - `$if windows`, `$if x64`,
`$if prealloc`, `$if ownership` - e la lista completa è nella sezione di riferimento.
## `$if` nel codice generico

Dentro una funzione generica il parametro di tipo `T` è noto a tempo di compilazione, quindi
`$if T is ...` permette a una funzione di avere un corpo diverso per tipo - nessuna interfaccia,
nessun controllo di tipo a runtime:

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

## Leggere i valori `-d` con `$d`

Un flag `-d` può portare un valore, e `$d('name', default)` lo legge a tempo di
compilazione. Il tipo segue il default:

```v
fn main() {
    level := $d('level', 1)
    println('level = ${level}')
}
```
```output
level = 1
```

`v -d level=3 run main.v` stampa `level = 3`; senza il flag si usa il default.

