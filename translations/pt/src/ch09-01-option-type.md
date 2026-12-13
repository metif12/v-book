# Tipo Option

Um option é um valor que pode estar ausente: `?T` é ou um `T` ou `none`. V não tem
`null`, então "não há nada aqui" é um tipo que o compilador te obriga a tratar.
Uma consulta a map que erra ou uma busca que não encontra nada retorna um option.

## O básico

Uma função que retorna `?T` ou retorna um valor ou `none`:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    println(half(10) or { -1 })
    println(half(7) or { -1 })
    println(half(10))
}
```
```output
5
-1
Option(5)
```

O bloco `or` roda só quando o resultado é `none`, e sua última expressão é
o fallback. Imprimir um option diretamente mostra seu invólucro: `Option(5)`.

## Criando um option

Qualquer expressão pode ser transformada em um option com um cast, e várias operações
padrão já retornam um - uma consulta a map, por exemplo:

```v
fn main() {
    a := ?int(42)
    b := ?int(none)
    println(a or { 0 })
    println(b or { 8080 })
    m := {
        'v': 1
    }
    println(m['v'] or { 0 })
    println(m['missing'] or { 0 })
}
```
```output
42
8080
1
0
```

Um campo de struct também pode ser opcional, que é como uma configuração expressa "não definido":

```v
struct Config {
mut:
    port ?int
}

fn main() {
    mut c := Config{}
    println(c.port or { 80 })
    c.port = 8080
    println(c.port or { 80 })
    c.port = none
    println(c.port or { 80 })
}
```
```output
80
8080
80
```

## Desembrulhando

Quatro formas cobrem a maior parte do código. A primeira é um padrão:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    println(half(10) or { 0 })
    println(half(8) or { panic('no half') })
}
```
```output
5
4
```

A segunda sai da função - `or { return }` em `main`, `or { return none }`
em outra função option:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn quarter(n int) ?int {
    h := half(n) or { return none }
    return h / 2
}

fn main() {
    println(quarter(8) or { -1 })
    println(quarter(7) or { -1 })
}
```
```output
2
-1
```

A terceira é a guarda `if`, que desembrulha só no seu ramo de sucesso:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    if x := half(10) {
        println('half is ${x}')
    } else {
        println('no half')
    }
    if x := half(7) {
        println('half is ${x}')
    } else {
        println('no half')
    }
}
```
```output
half is 5
no half
```

A quarta propaga `none` para o chamador com `?`:

```v
fn inner(n int) ?int {
    if n < 0 {
        return none
    }
    return n * 2
}

fn outer(n int) ?int {
    x := inner(n)?
    return x + 1
}

fn main() {
    println(outer(3) or { -1 })
    println(outer(-1) or { -1 })
}
```
```output
7
-1
```

`?` só é permitido em uma função que ela mesma retorna um option.

## Aprofundando

**`or` precisa produzir o tipo do valor, ou sair.** `x or { none }` é um erro de
compilação: o bloco precisa fornecer um `int`, não `none`. Escreva `or { return none }`
quando você quiser propagar.

**Um option não é um booleano.** `if x` onde `x` é `?int` falha com "non-bool
type `?int` used as if condition". Use `if x != none`, uma guarda `if`, ou `or`.

**`if x != none` desembrulha só dentro do ramo.** Fora, `x` é um option
de novo:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    x := half(10)
    if x != none {
        println(x + 1)
    }
    println(x)
}
```
```output
6
Option(5)
```

A primeira linha imprime `6`; a segunda imprime `Option(5)`, porque a verificação não
mudou a variável.

**`match` também não desembrulha.** Um braço `none` funciona, mas o ramo `else`
ainda recebe o option:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    x := half(10)
    match x {
        none { println('none') }
        else { println('some ${x}') }
    }
}
```
```output
some Option(5)
```

Ele imprime `some Option(5)`. Prefira `or` ou a guarda `if` quando você quiser o
valor desembrulhado.

**Options comparam por valor.** `==` e `!=` funcionam entre dois options do
mesmo tipo, e contra `none`:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    a := half(10)
    b := half(10)
    c := half(8)
    println(a == b)
    println(a == c)
    println(a == none)
}
```
```output
true
false
false
```

**`?` e `!` não são intercambiáveis.** `?` propaga só um option; em uma
chamada result ele está depreciado ("propagating a Result like an Option is
deprecated, use `r(n)!`"). `!` em uma chamada option é um erro de compilação.

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| `x := f()` quando `f` retorna `?T` | Erro de compilação: a chamada precisa ter um bloco `or` ou `?` | Adicione `or { ... }` ou propague |
| `if x` onde `x` é `?int` | Erro de compilação: tipo não-bool | `if x != none` ou uma guarda `if` |
| `or { none }` | Erro de compilação: o bloco precisa fornecer um `T` | `or { return none }` |
| `f()!` em uma função option | Erro de compilação: `!` propaga Results | `f()?` ou `or` |
| `r()?` em uma função result | Erro de depreciação | `r()!` |
| Usar `x` como `int` depois de `if x != none` | Continua sendo um option | Mantenha o uso dentro do ramo |
| Assumir que `match` `else` desembrulha | Ele ainda guarda o option | Use `or` ou uma guarda |

## Referência

| Forma | Significado |
|---|---|
| `?T` | Um `T` ou `none` |
| `none` | O valor ausente |
| `?int(x)` | Um valor option explícito |
| `x or { fallback }` | Desembrulha, ou usa o fallback |
| `x or { return none }` | Desembrulha, ou propaga |
| `x or { panic('message') }` | Desembrulha, ou aborta |
| `x?` | Propaga `none` (o chamador retorna `?T`) |
| `if x := f() { } else { }` | Desembrulha no ramo de sucesso |
| `if x != none { }` | Verifica, desembrulhado dentro do ramo |
| `m[key]` | Uma consulta a map, já um option |
| `x == y`, `x == none` | Igualdade de options |

## Exercícios

1. Escreva `first_even(items []int) ?int` que retorna o primeiro número par, ou
   `none`. Chame com um padrão e com propagação `?`.
2. Dê a uma struct um campo opcional. Leia com `or`, atribua `none`, leia
   de novo, e explique as duas saídas.
3. Chame uma função `?int` de dentro de uma função `!int`. Leia o erro, depois
   corrija com um bloco `or` que retorna um erro.

## Próximo

[Tipo Result](ch09-02-result-type.md)
