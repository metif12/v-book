# Глава 3: Общие концепции

Эта глава охватывает общие концепции программирования на V: переменные, типы данных, функции, комментарии и управляющие конструкции.

## Переменные и изменяемость

В V переменные по умолчанию неизменяемы. Используйте `mut`, чтобы сделать их изменяемыми:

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
## Типы данных

В V богатая система типов:

```v
fn main() {
    // Integers
    a := 42        // int
    b := i64(100)  // 64-bit integer
    c := u8(255)   // unsigned 8-bit

    // Floats
    pi := 3.14     // f64
    e := f32(2.71) // 32-bit float

    // Other types
    name := 'V'    // string
    is_ok := true  // bool
    letter := `A`  // rune (single character)

    println('${a} ${b} ${c}')
    println('${pi} ${e}')
    println('${name} ${is_ok} ${letter}')
}
```
```output
42 100 255
3.14 2.71
V true A
```
## Функции

Функции объявляются с помощью `fn`:

```v
fn add(a int, b int) int {
    return a + b
}

fn greet(name string) {
    println('Hello, ${name}!')
}

fn main() {
    result := add(2, 3)
    println(result)
    greet('World')
}
```
```output
5
Hello, World!
```
## Комментарии

```v
// This is a line comment

/* This is a
   block comment */
```
## Управляющие конструкции

### If

```v
fn main() {
    age := 25
    if age >= 18 {
        println('Adult')
    } else {
        println('Minor')
    }
}
```
```output
Adult
```
### Цикл for

```v
fn main() {
    // Loop over an array
    fruits := ['apple', 'banana', 'cherry']
    for fruit in fruits {
        println(fruit)
    }

    // Range loop
    for i in 0 .. 5 {
        println(i)
    }
}
```
```output
apple
banana
cherry
0
1
2
3
4
```
### Match

```v
fn main() {
    color := 'blue'
    match color {
        'red' { println('Red!') }
        'blue' { println('Blue!') }
        else { println('Other color') }
    }
}
```
```output
Blue!
```
## Итоги

В этой главе вы узнали о переменных, типах данных, функциях, комментариях и управляющих конструкциях в V. В следующей главе мы рассмотрим владение и управление памятью.
