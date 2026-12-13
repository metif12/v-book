# Maps

Um map é uma coleção de pares chave/valor: cada chave aparece uma vez, e consultar uma
chave é rápido independentemente de quantas entradas o map guarda. O tipo é
`map[K]V`, onde `K` é o tipo da chave e `V` o tipo do valor.

Maps são a ferramenta certa quando você está contando coisas, agrupando coisas, ou
lembrando algo sob um nome. Sua ordem de iteração é um detalhe em que você
não deve se apoiar, e esse único fato causa mais bugs do que todo o resto
sobre eles junto.

## O básico

```v
fn main() {
    mut ages := map[string]int{}
    ages['Ada'] = 36
    ages['Grace'] = 45
    println(ages['Ada'])
    println(ages.len)
    println(ages['Nobody'])
}
```
```output
36
2
0
```

A primeira linha cria um map vazio. Atribuição insere ou substitui, `.len`
conta entradas, e ler uma chave que nunca foi definida retorna o valor zero de
`V` - aqui `0`. Esse último comportamento é deliberado: ele deixa um contador ser escrito
como `m[k]++` sem uma verificação antes.

Um literal preenche um map em uma expressão:

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    println(prices['book'])
    println(prices.len)
}
```
```output
12
2
```

### A chave existia?

O valor zero torna uma chave ausente indistinguível de um zero guardado. Quando
isso importa, teste pertencimento com `in`, ou leia com `or`:

```v
fn main() {
    ages := {
        'Ada': 36
    }
    println('Ada' in ages)
    println('Alan' in ages)
    println(ages['Alan'] or { -1 })
    println(ages['Ada']!)
}
```
```output
true
false
-1
36
```

`ages['Alan']!` entraria em panic - `V panic: map key does not exist` - porque `!`
afirma que a chave está presente. Use `or` quando a ausência é normal, e `!` só quando
a ausência é um bug sobre o qual você quer ouvir.

### Escrita

Escrever precisa de `mut`. Atribuir a uma chave existente substitui seu valor:

```v
fn main() {
    mut capitals := map[string]string{}
    capitals['france'] = 'paris'
    capitals['france'] = 'PARIS'
    println(capitals['france'])

    mut counts := map[string]int{}
    counts['a']++
    counts['a']++
    println(counts['a'])
}
```
```output
PARIS
2
```

### Iteração

Uma iteração de map produz uma chave e um valor. Você precisa declarar ambos - use `_` para
o que não precisa:

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    mut total := 0
    for _, price in prices {
        total += price
    }
    println(total)
}
```
```output
14
```

`for v in m` é um erro de compilação: `declare a key and a value variable when
ranging a map`.

**Não dependa da ordem de iteração.** A documentação de V hoje descreve ordem de
inserção, mas essa garantia é explicitamente permitida a mudar, então nunca construa lógica
sobre qual chave vem primeiro. Quando a saída precisa ser estável, colete as chaves e ordene-as:

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    mut keys := prices.keys()
    keys.sort()
    for key in keys {
        println('${key}: ${prices[key]}')
    }
}
```
```output
book: 12
pencil: 2
```

### Removendo e limpando

```v
fn main() {
    mut cache := map[string]int{}
    for i in 0 .. 4 {
        cache['k${i}'] = i
    }
    assert cache.len == 4
    cache.delete('k1')
    assert cache.len == 3
    assert 'k1' !in cache
    cache.clear()
    assert cache.len == 0
}
```

## Valores de qualquer tipo

O valor de um map pode ele mesmo ser uma coleção, que é como agrupamento e contagem são
geralmente escritos:

```v
fn main() {
    mut words := map[string][]int{}
    words['a'] << 1
    words['a'] << 2
    println(words['a'])
    println(words.len)
}
```
```output
[1, 2]
1
```

`words['a']` em uma chave ausente é lido como um array vazio, e `<<` então o preenche -
a entrada é criada pela escrita. Maps aninhados se comportam da mesma forma para escritas:

```v
fn main() {
    mut m := map[string]map[string]int{}
    m['a']['b'] = 1
    println(m['a']['b'])
    println(m.len)
}
```
```output
1
1
```

Uma leitura de uma chave aninhada ausente ainda retorna o valor zero, então
`m['missing']['x']` é `0`; só uma escrita cria o map interno.

## Maps são referências

Uma variável de map aponta para dados compartilhados, e V 0.5.3 não deixa você copiar essa
referência por atribuição:

```v ignore
fn main() {
    m := {
        'a': 1
    }
    n := m // error: cannot copy map: call `move` or `clone` method (or use a reference)
}
```

Use `.clone()` para uma cópia independente, ou passe o map para uma função:

```v
fn add(mut m map[string]int) {
    m['x'] = 1
}

