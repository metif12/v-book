# Capítulo 14: Concorrência

A maioria dos programas passa o tempo esperando: por um disco, uma resposta de rede, ou um cálculo
longo. Concorrência deixa o programa fazer outra coisa durante essa espera. V te dá três ferramentas
para isso:

- `go` inicia uma função em segundo plano e esquece dela.
- `spawn` inicia uma função em segundo plano e devolve um handle no qual você pode esperar.
- Canais e o módulo `sync` movem valores entre as peças em execução e
  protegem a memória que elas compartilham.

Este capítulo começa com as formas simples e termina nos detalhes que decidem
se um programa concorrente é correto ou só sortudo.

## O básico

### Iniciando trabalho com `go`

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

### Juntando uma única tarefa com `spawn`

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

### Esperando um grupo com `sync.WaitGroup`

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

### Canais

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

### Fechando um canal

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

### Envios e receives não bloqueantes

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

### Protegendo estado compartilhado

Duas goroutines que escrevem a mesma variável sem coordenação produzem uma data
race: o resultado depende do timing. Um `sync.Mutex` faz a seção de código
que toca o valor rodar para uma goroutine por vez:

```v
import sync

struct Counter {
mut:
	mu    &sync.Mutex
	count int
}

fn (mut c Counter) add(n int) {
	c.mu.lock()
	c.count += n
	c.mu.unlock()
}

fn (c Counter) get() int {
	c.mu.lock()
	defer {
		c.mu.unlock()
	}
	return c.count
}

fn main() {
	mut c := &Counter{
		mu:    sync.new_mutex()
		count: 0
	}
	c.add(5)
	c.add(3)
	println(c.get())
}
```
```output
8
```

Mantenha a seção travada curta: tudo dentro dela, incluindo um `println` lento, faz
outras goroutines esperarem.

Quando muitas goroutines leem e poucas escrevem, `sync.RwMutex` deixa leitores rodarem ao
mesmo tempo enquanto um escritor recebe acesso exclusivo:

```v
import sync

struct Cache {
mut:
	mu   &sync.RwMutex
	data map[string]int
}

fn (mut c Cache) set(key string, value int) {
	c.mu.lock()
	c.data[key] = value
	c.mu.unlock()
}

fn (c Cache) get(key string) int {
	c.mu.rlock()
	defer {
		c.mu.runlock()
	}
	return c.data[key]
}

fn main() {
	mut c := &Cache{
		mu:   sync.new_rwmutex()
		data: map[string]int{}
	}
	c.set('a', 1)
	c.set('b', 2)
	println(c.get('a'))
	println(c.get('b'))
}
```
```output
1
2
```

`sync.Once` é o terceiro primitivo cotidiano: ele roda uma função exatamente uma vez,
mesmo quando várias goroutines o chamam:
```v
import sync

fn main() {
	mut once := sync.new_once()
	once.do(fn () {
		println('runs once')
	})
	once.do(fn () {
		println('never printed')
	})
}
```
```output
runs once
```

`sync.arc` é o primitivo de posse compartilhada: um `Arc[T]` mantém um valor no heap
vivo enquanto vários donos mantêm clones dele, e o libera quando o último
é descartado. A contagem é atualizada atomicamente, então clones podem atravessar
fronteiras de goroutines:

```v ignore
import sync.arc

struct Config {
	name string
}

fn main() {
	shared := arc.new(Config{ name: 'server' })
	copy := shared.clone()
	println(copy.get().name)       // both handles see the same value
	println(shared.strong_count()) // 2
}
```

Ele requer o modo de posse (`v -ownership run main.v`): com a posse rastreada,
o compilador sabe quando cada handle sai de escopo e o descarta. Um `Weak[T]`
(`shared.downgrade()`, depois `weak.upgrade()`) pode observar a alocação sem
mantê-la viva. O Capítulo 18 cobre o próprio modo de posse.

### Variáveis compartilhadas

V também tem um marcador `shared` no nível da linguagem. Uma variável shared só pode ser
tocada dentro de blocos `lock` (escrita) ou `rlock` (leitura), e o compilador impõe
isso:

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

Acessar `total` fora de um bloco de lock é um erro de compilação, não uma surpresa
em tempo de execução. O mesmo marcador funciona em campos de struct:

```v
struct Account {
mut:
	balance shared i64
}

fn (mut a Account) deposit(n i64) {
	lock a.balance {
		a.balance += n
	}
}

fn (a Account) total() i64 {
	rlock a.balance {
		return a.balance
	}
}

fn main() {
	mut a := Account{}
	a.deposit(10)
	a.deposit(5)
	println(a.total())
}
```
```output
15
```

### Atômicos

Para um inteiro ou ponteiro, um lock é mais pesado do que o necessário. `sync.stdatomic`
fornece operações atômicas que são seguras entre goroutines:

```v
import sync.stdatomic

fn main() {
	mut counter := stdatomic.new_atomic(u64(0))
	counter.add(1)
	counter.add(1)
	println(counter.load())
	println(counter.compare_and_swap(2, 10))
	println(counter.load())
}
```
```output
2
true
10
```

### `select`

