# Capítulo 13: Recursos Funcionais

V não é uma linguagem funcional, mas empresta as partes que tornam o código
mais curto: funções são valores, podem ser passadas para outras funções, e podem
carregar variáveis do escopo onde foram escritas.

## Funções são valores

Um tipo de função é escrito como sua assinatura - `fn (int) int` é "uma função
que recebe um `int` e retorna um `int`":

```v
fn double(x int) int {
    return x * 2
}

fn apply(f fn (int) int, x int) int {
    return f(x)
}

fn main() {
    println(apply(double, 21))
}
```
```output
42
```

## Funções anônimas

Um literal de função não tem nome:

```v
fn main() {
    add := fn (a int, b int) int {
        return a + b
    }
    println(add(2, 3))
}
```
```output
5
```

## Closures capturam cópias

Uma closure é uma função que usa variáveis de fora. V exige que elas sejam
listadas entre colchetes depois de `fn`:

```v
fn main() {
    mut count := 0
    inc := fn [mut count] () int {
        count++
        return count
    }
    println(inc())
    println(inc())
    println(count)
}
```
```output
1
2
0
```

A captura é uma **cópia**. `inc` tem seu próprio `count` e o incrementa, que
é por isso que imprime 1 e 2 - enquanto `count` em `main` continua 0. Capturar
não compartilha estado de volta.

Uma closure que é retornada mantém sua cópia capturada viva:

```v
fn make(start int) fn () int {
    mut n := start
    return fn [mut n] () int {
        n++
        return n
    }
}

fn main() {
    c := make(10)
    println(c())
    println(c())
}
```
```output
11
12
```

## Métodos de array

Arrays aceitam funções, o que cobre a maior parte do que você escreveria como um laço:

```v
fn main() {
    nums := [1, 2, 3, 4, 5]
    doubled := nums.map(fn (x int) int {
        return x * 2
    })
    println(doubled)
    evens := nums.filter(fn (x int) bool {
        return x % 2 == 0
    })
    println(evens)
    println(nums.any(fn (x int) bool {
        return x > 4
    }))
    println(nums.all(fn (x int) bool {
        return x > 0
    }))
}
```
```output
[2, 4, 6, 8, 10]
[2, 4]
true
true
```

## Ordenando com um comparador

`sort()` ordena elementos comparáveis; `sort_with_compare` te deixa decidir. O comparador recebe ponteiros e retorna negativo, zero ou positivo:

```v
fn main() {
    mut nums := [3, 1, 2]
    nums.sort()
    println(nums)
    nums.sort_with_compare(fn (a &int, b &int) int {
        return *b - *a
    })
    println(nums)
}
```
```output
[1, 2, 3]
[3, 2, 1]
```

## Aprofundando

- Não há `reduce` em arrays - use um laço ou seu próprio helper.
- A lista de captura é obrigatória: usar uma variável externa sem listá-la é um erro de compilação.
- Capturas são cópias, então para compartilhar estado capture algo parecido com referência (um array ou um map) ou use uma struct com métodos.
- Tipos de função funcionam como parâmetros, campos de struct e tipos de retorno - é assim que callbacks são construídos.
- Os valores capturados de uma closure vivem enquanto a closure viver, mesmo depois que a função que a criou retorna.

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| Usar uma variável externa sem listá-la | Erro de compilação: must be explicitly listed as inherited variable | Escreva `fn [x] () { ... }` |
| Esperar que uma captura escreva de volta | A variável externa fica inalterada | Retorne o valor, ou capture um contêiner compartilhado |
| Chamar `nums.reduce(...)` | Função desconhecida | Use um laço |
| Comparador recebe `int` em vez de `&int` | Incompatibilidade de tipos | Use `fn (a &int, b &int) int` |

## Referência

| Forma | Significado |
|---|---|
| `fn (int) int` | Um tipo de função |
| `fn (x int) int { ... }` | Uma função anônima |
| `fn [x, mut y] () { ... }` | Uma closure com capturas |
| `arr.map(fn (x T) U { ... })` | Transforma cada elemento |
| `arr.filter(fn (x T) bool { ... })` | Mantém elementos correspondentes |
| `arr.any(...)` / `arr.all(...)` | Um / todos correspondem |
| `arr.sort_with_compare(fn (a &T, b &T) int)` | Ordenação customizada |

## Exercícios

1. Escreva `fn apply_all(xs []int, f fn (int) int) []int` que mapeia `f` sobre o array.
2. Construa uma closure contadora e explique por que a variável externa não muda.
3. Ordene um array de strings por comprimento com `sort_with_compare`.

## Próximo

[Capítulo 14: Concorrência](ch14-concurrency.md)
