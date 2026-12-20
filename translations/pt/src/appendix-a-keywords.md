# Apêndice A: Palavras-chave

Estas 48 palavras são reservadas pelo compilador V - você não pode usá-las como nomes de variáveis, funções ou tipos. Todo o resto, incluindo palavras como `string` e `map`, é um identificador comum ou o nome de um tipo embutido.

| Palavra-chave | Significado |
|---|---|
| `as` | Alias de import: `import os as system` |
| `asm` | Assembly inline |
| `assert` | Verifica uma condição em tempo de execução |
| `atomic` | Declara uma variável atômica para acesso concorrente |
| `break` | Sai de um laço ou `match` |
| `const` | Constante de tempo de compilação |
| `continue` | Pula para a próxima iteração do laço |
| `defer` | Executa quando a função retorna |
| `dump` | Imprime uma expressão junto com seu valor (depuração) |
| `else` | Ramo alternativo |
| `enum` | Declaração de enumeração |
| `false` | Booleano falso |
| `fn` | Declaração de função ou método |
| `for` | Laço |
| `global` | A seção de campos `__global` / acesso global |
| `go` | Inicia uma função em uma nova goroutine |
| `goto` | Pula para um rótulo |
| `if` | Condicional |
| `import` | Traz um módulo para o arquivo |
| `in` | Teste de pertencimento |
| `interface` | Declaração de interface |
| `is` | Teste de tipo: `x is Type` |
| `isreftype` | Verificação `$isreftype(...)` em tempo de compilação |
| `likely` | Dica de ramo: geralmente verdadeiro |
| `lock` | Trava um objeto `shared` para escrita |
| `match` | Pattern matching |
| `module` | Declaração de módulo |
| `mut` | Permite mutação |
| `nil` | O ponteiro nulo |
| `none` | O valor option ausente |
| `offsetof` | `__offsetof(Struct, field)` em tempo de compilação |
| `or` | Trata uma falha de option ou result |
| `pub` | Exporta do módulo |
| `return` | Sai da função, opcionalmente com um valor |
| `rlock` | Trava um objeto `shared` para leitura |
| `select` | Espera em várias operações de canal |
| `shared` | Dados compartilhados entre goroutines |
| `sizeof` | Tamanho de um tipo em bytes |
| `spawn` | Inicia trabalho concorrente (forma antiga; `go` é a atual) |
| `static` | Variável estática - só em código traduzido ou `unsafe` |
| `struct` | Declaração de struct |
| `true` | Booleano verdadeiro |
| `type` | Declaração de tipo ou alias |
| `typeof` | `typeof(x)` - o tipo de um valor em tempo de compilação |
| `union` | Declaração de union |
| `unlikely` | Dica de ramo: raramente verdadeiro |
| `unsafe` | Abre mão das verificações de segurança |
| `volatile` | Memória que hardware ou outro código pode mudar |

## Grupos que vale conhecer

- **Mutabilidade e visibilidade:** `mut`, `pub`, `const`.
- **Fluxo de controle:** `if`, `else`, `for`, `match`, `break`, `continue`, `return`, `goto`, `defer`.
- **Concorrência:** `go`, `spawn`, `shared`, `atomic`, `lock`, `rlock`, `select`.
- **Tipos:** `struct`, `enum`, `union`, `interface`, `type`, `fn`, `module`, `import`, `pub`.
- **Saídas de emergência de baixo nível:** `unsafe`, `asm`, `volatile`, `static`, `global`.
- **Tempo de compilação:** `sizeof`, `typeof`, `offsetof`, `isreftype`, `likely`, `unlikely`.

## Não são palavras-chave: as formas `$`

Construções comptime começam com `$` e não são palavras reservadas: `$if`, `$else`, `$for`, `$d`, `$embed_file`, `$env`, `$tmpl`, `$isreftype`, `$offsetof`. Elas são documentadas em [Capítulo 12: Recursos Avançados](ch12-advanced-features.md).

## Próximo

[Apêndice B: Operadores](appendix-b-operators.md)
