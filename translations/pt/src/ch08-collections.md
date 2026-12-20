# Capítulo 8: Coleções

A maioria dos programas é em grande parte coleções: uma lista de linhas, uma tabela de consulta, um pedaço
de texto. V tem três que você vai usar todo dia - arrays, maps e strings - mais
os módulos da biblioteca padrão que as estendem. Este capítulo é o passeio; as
próximas três páginas são a referência.

## O básico

### Arrays

```v
fn main() {
    mut nums := [1, 2, 3]
    nums << 4
    println(nums)
    println(nums.len)
    println(nums#[-1])
}
```
```output
[1, 2, 3, 4]
4
4
```

Arrays são ordenados e indexáveis. `<<` anexa, `.len` conta, e `#[-1]`
lê do fim. Veja [Arrays](ch08-01-arrays.md).

### Maps

```v
fn main() {
    mut ages := map[string]int{}
    ages['Ada'] = 36
    ages['Ada']++
    println(ages['Ada'])
    println(ages.len)
    println('Ada' in ages)
}
```
```output
37
1
true
```

Maps são tabelas de consulta por chave. Uma chave ausente é lida como o valor zero
do tipo do valor, `in` testa pertencimento, e a ordem de iteração não é algo com que contar.
Veja [Maps](ch08-02-maps.md).

### Strings

```v
fn main() {
    s := 'Hello, World!'
    println(s.len)
    println(s.contains('World'))
    println(s.to_upper())
    println(s.split(', '))
}
```
```output
13
true
HELLO, WORLD!
['Hello', 'World!']
```

Strings são texto UTF-8 imutável. `.len` conta bytes, indexar produz bytes,
e métodos retornam novas strings em vez de mudar a original. Veja
[Strings](ch08-03-strings.md).

## As três páginas

| Página | Tipo | Use para |
|---|---|---|
| [Arrays](ch08-01-arrays.md) | `[]T`, `[N]T` | Sequências ordenadas, pilhas, buffers |
| [Maps](ch08-02-maps.md) | `map[K]V` | Consulta por chave, contagem, agrupamento |
| [Strings](ch08-03-strings.md) | `string` | Texto, parsing, construção de saída |
| [Coleções](ch08-04-by-example-collections.md) | |

## Aprofundando

- **Os três usam `.len`.** É um campo no valor, não uma chamada de método.
- **Arrays e maps são parecidos com referência; strings são imutáveis.** Uma variável de array ou
  map aponta para dados compartilhados, então cópias exigem cuidado (`.clone()` quando você
  quer independência). Uma string pode ser compartilhada livremente porque ninguém consegue mudá-la
  no lugar.
- **Indexar falha de formas diferentes.** Um índice de array fora do intervalo entra em panic; uma chave
  de map ausente retorna o valor zero (ou entra em panic com `!`); um índice de string
  é um byte.
- **`or` é o idioma para "talvez ausente".** `m[k] or { default }` para maps,
  `s.index(x) or { -1 }` para métodos de string que retornam option.
- **V recente: `byte` não existe mais.** Use `u8` - é o que a indexação de string retorna.
- **V recente: indexação negativa é `a#[-1]`.** `a[-1]` simples é um erro de
  compilação.
- **Nunca dependa da ordem de map.** Ordene as chaves quando a saída precisa ser estável.

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| `a[-1]` | `negative index -1` | `a#[-1]` |
| Esperar que `b := a` copie um array | Os dois nomes compartilham o buffer | `a.clone()` |
| `for v in m` sobre um map | Erro de compilação | `for k, v in m` |
| Imprimir um map e esperar ordem | Ordem não especificada | Ordene as chaves |
| `s[0]` tratado como um caractere | É um byte `u8` | `s.runes()[0]` para um rune |
| Tratar `s.len` como caracteres | Bytes, não runes | `s.runes().len` |
| `byte(...)` | `unknown function: byte` | `u8(...)` |

## Referência

| Operação | Array | Map | String |
|---|---|---|---|
| Comprimento | `a.len` | `m.len` | `s.len` (bytes) |
| Leitura | `a[i]` | `m[k]` (zero se ausente) | `s[i]` (`u8`) |
| Escrita | `a[i] = v` | `m[k] = v` | Não permitido |
| Anexar | `a << v` | - | `s += t` |
| Pertencimento | `a.contains(v)` | `k in m` | `s.contains(t)` |
| Iterar | `for v in a` | `for k, v in m` | `for r in s.runes()` |
| Copiar | `a.clone()` | `m.clone()` | Compartilhar é seguro |

## Exercícios

1. Conte quantas vezes cada palavra aparece em uma frase, usando um map.
2. Inverta um array no lugar sem usar `reverse_in_place`.
3. Pegue uma string, divida em palavras, e reconstrua-a com cada palavra
   capitalizada.

## Próximo

[Capítulo 9: Tratamento de Erros](ch09-error-handling.md)
