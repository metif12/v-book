# Concurrence

Goroutines, channels et état partagé. [Concurrence](ch14-concurrency.md) contient l'explication complète et les pièges.

## Une goroutine et un channel

Un channel synchronise les deux, donc la sortie est déterministe :

```v
fn worker(done chan bool) {
	println('worker done')
	done <- true
}

fn main() {
	done := chan bool{}
	go worker(done)
	_ := <-done
}
```
```output
worker done
```

## spawn et wait

`spawn` garde la valeur de retour ; `wait()` la récupère :

```v
fn square(n int) int {
	return n * n
}

fn main() {
	t := spawn square(7)
	println(t.wait())
}
```
```output
49
```

## Un channel tamponné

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

## État partagé et lock

```v
fn main() {
	shared total := 0
	lock total {
		total += 1
	}
	rlock total {
		println(total)
	}
}
```
```output
1
```

`lock` prend un verrou d'écriture et `rlock` un verrou de lecture ; le compilateur refuse de toucher une valeur `shared` en dehors de l'un.

## Suivant

Retour à [V par l'exemple](by-example-01-hello-world.md), ou plus loin dans [Chapitre 14 : Concurrence](ch14-concurrency.md).
