# Apêndice B: Operadores

V tem o conjunto de operadores que você espera de uma linguagem da família C, com algumas regras próprias: operações não convertem tipos implicitamente, e `&&`/`||` avaliam em curto-circuito.

## Aritmética

```v
fn main() {
    println(1 + 2 * 3)
    println(7 / 2)
    println(7 % 2)
    println(2 ** 10)
}
```
```output
7
3
1
1024
```

| Operador | Significado |
|---|---|
| `+` | Adição (também concatenação de strings) |
| `-` | Subtração |
| `*` | Multiplicação |
| `/` | Divisão - trunca para inteiros |
| `%` | Resto (módulo) |
| `**` | Potência (novo em 0.5.x) |

Operandos precisam compartilhar um tipo: `1 + 2.0` não compila. Converta explicitamente (`f64(1) + 2.0`).

## Strings

```v
fn main() {
    name := 'V'
    mut s := 'Hello, ' + name
    s += '!'
    println(s)
}
```
```output
Hello, V!
```

`+` concatena strings; `+=` anexa. Não há operador de repetição de string.

## Comparação

| Operador | Significado |
|---|---|
| `==` | Igual |
| `!=` | Diferente |
| `<` | Menor que |
| `>` | Maior que |
| `<=` | Menor ou igual |
| `>=` | Maior ou igual |

Comparações retornam `bool` e exigem operandos comparáveis do mesmo tipo.

## Lógicos

```v
fn boom() bool {
    println('boom')
    return true
}

fn main() {
    println(1 < 2)
    println(1 == 2)
    println(false && boom())
    println(true || boom())
}
```
```output
true
false
false
true
```

| Operador | Significado |
|---|---|
| `&&` | E lógico |
| `\|\|` | OU lógico |
| `!` | NÃO lógico |

`boom()` nunca roda: o operando esquerdo já decide o resultado. Isso é curto-circuito.

## Bit a bit

```v
fn main() {
    println(10 & 6)
    println(10 | 6)
    println(10 ^ 6)
    println(~10)
    println(1 << 4)
    println(16 >> 2)
}
```
```output
2
14
12
-11
16
4
```

| Operador | Significado |
|---|---|
| `&` | E bit a bit |
| `\|` | OU bit a bit |
| `^` | XOR bit a bit |
| `~` | NÃO bit a bit |
| `<<` | Deslocamento à esquerda |
| `>>` | Deslocamento à direita |

Estes funcionam em tipos inteiros.

## Atribuição

```v
fn main() {
    mut x := 10
    x += 5
    x -= 3
    x *= 2
    x /= 4
    x %= 4
    println(x)
    mut bits := 12
    bits &= 10
    bits |= 1
    bits ^= 15
    bits <<= 2
    bits >>= 1
    println(bits)
}
```
```output
2
12
```

| Operador | Significado |
|---|---|
| `=` | Atribui a uma variável existente |
| `:=` | Declara e inicializa |
| `+=` `-=` `*=` `/=` `%=` | Aritmética e atribuição |
| `&=` `\|=` `^=` `<<=` `>>=` | Bit a bit e atribuição |

## Incremento e decremento

`++` e `--` são instruções, não expressões:

```v
fn main() {
    mut i := 0
    i++
    i++
    i--
    println(i)
}
```
```output
1
```

## Pertencimento e intervalo

```v
fn main() {
    println(3 in [1, 2, 3])
    println('a' in {'a': 1})
    for i in 0 .. 3 {
        println(i)
    }
}
```
```output
true
true
0
1
2
```

| Operador | Significado |
|---|---|
| `in` | Pertencimento em um array ou map |
| `is` | Teste de tipo (interfaces e tipos soma) |
| `..` | Intervalo, limite superior excluído |

## Precedência na prática

Em caso de dúvida, adicione parênteses. Estas expressões mostram como V realmente as agrupa - os valores impressos são a resposta:

```v
fn main() {
    println(1 + 2 * 3)
    println(1 << 2 + 1)
    println(1 & 3 == 3)
    println(true || false && false)
}
```
```output
7
5
false
true
```

## Não são operadores

V não tem ternário `? :` - use uma expressão `if`:

```v
fn main() {
    n := 5
    println(if n % 2 == 0 { 'even' } else { 'odd' })
}
```
```output
odd
```

`&` (endereço) e `*` (desreferência) são cobertos em [Referências](ch04-04-references.md).

## Próximo

[Apêndice C: Referência de Sintaxe V](appendix-c-syntax-reference.md)
