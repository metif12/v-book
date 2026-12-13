# Enums

Um enum é um tipo com um conjunto fixo de valores nomeados. Ele transforma um conjunto de
constantes em um tipo que o compilador pode verificar, então uma função que recebe um
`Color` não pode receber um dia da semana. Cada variante tem um valor inteiro por
baixo dos panos, o que torna enums baratos, hasháveis e fáceis de converter.

## Declarando um enum

```v
enum Direction {
    up
    down
    left
    right
}

fn turn(d Direction) Direction {
    return match d {
        .up { .right }
        .right { .down }
        .down { .left }
        .left { .up }
    }
}

fn main() {
    mut steps := Direction.up
    println(steps)
    steps = turn(steps)
    println(steps)
    println(int(steps))
}
```
```output
up
right
3
```

Dentro de um ramo de `match`, `.up` significa `Direction.up` - o tipo já é
conhecido a partir do valor que está sendo comparado. A forma abreviada também funciona em atribuições
quando o tipo alvo é conhecido (`steps = .left`).

## Valores e conversão

Por padrão a primeira variante é `0` e cada seguinte é uma a mais, então um
enum converte para `int`:

```v
enum HttpStatus {
    ok        = 200
    not_found = 404
    failure   = 500
}

fn main() {
    println(int(HttpStatus.ok))
    println(HttpStatus.not_found)
    println(int(HttpStatus.not_found))
}
```
```output
200
not_found
404
```

Depois de um valor explícito, a numeração continua a partir dele:

```v
enum Code {
    a = -1
    b
    c = 10
    d
}

fn main() {
    println('${int(Code.a)} ${int(Code.b)} ${int(Code.c)} ${int(Code.d)}')
}
```
```output
-1 0 10 11
```

`b` é `0` (um depois de `-1`) e `d` é `11` (um depois de `10`).

`E.from(n)` vai no sentido contrário e retorna um result, porque nem todo inteiro
é uma variante:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := Color.from(1) or {
        println('bad value')
        return
    }
    println(c)
    fallback := Color.from(9) or { Color.red }
    println(fallback)
}
```
```output
green
red
```

`from` falha com `invalid value` para um número fora do intervalo.

## `str()` e nomes customizados

`str()` retorna o identificador da variante como string, e `println` o usa:

```v
enum Theme {
    light
    dark
}

fn main() {
    println(Theme.light)
    println(Theme.dark.str())
}
```
```output
light
dark
```

Definir seu próprio método `str()` substitui esse padrão:

```v
enum Color {
    red
    green
    blue
}

fn (c Color) str() string {
    return match c {
        .red { 'RED' }
        .green { 'GREEN' }
        .blue { 'BLUE' }
    }
}

fn main() {
    println(Color.red)
    println('${Color.green}')
}
```
```output
RED
GREEN
```

## Tipos inteiros subjacentes

Por padrão o tipo subjacente é `int`. `as` escolhe um mais estreito, o que
reduz o tamanho do valor:

```v
enum Small as u8 {
    a
    b
    c
}

fn main() {
    println(sizeof(Small))
    println(int(Small.c))
    println(Small.b)
}
```
```output
1
2
b
```

## Enums de flag

`@[flag]` torna as variantes flags de bits - valores `1`, `2`, `4`, ... - então elas
se combinam com `|` e são testadas com `&` ou `.has()`:

```v
@[flag]
enum Permission {
    read
    write
    exec
}

fn main() {
    p := Permission.read | Permission.exec
    println(p)
    println(p.has(.read))
    println(p.has(.write))
    println(int(p))
}
```
```output
Permission{.read | .exec}
true
false
5
```

Flags são ideais para conjuntos de opções que viajam como um único inteiro.

## Enums como chaves de map

Enums são hasháveis, então funcionam bem como chaves de map - uma tabela de estados, ou um
rótulo por opção:

```v
enum Theme {
    light
    dark
}

fn main() {
    labels := {
        Theme.light: 'Light'
        Theme.dark:  'Dark'
    }
    println(labels[Theme.dark])
    println(labels[Theme.light])
}
```
```output
Dark
Light
```

## Aprofundando

### Valores precisam ser únicos

Duas variantes com o mesmo valor são um erro de compilação:

```v ignore
enum Dup {
    x = 1
    y = 1 // error: enum value `1` already exists
}
```

O compilador sugere `@[_allow_multiple_values]` quando duplicatas são
deliberadas - por exemplo aliases do mesmo estado - mas use com moderação,
porque `str()` e `from()` só conseguem nomear uma das duplicatas.

### Só a igualdade é definida

`==` e `!=` funcionam em enums; ordenação não:

```v ignore
enum Color {
    red
    green
}

fn main() {
    println(Color.red < Color.green) // error: only `==` and `!=` are defined on `enum`
}
```

Converta com `int()` quando precisar comparar ou fazer aritmética.

### Fazer cast de um inteiro para enum é inseguro

`E.from(n)` é verificado; um cast cru não é, e V exige que você diga isso:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := unsafe { Color(2) }
    println(c)
}
```
```output
blue
```

### Matches em enums não são verificados quanto a exaustividade

Diferente de um match em um tipo soma, um match em um enum não precisa cobrir toda
variante. Se o valor não cair em nenhum ramo, o resultado é indefinido - muitas vezes o valor
zero, às vezes pior. Sempre cubra toda variante, ou adicione `else`.

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| Duas variantes com o mesmo valor | `` enum value `1` already exists `` | Dê a cada uma um valor único, ou opte por `@[_allow_multiple_values]` |
| `Color.red < Color.green` | `` only `==` and `!=` are defined on `enum` `` | Compare `int(a) < int(b)` |
| `Color(2)` sem `unsafe` | `` casting numbers to enums, should be done inside `unsafe{}` blocks `` | Use `Color.from(2)` |
| Um `match` não exaustivo em um enum | Compila; valores não tratados produzem um resultado indefinido | Liste toda variante ou adicione `else` |
| Esperar que `str()` retorne um rótulo customizado | Ele retorna o identificador a menos que você o sobrescreva | Defina `fn (e E) str() string` |

## Referência

| Forma | Significado |
|---|---|
| `enum E { a b c }` | Variantes com valores `0`, `1`, `2` |
| `enum E { a = 10 b }` | Valores explícitos e continuados |
| `enum E as u8` | Tipo inteiro subjacente mais estreito |
| `@[flag] enum E` | Flags de bits: `1`, `2`, `4`, ... |
| `E.a` / `.a` | Variante qualificada / abreviada |
| `int(e)` | O inteiro subjacente |
| `e.str()` | O nome da variante, ou sua sobrescrita |
| `E.from(n)` | `!E` a partir de um inteiro |
| `unsafe { E(n) }` | Cast não verificado de um inteiro |

## Exercícios

1. Modele um semáforo como um enum com um método `next()` que cicla vermelho, verde, amarelo.
2. Escreva um enum para os dias da semana com um método `is_weekend() bool`.
3. Dê a um enum `@[flag]` de permissões os valores `read`, `write`, `exec`; combine dois e teste cada um com `has()`.

## Próximo

[Tipos Soma](ch06-02-sum-types.md)