`select` espera em várias operações de canal ao mesmo tempo e executa o ramo que
estiver pronto primeiro. Um ramo de timeout é escrito como uma duração:

```v
import time

fn main() {
	ch := chan int{}
	select {
		x := <-ch {
			println('got ${x}')
		}
		50 * time.millisecond {
			println('timeout')
		}
	}
}
```
```output
timeout
```

`select` também pode enviar, e um ramo `else` roda quando nada está pronto:

```v
fn main() {
	a := chan int{cap: 1}
	b := chan string{}
	select {
		a <- 42 {
			println('sent ${<-a}')
		}
		x := <-b {
			println('got ${x}')
		}
		else {
			println('nothing ready')
		}
	}
}
```
```output
sent 42
```

## Aprofundando

### O que fechar um canal realmente faz

Depois de `close()`, receives continuam tendo sucesso com o valor zero até o buffer
esvaziar, depois retornam imediatamente o valor zero. O ramo `or` é como você
detecta isso:

```v
fn main() {
	ch := chan int{cap: 1}
	ch.close()
	x := <-ch
	println('received ${x}')
	println('closed: ${ch.closed}')
}
```
```output
received 0
closed: true
```

Enviar em um canal fechado é um panic em tempo de execução (`V panic: push on closed
channel`). Quando um remetente pode correr com um fechador, use a forma `or` do envio:

```v
fn main() {
	ch := chan int{cap: 1}
	ch.close()
	ch <- 1 or { println('send failed: ${err}') }
	println('still running')
}
```
```output
send failed: channel closed
still running
```

`ch.closed` é uma propriedade legível, e `ch.len` reporta quantos valores estão
no buffer.

`close()` também pode receber um erro. Receptores o veem no ramo `or`, o que
transforma um canal em uma forma de reportar por que um produtor parou:

```v
fn main() {
	ch := chan int{cap: 2}
	ch <- 1
	ch.close(error('producer finished'))
	for {
		x := <-ch or {
			println('stopped: ${err}')
			break
		}
		println(x)
	}
}
```
```output
1
stopped: producer finished
```

### Regras de canal que vale saber

Canais V são bidirecionais. Não há tipos de canal só-envio ou só-recebimento, então
isto não compila:

```v ignore
fn sender(ch chan<- int) {
	ch <- 42
}

fn receiver(ch <-chan int) {
	println(<-ch)
}
```

Um canal também não é iterável. Isto é um erro de compilação:

```v ignore
fn main() {
	ch := chan int{}
	for x in ch {
		println(x)
	}
}
```

Use `for { x := <-ch or { break } }` no lugar. Canais podem carregar structs e
até valores de função:

```v
fn main() {
	ch := chan fn (){cap: 1}
	ch <- fn () {
		println('called from a channel')
	}
	f := <-ch
	f()
}
```
```output
called from a channel
```

### Closures capturam explicitamente

Uma closure precisa listar toda variável externa que usa entre colchetes. O
compilador rejeita uma captura implícita:

```v ignore
fn main() {
	msg := 'hello'
	f := fn () {
		println(msg) // error: `msg` must be explicitly listed as inherited variable
	}
	f()
}
```

A correção é `fn [msg] () {`. Dentro de um laço, capture a variável do laço para ter uma
cópia por iteração:

```v
fn main() {
	mut fns := []fn ()
	for i in 0 .. 3 {
		fns << fn [i] () {
			println(i)
		}
	}
	for f in fns {
		f()
	}
}
```
```output
0
1
2
```

Capturar `i` na lista dá a cada closure sua própria cópia, então as três
funções imprimem `0 1 2`.

### `go`, `spawn` e receptores de método

`go` e `spawn` funcionam em funções e em métodos, mas um método com receptor de valor
`mut` não pode ser iniciado assim:

```v ignore
struct Counter {
mut:
	n int
}

fn (mut c Counter) inc() {
	c.n++
}

fn main() {
	mut c := Counter{}
	go c.inc() // error: method in `spawn` statement cannot have non-reference mutable receiver
}
```

Use um receptor de referência (`fn (c &Counter) read()`) ou passe os dados explicitamente.
Uma chamada `go` também descarta um valor de retorno silenciosamente; `spawn` é a forma que o
mantém:

```v
fn work() int {
	return 1
}

fn main() {
	go work() // the 1 is thrown away
	t := spawn work()
	println(t.wait())
}
```

### O processo termina com `main`

Quando `main` retorna, o processo sai, mesmo se goroutines ainda estiverem rodando:

```v
import time

fn main() {
	go fn () {
		time.sleep(5 * time.second)
		println('never printed')
	}()
	println('main returns now')
}
```

É por isso que `WaitGroup.wait()` ou `handle.wait()` importa: sem uma junção, uma
tarefa de segundo plano pode ser morta no meio do trabalho.

### Pool de workers

Canais e um WaitGroup se combinam no pool de workers padrão: produtores enviam
jobs, workers os consomem, e fechar o canal de jobs encerra os workers.

