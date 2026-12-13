# Sistema de Módulos

Um programa V é um conjunto de módulos. Um módulo é um diretório de arquivos `.v` que
compartilham um namespace: toda declaração naquele diretório vê todas as outras,
independentemente de em qual arquivo elas vivem. Imports conectam módulos, e o nome do módulo
é o que você escreve antes do ponto.

Esse design é por que um projeto V continua legível enquanto cresce. Você divide o código em
pastas por responsabilidade, cada pasta ganha um namespace, e um arquivo só consegue
alcançar outra pasta por meio de um `import` explícito.

## O básico

### Um programa é um módulo

Todo arquivo `.v` pertence a um módulo. O ponto de entrada é `fn main()` no
módulo `main`, e um arquivo sem declaração de módulo faz parte de `main`:

```v
fn main() {
    println('hello from module main')
}
```
```output
hello from module main
```

Escrever a declaração por extenso também é permitido, e é útil quando um arquivo não é
obviamente o ponto de entrada:

```v
module main

fn main() {
    println('explicit module main')
}
```
```output
explicit module main
```

### Importando um módulo

`import` traz outro módulo para o arquivo. Você então chama suas declarações
públicas através do nome do módulo:

```v
import math

fn main() {
    println(math.sqrt(16))
    println(math.max(2, 7))
}
```
```output
4.0
7
```

Um import é por arquivo, não por projeto. Outro arquivo no mesmo módulo precisa
escrever seu próprio `import` se também quiser usar `math`.

### Seu próprio módulo

Um módulo é só um diretório ao lado do seu código:

```
my_project/
├── v.mod
├── main.v
└── calc/
    ├── calc.v
    └── extra.v
```

`calc/calc.v` declara o módulo e marca o que o exterior pode usar com
`pub`:

```v ignore
module calc

pub const version = '1.0'

pub fn add(a int, b int) int {
    return a + b
}

fn secret() int {
    return 42
}
```

`calc/extra.v` é um segundo arquivo no mesmo módulo. Ele compartilha o namespace, então
chama `add` e `secret` sem importar nada:

```v ignore
module calc

pub fn double(x int) int {
    return add(x, x)
}

pub fn answer() int {
    return secret()
}
```

`main.v` importa o diretório pelo seu nome de módulo:

```v ignore
import calc

fn main() {
    println(calc.add(2, 3))
    println(calc.double(4))
    println(calc.answer())
    println(calc.version)
}
```

### Executando um projeto

Há dois comandos diferentes, e a diferença importa:

```bash
v run .          # compile every .v file in the main module directory
v run main.v     # compile just this file
```

`v run .` é o comando de projeto. Se `main.v` chama um helper que vive em
`util.v`, só `v run .` o vê; `v run main.v` reporta `unknown function:
helper`. Use `v run .` enquanto desenvolve um programa com vários arquivos.

### Imports seletivos e aliases

Um import completo não é a única forma. Chaves trazem nomes específicos para o
escopo, e `as` renomeia o módulo:

```v
import math as m

fn main() {
    println(m.abs(-3))
}
```
```output
3
```

```v
import math { max, min }

fn main() {
    println(max(2, 7))
    println(min(2, 7))
}
```
```output
7
2
```

Um import seletivo continua sendo um import de módulo - o compilador verifica que todo
nome que você lista existe e é público.

### Submódulos

Um diretório dentro de um diretório de módulo é um submódulo. Seu nome de módulo é o
nome do próprio diretório, e o caminho de import os junta com um ponto:

```
shapes/
├── shapes.v          module shapes
└── circle/
    └── circle.v      module circle
```

```v ignore
// shapes/circle/circle.v
module circle

import math

pub fn area(r f64) f64 {
    return math.pi * r * r
}

pub fn name() string {
    return 'circle'
}
```

```v ignore
// main.v
import shapes.circle

fn main() {
    println(circle.area(2))
    println(circle.name())
}
```

O caminho de import é `shapes.circle`, mas o nome que você chama é o último segmento:
`circle.area`, não `shapes.circle.area`.

### v.mod

`v.mod` marca a raiz de um projeto e o descreve:

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

Um build comum não exige ele - `v run .` compila uma pasta sem um -
mas o VPM, `v link` e a resolução de dependências o leem, então todo projeto que será
compartilhado ou instalado deve tê-lo. A lista `dependencies` é o que
`v install` sem argumentos instala.

