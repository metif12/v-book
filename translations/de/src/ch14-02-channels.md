# Channels

Ein Channel ist eine typisierte Röhre zwischen Goroutines. Senden verwendet `<-` links, Empfangen rechts:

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

`chan int{}` ist ungepuffert: Ein Senden blockiert, bis jemand empfängt. `chan int{cap: 2}` hat Platz für zwei Werte, die Sendevorgänge oben blockieren also nicht. Das ist der klassische Weg, Arbeit an eine andere Goroutine zu geben:

```v
fn main() {
	ch := chan int{}
	go fn (ch chan int) {
		ch <- 42
	}(ch)
	println(<-ch)
}
```

Die Haupt-Goroutine blockiert auf `<-ch`, bis der Sender 42 hineinlegt.

## Einen Channel schließen

`close()` sagt, dass keine weiteren Werte gesendet werden. Ein Empfang von einem geschlossenen Channel liefert den Nullwert des Elements, und der `or`-Zweig sagt Ihnen, dass der Channel geschlossen wurde, statt dass ein echter Wert ankam:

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

Dieses `for` + `or { break }`-Muster ist der Weg, in V einen Channel zu leeren: Es gibt keine `for x in ch`-Form.

## Nicht blockierende Sends und Receives

`try_push` und `try_pop` blockieren nie. Sie geben ein Enum zurück: `.success`, wenn die Operation stattfand, `.not_ready`, wenn der Channel gerade keinen Wert annehmen oder liefern konnte:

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
