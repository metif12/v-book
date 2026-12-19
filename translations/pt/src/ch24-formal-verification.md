# Capítulo 24: Verificação Formal e V

## In this chapter

- [The Idea](ch24-01-the-idea.md)
- [Types and Exhaustiveness](ch24-02-types-and-exhaustiveness.md)
- [Guards and Invariants](ch24-03-guards-and-invariants.md)
- [Designing for Verification](ch24-04-designing-for-verification.md)

## Referência

| Você quer | V te dá |
|---|---|
| Uma propriedade para todos os valores de um enum | `match` exaustivo |
| Sem crashes de null | `?T` |
| Erros tratados | `!T` |
| Uma pré-condição em tempo de compilação | `$if` + `$compile_error` |
| Um invariante em tempo de execução | `assert` |
| Um move verificado estaticamente | `-ownership` |
| Uma corrida encontrada durante os testes | `-race` |

## Exercícios

1. Escreva um `match` sobre um enum de três formas e adicione uma quarta variante - leia o erro do compilador.
2. Escreva uma função genérica cujo ramo `$else` chama `$compile_error`, e tente instanciá-la com `bool`.
3. Adicione um `assert` a uma função que calcula um máximo, e explique qual entrada o quebraria.

## Próximo

[Apêndice A: Palavras-chave](appendix-a-keywords.md)
