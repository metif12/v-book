# Channels

Un canale è una pipe tipizzata tra goroutine. L'invio usa `<-` a sinistra,
la ricezione lo usa a destra:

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

`chan int{}` non ha buffer: un invio blocca finché qualcuno riceve. `chan int{cap: 2}`
ha spazio per due valori, quindi gli invii sopra non bloccano. È il modo classico
di passare lavoro a un'altra goroutine:

```v
fn main() {
	ch := chan int{}
	go fn (ch chan int) {
		ch <- 42
	}(ch)
	println(<-ch)
}
```

La goroutine principale blocca su `<-ch` finché il sender non ci mette 42.

## Chiudere un canale

`close()` dice che non verranno inviati altri valori. Una ricezione da un canale chiuso
restituisce il valore zero dell'elemento, e il ramo `or` ti dice che il canale
si è chiuso invece di essere arrivato un valore vero:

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

Questo pattern `for` + `or { break }` è il modo di drenare un canale in V: non c'è
una forma `for x in ch`.

## Invii e ricezioni non bloccanti

`try_push` e `try_pop` non bloccano mai. Restituiscono un enum: `.success` quando
l'operazione è avvenuta, `.not_ready` quando il canale non poteva accettare o fornire
un valore in quel momento:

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
