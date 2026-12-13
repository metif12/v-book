# Arrays

Arrays são a coleção de trabalho de V. Um array é uma sequência contígua e expansível
de valores de um tipo, escrita `[]T` - e é o tipo que você vai usar
para quase toda lista em um programa. Esta página cobre o array dinâmico, o
array de tamanho fixo, slices, e os métodos que os tornam agradáveis de usar.

## O básico

Um literal de array lista seus elementos entre colchetes. `<<` anexa, `.len`
conta, e `[i]` lê um elemento:

```v
fn main() {
    mut names := []string{}
    names << 'Ada'
    names << 'Grace'
    println(names)
    println(names.len)
    println(names[0])
}
```
```output
['Ada', 'Grace']
2
Ada
```

O tipo pode sempre ser escrito por extenso: `[]int`, `[]string`, `[][]f64` (um array de
arrays). O tipo do elemento é inferido do literal ou dos valores que você
anexa.

### Criando com um tamanho

`[]T{len: n}` cria `n` valores zero, `init:` os preenche, e `cap:` reserva
espaço sem mudar o comprimento:

```v
fn main() {
    zeros := []int{len: 3}
    sevens := []int{len: 3, init: 7}
    roomy := []int{cap: 10}
    println(zeros)
    println(sevens)
    println(roomy.len)
    println(roomy.cap)
}
```
```output
[0, 0, 0]
[7, 7, 7]
0
10
```

### Verificação de limites

A indexação é verificada. Ler ou escrever além do fim entra em panic em vez de tocar
o que quer que esteja na memória:

```v ignore
fn main() {
    a := [1, 2, 3]
    println(a[3]) // V panic: array.get: index out of range (i,a.len):3, 3
}
```

Esse panic é o ponto: um índice fora do intervalo é um bug barulhento, não silencioso.

### Iterando

`for v in a` produz valores, `for i, v in a` produz o índice também, e
`for mut v in a` produz uma referência mutável a cada elemento:

```v
fn main() {
    mut nums := [10, 20, 30]
    for n in nums {
        println(n)
    }
    for i, n in nums {
        println('${i}: ${n}')
    }
    for mut n in nums {
        n *= 2
    }
    println(nums)
}
```
```output
10
20
30
0: 10
1: 20
2: 30
[20, 40, 60]
```

## Slices

Um slice é uma visão dos elementos de um array, escrita com um intervalo:

```v
fn main() {
    data := [1, 2, 3, 4, 5]
    println(data[1..4])
    println(data[..2])
    println(data[3..])
    println(data[..])
}
```
```output
[2, 3, 4]
[1, 2]
[4, 5]
[1, 2, 3, 4, 5]
```

O início é inclusivo e o fim é exclusivo, então `data[1..4]` contém
os elementos 1, 2 e 3. `a[n]` descarta os primeiros `n` e `..n` para em `n`.

### Índices negativos e o portão `#`

A indexação simples rejeita números negativos (`error: negative index -1`). Um `#`
entre o array e o colchete habilita a forma a partir do fim:

```v
fn main() {
    a := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]
    println(a#[-1])
    println(a#[-3..])
    println(a#[..-3])
    println(a#[20..30])
}
```
```output
9
[7, 8, 9]
[0, 1, 2, 3, 4, 5, 6]
[]
```

`a#[-1]` é o último elemento, `a#[-3..]` são os três últimos, e `a#[..-3]`
descarta os três últimos. Em um slice a forma `#` também limita: `a#[20..30]` em um
array de 10 elementos é um array vazio, não um panic.

### Slices compartilham memória

Um slice aponta para o buffer do pai. Escrever através dele escreve no pai:

```v
fn main() {
    mut a := [1, 2, 3, 4, 5]
    mut s := unsafe { a[1..4] }
    s[0] = 99
    println(a)
    s << 6
    println(a)
    println(s)
}
```
```output
[1, 99, 3, 4, 5]
[1, 99, 3, 4, 5]
[99, 3, 4, 6]
```

