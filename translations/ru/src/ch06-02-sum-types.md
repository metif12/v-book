# Суммирующие типы

Суммирующий тип - это тип, который содержит ровно один из фиксированного набора других типов. Это
ответ V на «это значение либо круг, либо прямоугольник» без
обращения к интерфейсу или нетипизированному блобу: компилятор знает каждый
возможный вариант, и `match` может обработать каждый с правильными полями.

## Основы

Объявите суммирующий тип через `type Name = A | B | C`:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn area(s Shape) f64 {
    return match s {
        Circle { 3.14 * s.radius * s.radius }
        Rectangle { s.width * s.height }
    }
}

fn main() {
    c := Circle{radius: 5.0}
    r := Rectangle{width: 10.0, height: 20.0}
    println(area(c))
    println(area(r))
}
```
```output
78.5
200.0
```

Передача `Circle` туда, где ожидается `Shape`, преобразуется неявно. Внутри ветви
`Circle` компилятор сужает `s` до `Circle`, поэтому `s.radius` законен.
Преобразование может быть и явным: `Shape(c)`.

## `is` и `as`

`is` проверяет вариант, а внутри `if` сужает тип:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn describe(s Shape) string {
    if s is Circle {
        return 'circle with radius ${s.radius}'
    }
    return 'rectangle'
}

fn main() {
    println(describe(Circle{radius: 2.0}))
    println(describe(Rectangle{width: 1.0, height: 2.0}))
}
```
```output
circle with radius 2.0
rectangle
```

`as` преобразует значение суммы в вариант, когда вы уже знаете, который это:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn main() {
    s := Shape(Circle{radius: 2.0})
    if s is Circle {
        c := s as Circle
        println(c.radius)
    }
}
```
```output
2.0
```

Приведение `as` к неверному варианту - паника во время выполнения, а не ошибка компиляции.
Паника выглядит как `as cast: cannot cast main.Rectangle to main.Circle`. Предпочитайте
`match` или проверку `is`.

## Несколько вариантов в одной ветви

Ветвь может перечислять больше одного типа, когда они обрабатываются одинаково:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn kind(s Shape) string {
    return match s {
        Circle, Rectangle { 'shape' }
    }
}

fn main() {
    println(kind(Circle{radius: 1.0}))
    println(kind(Rectangle{width: 1.0, height: 2.0}))
}
```
```output
shape
shape
```

Ветвь не сужается до одного варианта, поэтому внутри неё нельзя читать
поля конкретного варианта.

## Методы суммирующего типа

Методы прикрепляются к суммирующему типу, как и к любому другому, и каждый сопоставляет
`self`:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn (s Shape) area() f64 {
    return match s {
        Circle { 3.14 * s.radius * s.radius }
        Rectangle { s.width * s.height }
    }
}

fn (s Shape) str() string {
    return match s {
        Circle { 'circle(${s.radius})' }
        Rectangle { 'rect(${s.width}x${s.height})' }
    }
}

fn main() {
    shapes := [Shape(Circle{radius: 1.0}), Shape(Rectangle{width: 2.0, height: 3.0})]
    for s in shapes {
        println('${s} area=${s.area()}')
    }
}
```
```output
circle(1.0) area=3.14
rect(2.0x3.0) area=6.0
```

## Примитивы и массивы как варианты

Варианты не обязаны быть структурами - подходит любой тип, включая примитивы,
массивы и ссылки:

```v
type Value = int | string | []int

fn show(v Value) string {
    return match v {
        int { 'int ${v}' }
        string { 'string ${v}' }
        []int { 'ints ${v}' }
    }
}

fn main() {
    println(show(1))
    println(show('hi'))
    println(show([1, 2]))
}
```
```output
int 1
string hi
ints [1, 2]
```

## Глубже

### Matches должны быть полными

Каждый вариант суммирующего типа должен появляться в `match`, иначе компилятор его отвергнет:

```v ignore
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width f64
}

fn area(s Shape) f64 {
    return match s {
        Circle { s.radius } // error: match must be exhaustive (add `Rectangle` or `else`)
    }
}
```

Когда покрыты все варианты, добавление `else` само по себе ошибка: компилятор
говорит, что match полный и `else` не нужен. Используйте `else`, только пока
какой-то вариант действительно не обработан.

### Равенство и печать

Значения сумм сравниваются через `==` и `!=`, когда сравнимы их полезные нагрузки, и печатаются как
суммирующий тип, оборачивающий вариант:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn main() {
    a := Shape(Circle{radius: 1.0})
    b := Shape(Circle{radius: 1.0})
    c := Shape(Rectangle{width: 1.0, height: 2.0})
    println(a == b)
    println(a == c)
    println(a)
}
```
```output
true
false
Shape(Circle{
    radius: 1.0
})
```

### Объявление `type` с одним типом - это отдельный тип

`type One = Circle` - не псевдоним: это новый именованный тип, единственный вариант
которого - `Circle`, и он печатается как `One(Circle{...})`.

### Суммирующие типы могут содержать ссылки

Вариант может быть ссылкой, что не даёт рекурсивной структуре копировать
своих детей:

```v
type Node = &Leaf | &Branch

struct Leaf {
    value int
}

struct Branch {
    left  int
    right int
}

fn main() {
    l := &Leaf{value: 1}
    n := Node(l)
    println(n is &Leaf)
    println(match n {
        &Leaf { n.value }
        &Branch { n.left + n.right }
    })
}
```
```output
true
1
```

## Частые ошибки

| Ошибка | Что происходит | Исправление |
|---|---|---|
| Пропущен вариант в `match` | `` match must be exhaustive `` | Добавьте ветвь или `else` |
| `else`, когда все варианты покрыты | `` match expression is exhaustive, `else` is unnecessary `` | Уберите `else` |
| `s.radius` без сужения | `` field `radius` does not exist ... in these sumtype `Shape` variants `` | Используйте ветвь `Circle` или `if s is Circle` |
| `s as Circle` для `Rectangle` | Паника во время выполнения: `as cast: cannot cast ...` | Сначала проверьте через `is` или используйте `match` |
| Добавление `none` как варианта | `` named sum type cannot have none as its variant `` | Используйте `?Shape` для необязательного суммирующего типа |
| Ожидание динамической диспетчеризации интерфейса | Суммирующий тип - закрытый набор конкретных типов | Для открытого полиморфизма используйте интерфейс |

## Справочник

| Форма | Значение |
|---|---|
| `type S = A ...` | Объявить суммирующий тип; варианты разделяются через `|` |
| `S(a)` | Преобразовать вариант в суммирующий тип |
| `match s { A { ... } B { ... } }` | Обработать каждый вариант с сужением |
| `s is A` | Проверить вариант; сужает внутри `if` |
| `s as A` | Преобразовать в вариант; паникует при ошибке |

## Упражнения

1. Определите `type Expr = int | string`, затем напишите `describe(e Expr) string` с `match`.
2. Добавьте вариант `Square` к `Shape` и метод `perimeter()`, обрабатывающий каждый вариант.
3. Вызовите `as` на неверном варианте один раз, прочитайте панику, затем перепишите через `is`.

## Далее

[Сопоставление с образцом](ch06-03-pattern-matching.md)
