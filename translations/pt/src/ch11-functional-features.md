# Capítulo 11: Recursos Funcionais

V não é uma linguagem funcional, mas empresta as partes que tornam o código
mais curto: funções são valores, podem ser passadas para outras funções, e podem
carregar variáveis do escopo onde foram escritas.

## Neste capítulo

- [Funções como valores](ch11-01-functions-as-values.md)
- [Closures](ch11-02-closures.md)
- [Métodos de array e ordenação](ch11-03-array-methods-and-sorting.md)
- [Tipos de função](ch11-04-function-types.md)
- [Funções e Closures](ch11-05-by-example-functions-and-closures.md)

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

[Capítulo 12: Recursos Avançados](ch12-advanced-features.md)
