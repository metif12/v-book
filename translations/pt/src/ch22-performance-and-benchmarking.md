# Desempenho e Benchmarking

Otimize o que você mediu, e pare quando a medição disser que você pode
parar. Este capítulo mostra como medir um programa V, para onde os números
costumam apontar, e quais mudanças quase sempre valem a pena.

Duas regras o atravessam. Primeiro, um programa mais rápido precisa ainda calcular a mesma
resposta - todo benchmark aqui mantém sua asserção. Segundo, um número de uma
execução é ruído: tempos variam com a máquina, o build e o clima, então o
livro nunca promete a você um ganho específico, só uma forma de encontrar o seu.

## O básico

### Um micro-benchmark

Um cronômetro, um laço, e iterações suficientes para o ruído do timer desaparecer:

```v no_run
import time

fn sum_slice(s []int) int {
	mut total := 0
	for v in s {
		total += v
	}
	return total
}

fn bench(iters int) (i64, int) {
	data := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
	mut sw := time.new_stopwatch()
	mut last := 0
	for _ in 0 .. iters {
		last = sum_slice(data)
	}
	elapsed := sw.elapsed().nanoseconds()
	return elapsed, last
}

fn main() {
	iters := 200000
	elapsed_ns, last := bench(iters)
	println('${iters} iterations in ${elapsed_ns} ns')
	println('${f64(elapsed_ns) / 200000.0:.1f} ns per call, result ${last}')
}
```

`time.new_stopwatch()` inicia um relógio, e `sw.elapsed()` retorna um
`time.Duration` com acessores `nanoseconds()`, `microseconds()` e `milliseconds()`.
O bloco é `v no_run` porque sua saída são dados de tempo - rode-o
você mesmo, várias vezes.

Rode-o várias vezes e pegue o melhor número em vez da média: o ruído
só adiciona tempo, então o mínimo é o mais próximo da verdade.

### O build importa mais que o código

O maior ganho único geralmente é o build de release:

```bash
v -prod -o bench bench.v
```

Um segundo ajuste, menor, é o coletor de lixo, escolhido com `-gc`. O
padrão é Boehm no seu modo padrão; `v help build-c` lista as variantes:

| Modo | O que o help diz |
|---|---|
| (padrão) `-gc boehm` | O coletor de lixo padrão |
| `-gc boehm_full` / `boehm_full_opt` | Coleta completa, opcionalmente otimizada |
| `-gc boehm_incr` / `boehm_incr_opt` | Incremental/generacional, opcionalmente otimizada |
| `-gc boehm_leak` | Modo de detecção de vazamentos, para depuração |
| `-gc none` | Nenhum coletor de lixo |

Compare os números que você obtém, nessa ordem, antes de tocar em uma linha de código:

```bash
v run bench.v
v -prod -o bench bench.v
./bench
```

### Mantenha uma asserção

Um benchmark que calcula a resposta errada rapidamente não vale nada. Todo
exemplo que compara duas implementações termina com `assert`:

```v
import strings

fn main() {
	mut slow := ''
	mut fast := strings.new_builder(64)
	for i in 0 .. 100 {
		slow += '${i},'
		fast.write_string('${i},')
	}
	assert slow == fast.str()
	println('both produce ${slow.len} chars')
}
```
```output
both produce 290 chars
```

## Aprofundando

### Onde o tempo costuma ir

Quatro coisas respondem pela maioria dos caminhos lentos em um programa V:

1. **Alocação em um laço.** Todo `s += 'x'`, todo literal de array dentro de um
   laço, e as interpolações de string que o compilador sinaliza alocam.
2. **Uma cópia passada por engano.** Uma struct grande passada sem `&` é copiada
   em toda chamada.
3. **Uma busca que é linear mas poderia ser uma consulta.** Uma chave de map é uma consulta
   hash; uma varredura de slice é `O(n)`.
4. **Uma coleção reconstruída a cada uso.** Ordenar o mesmo slice duas vezes,
   fazer parse do mesmo arquivo de novo.