### Inicialização de módulo

Um módulo pode declarar `fn init()`. Ela roda uma vez quando o módulo é importado,
antes de `main`:

```v ignore
// db/db.v
module db

fn init() {
    println('db ready')
}

pub fn connect() string {
    return 'connected'
}
```

Mantenha `init` pequena. Ela roda como efeito colateral de um import, o que a torna um péssimo
lugar para trabalho que o chamador pode não esperar.

## Aprofundando

- **Um namespace por módulo.** Todos os arquivos em um diretório o compartilham. A ordem dos arquivos
  não importa, e um helper privado em `calc.v` é chamável de
  `extra.v`.
- **O nome do módulo deve corresponder ao nome do diretório.** Um diretório `calc` cujo
  arquivo diz `module maths` falha com `bad module definition: main.v imports
  module "calc" but calc/calc.v is defined as module 'maths'`.
- **O caminho de busca** é a pasta do projeto, `vlib` (a biblioteca padrão), e
  as pastas globais de módulos (VMODULES). É por isso que `import math` encontra a
  biblioteca padrão enquanto `import calc` encontra sua pasta.
- **Constantes de localização em tempo de compilação.** `@MOD` é o nome do módulo atual e
  `@FILE` o caminho do arquivo atual:

  ```v
  fn main() {
      println(@MOD)
  }
  ```
```output
main
```

  Em um módulo de biblioteca `@MOD` imprime o nome daquele módulo; em um programa ele imprime
  `main`.
- **Documentação segue a visibilidade.** `v doc calc` imprime a API
  pública do módulo - constantes, funções, tipos e métodos que são `pub` - o que
  o torna uma forma rápida de revisar o que um módulo realmente expõe.
- **Não reutilize um nome da biblioteca padrão.** Um módulo local chamado `math`
  colide com `vlib/math` no nível de C (`conflicting types for 'math__abs'`).
  Escolha um nome específico do projeto.

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| `module maths` em um diretório chamado `calc` | `bad module definition: main.v imports module "calc" but calc/calc.v is defined as module 'maths'` | Faça o nome do módulo igual ao nome do diretório |
| `v run main.v` enquanto um helper vive em `util.v` | `unknown function: helper` | Use `v run .` |
| Importar um módulo e nunca usá-lo | Aviso: `module 'os' is imported but never used` | Remova o import, ou escreva `import os as _` |
| Nomear um módulo com o nome de um da biblioteca padrão | Um conflito de tipo no nível de C em tempo de build | Escolha um nome de módulo único |
| Chamar `shapes.circle.area()` para `import shapes.circle` | `unknown function` em `shapes` | Chame `circle.area()` |
| Esquecer `pub` na função que você importa | `function ... is private` | Marque a declaração `pub` |

## Referência

| Forma | Significado |
|---|---|
| `module name` | Declara o módulo deste arquivo (opcional para `main`) |
| `import m` | Importa o módulo `m`, chame-o como `m.fn()` |
| `import m { a, b }` | Importa o módulo `m`, traz `a` e `b` para o escopo |
| `import m as x` | Importa o módulo `m`, chame-o como `x.fn()` |
| `import parent.child` | Importa um submódulo, chame-o como `child.fn()` |
| `pub fn f()` | Exporta uma função para outros módulos |
| `pub const c = 1` | Exporta uma constante |
| `pub struct S {}` | Exporta um tipo |
| `fn init()` | Roda uma vez quando o módulo é importado |
| `@MOD` / `@FILE` | Nome do módulo atual / caminho do arquivo |
| `v run .` | Compila e executa o módulo main no diretório atual |
| `v run file.v` | Compila e executa um arquivo |
| `v doc m` | Imprime a API pública do módulo `m` |

## Exercícios

1. Crie um módulo `greet` com `pub fn hello(name string) string`, importe-o
   de `main.v`, e rode o projeto com `v run .`.
2. Divida um programa em dois arquivos no mesmo módulo: um helper privado em
   `util.v` usado por `main.v`. Confirme que `v run main.v` falha e `v run .`
   funciona.
3. Adicione um submódulo `shapes/circle` e importe-o como `shapes.circle`. Explique
   por que a chamada é `circle.area(2)` e não `shapes.circle.area(2)`.

## Próximo

[Visibilidade](ch07-02-visibility.md)
