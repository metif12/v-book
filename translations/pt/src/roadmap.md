# O Roadmap de V

Um caminho por este livro, do primeiro `println` a um programa que você colocaria
na frente de outra pessoa. Cada etapa nomeia o capítulo que a ensina, então o
roadmap e o livro podem ser lidos juntos.

## O que um desenvolvedor V constrói

V é uma linguagem compilada e estaticamente tipada para software de fácil manutenção, com uma
biblioteca padrão que cobre a maior parte do que um programa precisa. Ela compila para C, então
os binários são tão rápidos quanto C e não têm runtime para instalar. Desenvolvedores a usam
para ferramentas de linha de comando, serviços web, utilitários multiplataforma e software
que precisa conversar com C — drivers, kernels, gráficos, embarcados.

O papel é em grande parte o trabalho de qualquer linguagem compilada: escreva o código, mantenha
a estrutura simples, teste, faça profiling, entregue um único binário. O que muda em V é quão
pouco fica entre a intenção e o código de máquina.

## O caminho

Percorra os estágios em ordem. Cada um termina com algo que você pode executar.


```roadmap
Stage 1 — The language
  Install V and run your first program | ch01-01-installation
  Read a program out loud | ch01-02-hello-world
  Set up the workflow: v fmt and v test | ch02-building-a-project
  Learn the core concepts | ch03-common-concepts
  Model data with structs, enums and match | ch05-structs
  Split a program into modules | ch07-modules-and-packages
Stage 2 — Data and errors
  Arrays, maps and the methods that replace loops | ch08-collections
  ?T for a value that may not exist, !T for one that can fail | ch09-error-handling
  Stack, heap and the GC modes | ch04-ownership-and-memory
Stage 3 — Build something a stranger can use
  Tests first: _test.v and assert | ch11-testing
  Ship a command-line tool | ch12-io-project
  Closures, map, filter and sort with a comparator | ch13-functional-features
  Goroutines, channels and shared state | ch14-concurrency
  Routes, JSON, templates, middleware, static files | ch15-veb-web-framework
  Call C, and let C call you | ch16-c-interop
  Store data in SQL with the ORM | ch23-orm
Stage 4 — Go deeper
  Generics and comptime | ch17-advanced-features
  What the compiler checks, and what it cannot prove | ch24-formal-verification
  GC modes, autofree and what a profile says | ch18-memory-management
  Measure: stopwatches and v -profile | ch22-performance-and-benchmarking
  The toolchain: v -check, v clean, v doctor | ch19-tooling
  Cross-compile and ship one binary | ch21-cross-compilation-and-deployment
  A whole application | ch20-final-project
```


## Escolha uma trilha

Os estágios acima são comuns a todo programa V. O que você constrói depois depende
do que você quer fazer com V, e cada trilha reutiliza partes diferentes do livro.

| Trilha | O que precisa | Onde neste livro |
|-------|---------------|--------------------|
| Ferramentas CLI | módulo `os`, argumentos, códigos de saída, testes | [Projeto de I/O](ch12-io-project.md), [Testes](ch11-testing.md) |
| Serviços web | veb, JSON, SQL | [Veb](ch15-veb-web-framework.md), [ORM](ch23-orm.md) |
| Sistemas e baixo nível | memória, unsafe, interop com C | [Interop com C](ch16-c-interop.md), [Gerenciamento de Memória](ch18-memory-management.md) |
| Gráficos e jogos | `gg`, `sokol`, o módulo de UI | [Recursos Avançados](ch17-advanced-features.md) |
| Scripts e automação | `.vsh`, `os.exec`, `os.system` | [Ferramentas](ch19-tooling.md) |
| Compiladores e metaprogramação | comptime `$for`, `$if`, reflexão | [Recursos Avançados](ch17-advanced-features.md), [Generics](ch10-generics.md) |

## Projetos, em ordem de dificuldade

1. **Um contador de palavras** — um arquivo de entrada, uma tabela de saída. Estágio 3.
2. **Uma API JSON com veb e SQLite** — rotas, persistência, tratamento de erros.
   Estágio 3.
3. **Um gerador de site estático** — Markdown entra, HTML sai, uma CLI em volta. Este
   livro é um.
4. **Um servidor de chat** — goroutines, canais, uma porta.
5. **Um harness de benchmark** — cronômetros, `v -profile`, e um relatório que você
   mostraria a alguém. Estágio 4.

## Perguntas frequentes

**V é usado em produção?** V está pré-1.0 e a linguagem é estável, mas
mudanças que quebram compatibilidade ainda acontecem antes do congelamento da 1.0, e a biblioteca padrão
cresce depois disso sem quebrar. Fixe uma versão se você depender de uma, e espere
ter que ler um changelog.

**Para que V é realmente bom?** Programas rápidos com binários pequenos, código que
continua legível, e chamar C. Se um projeto é uma ferramenta de linha de comando, um serviço,
ou um pedaço de maquinário que precisa conversar com uma biblioteca C existente, V está no seu
melhor aí.

**Posso usar V para <coisa>?** Existem apps veb, UIs de terminal, programas
gráficos e componentes de sistema operacional escritos em V. O que ainda não existe
é um ecossistema profundo de pacotes: a biblioteca padrão cobre muito, e o VPM é
pequeno, então reserve tempo para o código que você instalaria de outra forma.

**Quanto tempo este livro leva?** A documentação de V foi feita para ser
lida em um fim de semana; este livro vai além, com mais exemplos e o raciocínio
por trás deles. Ler e executar cada capítulo é trabalho de algumas noites, não de
algumas horas.
