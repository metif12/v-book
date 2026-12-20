# Циклы времени компиляции

`$for` разворачивает своё тело по одному разу на элемент источника, известного компилятору. Два
повседневных источника - сегменты строки времени компиляции и значения
перечисления:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    $for segment in 'users/:id/posts'.split('/') {
        $if !segment.starts_with(':') {
            println(segment)
        }
    }
    $for c in Color.values {
        println(c.name)
    }
}
```
```output
users
posts
red
green
blue
```

Каждая итерация - это сгенерированный код: `segment` является строковым литералом в своей
области видимости, и `$if` решается для каждого отдельно.
## Рефлексия времени компиляции

Каждая структура несёт метаданные, которые компилятор может прочитать: имена и типы её
полей и записанные на них атрибуты. `$for field in T.fields` обходит эти
метаданные, а `$if field.typ is ...` их сужает.

```v
struct User {
    id    int    @[json: 'userId'; required]
    name  string
    email string
}

fn main() {
    u := User{id: 1, name: 'Alice', email: 'alice@example.com'}
    $for field in User.fields {
        $if field.typ is string {
            value := u.$(field.name)
            println('${field.name} = ${value}')
        }
        for attr in field.attrs {
            println('  ${field.name} attr: ${attr}')
        }
    }
}
```
```output
id attr: json: 'userId'
  id attr: required
name = Alice
email = alice@example.com
```

`u.$(field.name)` - доступ к полю по имени времени компиляции. Он работает только вне
интерполяции строк - сначала присвойте его локальной переменной.

Тот же механизм один раз пишет код валидации для каждого поля:

```v
struct Config {
    host    string
    port    int
    timeout f64
}

fn validate_config(c Config) ! {
    $for field in Config.fields {
        $if field.typ is string {
            if c.$(field.name).len == 0 {
                return error('${field.name} must not be empty')
            }
        } $else $if field.typ is int {
            if c.$(field.name) <= 0 {
                return error('${field.name} must be positive')
            }
        }
    }
}

fn main() {
    cfg := Config{
        host: 'localhost'
        port: 8080
        timeout: 30.0
    }
    validate_config(cfg) or {
        println('Config invalid: ${err}')
        return
    }
    println('Config is valid')
}
```
```output
Config is valid
```

Цикл исчезает во время компиляции: готовая программа содержит проверки,
развёрнутые для трёх полей, и ничего, что смотрит на метаданные во время выполнения.

Суммирующие типы открывают свои варианты так же:

```v
type Value = int | string

fn main() {
    $for v in Value.variants {
        $if v.typ is int {
            println('int variant')
        } $else {
            println('string variant')
        }
    }
}
```
```output
int variant
string variant
```

Методы тоже можно отражать. `$method()` вызывает метод, на который сейчас
смотрит цикл:

```v
struct Calc {}

fn (c Calc) double(n int) int {
    return n * 2
}

fn (c Calc) triple(n int) int {
    return n * 3
}

fn main() {
    c := Calc{}
    $for m in Calc.methods {
        $if m.return_type is int {
            result := c.$method(5)
            println('${m.name}: ${result}')
        }
    }
}
```
```output
double: 10
triple: 15
```

