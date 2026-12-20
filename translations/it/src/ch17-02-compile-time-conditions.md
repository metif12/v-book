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
