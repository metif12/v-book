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
## `$if` в дженерик-коде

Внутри дженерик-функции параметр типа `T` известен во время компиляции, поэтому
`$if T is ...` позволяет одной функции иметь разное тело для каждого типа - без интерфейса
и без проверки типа во время выполнения:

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

## Чтение значений `-d` через `$d`

Флаг `-d` может нести значение, и `$d('name', default)` читает его во время компиляции. Тип
следует за значением по умолчанию:

```v
fn main() {
    level := $d('level', 1)
    println('level = ${level}')
}
```
```output
level = 1
```

`v -d level=3 run main.v` печатает `level = 3`; без флага используется значение
по умолчанию.

