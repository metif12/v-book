# Channels

Un canal est un tuyau typé entre goroutines. L'envoi utilise `<-` à gauche, la réception l'utilise à droite :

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

`chan int{}` n'est pas tamponné : un envoi bloque jusqu'à ce que quelqu'un reçoive. `chan int{cap: 2}` a de la place pour deux valeurs, donc les envois ci-dessus ne bloquent pas. C'est la façon classique de confier du travail à une autre goroutine :

```v
fn main() {
	ch := chan int{}
	go fn (ch chan int) {
		ch <- 42
	}(ch)
	println(<-ch)
}
```

La goroutine principale bloque sur `<-ch` jusqu'à ce que l'expéditeur y mette 42.

## Fermer un canal

`close()` dit qu'aucune valeur ne sera plus envoyée. Une réception depuis un canal fermé renvoie la valeur zéro de l'élément, et la branche `or` vous dit que le canal s'est fermé au lieu qu'une vraie valeur soit arrivée :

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

Ce motif `for` + `or { break }` est la façon de vider un canal en V : il n'y a pas de forme `for x in ch`.

## Envois et réceptions non bloquants

`try_push` et `try_pop` ne bloquent jamais. Ils renvoient un enum : `.success` quand l'opération a eu lieu, `.not_ready` quand le canal ne pouvait pas accepter ou fournir une valeur pour l'instant :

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
