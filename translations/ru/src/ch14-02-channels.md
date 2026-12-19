# Channels

Канал - это типизированная труба между горутинами. Отправка использует `<-` слева,
получение - справа:

```v
fn main() {
	ch := chan int{cap: 2}
	ch <- 1
	ch <- 2
	println(<-ch)
	println(<-ch)
}
```
```output
1
2
```

`chan int{}` небуферизован: отправка блокируется, пока кто-то не получит. У `chan int{cap: 2}`
есть место для двух значений, поэтому отправки выше не блокируются. Это классический
способ передать работу другой горутине:

```v
fn main() {
	ch := chan int{}
	go fn (ch chan int) {
		ch <- 42
	}(ch)
	println(<-ch)
}
```

Главная горутина блокируется на `<-ch`, пока отправитель не положит 42.

## Закрытие канала

`close()` говорит, что больше значений не будет. Получение из закрытого канала
возвращает нулевое значение элемента, а ветвь `or` сообщает, что канал
закрылся, а не пришло настоящее значение:

```v
fn main() {
	ch := chan int{cap: 2}
	ch <- 1
	ch <- 2
	ch.close()
	for {
		x := <-ch or { break }
		println(x)
	}
	println('channel closed')
}
```
```output
1
2
channel closed
```

Этот шаблон `for` + `or { break }` - способ опустошить канал в V: формы
`for x in ch` нет.

## Неблокирующие отправка и получение

`try_push` и `try_pop` никогда не блокируются. Они возвращают перечисление: `.success`, когда
операция произошла, `.not_ready`, когда канал не мог сейчас принять или выдать
значение:

```v
fn main() {
	ch := chan int{cap: 1}
	println(ch.try_push(7))
	println(ch.try_push(8))
	mut out := 0
	println(ch.try_pop(mut out))
	println(out)
}
```
```output
success
not_ready
success
7
```
