# Strings

Uma string V é uma sequência imutável de bytes que se espera conter texto
UTF-8. Imutável significa que você nunca edita uma string no lugar: você a fatia, constrói
uma nova, ou usa um builder. UTF-8 significa que a contagem de bytes e a contagem de
caracteres não são a mesma coisa - uma distinção à qual esta página volta o tempo todo.

## O básico

```v
fn main() {
    s := 'Hello'
    println(s.len)
    b := s[0]
    println(b)
    println(typeof(b).name)
    println(s[1..4])
    println(s#[-3..])
    println(s#[..-3])
}
```
```output
5
72
u8
ell
llo
He
```

Três coisas a notar:

- `.len` é o número de **bytes**, não de caracteres.
- `s[0]` é um byte `u8`, não uma string de um caractere.
- Fatiar usa a mesma sintaxe de intervalo dos arrays, com `#` habilitando índices a partir
  do fim: `s#[-3..]` são os três últimos bytes, `s#[..-3]` descarta os três últimos.

Strings se concatenam com `+`, comparam com os operadores usuais, e interpolam
com `${}`:

```v
fn main() {
    mut s := 'abc'
    s += 'def'
    println('joined: ${s}')
    println('abc' < 'abd')
    name := 'V'
    n := 3
    println('hello ${name} ${n + 1}')
}
```
```output
joined: abcdef
true
hello V 4
```

`${...}` aceita qualquer expressão, incluindo outro literal de string, e é a
alternativa legível a colar pedaços com `+`.

### Bytes versus runes

`'héllo'` parece cinco caracteres, mas `é` é dois bytes em UTF-8:

```v
fn main() {
    s := 'héllo'
    println(s.len)
    println(s.runes().len)
    println(s.runes())
    println(s.to_upper())
}
```
```output
6
5
[`h`, `é`, `l`, `l`, `o`]
HÉLLO
```

`runes()` decodifica o texto em `[]rune`, então seu comprimento é a contagem de caracteres.
`to_upper()` também respeita runes. Indexação e fatiamento não: eles trabalham em bytes
crus e vão alegremente partir um caractere multibyte se você der a eles o limite
errado.

### Métodos comuns

```v
fn main() {
    s := 'a,b,c'
    println(s.split(','))
    println(s.split_nth(',', 2))
    println(s.index('b') or { -1 })
    println(s.index('z') or { -1 })
    println(s.contains('b'))
    println(s.count(','))
    println(s.replace(',', '-'))
    println(s.repeat(2))
    println('  hi  '.trim_space())
    println('abc'.reverse())
    println(['a', 'b'].join('-'))
}
```
```output
['a', 'b', 'c']
['a', 'b,c']
2
-1
true
2
a-b-c
a,b,ca,b,c
hi
cba
a-b
```

`index` retorna um option, então é usado com `or` (ou verificado com `if`).
`join` é um método em `[]string`, não em strings. `reverse()` inverte bytes -
bom para ASCII, errado para texto com caracteres multibyte.

### Escapes, strings cruas, multilinha

```v
fn main() {
    println('a\tb')
    println('line1\nline2')
    println(r'raw\n stays')
    println('\x41')
    s := 'multi
line'
    println(s.len)
}
```
```output
a	b
line1
line2
raw\n stays
A
10
```

Strings entre aspas simples processam escapes (`\n`, `\t`, `\\`, `\'`, `\xNN`,
`\uNNNN`). Um `r` inicial cria uma string crua onde barras invertidas são literais. Um
literal de string pode se estender por linhas; a nova linha faz parte da string.

### Convertendo

```v
fn main() {
    println('42'.int())
    println('3.5'.f64())
    println('true'.bool())
    println('nope'.int())
}
```
```output
42
3.5
true
0
```

A conversão é um método na string, e uma string que não faz parse produz
o valor zero (`0`, `false`, `0.0`) em vez de um erro. Verifique a entrada primeiro
quando um valor ruim precisa ser rejeitado.

## Construindo strings

`s += pedaço` repetido funciona, mas um builder é a ferramenta pretendida para montar
uma string em um laço:

```v
import strings

fn main() {
    mut b := strings.new_builder(10)
    b.write_string('Hello')
    b.write_u8(` `)
    b.write_string('builder')
    println(b.str())
}
```
```output
Hello builder
```

