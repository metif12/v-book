# Определение структур

Структура группирует связанные значения под одним именем. Это способ V создать новый
тип, несущий данные, и форма, которую принимает большинство данных программы.
Эта страница охватывает само объявление: поля, литералы, значения по умолчанию, синтаксис
обновления и атрибуты, меняющие то, как структура строится или раскладывается.

## Основы

Объявление перечисляет поля как `name type`:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    println(p)
    println('${p.x}, ${p.y}')
}
```
```output
Point{
    x: 1
    y: 2
}
1, 2
```

Литерал может быть и позиционным - значения следуют порядку объявления, - а
пустой литерал заполняет каждое опущенное поле его значением по умолчанию:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    q := Point{3, 4}
    empty := Point{}
    println(p)
    println(q)
    println(empty)
}
```
```output
Point{
    x: 1
    y: 2
}
Point{
    x: 3
    y: 4
}
Point{
    x: 0
    y: 0
}
```

Позиционные литералы компактны, но молча ломаются, когда поле
переставляют или вставляют. Для всего длиннее пары используйте именованные поля.

Поля по умолчанию неизменяемы, даже через `mut`-переменную. Чтобы присвоить
поле, само поле должно быть объявлено под `mut:` (или со строчным
`mut`), а переменная должна быть `mut`:

```v
struct Counter {
mut:
    value int
}

fn main() {
    mut c := Counter{value: 1}
    c.value++
    println(c.value)
}
```
```output
2
```

## Значения по умолчанию

Значение поля по умолчанию пишется в объявлении и применяется всякий раз, когда литерал
не задаёт это поле:

```v
struct Options {
mut:
    verbose bool   = true
    retries int    = 3
    label   string = 'default'
}

fn main() {
    o := Options{}
    println('${o.verbose} ${o.retries} ${o.label}')
    custom := Options{
        retries: 0
        label:   'custom'
    }
    println('${custom.verbose} ${custom.retries} ${custom.label}')
}
```
```output
true 3 default
true 0 custom
```

Без значения по умолчанию поле получает нулевое значение своего типа: `0`, `false`, `''`,
`[]int{}` и так далее. Поэтому `Point{}` компилируется, хотя не называет ни одного
поля.

## Обязательные поля

`@[required]` убирает это удобство: поле должно быть задано в каждом литерале.

```v ignore
struct Request {
    id int @[required]
}

fn main() {
    r := Request{} // error: field `Request.id` must be initialized
}
```

```v
struct Request {
    id int @[required]
}

fn main() {
    r := Request{id: 1}
    println(r)
}
```
```output
Request{
    id: 1
}
```

## Вложенные литералы

Поле, тип которого - другая структура, заполняется другим литералом. Имя
внутреннего поля пишется слева, значение справа:

```v
struct Notes {
    count int
}

struct User {
    name  string
    notes Notes
}

fn main() {
    u := User{
        name:  'Ada'
        notes: Notes{
            count: 12
        }
    }
    println('${u.name} has ${u.notes.count} notes')
}
```
```output
Ada has 12 notes
```

`v fmt` выравнивает имена полей литерала, поэтому в примерах
двоеточия стоят в одном столбце.

## Синтаксис обновления структуры

`...u` копирует каждое поле `u` в новый литерал, затем перечисленные после него поля
переопределяют то, что нужно изменить:

```v
struct User {
    name string
    age  int
}

fn birthday(u User) User {
    return User{
        ...u
        age: u.age + 1
    }
}

fn main() {
    u := User{name: 'Ada', age: 36}
    older := birthday(u)
    println(older)
}
```
```output
User{
    name: 'Ada'
    age: 37
}
```

Это замена V для необязательных аргументов конструктора: исходная структура
поставляет скучные поля, а место вызова называет только то, что меняется.

## Завершающие аргументы-структуры

Структуру, помеченную `@[params]`, можно передать завершающим литералом, опустив его имя и
фигурные скобки:

```v
@[params]
struct ButtonConfig {
    text  string
    width int = 70
}

fn make_button(c ButtonConfig) string {
    return '${c.text}:${c.width}'
}

fn main() {
    println(make_button(text: 'OK', width: 100))
    println(make_button())
}
```
```output
OK:100
:70
```

Без `@[params]` последнему вызову требовалось бы хотя бы одно поле:
`make_button(text: '')`. Так V получает именованные и необязательные аргументы,
не добавляя их в язык.

## Литералы-ссылки и анонимные структуры

`&T{...}` создаёт значение структуры и выдаёт ссылку на него; доступ к полю
выглядит так же:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := &Point{x: 10, y: 20}
    println(p.x)
    println(typeof(p).name)
}
```
```output
10
&Point
```

Структуре не нужно имя, когда она используется один раз, например как
параметр или тип поля:

```v
fn describe(p struct {
    x int
    y int
}) string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := struct {
        x int
        y int
    }{
        x: 3
        y: 4
    }
    println(describe(p))
}
```
```output
(3, 4)
```

Они удобны для одноразовых форм; как только форма переиспользуется, дайте ей
имя.

## Далее

[Методы](ch05-02-methods.md)
