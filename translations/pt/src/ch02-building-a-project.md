# Capítulo 2: Construindo um Projeto

Um programa é mais que um arquivo. Um projeto V tem um layout de pastas, um manifesto, um formatador e testes - e `v` te dá os quatro. Este capítulo monta o fluxo de trabalho que você vai usar em todo projeto depois.

## O que você vai aprender

- [Estrutura do Projeto](ch02-01-project-structure.md) - pastas, módulos e o ponto de entrada.
- [v.mod](ch02-02-vmod.md) - o manifesto do projeto e suas dependências.
- [Formatação com v fmt](ch02-03-formatting.md) - um único estilo canônico, escrito pela ferramenta.
- [Testes com v test](ch02-04-testing.md) - testes que rodam com um comando.

## Uma amostra

`v init` cria a estrutura de um projeto no diretório atual. Seu `main.v` é o programa que você já conhece:

```v
module main

fn main() {
    println('Hello World!')
}
```
```output
Hello World!
```

Depois, os quatro comandos do capítulo:

```bash
v run .        # run the project
v fmt -w .     # format it
v test .       # run its tests
v mod graph    # inspect its dependencies
```

## Como ler este capítulo

- **Novo em V:** siga as quatro páginas em ordem - elas se baseiam umas nas outras.
- **Vindo de outra linguagem:** as diferenças interessantes são a regra de um módulo por diretório de V e a ausência de um arquivo de gerenciador de pacotes além do `v.mod`.
- **Montando um projeto novo:** as tabelas de referência em [Estrutura do Projeto](ch02-01-project-structure.md) e [v.mod](ch02-02-vmod.md) são tudo de que você precisa.

## Resumo

Agora você tem um projeto que roda, formata e testa a si mesmo. O próximo capítulo é a linguagem em si.

## Próximo

[Capítulo 3: Conceitos Comuns](ch03-common-concepts.md)