`strings.Builder` é um buffer de bytes expansível com `write_string`, `write_u8`,
`write_rune` e amigos; `str()` produz a string final. O tamanho inicial é
só uma dica.

## Aprofundando

- **Strings são imutáveis.** `s[0] = \`x\`` é rejeitado duas vezes: `s` é imutável,
  e `cannot assign to s[i] since V strings are immutable`. Para mudar texto,
  construa uma nova string - um slice, `replace`, ou um builder.
- **Um slice é uma visão do mesmo texto.** `s[1..3]` não muda `s`, e
  ambos os valores permanecem válidos: como nada pode modificar uma string no lugar, compartilhar
  uma entre variáveis é sempre seguro.
- **Fatiar não valida UTF-8.** `'é'[0..1]` é um byte de um caractere de dois bytes:
  compila, imprime lixo, e te deixa com uma string inválida. Fatia em limites de rune
  quando o texto importa.
- **`#` também limita slices de string.** `s#[..-3]` em uma string curta retorna uma
  string vazia em vez de entrar em panic, como os arrays.
- **Literais de rune usam crases.** `` `a` `` é um `rune`; `'a'` é uma string.
  Comparações como `for c in s.runes() { if c == `x` { ... } }` misturam os dois.
- **`byte` não existe mais.** Código V antigo diz `byte`; V atual usa `u8`, que é
  o que `s[i]` retorna.
- **`split` mantém campos vazios.** `'a,,b'.split(',')` tem três elementos,
  incluindo o vazio. Use `split_any` ou filtre quando você quer dizer "pule
  os vazios".

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| Tratar `s.len` como contagem de caracteres | Contagem errada para texto não-ASCII | `s.runes().len` |
| Tratar `s[i]` como um caractere | Você recebe um `u8` | Use `s.runes()` ou fatie os bytes de uma rune |
| `s[0] = \`x\`` | `V strings are immutable` | Construa uma nova string |
| `.reverse()` em texto Unicode | Saída UTF-8 quebrada | Inverta `s.runes()` e junte |
| Fatiar no meio de uma rune | UTF-8 inválido, saída lixo | Fatia em limites de rune |
| Usar `index()` como int | É um option | `s.index(x) or { -1 }` |
| Somar um número a uma string | `cannot use int literal as string` | Interpole: `'${n}'` |
| Fazer parse sem verificar | Entrada inválida vira `0` / `false` | Valide, ou use `strconv` |

## Referência

| Forma | Significado |
|---|---|
| `'text'`, `r'raw'` | Literal interpretado / cru |
| `\n`, `\t`, `\\`, `\'`, `\xNN`, `\uNNNN` | Escapes |
| `` `a` `` | Literal de rune |
| `s.len` | Comprimento em bytes |
| `s[i]` | Byte em `i` (`u8`) |
| `s[a..b]`, `s#[-3..]` | Slice de bytes, com forma a partir do fim |
| `s + t`, `s += t` | Concatenação |
| `'${expr}'` | Interpolação |
| `s.runes()`, `s.bytes()` | Visões `[]rune` / `[]u8` |
| `s.contains(t)`, `s.starts_with(t)`, `s.ends_with(t)` | Testes |
| `s.index(t)`, `s.last_index(t)` | Posições opcionais |
| `s.split(d)`, `s.split_nth(d, n)`, `s.rsplit(d)` | Divisão |
| `s.trim_space()`, `s.trim(cutset)` | Aparar |
| `s.to_upper()`, `s.to_lower()`, `s.capitalize()` | Caixa |
| `s.replace(a, b)`, `s.replace_once(a, b)` | Substituição |
| `s.repeat(n)`, `s.reverse()` | Repetição / inversão de bytes |
| `s.int()`, `s.f64()`, `s.bool()` | Conversão para zero em caso de falha |
| `[]string.join(sep)` | Junta um array de strings |

## Exercícios

1. Imprima o número de caracteres e o número de bytes no seu nome, e
   explique a diferença.
2. Escreva uma função que inverte uma string corretamente para texto Unicode.
3. Use `strings.Builder` para construir a string separada por vírgulas `1,2,3,4,5`
   a partir de um laço.

## Próximo

[Capítulo 9: Tratamento de Erros](ch09-error-handling.md)
