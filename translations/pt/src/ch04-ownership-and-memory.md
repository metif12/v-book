# Capítulo 4: Posse e Memória

Todo programa gerencia memória: ele cria valores, os usa, e eventualmente
precisa deixá-los ir. Linguagens diferem em quem é responsável por esse último passo.
A resposta de V é segura por padrão - um coletor de lixo - com formas explícitas de
assumir o controle quando você precisa.

Este capítulo constrói o modelo mental. As cinco seções vão mais fundo:

- [Stack e Heap](ch04-01-stack-and-heap.md) - onde os valores vivem.
- [Coleta de Lixo](ch04-02-garbage-collection.md) - a política padrão para liberar memória.
- [Autofree](ch04-03-autofree.md) - liberar sem um coletor.
- [Referências](ch04-04-references.md) - como valores são compartilhados e alterados.
- [Memory Internals](ch04-05-memory-internals.md) - layout, attributes and the collector reference.

## O modelo em uma imagem

Três perguntas cobrem o capítulo inteiro:

1. **Onde um valor vive?** Na stack (rápida, pequena, liberada no retorno) ou na heap (dinâmica, compartilhada, liberada por uma política).
2. **Quem libera a memória da heap?** Por padrão o coletor de lixo Boehm. Você pode escolher `-gc none`, `-prealloc` ou `-autofree` no lugar.
3. **Quem pode mudar um valor?** Só uma variável `mut` ou um argumento `mut` - e para um campo de struct, só um campo declarado `mut`.

## Copiar versus compartilhar

Tipos de valor copiam na atribuição:

```v
struct Point {
mut:
    x int
    y int
}

fn main() {
    a := Point{x: 1, y: 2}
    mut b := a
    b.x = 99
    println(a)
    println(b)
}
```
```output
Point{
    x: 1
    y: 2
}
Point{
    x: 99
    y: 2
}
```

`a` não muda: `b` é uma cópia independente.

Arrays se comportam diferente - a variável é um cabeçalho apontando para um
buffer compartilhado:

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

Ambos imprimem `[99, 2, 3]`. Use `.clone()` quando quiser um array independente.
[Referências](ch04-04-references.md) explica os detalhes.

## Escolhendo uma política de memória

| Sua situação | Use |
|---|---|
| Um programa comum, um servidor | O GC padrão - não faça nada |
| Uma ferramenta de vida curta ou job em lote | `-gc none` |
| Trabalho em lote único e single-threaded | `-prealloc` |
| Você não pode entregar um coletor | `-autofree` |
| Pegar use-after-move em tempo de compilação | `-ownership` |
| Você quer testar condições de corrida | O GC padrão mais `-race` |

Os modos são comparados em [Coleta de Lixo](ch04-02-garbage-collection.md).

## Novo em 0.5.x

V 0.5.2 adicionou o VGC (um coletor mark-and-sweep concorrente) e o verificador
opcional `-ownership` que rejeita usar um valor depois que ele foi movido. Ambos
são cobertos em [Coleta de Lixo](ch04-02-garbage-collection.md).

## Resumo

Agora você conhece a forma da história de memória de V: posicionamento em stack e heap, um GC por
padrão, modos manuais opcionais, e `mut` controlando o que pode mudar. No próximo
capítulo olhamos structs - a principal forma de agrupar dados em V.

## Próximo

[Capítulo 5: Structs](ch05-structs.md)