### Strings: `+=` versus `strings.Builder`

`slow += part` pode alocar um novo buffer e copiar o conteúdo antigo a cada
iteração. `strings.Builder` cresce um único buffer:

```v no_run
import strings
import time

fn main() {
	sw := time.new_stopwatch()
	mut slow := ''
	for i in 0 .. 20000 {
		slow += '${i},'
	}
	slow_time := sw.elapsed().nanoseconds()

	sw2 := time.new_stopwatch()
	mut b := strings.new_builder(64)
	for i in 0 .. 20000 {
		b.write_string('${i},')
	}
	fast := b.str()
	fast_time := sw2.elapsed().nanoseconds()

	println('+=      ${slow_time} ns')
	println('builder ${fast_time} ns')
	assert fast.len == slow.len
}
```

`strings.new_builder(cap)` recebe uma capacidade inicial, `write_string` anexa,
e `str()` retorna a string finalizada. A mesma forma se aplica a arrays.

### Slices e capacidade

Um array cresce realocando e copiando quando acaba a capacidade.
Reservar antecipadamente transforma muitas realocações pequenas em uma:

```v
fn main() {
	mut arr := []int{cap: 4}
	println('${arr.len} ${arr.cap}')
	for i in 0 .. 4 {
		arr << i
	}
	println('${arr.len} ${arr.cap}')
	arr << 4
	println('${arr.len} ${arr.cap}')
}
```
```output
0 4
4 4
5 8
```

`len` é quantos elementos estão guardados; `cap` é quantos cabem antes de o buffer
precisar crescer. `[]T{cap: n}` reserva sem mudar `len`. Use quando o tamanho final
é conhecido - construir uma lista de 10 000 registros deve reservar 10 000.

### Referências em vez de cópias

Uma struct de algumas dezenas de bytes é barata de copiar; uma struct que guarda um array, um
map, ou uma string longa não é. Passar uma referência mantém a chamada barata sem
abrir mão da imutabilidade:

```v
struct Report {
mut:
	lines []string
}

fn (mut r Report) add(line string) {
	r.lines << line
}

fn describe(r &Report) string {
	return '${r.lines.len} lines'
}

fn main() {
	mut r := Report{}
	for i in 0 .. 3 {
		r.add('line ${i}')
	}
	println(describe(&r))
	assert r.lines.len == 3
}
```
```output
3 lines
```

`&Report` é somente leitura: o chamado não consegue mudar o valor do chamador, então a
cópia desaparece sem o risco de mutabilidade. Um receptor `mut` é a outra
metade - ele também é passado por referência, e é por isso que `add` não copia o
slice a cada chamada.

### Algoritmo primeiro

Uma consulta a map substitui uma varredura linear quando a coleção é grande:

```v
fn find_linear(haystack []int, needle int) bool {
	for v in haystack {
		if v == needle {
			return true
		}
	}
	return false
}

fn find_map(haystack []int, needle int) bool {
	mut set := map[int]bool{}
	for v in haystack {
		set[v] = true
	}
	return needle in set
}

fn main() {
	data := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
	println(find_linear(data, 8))
	println(find_map(data, 8))
	println(find_linear(data, 99))
	println(find_map(data, 99))
}
```
```output
true
true
false
false
```

A versão com map paga para construir o map uma vez e depois responde em tempo constante;
a versão linear paga por consulta. Para uma consulta a varredura vence, para muitas
consultas o map - que é exatamente o tipo de decisão que uma medição,
não um palpite, deve resolver.

### Deixe o compilador ajudar

`-warn-about-allocs` avisa sobre as alocações que o código não mostra:
inicialização de array, interpolação de string, concatenação de string, casts para
interfaces, e locais movidos para a heap porque seu endereço escapa:

```bash
v -warn-about-allocs main.v
```

Leia a lista uma vez antes de um release; cada aviso nomeia uma linha e um tipo
(`allocation (array initialization)`, `allocation (string interpolation)`),
e muitos deles são inofensivos. O ponto é ver os que estão dentro de laços.

