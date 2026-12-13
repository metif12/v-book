# Stack e Heap

Todo valor que um programa cria vive em algum lugar na memória. V usa duas regiões
para isso, e a diferença explica a maior parte do que "gerenciamento de memória" significa:
a **stack** é rápida, pequena e automática; a **heap** é grande, flexível e
precisa de uma política para liberação.

## A stack

Cada chamada de função ganha um frame na stack contendo suas variáveis locais e
endereço de retorno. A stack cresce e encolhe conforme as chamadas acontecem, e um frame é
liberado no instante em que sua função retorna - sem contabilidade, sem coletor.

O que vive ali: valores cujo tamanho é conhecido em tempo de compilação - números,
booleanos, runes, valores de struct, arrays de tamanho fixo, ponteiros.

```v
struct Point {
    x int
    y int
}

fn main() {
    n := 42
    p := Point{x: 1, y: 2}
    println('${n} ${p}')
}
```
```output
42 Point{
    x: 1
    y: 2
}
```

## A heap

A heap é para coisas cujo tamanho ou tempo de vida não é conhecido quando a função é
compilada: um array que cresce, uma string construída em tempo de execução, dados retornados de uma
função e usados depois que seu frame sumiu.

```v
fn main() {
    mut big := []int{}
    for i in 0 .. 1000 {
        big << i
    }
    println(big.len)
}
```
```output
1000
```

Alocar na heap é mais lento que um ajuste de stack, e - esta é a parte importante -
algo precisa decidir quando a memória é liberada de novo. Esse é o trabalho
do [coletor de lixo](ch04-02-garbage-collection.md), do
[autofree](ch04-03-autofree.md), ou seu.

## Uma variável não é os dados

Para tipos dinâmicos a variável guarda um pequeno cabeçalho - ponteiro, comprimento,
capacidade - enquanto os elementos vivem em um buffer na heap. Copiar a variável
copia o cabeçalho, não o buffer:

```v
fn main() {
    mut a := [1, 2, 3]
    mut b := a
    b[0] = 99
    println(a)
}
```
```output
[99, 2, 3]
```

Ambos os nomes veem `[99, 2, 3]`. [Referências](ch04-04-references.md) vai mais fundo
no que é compartilhado e no que é copiado.

## Valores que escapam

Um valor que precisa sobreviver à sua função não pode ficar no frame de stack
daquela função, então V o coloca na heap:

```v
fn make() []int {
    mut v := []int{}
    v << 1
    v << 2
    return v
}

fn main() {
    println(make())
}
```
```output
[1, 2]
```

## Você não posiciona valores sozinho

Não há `new` ou `malloc` em código V normal. O compilador decide onde um
valor fica; você escolhe a *política* de memória (modo de GC) e, quando precisa,
pede um endereço com `&`.

## Aprofundando

- A stack é pequena (alguns megabytes no máximo) e a heap é limitada pela
  máquina. Recursão profunda cresce a stack; dados grandes pertencem à heap.
- `unsafe { &x }` te entrega o endereço de um valor na stack. Esse endereço é válido
  só enquanto o frame viver - nunca o retorne.
- `v -stats run main.v` relata alocações, que é a forma honesta de ver
  se um caminho quente é pesado na heap antes de otimizá-lo.

## Referência

| | Stack | Heap |
|---|---|---|
| Tamanho | Pequeno, fixo por frame | Grande, cresce sob demanda |
| Velocidade | Muito rápida | Mais lenta |
| Liberada | Automaticamente no retorno | Pelo modo de GC, autofree ou você |
| Guarda | Números, bools, runes, structs, arrays fixos, ponteiros | Buffers de array, tabelas de map, strings, valores que escapam |
| Compartilhada entre chamadas | Não | Sim, através de cabeçalhos e ponteiros |

## Exercícios

1. Preveja onde `x := 5`, `[2]int{}` e `[1, 2, 3]` vivem, depois explique cada um.
2. Escreva uma função que retorna uma string construída localmente, e explique por que a string sobrevive ao retorno.

## Próximo

[Coleta de Lixo](ch04-02-garbage-collection.md)