```v
import sync

fn worker(jobs chan int, results chan int, mut wg sync.WaitGroup) {
	defer {
		wg.done()
	}
	for {
		job := <-jobs or { break }
		results <- job * job
	}
}

fn main() {
	jobs := chan int{cap: 10}
	results := chan int{cap: 10}
	mut wg := sync.new_waitgroup()
	for _ in 0 .. 3 {
		wg.add(1)
		go worker(jobs, results, mut wg)
	}
	for i in 1 .. 6 {
		jobs <- i
	}
	jobs.close()
	wg.wait()
	results.close()
	mut sum := 0
	for {
		r := <-results or { break }
		sum += r
	}
	println(sum)
}
```

A soma é sempre 55 (`1 + 4 + 9 + 16 + 25`), mas qual worker computa qual
quadrado não é fixo.

### Variáveis compartilhadas e closures

Uma variável `shared` não pode ser capturada em uma closure e travada ali: a
captura a copia, e a cópia não é mais shared. O compilador diz
`` `counter` must be declared as `shared` variable to be locked ``. Passe dados shared
para uma função declarada com um parâmetro `shared`, ou use uma struct protegida por
mutex para trabalho entre goroutines.

### O módulo `goroutines`

A biblioteca padrão também traz um módulo `goroutines`, marcado como experimental no
seu README. Ele descreve um escalonador GMP estilo Go (goroutines multiplexadas sobre
threads de SO), e `import goroutines` compila ao lado da sintaxe `go` comum. Por ser
experimental, as formas `go` e `spawn` mostradas neste capítulo são o que vale usar.

### Encontrando races

Em plataformas suportadas, compile com `-race` para rodar sob ThreadSanitizer:

```bash
v -race run main.v
```

Builds de race reportam acessos conflitantes com stack traces. Eles são mais lentos e
usam mais memória, e não estão disponíveis em todo alvo - `v -race` no
Windows reporta a lista de plataformas suportadas. Use-os na CI, não como seu
build padrão.

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| Esperar que `main` espere por `go` | O processo pode sair antes da goroutine rodar | Use `sync.WaitGroup` ou `spawn(...).wait()` |
| Tocar dados compartilhados sem lock | Uma data race: resultados dependem do timing | `sync.Mutex`, ou `shared` + `lock`/`rlock` |
| Capturar uma variável em uma closure implicitamente | Erro de compilação: must be explicitly listed as inherited variable | Escreva `fn [x] () {` |
| `go c.inc()` em um receptor de valor `mut` | Erro de compilação: non-reference mutable receiver | Use um receptor `&T` ou passe valores |
| `for x in ch` | Erro de compilação: cannot index `chan T` | `for { x := <-ch or { break } }` |
| `chan<- int` / `<-chan int` | Erro de compilação: channels are bidirectional | Use `chan T` simples |
| Enviar em um canal fechado sem `or` | Panic em tempo de execução: push on closed channel | `ch <- v or { ... }` |
| Travar uma variável `shared` copiada | Erro de compilação: the closure copy is not shared | Passe-a como parâmetro `shared` ou use um mutex |

## Referência

| Operação | Significado |
|---|---|
| `go f()` | Inicia `f` concorrentemente, descarta seu resultado |
| `t := spawn f()` | Inicia `f`, mantém um handle |
| `t.wait()` | Bloqueia até terminar, retorna o resultado |
| `ch := chan T{}` | Canal sem buffer |
| `ch := chan T{cap: n}` | Canal com buffer, espaço para `n` valores |
| `ch <- v` | Envia (bloqueia quando cheio ou sem buffer) |
| `x := <-ch` | Recebe (bloqueia quando vazio) |
| `x := <-ch or { ... }` | Recebe, com um ramo para canal fechado |
| `ch <- v or { ... }` | Envia, com um ramo para canal fechado |
| `ch.close()` | Sem mais envios |
| `ch.closed` / `ch.len` | Flag de fechado / valores no buffer |
| `ch.try_push(v)` / `ch.try_pop(mut x)` | Não bloqueia, retorna `.success` ou `.not_ready` |
| `select { ... }` | A primeira operação de canal pronta vence |
| `lock x { ... }` / `rlock x { ... }` | Acesso exclusivo / compartilhado a uma variável `shared` |

| Item de `sync` | Uso |
|---|---|
| `sync.WaitGroup` | Espera por um grupo de tarefas |
| `sync.Mutex` | Um escritor por vez |
| `sync.RwMutex` | Muitos leitores ou um escritor |
| `sync.Once` | Roda uma função exatamente uma vez |
| `sync.stdatomic` | Operações sem lock em inteiros e ponteiros |

## Exercícios

1. Inicie três goroutines que cada uma imprime seu id, junte-as com um
   `WaitGroup`, e imprima `done` depois.
2. Construa um pipeline de canais: uma goroutine envia os números 1 a 10, uma segunda
   os eleva ao quadrado, e a goroutine principal soma os resultados.
3. Escreva um `Counter` com um `sync.Mutex`, rode 10 goroutines que cada uma soma 1
   mil vezes, e confira que o valor final é 10000. Depois remova o lock e
   veja se o resultado ainda é 10000.

## Próximo

[Capítulo 15: Framework Web Veb](ch15-veb-web-framework.md)