`-profile file.txt` escreve um profile por função depois que o programa roda. Cada
linha tem a contagem de chamadas, o tempo total, a média por chamada e o nome da função,
ordenados por nome:

```bash
v -profile profile.txt main.v
```

Leia por tempo total, não por média: a função que consumiu mais
tempo no total é a que vale o trabalho. O profiler não é thread-safe, então trate
profiles de programas concorrentes com desconfiança. `-profile -` escreve em stdout,
e `-profile-fns a,b` limita o relatório a funções selecionadas e seus
chamados.

### Atributos que ajudam - com cuidado

Dois atributos valem conhecer:

```v
@[inline]
fn add(a int, b int) int {
	return a + b
}

@[direct_array_access]
fn third(arr []int) int {
	return arr[2]
}
```

`@[inline]` pede ao compilador que faça inline de uma função pequena.
`@[direct_array_access]` desliga a verificação de limites dentro daquela função, e é
por isso que ela só deve conter código que comprovadamente fica no intervalo. A flag
`-no-bounds-checking` do compilador faz o mesmo globalmente, e o texto de help nota que o
impacto de desempenho da verificação de limites geralmente fica abaixo de 3% - então isso é um
último recurso depois de profiling, não um primeiro movimento.

### Fazendo benchmark honestamente

- Aqueça, depois meça: as primeiras iterações pagam por caches e inicialização preguiçosa.
- Fixe a entrada; um benchmark que muda seus dados entre execuções mede os dados.
- Cronometre o trabalho, não a preparação: inicie o cronômetro depois de construir a entrada.
- Compare o mesmo modo de build e a mesma máquina.
- Mantenha a asserção no programa cronometrado.
- Se uma mudança não aparece fora do ruído, ela não aconteceu.

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| Cronometrar um build de debug | Os números descrevem o binário errado | Compare builds `-prod` |
| Uma execução, um número | O ruído decide o "vencedor" | Rode várias vezes, pegue o melhor |
| Incluir a preparação na região cronometrada | O parse ofusca o código testado | Inicie o cronômetro depois da preparação |
| Benchmark sem asserção | Respostas rápidas e erradas | `assert` no resultado |
| `arr.len` usado como capacidade | Realocações que você não esperava | Reserve com `[]T{cap: n}` |
| Otimizar antes de fazer profiling | Tempo gasto em código frio | `-profile`, depois ataque o topo |
| `-prod` com TinyCC | `tcc is not allowed with -prod` | Use gcc ou clang |
| `@[direct_array_access]` em código inseguro | Acesso fora dos limites deixa de ser pego | Verifique os índices você mesmo |

## Referência

| Item | Significado |
|---|---|
| `time.new_stopwatch()` | Inicia um timer |
| `sw.elapsed()` | Um `time.Duration` |
| `d.nanoseconds()` / `milliseconds()` | Acessores de duração |
| `strings.new_builder(cap)` | Buffer de string expansível |
| `b.write_string(s)` / `b.str()` | Anexa / finaliza |
| `[]T{cap: n}` | Array com capacidade reservada |
| `-prod` | Build de release |
| `-gc none` | Sem coletor de lixo |
| `-profile file.txt` | Profile por função |
| `-profile-fns a,b` | Limita o profiling a funções |
| `-warn-about-allocs` | Avisa onde o código aloca |
| `-no-bounds-checking` | Desabilita verificações de limites globalmente |
| `@[inline]` | Sugere inlining |
| `@[direct_array_access]` | Sem verificações de limites naquela função |

## Exercícios

1. Faça benchmark de uma busca linear em slice, depois do mesmo trabalho com um map, e
   compare - em que tamanho de entrada o map vence?
2. Reescreva um laço `s += part` com `strings.Builder` e confirme que o resultado é
   idêntico com um `assert`.
3. Rode `v -profile out.txt` sobre um programa seu e nomeie as três
   funções com maior tempo total.
