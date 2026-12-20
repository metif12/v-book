# Conditions à la compilation

`$if` est un `if` que le compilateur évalue et retire. La branche fausse n'est pas compilée du tout, donc elle peut même contenir du code qui n'existe que sur une autre plateforme.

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

`debug` est le drapeau posé par `v -g`. `custom ?` est un drapeau à vous : le `?` signifie « `-d custom` a-t-il été passé ? », donc `v -d custom run main.v` bascule cette branche. La même forme fonctionne pour les drapeaux intégrés - `$if windows`, `$if x64`, `$if prealloc`, `$if ownership` - et la liste complète est dans la section de référence.
