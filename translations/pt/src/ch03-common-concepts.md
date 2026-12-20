# Capítulo 3: Conceitos Comuns

Este é o núcleo da linguagem: os conceitos que todo programa V usa. Cada seção é uma página completa, então você pode ler o capítulo em ordem ou pular para um tópico.

## O que você vai aprender

- [Variáveis e Mutabilidade](ch03-01-variables.md) - `:=`, `mut`, regras de sombreamento, constantes.
- [Tipos de Dados](ch03-02-data-types.md) - inteiros, floats, booleanos, strings, runes, conversões.
- [Funções](ch03-03-functions.md) - parâmetros, valores de retorno, variádicos, funções como valores.
- [Comentários](ch03-04-comments.md) - comentários de linha e de bloco.
- [Fluxo de Controle](ch03-05-control-flow.md) - `if`, `for`, `match`.
- [Variáveis e Tipos](ch03-06-by-example-variables-and-types.md)
- [Fluxo de Controle](ch03-07-by-example-flow-of-control.md)

## Uma amostra

Tudo neste capítulo aparece em um programa curto: uma função, um laço, uma
condição e interpolação de strings.

```v
fn classify(n int) string {
    if n < 0 {
        return 'negative'
    }
    if n == 0 {
        return 'zero'
    }
    return 'positive'
}

fn main() {
    for n in [-1, 0, 1] {
        println('${n}: ${classify(n)}')
    }
}
```
```output
-1: negative
0: zero
1: positive
```

## Como ler este capítulo

- **Novo em V:** leia as páginas em ordem. Pare antes de uma seção *Aprofundando* se ela parecer pesada e volte depois.
- **Consultando algo:** cada página termina com tabelas de referência e uma tabela de erros - pule direto para elas.
- **Avançado:** as seções *Aprofundando* cobrem comportamento do compilador, casos extremos e desempenho.

## Resumo

Depois deste capítulo você consegue ler e escrever pequenos programas V. O próximo capítulo explica o que acontece com a memória deles.

## Próximo

[Capítulo 4: Posse e Memória](ch04-ownership-and-memory.md)
