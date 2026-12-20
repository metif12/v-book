# Capítulo 21: ORM e Bancos de Dados

A maioria dos programas eventualmente guarda algo: um usuário, um pedido, uma nota. A resposta usual
é um banco de dados relacional, e V traz um ORM (mapeamento objeto-relacional)
que deixa você escrever consultas no próprio V.

O ORM está em **estado alpha**: funciona, mas espere que ele mude.

## Neste capítulo

- [Primeiros passos](ch21-01-getting-started.md)
- [Modelos e um exemplo completo](ch21-02-models-and-a-complete-example.md)
- [Ler resultados e consultas](ch21-03-reading-results-and-queries.md)

## Aprofundando

- O ORM traduz seu bloco para SQL em tempo de compilação: um nome de campo que
  não existe na struct é um erro de compilação, não de execução.
- A antiga API de chamada de função (`orm.new_query`, `QueryBuilder`) está depreciada e
  será removida depois de 2027-08-17; use a sintaxe `sql db { ... }` para código novo.
- A referência e a lista de drivers ficam em `vlib/orm/` e `vlib/db/`.

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| `insert Customer{...} into Customer` | Erro de compilação: ORM insert requires a variable | Atribua a struct a uma variável primeiro |
| Sem campo `id` primeiro | A tabela não tem chave primária que o ORM possa usar | Comece com `id int @[primary; serial]` |
| Esquecer `!` ou `or` | Erro de compilação: a consulta retorna um result | Adicione `!` ou `or { ... }` |
| Tratar um `?string` como `string` | É um option | Desembrulhe com `or { '' }` ou match |

## Exercícios

1. Modele um `Book` com título, autor e ano, insira dois deles e selecione os posteriores a 2000.
2. Adicione um campo `?string` e imprima as linhas em que ele é `none`.
3. Atualize uma linha e mostre a mudança com um novo select.

## Próximo

[Capítulo 22: Projeto de I/O: Construindo uma Ferramenta CLI](ch22-io-project.md)
