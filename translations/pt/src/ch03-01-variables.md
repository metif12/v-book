# Variáveis e Mutabilidade

Uma variável é um nome para um valor. V te dá um tipo de variável por padrão:
uma imutável. Se um nome deve apontar para um novo valor depois, você diz isso com
`mut`. Essa única regra - imutável a menos que marcada - é o hábito que a linguagem
pede, e o compilador o impõe.

## O básico

`:=` declara uma variável e dá a ela seu primeiro valor. O tipo é inferido
desse valor:

```v
fn main() {
    name := 'V'
    println(name)
}
```
```output
V
```

`name` é uma `string`, porque `'V'` é um literal de string.

## Imutável por padrão

Tentar alterá-la é um erro de compilação:

```v ignore
fn main() {
    name := 'V'
    name = 'Go' // error: `name` is immutable, declare it with `mut` to make it mutable
}
```

A mensagem nomeia a variável e a correção. Adicione `mut` e a atribuição é
permitida:

```v
fn main() {
    mut name := 'V'
    name = 'Go'
    println(name)
}
```
```output
Go
```

`mut` não é um tipo - `name` continua sendo uma `string`. É uma permissão verificada
em tempo de compilação, e não custa nada em tempo de execução.

## Contadores e atribuição composta

```v
fn main() {
    mut count := 0
    count = count + 1
    count++        // the same as count += 1
    count += 10
    println(count)
}
```
```output
12
```

## Declaração e atribuição são diferentes

`:=` declara um nome; `=` atribui um novo valor a um nome que já existe.
Declarar o mesmo nome duas vezes é um erro, e V também não deixa um bloco interno
sombrear um nome externo:

```v ignore
fn main() {
    x := 1
    x := 2 // error: redefinition of `x`
}
```

```v ignore
fn main() {
    x := 1
    if x > 0 {
        x := 2 // error: redefinition of `x`
    }
}
```

Use um nome diferente, ou atribua com `=`:

```v
fn main() {
    x := 1
    if x > 0 {
        y := 2
        println(y)
    }
    println(x)
}
```
```output
2
1
```

## Várias variáveis de uma vez

`:=` e `=` funcionam com vários nomes, o que transforma uma troca em uma linha. Cada
nome que vai mudar precisa do seu próprio `mut`:

```v
fn main() {
    mut a, mut b := 1, 2
    println('${a} ${b}')
    a, b = b, a
    println('${a} ${b}')
}
```
```output
1 2
2 1
```

## Descartando um valor

`_` é o identificador em branco: ele aceita um valor de que você não precisa, mais frequentemente um
de vários valores de retorno.

```v
fn min_max(a int, b int) (int, int) {
    if a < b {
        return a, b
    }
    return b, a
}

fn main() {
    _, high := min_max(3, 7)
    println(high)
}
```
```output
7
```

## Inferência e conversão explícita

Literais têm um tipo padrão: `42` é `int`, `3.14` é `f64`, `'hi'` é
`string`, `true` é `bool`. V nunca converte entre eles implicitamente - quando você
precisa de outro tipo, converta explicitamente:

```v
fn main() {
    a := 42        // int
    b := f64(a)    // explicit conversion
    c := int(3.9)  // 3: conversion truncates
    println('${a} ${b} ${c}')
}
```
```output
42 42.0 3
```

`int` é a palavra da máquina: 8 bytes em um build de 64 bits, 4 em um de 32 bits. Veja
[Tipos de Dados](ch03-02-data-types.md) para todos os tipos primitivos.

## Constantes

`const` nomeia um valor fixado em tempo de compilação. Constantes são declaradas fora
de funções e nunca são mutáveis:

```v
const max_players = 8
const greeting = 'hello'

fn main() {
    println('${greeting}, up to ${max_players} players')
}
```
```output
hello, up to 8 players
```

## Aprofundando: o que uma variável guarda

A atribuição se comporta de forma diferente para dois grupos de tipos:

- **Tipos de valor** - `int`, `f64`, `bool`, `rune`, structs, arrays de tamanho fixo:
  `b := a` copia o valor. Mudar `b` não pode mudar `a`.
- **Tipos parecidos com referência** - `string`, arrays, maps, canais: a variável é
  um pequeno cabeçalho apontando para dados compartilhados. `b := a` copia o cabeçalho, não os
  dados, então ambos os nomes veem o mesmo buffer. Use `.clone()` para uma cópia
  independente.

```v
fn main() {
    mut a := [1, 2, 3]
    mut b := a          // the same buffer
    b[0] = 99
    println(a)          // [99, 2, 3]
    mut c := a.clone()  // an independent copy
    c[1] = 7
    println(a)          // [99, 2, 3]
    println(c)          // [99, 7, 3]
}
```
```output
[99, 2, 3]
[99, 2, 3]
[99, 7, 3]
```

Isso importa quando um array é passado para uma função ou guardado em uma struct. O
quadro completo, incluindo quando V copia e quando compartilha, está em
[Capítulo 4: Posse e Memória](ch04-ownership-and-memory.md).

Uma variável não usada é só um aviso, mas o aviso vale a pena corrigir - geralmente
significa um erro de digitação:

```v
fn main() {
    unused := 1
}
```

Mais uma coisa que surpreende quem vem de outras linguagens: estouro de inteiro
dá a volta silenciosamente em vez de entrar em pânico. O máximo de `i64` mais um é
o mínimo de `i64`.

## Erros comuns

| Erro | O que o compilador diz | Correção |
|---|---|---|
| Atribuir a uma variável não-`mut` | `` `x` is immutable, declare it with `mut` to make it mutable `` | Escreva `mut x := ...` |
| Declarar um nome duas vezes | `` redefinition of `x` `` | Atribua com `=`, ou escolha um novo nome |
| Misturar `int` e `f64` | Um erro de tipos incompatíveis | Converta explicitamente: `f64(n)` |
| Esperar que `:=` reatribua | `` redefinition of `x` `` | Use `=` |

## Exercícios

1. Declare `mut score := 10`, some 5, dobre, depois imprima.
2. Troque dois números em uma instrução sem uma terceira variável.
3. Preveja o que `println(int(2.9))` imprime, depois verifique.

## Próximo

[Tipos de Dados](ch03-02-data-types.md)
