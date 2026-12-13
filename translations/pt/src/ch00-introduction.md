# Introdução

*O Livro da Linguagem de Programação V* é um guia abrangente para a [linguagem de programação V](https://vlang.io) — uma linguagem simples, rápida, segura e compilada para construir software de fácil manutenção.

## O que é V

V é uma linguagem pequena e estaticamente tipada que compila para binários nativos através de C (e para JavaScript ou código de máquina nativo com uma flag). Ela foi projetada para ser aprendida em um fim de semana e ainda assim ser usada em sistemas reais: servidores web, ferramentas de linha de comando, compiladores.

- **Simples** - uma única forma de escrever a maioria das coisas, sem herança, cerimônia mínima.
- **Rápida** - o compilador é veloz, e os programas rodam tão rápido quanto o C deles.
- **Segura** - sem null por padrão (`?T` e `!T` no lugar), variáveis imutáveis por padrão, arrays com verificação de limites.
- **De fácil manutenção** - uma linguagem pequena com uma biblioteca padrão rica.

## Para quem é este livro

Para os dois tipos de leitores:

- **Novo em programação ou em V** - leia os capítulos em ordem e pare antes das seções *Aprofundando*.
- **Programador experiente** - cada página também é uma referência: pule para as tabelas, as seções *Aprofundando* e os apêndices.

Nenhum conhecimento de V é pressuposto. Experiência com qualquer outra linguagem torna os primeiros capítulos rápidos.

## Como usar este livro

O livro está organizado em partes:

- **Parte I: Primeiros Passos** — Instale V, escreva seu primeiro programa, entenda a estrutura de projeto.
- **Parte II: Conceitos Comuns de Programação** — Variáveis, tipos, funções, fluxo de controle, memória, structs, enums, módulos, coleções, tratamento de erros.
- **Parte III: V Intermediário** — Generics, testes, concorrência, desenvolvimento web, interop com C, recursos avançados, ferramentas e projetos completos.
- **Apêndices** - referências de palavras-chave, operadores e sintaxe, o mapa da biblioteca padrão, exercícios e traduções.

Cada capítulo se baseia nos anteriores, mas cada página também se sustenta sozinha quando você precisa consultar algo.

## Exemplos de código

Cada bloco de código V neste livro é compilado e executado automaticamente em CI:

- Blocos `v` são compilados e executados.
- Blocos `v ignore` não são compilados (pseudocódigo ou exemplos incompletos).
- Blocos `v no_run` são compilados mas não executados (exemplos que bloqueariam ou precisariam de entrada).
- Blocos `output` mostram exatamente o que o bloco acima imprime - e a CI falha se o programa e a saída mostrada algum dia divergirem.

## Versões e precisão

Este livro foi escrito para **V 0.5.x** (0.5.3 durante esta revisão). Recursos adicionados na série 0.5 são marcados como tal. V ainda é pré-1.0, então pequenos detalhes podem mudar - cada afirmação aqui foi verificada contra o compilador, e quando algo parecer diferente na sua máquina, o compilador é a fonte da verdade.

## Traduções

Este livro está disponível em 16 idiomas. Veja o [Apêndice F](appendix-f-translations.md) para a lista completa.

## Contribuindo

Este livro é um projeto comunitário. Veja [o repositório no GitHub](https://github.com/metif12/v-book) para saber como contribuir.
