# Условия времени компиляции

`$if` - это `if`, который компилятор вычисляет и удаляет. Ложная ветвь
вообще не компилируется, поэтому может даже содержать код, существующий только на
другой платформе.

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

`debug` - флаг, который ставит `v -g`. `custom ?` - ваш собственный флаг: `?` означает
«был ли передан `-d custom`?», поэтому `v -d custom run main.v` переключает эту ветвь. Та же
форма работает для встроенных флагов - `$if windows`, `$if x64`,
`$if prealloc`, `$if ownership` - а полный список есть в разделе справочника.