`s[0] = 99` mudou `a[1]`. Anexar é diferente: `s << 6` cresce o slice,
o que primeiro clona o armazenamento subjacente, então `a` fica intacto. O bloco `unsafe`
só está ali para manter o exemplo quieto - V imprime um aviso quando um slice é
obtido de um array mutável (ou para uma variável mutável), porque um append posterior
vai clonar. Use `.clone()` quando você quiser uma cópia independente desde o início:

```v
fn main() {
    a := [1, 2, 3]
    b := a.clone()
    println(b)
}
```
```output
[1, 2, 3]
```

## Arrays de tamanho fixo

`[N]T` é um array cujo comprimento faz parte do seu tipo. Ele não cresce, e é
um valor: atribuí-lo copia a coisa inteira.

```v
fn main() {
    mut f := [3]int{init: 1}
    mut g := f
    g[0] = 9
    println(f)
    println(g)
}
```
```output
[1, 1, 1]
[9, 1, 1]
```

`f` continuou `[1, 1, 1]` enquanto `g` virou `[9, 1, 1]`. Use um array fixo para um
buffer cujo tamanho faz parte da especificação - um cabeçalho de 4 bytes, um trio de cores
- e `[]T` para tudo que cresce.

Dois detalhes são fáceis de tropeçar: um array fixo é inicializado com `{}` ou
`{init: value}`, não com uma lista (`[3]int{1, 2, 3}` é um erro:
`array initializer elements must use square brackets`), e fatiar um produz um
array dinâmico normal: `f[1..]` é um `[]int`.

## Métodos que vale memorizar

Os métodos de array cobrem a maior parte do que um programa faz com uma lista:

```v
fn main() {
    mut nums := [5, 3, 9, 1]
    nums.sort()
    println(nums)
    nums.sort(a > b)
    println(nums)
    println(nums.index(9))
    println(nums.index(42))
    println(nums.contains(3))
    println(nums.filter(it % 2 == 0))
    println(nums.map(it * 2))
    println(nums.any(it == 3))
    println(nums.all(it > 0))
    println(nums.count(it > 3))
    println(['a', 'b'].join('-'))
}
```
```output
[1, 3, 5, 9]
[9, 5, 3, 1]
0
-1
true
[]
[18, 10, 6, 2]
true
true
2
a-b
```

`it` é o elemento atual em `filter`, `map`, `any`, `all` e `count`.
`sort()` ordena ascendente e `sort(a > b)` descendente. `index` retorna `-1`
quando o valor está ausente.

Inserir e remover deslocam os elementos:

```v
fn main() {
    mut a := [3, 1, 2]
    a.insert(1, 9)
    a.prepend(0)
    println(a)
    println(a.pop())
    a.pop_left()
    a.delete(0)
    println(a)
}
```
```output
[0, 3, 9, 1, 2]
2
[9, 1]
```

`pop` remove o último elemento, `pop_left` o primeiro, `delete(i)` o elemento em
`i`. `reverse()` retorna uma cópia invertida e `reverse_in_place()` inverte o
array em si.

## O módulo arrays

O módulo `arrays` da biblioteca padrão guarda os algoritmos que não pertencem
a todo array: busca, folding, chunking, operações parecidas com conjuntos.

```v
import arrays

fn main() {
    println(arrays.sum([1, 2, 3])!)
    println(arrays.max([3, 1, 2])!)
    println(arrays.binary_search([1, 3, 5, 7], 5)!)
}
```
```output
6
3
2
```

Funções que podem falhar retornam um result, então são desembrulhadas com `!`; a
lista completa está em `v doc arrays`.

## Aprofundando

- **Uma variável de array é um cabeçalho, não os dados.** Ela guarda um ponteiro, um
  comprimento e uma capacidade. `mut b := a` copia o cabeçalho, então `b[0] = 99` é
  visível através de `a` também. `.clone()` copia o buffer.
