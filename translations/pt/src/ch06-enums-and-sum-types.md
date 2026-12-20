# Capítulo 6: Enums e Tipos Soma

Dois tipos para "um de um conjunto fixo de coisas". Um enum é uma de um conjunto fixo
de constantes nomeadas - uma cor, um estado, uma direção. Um tipo soma é um de um
conjunto fixo de *tipos* - uma forma que é ou um círculo ou um retângulo, um valor
que é ou um int ou uma string. Ambos são tipos verificados, e ambos combinam
naturalmente com `match`, a construção de pattern matching de V.

## Enums

Um enum declara um conjunto de variantes. Cada variante tem um valor inteiro, e
o compilador verifica que um valor do tipo enum é uma delas:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := Color.blue
    println(c)
    println(int(c))
    match c {
        .red { println('warm') }
        .green { println('cool') }
        .blue { println('cool') }
    }
}
```
```output
blue
2
cool
```

Dentro de um ramo de `match`, `.red` é açúcar para `Color.red`. Enums também podem
carregar valores explícitos (`ok = 200`), usar uma base inteira mais estreita
(`enum Code as u8`), funcionar como flags de bits com `@[flag]`, e converter de e para
`int`. Tudo isso está em [Enums](ch06-01-enums.md).

## Tipos soma

Um tipo soma nomeia uma união de tipos existentes:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn area(s Shape) f64 {
    return match s {
        Circle { 3.14 * s.radius * s.radius }
        Rectangle { s.width * s.height }
    }
}

fn main() {
    println(area(Circle{radius: 5.0}))
    println(area(Rectangle{width: 10.0, height: 20.0}))
}
```
```output
78.5
200.0
```

Dentro de um ramo `Circle`, o compilador sabe que `s` é um `Circle`, então
`s.radius` é legal. Esse estreitamento é o ponto: o match trata toda
variante, e cada ramo vê o tipo certo. A história completa, incluindo
verificações `is` e casts `as`, está em [Tipos Soma](ch06-02-sum-types.md).

## Pattern matching

`match` compara um valor com ramos e executa o primeiro que se encaixa. Também é
uma expressão, então pode produzir um valor:

```v
fn describe(x ?int) string {
    if v := x {
        return 'value: ${v}'
    }
    return 'no value'
}

fn main() {
    println(describe(42))
    println(describe(none))
}
```
```output
value: 42
no value
```

`if v := x` desembrulha um opcional só quando ele tem um valor - uma de várias
formas de padrão cobertas em [Pattern Matching](ch06-03-pattern-matching.md).

## Aprofundando: exaustividade não é uniforme

Um match sobre um tipo soma precisa cobrir toda variante, ou o compilador o rejeita. Um
match sobre um enum *não* é verificado da mesma forma: omitir uma variante compila,
e o valor não tratado cai em um resultado indefinido. Sempre liste
toda variante de enum, ou adicione `else`. Essa assimetria é fácil de passar despercebida e vale
a pena lembrar; ela é demonstrada em
[Pattern Matching](ch06-03-pattern-matching.md).

## Neste capítulo

| Página | O que cobre |
|---|---|
| [Enums](ch06-01-enums.md) | Variantes, valores, `from`, flags, tipos subjacentes |
| [Tipos Soma](ch06-02-sum-types.md) | Uniões de tipos, `is`, `as`, métodos, exaustividade |
| [Pattern Matching](ch06-03-pattern-matching.md) | Formas de `match`, intervalos, options, guards via `match true` |
| [Structs, Enums e Match](ch06-04-by-example-structs-and-enums.md) | |

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| `match` em um enum sem `else` e faltando uma variante | Compila; o valor não tratado produz um resultado indefinido | Cubra toda variante ou adicione `else` |
| `match` em um tipo soma sem `else` e faltando uma variante | `` match must be exhaustive `` | Adicione o ramo, ou `else` |
| `s.radius` fora de um ramo `Circle` | `` field `radius` does not exist ... in these sumtype `Shape` variants `` | Estreite primeiro com `match` ou `is` |
| Cast `Color(2)` de um int | `` casting numbers to enums, should be done inside `unsafe{}` blocks `` | Use `Color.from(2)` |
| `match` em um option contra um valor | `` only checks against none `` | Desembrulhe primeiro: `if v := x { ... }` |

## Exercícios

1. Modele um semáforo como um enum com um método `next()`, e faça match nele.
2. Defina `type Expr = int | string` e escreva `describe(e Expr) string`.
3. Escreva um match em um enum que omite uma variante, depois adicione `else` e explique a diferença.

## Próximo

[Capítulo 7: Módulos e Pacotes](ch07-modules-and-packages.md)
