# Атрибуты

Атрибут - это инструкция компилятору, записанная в `@[...]` прямо перед
объявлением. Он применяется только к этому объявлению, и несколько можно объединить
через `;`.

`@[deprecated]` помечает элемент как старый. Компилятор предупреждает везде, где его всё ещё
используют, а аргумент добавляет причину:

```v
@[deprecated]
fn old_add(a int, b int) int {
    return a + b
}

@[deprecated: 'Use old_multiply instead']
fn old_multiply(a int, b int) int {
    return a * b
}

fn main() {
    println(old_add(1, 2))
    println(old_multiply(3, 4))
}
```
```output
3
12
```

Предупреждения - это сообщения времени компиляции в stderr; программа всё равно выполняется.

`@[inline]` просит C-компилятор вставить небольшую функцию в места её вызова,
убирая накладные расходы вызова ценой большего бинарника:

```v
@[inline]
fn square(x int) int {
    return x * x
}

fn main() {
    println(square(5))
}
```
```output
25
```

`@[unsafe]` помечает функцию как делающую опасные вещи. Вызывающих
предупреждают, если они не вызывают её внутри блока `unsafe`:

```v
@[unsafe]
fn read_pointer(ptr voidptr) int {
    return unsafe { *(&int(ptr)) }
}

fn main() {
    x := 42
    println(unsafe { read_pointer(&x) })
}
```
```output
42
```
## Атрибуты, зависящие от сборки

`@[if condition]` компилирует объявление только когда условие истинно - так
помощник для отладки существует в debug-сборках и исчезает в release-сборках:

```v
@[if debug]
fn log_debug(msg string) {
    println('debug: ${msg}')
}

fn main() {
    $if debug {
        log_debug('starting')
    }
    println('done')
}
```
```output
done
```

`@[if]` могут нести только функции, ничего не возвращающие, потому что вызывающий
не может использовать значение, которого может не быть.

