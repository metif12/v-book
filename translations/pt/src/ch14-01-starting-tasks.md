# Iniciar tarefas

Coloque `go` na frente de uma chamada de função e a chamada roda concorrentemente com
o resto do programa:

```v
fn worker(id int) {
	println('worker ${id}')
}

fn main() {
	for i in 0 .. 3 {
		go worker(i)
	}
	println('main done')
}
```

`go` retorna imediatamente. A ordem das linhas acima não é fixa, e o
programa pode até terminar antes que um worker imprima algo. Esse é o ponto de uma
goroutine: é trabalho independente, não uma chamada de função com a qual você pode contar.

Uma chamada `go` descarta qualquer valor de retorno. Se você precisa do resultado, use `spawn`.

## Juntando uma única tarefa com `spawn`

`spawn` também inicia a função, mas retorna um handle de thread. Chamar `wait()`
no handle bloqueia até a função terminar e te dá seu valor de retorno:

```v
fn square(n int) int {
	return n * n
}

fn main() {
	t := spawn square(6)
	println(t.wait())
}
```
```output
36
```

`wait()` só pode ser chamado uma vez por handle (uma segunda chamada falha em tempo de execução),
e é o que transforma uma tarefa de segundo plano em uma tarefa juntada. Uma closure também
funciona:

```v
fn main() {
	t := spawn fn () int {
		return 6 * 7
	}()
	println(t.wait())
}
```
```output
42
```

## Esperando um grupo com `sync.WaitGroup`

Quando várias goroutines precisam todas terminar antes de o programa continuar, use um
`sync.WaitGroup`. Adicione um ao contador antes de iniciar cada tarefa, marque-a como feita
quando a tarefa termina, e espere o contador chegar a zero:

```v
import sync

fn worker(id int, mut wg sync.WaitGroup) {
	defer {
		wg.done()
	}
	println('worker ${id} done')
}

fn main() {
	mut wg := sync.new_waitgroup()
	for i in 0 .. 3 {
		wg.add(1)
		go worker(i, mut wg)
	}
	wg.wait()
	println('all workers finished')
}
```

O `defer` garante `done()` mesmo se o worker retornar cedo através de um
`return`. Chamar `add` depois que `wait` começou é um bug: a espera pode retornar
enquanto a nova tarefa ainda está rodando.
