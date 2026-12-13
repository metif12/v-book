# v.mod

Todo projeto V pode carregar um `v.mod` na raiz: um manifesto que nomeia o
projeto e registra do que ele depende. O compilador e o VPM o leem - você o
escreve.

## Um arquivo mínimo

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

É sintaxe V comum - um literal da struct `Module` com strings entre aspas simples.

## Campos

| Campo | Significado |
|---|---|
| `name` | O nome do módulo do projeto, por exemplo `v_book` |
| `description` | Uma linha sobre o projeto |
| `version` | Versão semântica do seu projeto |
| `license` | Identificador de licença |
| `dependencies` | Pacotes VPM que este projeto importa |

O nome é a identidade do próprio projeto: ele não precisa corresponder exatamente ao nome da
pasta (este livro fica em `v-book/` e se chama `v_book`).

## Dependências

Dependências são listadas à mão em `dependencies`. Ao compilar, V resolve
imports contra três lugares, em ordem: a pasta do projeto, `vlib` e as
pastas globais de módulos. Nada registra qual desses um build realmente usa, então
uma dependência pode ficar no `v.mod` muito depois de o código ter parado de importá-la.

O VPM gerencia os módulos instalados:

| Comando | Faz |
|---|---|
| `v install <pkg>` | Instala um módulo do VPM |
| `v remove <pkg>` | Remove um módulo instalado |
| `v search <term>` | Pesquisa no VPM |
| `v update <pkg>` | Atualiza um módulo instalado |
| `v list` | Lista os módulos instalados |

As perguntas sobre as dependências do próprio projeto são respondidas por:

| Comando | Faz |
|---|---|
| `v mod why <module>` | Imprime a cadeia de imports que traz um módulo para o build |
| `v mod graph` | Mostra o grafo de dependências |

## É obrigatório?

Um programa de um único arquivo (`v run main.v`) não precisa de nenhum. Um projeto com imports e
pacotes externos se beneficia de um: o VPM e as ferramentas o usam para saber o que
seu projeto é e do que precisa.

## Aprofundando

- `v.mod` é código V, então um erro de sintaxe nele parece um erro de sintaxe em um programa.
- O compilador procura primeiro na pasta do projeto - um módulo local sombreia um pacote instalado com o mesmo nome.
- Mantenha `dependencies` honesto: rode `v mod why` antes de apagar uma entrada que você acha que não é usada.

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| Esquecer uma dependência | Erro de import ao compilar | Adicione-a a `dependencies` e instale |
| Deixar uma dependência obsoleta | `v mod why` mostra que nada a usa | Remova a entrada |
| Aspas duplas no arquivo | É sintaxe V - aspas simples são o estilo | Use `'name'` |

## Exercícios

1. Adicione um pacote que você encontrar com `v search` a um projeto de rascunho e inspecione o resultado com `v mod graph`.
2. Rode `v mod why` para um módulo que este livro importa e leia a cadeia.

## Próximo

[Formatação com v fmt](ch02-03-formatting.md)
