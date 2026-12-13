# Встроенные структуры

Встраивание кладёт одну структуру внутрь другой без имени поля. Поля и методы внутренней
структуры продвигаются наружу - так V выражает отношения «имеет»
без наследования: `Circle` имеет `Point` и радиус и может использовать поля точки
напрямую.

## Встраивание значения

Напишите имя типа отдельной строкой внутри внешней структуры:

```v
struct Name {
    first string
    last  string
}

struct Person {
    Name
    age int
}

fn main() {
    p := Person{
        Name: Name{
            first: 'Ada'
            last:  'Lovelace'
        }
        age:   36
    }
    // Promoted fields: they are read as if they were declared on Person.
    println('${p.first} ${p.last}, ${p.age}')
    println(p.Name.first)
}
```
```output
Ada Lovelace, 36
Ada
```

Встроенное поле сохраняет имя своего типа, поэтому `p.Name.first` всегда доступен
как явная форма. Продвижение - то, что позволяет писать `p.first`.

## Инициализация продвинутых полей

Литерал может задавать продвинутые имена напрямую, вместо того чтобы вручную строить внутреннюю
структуру:

```v
struct Name {
    first string
    last  string
}

struct Person {
    Name
    age int
}

fn main() {
    p := Person{
        first: 'Ada'
        last:  'Lovelace'
        age:   36
    }
    println(p)
}
```
```output
Person{
    Name: Name{
        first: 'Ada'
        last: 'Lovelace'
    }
    age: 36
}
```

Оба стиля допустимы; явная форма `Name: Name{...}` яснее, когда
несколько встроенных структур делят имена полей.

## Встраивание ради методов

Обычная причина встраивать - продвижение методов. Небольшой переиспользуемый тип приносит
с собой своё поведение:

```v
struct Timestamp {
    created_at i64
}

fn (t Timestamp) age_seconds(now i64) i64 {
    return now - t.created_at
}

struct Note {
    Timestamp
    text string
}

fn main() {
    note := Note{
        Timestamp: Timestamp{
            created_at: 100
        }
        text:       'buy milk'
    }
    println(note.age_seconds(160))
    println(note.text)
}
```
```output
60
buy milk
```

У `Note` есть собственный `text` и `age_seconds` от `Timestamp`, без
объявления чего-либо.

## Разрешение конфликта имён

Когда два встроенных типа предоставляют одно и то же имя, ссылка неоднозначна и
компилятор её отвергает:

```v ignore
struct Alpha {
    value string = 'from Alpha'
}

struct Beta {
    value string = 'from Beta'
}

struct Outer {
    Alpha
    Beta
}

fn main() {
    o := Outer{}
    println(o.value) // error: ambiguous field `value`
}
```

Исправление - быть явным в месте использования:

```v
struct Alpha {
    value string = 'from Alpha'
}

struct Beta {
    value string = 'from Beta'
}

struct Outer {
    Alpha
    Beta
}

fn main() {
    o := Outer{}
    println(o.Alpha.value)
    println(o.Beta.value)
}
```
```output
from Alpha
from Beta
```

Поле, объявленное на самой внешней структуре, побеждает единственное встроенное поле
с тем же именем:

```v
struct Base {
    value string = 'base'
}

struct Outer {
    Base
    value string = 'outer'
}

fn main() {
    o := Outer{}
    println(o.value)
    println(o.Base.value)
}
```
```output
outer
base
```

## Глубже

### Внешний метод перекрывает продвинутый

Если внешний тип объявляет метод с тем же именем, что и метод встроенного типа,
при прямых вызовах побеждает внешний. Встроенный метод остаётся
достижимым через имя поля:

```v
struct Base {
mut:
    n int
}

fn (mut b Base) bump() {
    b.n++
}

fn (b Base) describe() string {
    return 'Base(${b.n})'
}

struct Child {
    Base
    name string
}

fn (c Child) describe() string {
    return 'Child ${c.name} / ${c.Base.describe()}'
}

fn main() {
    mut c := Child{
        Base: Base{n: 1}
        name: 'x'
    }
    c.bump()
    println(c.n)
    println(c.describe())
    println(c.Base.describe())
}
```
```output
2
Child x / Base(2)
Base(2)
```

`c.bump()` - продвинутый метод, `c.describe()` - метод `Child`, а
`c.Base.describe()` - встроенный.

### Между модулями продвигаются экспортируемые члены

Встраивание `pub`-структуры из другого модуля продвигает её `pub`-поля и
`pub`-методы, поэтому внешний тип может использовать их как свои:

```v ignore
// in module geo
pub struct Name {
pub:
    first string
}

pub fn (n Name) full() string {
    return n.first
}

// in main
import geo

struct Person {
    geo.Name
    age int
}

fn main() {
    p := Person{
        Name: geo.Name{first: 'Ada'}
        age:  36
    }
    println(p.first)    // promoted pub field
    println(p.full())   // promoted pub method
}
```

### Встраивание - не наследование

Встроенная структура - это значение внутри структуры, а не базовый класс. Виртуальной
диспетчеризации нет: вызов метода у встроенного значения выполняет собственный
метод этого значения. И `Note` нельзя передать туда, где ожидается `Timestamp` - передайте
`note.Timestamp`:

```v
struct Timestamp {
    created_at i64
}

fn age(t Timestamp, now i64) i64 {
    return now - t.created_at
}

struct Note {
    Timestamp
    text string
}

fn main() {
    note := Note{
        Timestamp: Timestamp{
            created_at: 100
        }
        text:       'buy milk'
    }
    println(age(note.Timestamp, 160))
}
```
```output
60
```

Если нужен полиморфизм - одна функция, принимающая несколько типов - используйте
интерфейс или суммирующий тип; см.
[Главу 6](ch06-enums-and-sum-types.md).

## Частые ошибки

| Ошибка | Что происходит | Исправление |
|---|---|---|
| `o.value` при двух встроенных полях `value` | `` ambiguous field `value` `` | Уточните: `o.Alpha.value` |
| Ожидание, что продвинутые поля делают тип подтипом | `Note` не является `Timestamp` | Передайте `note.Timestamp` |
| Забыта инициализация встроенной структуры | Она получает нулевое значение | Задайте `Name: Name{...}` или продвинутые поля |
| Предположение, что внешний метод перекрыт виртуально | Внешний метод просто побеждает по имени | Для внутреннего вызовите `c.Base.describe()` |

## Справочник

| Форма | Значение |
|---|---|
| `struct Outer { Inner }` | Встроить `Inner` как значение |
| `Outer{Inner: Inner{...}}` | Инициализировать встроенное значение явно |
| `Outer{field: ...}` | Инициализировать продвинутые поля напрямую |
| `o.field` | Доступ к продвинутому полю |
| `o.Inner.field` | Явный доступ к полю |
| `o.method()` | Вызов продвинутого или перекрытого метода |
| `o.Inner.method()` | Явно вызвать метод встроенного типа |

## Упражнения

1. Встройте `Rect` в `Frame` и покажите продвинутый метод у `Frame`.
2. Напишите две структуры, обе встраивающие `Timestamp`, и вызовите `age_seconds` у каждой.
3. Создайте намеренный конфликт имён и исправьте его, будучи явным в месте вызова.

## Далее

[Модификаторы доступа](ch05-04-access-modifiers.md)
