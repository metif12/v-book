# Pattern Matching

`match` é o desvio múltiplo de V. Ele compara um valor com uma lista de
padrões, executa o primeiro ramo que se encaixa, e - diferente de um `switch` em muitas
linguagens - é uma expressão, então a construção inteira pode produzir um valor.
Ele funciona em números, strings, runes, enums, options e tipos soma, o que o torna
o companheiro natural do [Capítulo 6](ch06-enums-and-sum-types.md).

## O básico

Cada ramo é um padrão seguido de um bloco. `else` pega o que nenhum padrão
tratou:

```v
fn grade(n int) string {
    return match n {
        0, 1, 2 { 'low' }
        3...5 { 'mid' }
        6...100 { 'high' }
        else { 'other' }
    }
}

fn main() {
    for n in [0, 4, 6, 101] {
        println('${n}: ${grade(n)}')
    }
}
```
```output
0: low
4: mid
6: high
101: other
```

Vírgulas listam vários valores para um ramo, e `a...b` é um intervalo inclusivo:
`3...5` casa com `3`, `4` e `5`. O ramo `else` pega valores que os padrões
não cobrem - sem ele, um `int` não tratado produz silenciosamente o valor
zero.

A mesma forma funciona em strings, e a expressão final do ramo escolhido é
o valor do `match` inteiro:

```v
fn shell(os_name string) string {
    return match os_name {
        'windows' { 'PowerShell' }
        'linux' { 'bash' }
        else { 'unknown' }
    }
}

fn main() {
    println(shell('windows'))
    println(shell('linux'))
    println(shell('plan9'))
}
```
```output
PowerShell
bash
unknown
```

## Casando em condições

Casar `true` transforma `match` em uma cadeia `if - else if - else`:

```v
fn size(n int) string {
    return match true {
        n > 10 { 'big' }
        n > 3 { 'medium' }
        else { 'small' }
    }
}

fn main() {
    println(size(20))
    println(size(5))
    println(size(1))
}
```
```output
big
medium
small
```

Esta é a forma idiomática de escrever ramos com guarda - uma condição por
ramo, em ordem de prioridade.

## Enums

Para um enum, `.variant` é açúcar para `Enum.variant`, e os ramos se leem
como uma máquina de estados:

```v
enum Direction {
    north
    south
    east
    west
}

fn turn(d Direction) string {
    return match d {
        .north { 'turning north' }
        .south { 'turning south' }
        .east { 'turning east' }
        .west { 'turning west' }
    }
}

fn main() {
    println(turn(.north))
    println(turn(.west))
}
```
```output
turning north
turning west
```

## Tipos soma

Casar um tipo soma nomeia os tipos das variantes. Dentro de um ramo o valor é
estreitado para aquele tipo:

```v
type Shape = Circle | Rect

struct Circle {
    radius f64
}

struct Rect {
    w f64
    h f64
}

fn area(s Shape) f64 {
    return match s {
        Circle {
            c := s
            3.14 * c.radius * c.radius
        }
        Rect { s.w * s.h }
    }
}

fn main() {
    println(area(Circle{radius: 2.0}))
    println(area(Rect{w: 2.0, h: 3.0}))
}
```
```output
12.56
6.0
```

Não há `else` aqui, e o compilador exige que toda variante seja
coberta: um ramo faltando é um erro, e um `else` desnecessário também é um erro.

## Options

Um valor opcional casa com `none`; todo o resto vai para `else`:

```v
fn maybe(n int) ?int {
    if n > 0 {
        return n
    }
    return none
}

fn main() {
    o := maybe(3)
    match o {
        none { println('none') }
        else { println('some value') }
    }
    if v := maybe(5) {
        println('unwrapped ${v}')
    } else {
        println('none')
    }
}
```
```output
some value
unwrapped 5
```

Dentro do ramo `else` `o` continua sendo um `?int` - para usar o valor, desembrulhe-o
com `if v := o { ... }` ou `or`.

