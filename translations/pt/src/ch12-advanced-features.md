# Capítulo 12: Recursos Avançados

A maior parte de V é código comum: valores, funções, fluxo de controle. Este capítulo é
sobre a camada acima disso - as partes da linguagem que rodam enquanto o
programa ainda está sendo compilado. Atributos dizem algo ao compilador sobre uma
declaração, `$if` e `$for` decidem o que o programa vai conter, e sobrecarga de operadores
e reflexão em tempo de compilação deixam um tipo se descrever. Bem usados,
eles removem duplicação e não custam nada em tempo de execução.


## Neste capítulo

- [Atributos](ch12-01-attributes.md)
- [Condições de compilação](ch12-02-compile-time-conditions.md)
- [Laços de compilação](ch12-03-compile-time-loops.md)
- [Operator Overloading](ch12-04-operator-overloading.md)

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| `@[if debug]` em uma função que retorna um valor | Erro de compilação: only functions that do NOT return values can have `@[if debug]` tags | Retorne através de um parâmetro, ou mova `$if` para o corpo |
| `$for x in some_array` | O corpo silenciosamente nunca roda - `$for` não é um laço de tempo de execução | Use um `for` normal para arrays |
| `println('${u.$(field.name)}')` | Erro de parse: unexpected token `${`, expecting name | Leia em um local: `value := u.$(field.name)` |
| Definir `>` ou `!=` | Erro de compilação: they are auto generated from `==` and `<` | Defina `==` e `<` no lugar |
| Chamar uma função `@[unsafe]` fora de `unsafe` | Aviso: must be called from an `unsafe` block | Envolva a chamada em `unsafe { }` |
| `$if sizeof(int) == 1` | Erro de compilação: cannot evaluate the condition at compile time | Use um `if` de tempo de execução, ou `$compile_error` dentro de um `$if` suportado |

## Referência

### Atributos

| Atributo | Efeito |
|---|---|
| `@[deprecated]` | Avisa onde a declaração é usada |
| `@[deprecated: 'reason']` | O mesmo, com o motivo no aviso |
| `@[inline]` / `@[noinline]` | Pede ao compilador C que faça (ou não) inline de uma função |
| `@[unsafe]` | Marca uma função como insegura; chamadores são avisados fora de `unsafe` |
| `@[if flag]` | Compila a declaração só quando `flag` vale; funções precisam não retornar nada |
| `@[direct_array_access]` | Confia nos índices de array do programador na função, pulando verificações de limites |
| `@[heap]` | Sempre aloca a struct na heap (veja [Capítulo 4](ch04-ownership-and-memory.md)) |
| `@[packed]` | Empacota campos de struct sem padding (veja [Capítulo 4](ch04-ownership-and-memory.md)) |

### Formas de tempo de compilação

| Forma | Significado |
|---|---|
| `$if cond { } $else { }` | Compila só o ramo correspondente |
| `$if flag ? { }` | Ramifica em uma `-d flag` |
| `$if cond { a } $else { b }` | O mesmo, como expressão |
| `$for field in T.fields` | Desenrola sobre campos de struct |
| `$for e in T.values` | Desenrola sobre valores de enum |
| `$for v in T.variants` | Desenrola sobre variantes de tipo soma |
| `$for m in T.methods` | Desenrola sobre métodos |
| `$for a in T.attributes` | Desenrola sobre atributos de declaração |
| `$for part in 'a/b'.split('/')` | Desenrola sobre um split de string de tempo de compilação |
| `$d('name', default)` | Lê o valor de `-d name=value` |
| `$(field.name)` | Acessa um campo pelo nome refletido |
| `$method(args)` | Chama um método pelo nome refletido |
| `$embed_file(path)` | Embute um arquivo no executável em tempo de compilação |
| `$compile_error('msg')` / `$compile_warn('msg')` | Para / avisa a compilação |

### Condições `$if`

| Condição | Verdadeira quando |
|---|---|
| `windows`, `linux`, `macos` | Compilando para aquele SO |
| `x64` | Compilando para um alvo de 64 bits |
| `debug` | Compilado com `-g` |
| `test` | Compilado por `v test` |
| `prealloc` | Compilado com `-prealloc` |
| `autofree` | Compilado com `-autofree` |
| `ownership` | Compilado com `-ownership` |
| `gcboehm` | Usando o coletor Boehm |
| `vgc` | Usando o coletor próprio de V |
| `myflag ?` | Compilado com `-d myflag` |

### Operadores que você pode sobrecarregar

| Operador | Forma de método | Notas |
|---|---|---|
| `+ - * / %` | `fn (a T) + (b T) T` | Atribuição composta é gerada |
| `< ==` | `fn (a T) < (b T) bool` | Geram `> <= >=` e `!=` |
| `[]` | `fn (a T) [] (i int) E` | Leitura por índice |
| `[]=` | `fn (mut a T) []= (i int, v E)` | Escrita por índice |

## Exercícios

1. Escreva um wrapper `@[deprecated: 'use area2']` em volta de uma função, chame-o, e leia o aviso.
2. Escreva `fn sum[T](values []T) T` que só compila para `T` numérico usando `$if T is int { ... } $else $if T is f64 { ... }`.
3. Adicione um método `validate` que usa `$for field in Config.fields` para rejeitar strings vazias, e um atributo `@[json: 'name']` em um campo que o laço imprime.

## Próximo

[Capítulo 13: Verificação Formal e V](ch13-formal-verification.md)