- **As verificações de posse de V impedem aliasing inseguro.** Copiar um array de
  uma variável imutável para uma `mut` é rejeitado:
  `` `c` aliases mutable data from an immutable value, clone it first (or use `unsafe`) ``.
- **A capacidade cresce geometricamente.** Anexar dobra a capacidade quando o
  array está cheio (2, 4, 8, 16...), e é por isso que `<<` é barato em média:

  ```v
  fn main() {
      mut a := []int{}
      for i in 0 .. 5 {
          a << i
      }
      println(a.len)
      println(a.cap)
  }
  ```
```output
5
8
```

- **Anexar um array anexa seus elementos.** `a << b` onde ambos são `[]int`
  estende `a` com todo `b`, e `[0, ...a, 5]` espalha um array dentro de um
  literal:

  ```v
  fn main() {
      mut a := [1, 2]
      b := [3, 4]
      a << b
      println(a)
      println([0, ...a, 5])
  }
  ```
```output
[1, 2, 3, 4]
[0, 1, 2, 3, 4, 5]
```

- **`join` é para strings.** `['a', 'b'].join('-')` funciona porque o tipo do elemento
  é `string`; `[1, 2].join('-')` é `unknown function: join`. Converta
  primeiro com `.map(it.str())`.

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| Ler `a[a.len]` | `V panic: array.get: index out of range` | Indexe só `0 .. a.len - 1` |
| `a[-1]` | `error: negative index -1` | Use `a#[-1]` |
| `[1, 2].join('-')` | `unknown function: join` | Mapeie para strings primeiro |
| Anexar a um array imutável | `a` is immutable, declare it with `mut` | `mut a := ...` |
| Esperar que `b := a` copie | Os dois nomes compartilham o buffer | Use `a.clone()` |
| Anexar a um slice e esperar que o pai cresça | O slice clona seu buffer | Mantenha o pai, ou use o resultado do slice |
| `[3]int{1, 2, 3}` | `array initializer elements must use square brackets` | `[3]int{}` e depois atribua, ou `{init: 7}` |

## Referência

| Forma | Significado |
|---|---|
| `[]T{}` / `[]T{len: n}` / `[]T{len: n, init: v}` / `[]T{cap: n}` | Cria um array dinâmico |
| `[N]T{}` / `[N]T{init: v}` | Cria um array fixo |
| `a << v` | Anexa um elemento (ou todos os elementos de um array) |
| `a[i]`, `a[i] = v` | Índice verificado |
| `a#[-1]` | Índice a partir do fim |
| `a[1..3]`, `a[..3]`, `a[1..]`, `a[..]` | Slice |
| `a#[..-3]`, `a#[-3..]` | Slice a partir do fim (limitado) |
| `a.len`, `a.cap` | Comprimento e capacidade |
| `a.clone()` | Cópia independente |
| `for v in a`, `for i, v in a`, `for mut v in a` | Iterar |
| `a.sort()`, `a.sort(a > b)` | Ordenar ascendente / com um comparador |
| `a.filter(it > 0)`, `a.map(it * 2)`, `a.any(...)`, `a.all(...)`, `a.count(...)` | Helpers funcionais |
| `a.contains(v)`, `a.index(v)` | Busca (`index` é `-1` quando ausente) |
| `a.insert(i, v)`, `a.delete(i)`, `a.prepend(v)`, `a.pop()`, `a.pop_left()` | Modificar por posição |

## Exercícios

1. Escreva uma função que retorna o maior elemento de `[]int` sem usar
   `sort`.
2. Construa uma matriz `[][]int` e escreva uma função que a transpõe.
3. Usando só `filter` e `map`, transforme `[1, 2, 3, 4, 5]` em `[4, 8]`.

## Próximo

[Maps](ch08-02-maps.md)
