# The Project

```
wordcount/
  v.mod
  main.v
```

Um arquivo basta para uma ferramenta deste tamanho. `main.v` guarda a lógica de
contagem, o parser de argumentos e `fn main`; um arquivo de teste fica ao lado depois.

## Configuração do projeto

`v init` cria o arquivo de módulo e um `main.v` hello-world:

```bash
mkdir wordcount
cd wordcount
v init
```

Ele escreve um `v.mod` com o nome do projeto, e um `main.v` que imprime
`Hello World!`. Daqui em diante substituímos `main.v` pelo nosso próprio código e rodamos
com `v run .`.
