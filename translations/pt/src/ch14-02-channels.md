# Channels

Um canal é um tubo tipado entre goroutines. Enviar usa `<-` à esquerda,
receber usa à direita:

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

`chan int{}` é sem buffer: um envio bloqueia até alguém receber. `chan int{cap: 2}`
tem espaço para dois valores, então os envios acima não bloqueiam. Esta é a forma clássica
de entregar trabalho a outra goroutine:

```v
fn main() {
	ch := chan int{}
	go fn (ch chan int) {
		ch <- 42
	}(ch)
	println(<-ch)
}
```

A goroutine principal bloqueia em `<-ch` até o remetente colocar 42.

## Fechando um canal

`close()` diz que não mais valores serão enviados. Um receive de um canal fechado
retorna o valor zero do elemento, e o ramo `or` te diz que o canal
fechou em vez de um valor real chegar:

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

Esse padrão `for` + `or { break }` é a forma de drenar um canal em V: não há
forma `for x in ch`.

## Envios e receives não bloqueantes

`try_push` e `try_pop` nunca bloqueiam. Eles retornam um enum: `.success` quando a
operação aconteceu, `.not_ready` quando o canal não pôde aceitar ou fornecer um
valor naquele momento:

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
