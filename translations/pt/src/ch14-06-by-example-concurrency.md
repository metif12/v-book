# Concorrência

Goroutines, channels e estado compartilhado. [Concorrência](ch14-concurrency.md)
tem a explicação completa e as armadilhas.

## Uma goroutine e um channel

Um channel sincroniza os dois, então a saída é determinística:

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

## spawn e wait

`spawn` guarda o valor de retorno; `wait()` o coleta:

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

## Um channel com buffer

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

## Estado compartilhado e lock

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

`lock` pega um lock de escrita e `rlock` um de leitura; o compilador rejeita
tocar em um valor `shared` fora de um deles.

## Próximo

De volta a [Capítulo 15: Interop com C](ch15-c-interop.md), ou mais fundo em
[Capítulo 14: Concorrência](ch14-concurrency.md).
