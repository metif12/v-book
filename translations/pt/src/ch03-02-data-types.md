# Tipos de Dados

V é estaticamente tipada: todo valor tem um tipo que o compilador conhece antes de o
programa rodar. Tipos decidem o que cabe em uma variável, o que uma operação significa,
e quais erros são pegos em tempo de compilação em vez de em produção.

## Tipos primitivos

| Tipo | Tamanho (bytes) | Intervalo ou significado |
|---|---|---|
| `i8` | 1 | -128 a 127 |
| `i16` | 2 | -32.768 a 32.767 |
| `i32` | 4 | -2^31 a 2^31-1 |
| `i64` | 8 | -2^63 a 2^63-1 |
| `int` | palavra da plataforma | 8 bytes em 64 bits, 4 em 32 bits |
| `u8` | 1 | 0 a 255 |
| `u16` | 2 | 0 a 65.535 |
| `u32` | 4 | 0 a 2^32-1 |
| `u64` | 8 | 0 a 2^64-1 |
| `f32` | 4 | ponto flutuante de 32 bits |
| `f64` | 8 | ponto flutuante de 64 bits |
| `bool` | 1 | `true` ou `false` |
| `rune` | 4 | um ponto de código Unicode (`u32`) |
| `string` | cabeçalho | texto UTF-8 |

`i128` e `u128` também existem para inteiros de 128 bits.

Código V antigo usa `byte`; ele foi removido. Escreva `u8`.

`isize` e `usize` são os nomes antigos de `int` e `uint`; o V atual os
deprecia. Lembre-se de que `int` é a largura do ponteiro do alvo - use
`i64`/`i32` (ou `u64`/`u32`) quando o tamanho não puder depender do alvo.

## Inteiros

```v
fn main() {
    small := i8(127)
    big := i64(9000000000)
    unsigned := u8(255)
    println('${small} ${big} ${unsigned}')
}
```
```output
127 9000000000 255
```

Um literal sozinho é um `int`. Converta com `T(valor)` quando precisar de outra
largura:

```v
fn main() {
    n := 42
    wide := i64(n)
    narrow := u8(255)
    println('${n} ${wide} ${narrow}')
}
```
```output
42 42 255
```

## Aritmética de inteiros

`/` entre inteiros descarta o resto; `%` o devolve:

```v
fn main() {
    println(7 / 2)
    println(7 % 2)
}
```
```output
3
1
```

Estouro dá a volta silenciosamente - não há pânico:

```v
fn main() {
    x := i64(9223372036854775807)
    println(x + 1)
}
```
```output
-9223372036854775808
```

Esse é o mínimo de `i64`. Verifique seus intervalos antes de fazer aritmética em valores
que podem crescer.

## Floats

`f64` é o tipo de ponto flutuante padrão; `f32` reduz pela metade a memória por menos precisão.

```v
fn main() {
    pi := 3.14159
    radius := 2.0
    println(pi * radius * radius)
    println(f64(1) / 3)
}
```
```output
12.56636
0.3333333333333333
```

Ponto flutuante é uma aproximação - nunca compare dois floats com `==`.

## Booleanos

```v
fn main() {
    ready := true
    println(!ready)
    println(ready && false)
    println(ready || false)
}
```
```output
false
false
true
```

`&&` e `||` avaliam em curto-circuito: o lado direito não é avaliado quando o esquerdo
já decide o resultado.

## Strings

Uma `string` é uma sequência de bytes UTF-8. Ela é imutável, e conhece seu próprio
tamanho:

```v
fn main() {
    s := 'héllo'
    println(s.len)      // bytes, not characters
    println(s[0])       // 104: indexing gives a byte (u8)
    println(s.runes())  // the code points
}
```
```output
6
104
[`h`, `é`, `l`, `l`, `o`]
```

`é` é um caractere mas dois bytes, e é por isso que `len` é 6 e `runes()` tem
5 entradas. Use `.runes()` quando você se importa com caracteres.

Construa strings com `+`, e anexe com `+=` quando a variável for `mut`:

```v
fn main() {
    name := 'V'
    mut s := 'hello, ' + name
    s += '!'
    println(s)
    println('1 + 1 = ${1 + 1}')
}
```
```output
hello, V!
1 + 1 = 2
```

A interpolação `${...}` funciona dentro de strings entre aspas simples e executa qualquer
expressão.

## Runes

Um `rune` é um ponto de código Unicode, escrito com crases:

```v
fn main() {
    r := `A`
    println(r)
    println(int(r))
}
```
```output
A
65
```

## Conversão é sempre explícita

V nunca converte tipos pelas suas costas:

```v ignore
fn main() {
    a := 1
    b := 2.0
    println(a + b) // does not compile: int and f64 do not mix
}
```

Escreva a conversão que você quer dizer:

```v
fn main() {
    println(int(3.9))   // 3: truncates
    println(f64(7) / 2) // 3.5
    println(u8(200))
}
```
```output
3
3.5
200
```

## Tipos compostos

Tipos primitivos são as folhas; os capítulos à frente adicionam os contêineres:
[arrays, maps e strings](ch08-collections.md), [structs](ch05-structs.md),
[enums e tipos soma](ch06-enums-and-sum-types.md).

```v
fn main() {
    numbers := [1, 2, 3]
    println(numbers)
}
```
```output
[1, 2, 3]
```

## Aprofundando: tamanhos

`sizeof(T)` é uma constante de tempo de compilação. Ele é útil quando o tamanho de um tipo importa
para memória ou ao conversar com C:

```v
fn main() {
    println(sizeof(int))
    println(sizeof(i64))
    println(sizeof(bool))
    println(sizeof(rune))
}
```
```output
8
8
1
4
```

`int` segue a palavra da plataforma, então ele é 8 aqui e 4 em um build de 32 bits -
nunca assuma 4. `bool` tem um byte, e `rune` tem 4 porque é um `u32`.

## Erros comuns

| Erro | Por quê | Correção |
|---|---|---|
| Assumir que `int` tem 32 bits | Ele é a palavra da plataforma | Use `i32` quando precisar de exatamente 4 bytes |
| Contar `'é'.len` como 1 | `len` conta bytes | Use `.runes()` para caracteres |
| `1 + 2.0` | Sem conversão implícita | `f64(1) + 2.0` |
| Comparar floats com `==` | Valores são aproximações | Compare com uma tolerância |

## Exercícios

1. Imprima o tamanho de todo tipo inteiro com `sizeof`.
2. Converta `2.99` para `int` e explique o resultado.
3. Imprima o comprimento em bytes e a contagem de runes de `'naïve'`.

## Próximo

[Funções](ch03-03-functions.md)