fn main() {
    mut m := map[string]int{}
    add(mut m)
    println(m.len)
    mut c := m.clone()
    c['y'] = 2
    println(m.len)
    println(c.len)
}
```
```output
1
1
2
```

Um map guardado em uma struct é compartilhado com quem lê o campo:

```v
struct Registry {
mut:
    counts map[string]int
}

fn (mut r Registry) add(word string) {
    r.counts[word]++
}

fn main() {
    mut r := Registry{}
    r.add('the')
    r.add('the')
    r.add('cat')
    println(r.counts['the'])
    println(r.counts.len)
}
```
```output
2
2
```

## Chaves

Tipos de chave suportados incluem strings, inteiros, booleanos, runes, enums e
floats:

```v
enum Color {
    red
    green
}

fn main() {
    mut by_color := map[Color]int{}
    by_color[.red] = 1
    println(by_color[.red])

    mut by_rune := map[rune]int{}
    by_rune[`a`] = 2
    println(by_rune[`a`])

    mut by_bool := map[bool]string{}
    by_bool[true] = 'yes'
    println(by_bool[true])

    mut by_float := map[f64]int{}
    by_float[1.5] = 3
    println(by_float[1.5])
}
```
```output
1
2
yes
3
```

Uma struct não é um tipo de chave suportado:
`map key type 'Key' not supported`. Arrays são aceitos como chaves em 0.5.3, mas
eles fazem hash por identidade em vez de conteúdo - guardar sob `[1, 2]` e consultar
um literal `[1, 2]` novo não encontra a entrada. Use uma chave string, inteira ou
enum.

## Aprofundando

- **A ordem é um detalhe do qual você não deve depender.** Hoje ela segue a inserção,
  mas a documentação permite que isso mude; trate qualquer ordem como acidente.
- **`keys()` e `values()` seguem a ordem de iteração do map**, na qual você não deve
  confiar; ordene-os antes de usá-los para saída.
- **Igualdade compara conteúdo.** `m == n` é verdadeiro quando ambos os maps têm as
  mesmas chaves e valores, incluindo valores aninhados:

  ```v
  fn main() {
      a := {
          'x': 1
      }
      b := {
          'x': 1
      }
      c := {
          'x': 2
      }
      println(a == b)
      println(a == c)
  }
  ```
```output
true
false
```

- **Remover ou inserir durante a iteração** é fácil de errar. Colete as
  chaves primeiro, depois remova ou atualize.
- **`for k, mut v in m` edita os valores no lugar**, o que é útil para
  normalizar um map:

  ```v
  fn main() {
      mut m := {
          'a': 1
      }
      for _, mut v in m {
          v += 10
      }
      println(m['a'])
  }
  ```
```output
11
```

- **Uma consulta a map é uma consulta hash.** O custo médio não cresce com o
  número de entradas, e é por isso que maps vencem varrer um array para pertencimento.

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| `for v in m` | `declare a key and a value variable when ranging a map` | `for k, v in m` ou `for _, v in m` |
| `n := m` | `cannot copy map: call move or clone method` | `m.clone()`, ou passe-o para uma função |
| Depender da ordem de iteração de map | A documentação permite que a ordem mude | Ordene as chaves primeiro |
| Tratar uma chave ausente como erro | Você recebe o valor zero, ou um panic com `!` | Use `in` ou `or` |
| `m['missing']!` | `V panic: map key does not exist` | Use `or { ... }` |
| Struct como chave | `map key type 'Key' not supported` | Use uma string ou um enum |
| Array como chave esperando igualdade de conteúdo | A consulta é por identidade; um literal novo não encontra | Use uma chave string |
| Escrever em um map sem `mut` | `` `m` is immutable, declare it with `mut` to make it mutable `` | `mut m := ...` |

## Referência

| Forma | Significado |
|---|---|
| `map[K]V{}` | Map vazio |
| `{'a': 1, 'b': 2}` | Literal (tipo inferido) |
| `m[k]` | Leitura, valor zero quando ausente |
| `m[k] = v` | Insere ou substitui (precisa de `mut`) |
| `m[k]++` | Incrementa, começando de zero |
| `k in m`, `k !in m` | Pertencimento |
| `m[k] or { default }` | Leitura com fallback |
| `m[k]!` | Leitura, panic quando ausente |
| `m.len` | Número de entradas |
| `m.delete(k)`, `m.clear()` | Remove uma / todas |
| `m.keys()`, `m.values()` | Chaves / valores (não dependa da ordem) |
| `m.clone()` | Cópia independente |
| `m == n` | Igualdade de conteúdo |
| `for k, v in m`, `for k, mut v in m` | Iterar (não dependa da ordem) |

## Exercícios

1. Escreva `fn invert(m map[string]int) map[int]string`.
2. Escreva uma função que reporta a palavra mais comum em um slice de strings.
3. Preveja o que `map[[]int]bool` faz quando você guarda sob um array e consulta
   um literal igual, depois verifique e explique o resultado.

## Próximo

[Strings](ch08-03-strings.md)