## Aprofundando

### Intervalos são inclusivos e usam três pontos

`1...5` casa de `1` a `5`. A forma exclusiva `1..5` é rejeitada:

```v ignore
fn main() {
    n := 3
    println(match n {
        1..5 { 'in' } // error: match only supports inclusive (`...`) ranges
        else { 'out' }
    })
}
```

Intervalos funcionam em `int` e `rune` (e constantes desses tipos):

```v
fn classify(c rune) string {
    return match c {
        `a`...`z` { 'lower' }
        `A`...`Z` { 'upper' }
        `0`...`9` { 'digit' }
        else { 'other' }
    }
}

fn main() {
    for c in [`q`, `Q`, `5`, `!`] {
        println('${c} ${classify(c)}')
    }
}
```
```output
q lower
Q upper
5 digit
! other
```

### Matches em enums não são verificados, os de tipos soma são

Um `match` em um enum compila mesmo quando falta uma variante. Se essa variante
aparecer em tempo de execução, a expressão produz um resultado indefinido - uma string
vazia em uma execução, um crash em outra. Sempre liste toda variante ou adicione
`else`.

Um `match` em um tipo soma é verificado em tempo de compilação, então o hábito seguro dos
enums é desnecessário ali - e `else` é proibido quando tudo está
coberto.

### Arrays casam por conteúdo

Um padrão pode ser um array, e ele compara elemento a elemento:

```v
fn main() {
    a := [1, 2]
    b := [1, 2]
    match a {
        b { println('same contents') }
        else { println('different') }
    }
    match [1, 2] {
        [1, 3] { println('wrong') }
        [1, 2] { println('right') }
        else { println('else') }
    }
}
```
```output
same contents
right
```

### O que não pode ser um padrão

- Literais de struct: `Point{x: 1, y: 2}` é um erro de sintaxe em um ramo de match.
  Case um campo, ou use `if`.
- Um valor dentro de um option: `match o { 5 { ... } }` é rejeitado com
  `` match expression with Option type only checks against `none` ``. Desembrulhe
  primeiro.
- Ramos `ok` / `err` para results: V não tem esses padrões. Trate um `!T`
  com `or { ... }` ou `!`.

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| `1..5` em um ramo | `` match only supports inclusive (`...`) ranges `` | Escreva `1...5` |
| Faltar variante de enum sem `else` | Compila; resultado indefinido em tempo de execução | Cubra toda variante ou adicione `else` |
| Faltar variante de tipo soma | `` match must be exhaustive `` | Adicione o ramo |
| `else` em um match exaustivo de tipo soma | `` match expression is exhaustive, `else` is unnecessary `` | Remova `else` |
| Casar um option contra um valor | `` only checks against `none` `` | Desembrulhe com `if v := o` |
| `ok` / `err` em um match | `` undefined ident: `ok` `` | Use `or { ... }` ou `!` |
| `Point{x: 1}` como padrão | `` invalid expression: unexpected token `{` `` | Case `p.x`, ou use `if` |

## Referência

| Padrão | Casa com |
|---|---|
| `5` | Um valor exato |
| `1, 2` | Qualquer um de vários valores |
| `1...5` | Um intervalo inclusivo |
| `'text'` | Uma string |
| `.variant` | Uma variante de enum |
| `Type { ... }` | Uma variante de tipo soma, estreitada |
| `none` | Um option vazio |
| `else` | Qualquer coisa não casada acima |
| `match true { cond { ... } }` | Condições booleanas |

## Exercícios

1. Escreva `fn season(month int) string` usando intervalos, com `else` para meses inválidos.
2. Case um `?string`: imprima `none` para o caso vazio e desembrulhe o valor caso contrário.
3. Estenda `Shape` com uma variante `Square` e trate-a em `area` e em um novo `match` que não tem `else`.

## Próximo

[Structs, Enums e Match](ch06-04-by-example-structs-and-enums.md)
