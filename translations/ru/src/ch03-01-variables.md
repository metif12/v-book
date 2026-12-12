# Переменные и изменяемость

В V переменные по умолчанию неизменяемы:

```v
fn main() {
    name := 'V'
    // name = 'Go'  // Error: name is immutable

    mut count := 0
    count = 1  // OK: count is mutable
    count++
    println(count)
}
```
```output
2
```
## Объявление

Используйте `:=` для объявления и инициализации:

```v
x := 42
name := 'V'
is_ready := true
```
## Вывод типов

V выводит типы из инициализатора:

```v
a := 42      // int
b := 3.14    // f64
c := 'hello' // string
d := true    // bool
```
## Явные типы

Вы можете указать типы явно:

```v
a := i64(42)
b := f32(3.14)
c := u8(255)
```
## Далее

[Типы данных](ch03-02-data-types.md)
