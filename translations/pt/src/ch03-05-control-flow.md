# Fluxo de Controle

Programas decidem e repetem. V tem três ferramentas para isso: `if`, `for` e
`match` (que ganha sua própria página em
[Enums e Tipos Soma](ch06-enums-and-sum-types.md)).

## If

A condição precisa ser um `bool`, as chaves são sempre obrigatórias, e os parênteses
de linguagens estilo C são opcionais:

```v
fn main() {
    age := 25
    if age >= 18 {
        println('Adult')
    } else if age >= 13 {
        println('Teenager')
    } else {
        println('Minor')
    }
}
```
```output
Adult
```

Não existe truthiness: `if 1 {` ou `if 'text' {` não compilam. Compare
explicitamente - `if items.len > 0 {` em vez de `if items.len {`.

## If como expressão

Um `if` produz um valor, então ele pode inicializar uma variável ou ficar dentro de outra
expressão:

```v
fn main() {
    age := 25
    category := if age >= 18 { 'adult' } else { 'minor' }
    println(category)
    println(if age % 2 == 0 { 'even' } else { 'odd' })
}
```
```output
adult
odd
```

Os dois ramos precisam produzir o mesmo tipo.

## For

V tem uma única palavra-chave de laço, `for`, com várias formas:

| Forma | Itera sobre |
|---|---|
| `for {}` | para sempre - saia com `break` |
| `for i := 0; i < n; i++ {}` | contador estilo C |
| `for i in 0 .. n {}` | um intervalo, `n` excluído |
| `for x in arr {}` | valores do array |
| `for i, x in arr {}` | índice e valor do array |
| `for k, v in m {}` | chave e valor do map |

```v
fn main() {
    for i in 0 .. 3 {
        println(i)
    }
    fruits := ['apple', 'banana']
    for i, fruit in fruits {
        println('${i}: ${fruit}')
    }
    m := {'a': 1}
    for k, v in m {
        println('${k}=${v}')
    }
}
```
```output
0
1
2
0: apple
1: banana
a=1
```

`0 .. 3` é `0, 1, 2`: o limite superior não é incluído.

A forma estilo C está lá quando você precisa de um contador que você mesmo controla:

```v
fn main() {
    for i := 0; i < 3; i++ {
        println(i)
    }
}
```
```output
0
1
2
```

## Break e continue

`break` sai do laço, `continue` pula para a próxima iteração:

```v
fn main() {
    nums := [1, 2, 3, 4, 5]
    mut total := 0
    for n in nums {
        if n == 4 {
            break
        }
        if n % 2 == 0 {
            continue
        }
        total += n
    }
    println(total)
}
```
```output
4
```

Isso soma 1 e 3, depois para em 4: o total é 4.

Um laço infinito com um `break` é uma forma normal de escrever "repita até":

```v
fn main() {
    mut guard := 0
    for {
        guard++
        if guard == 2 {
            break
        }
    }
    println(guard)
}
```
```output
2
```

## Match

Um `match` escolhe um ramo por valor e é verificado quanto a exaustividade sobre enums:

```v
fn main() {
    color := 'blue'
    match color {
        'red' { println('Red!') }
        'blue' { println('Blue!') }
        else { println('Other color') }
    }
}
```
```output
Blue!
```

Veja [Pattern Matching](ch06-03-pattern-matching.md) para intervalos, tipos e tipos
soma em padrões.

## O operador `in`

`in` testa pertencimento em um array ou chave de map:

```v
fn main() {
    x := 3
    println(x in [1, 2, 3])
    ages := {'ada': 36}
    println('ada' in ages)
    println('bob' in ages)
}
```
```output
true
true
false
```

## Aprofundando

- Um intervalo `a .. b` com `a > b` roda zero vezes, o que torna `for i in 0 .. n`
  seguro para `n == 0`.
- A ordem de iteração de map não é garantida. Ordene as chaves se a ordem importar.
- `for x in arr` copia cada elemento para `x`. Para mudar o array em si,
  indexe-o (`for i in 0 .. arr.len { ... arr[i] ... }`) ou use uma forma de elemento
  `mut` - os detalhes estão em [Coleções](ch08-collections.md).

## Erros comuns

| Erro | Por quê | Correção |
|---|---|---|
| `if x {` com um número | V não tem truthiness | `if x != 0 {` |
| `if x = 1 {` | `=` atribui; a condição precisa de um bool | `if x == 1 {` |
| Esperar que `0 .. 5` inclua 5 | O fim é exclusivo | Use `0 .. 6` |
| Depender da ordem do map | A ordem de iteração pode mudar | Ordene as chaves |

## Exercícios

1. Imprima os números pares de 0 a 20 com um laço de intervalo.
2. Encontre o primeiro número de um array divisível por 7, usando `break`.
3. Reescreva um laço estilo C como laço de intervalo, e explique quando a forma estilo C ainda é necessária.

## Próximo

[Variáveis e Tipos](ch03-06-by-example-variables-and-types.md)
