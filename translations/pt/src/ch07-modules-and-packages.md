# Capítulo 7: Módulos e Pacotes

Programas crescem sendo divididos. V faz isso com módulos: um módulo é um diretório
de arquivos `.v` com um namespace compartilhado, e `import` é a única forma de um módulo
alcançar outro. Este capítulo cobre as regras de layout, o que um módulo expõe aos
seus importadores, e como pacotes viajam entre máquinas com o VPM.

## O básico

Um módulo é uma pasta. `main.v` na raiz do projeto é o módulo `main`, e
cada subpasta pode ser um módulo próprio:

```
my_project/
├── v.mod
├── main.v
└── math/
    └── math.v
```

```v ignore
// math/math.v
module math

pub fn add(a int, b int) int {
    return a + b
}
```

```v ignore
// main.v
import math

fn main() {
    println(math.add(2, 3))
}
```

O nome do import é o nome da pasta, e `pub` é o que torna `add` chamável de
fora. Tudo sem `pub` fica dentro do módulo.

O mesmo mecanismo alcança a biblioteca padrão:

```v
import math

fn main() {
    println(math.sqrt(144))
    println(math.min(3, 5))
}
```
```output
12.0
3
```

Módulos também podem vir do VPM, o registro de pacotes de V. `v install` coloca um
pacote na pasta global de módulos e o import fica idêntico:

```bash
v install PACKAGE
```

## As três peças

| Página | Pergunta que responde |
|---|---|
| [Sistema de Módulos](ch07-01-module-system.md) | Como arquivos e pastas são organizados em módulos, e como `import` resolve? |
| [Visibilidade](ch07-02-visibility.md) | O que outro módulo pode ver e usar? |
| [VPM](ch07-03-vpm.md) | Como pacotes são instalados, vinculados, atualizados e removidos? |

## Aprofundando

- **Um módulo é um namespace, não um arquivo.** Todo arquivo `.v` em um diretório
  compartilha o namespace, então dividir um módulo em vários arquivos não muda
  nada para importadores.
- **Import é por arquivo.** Dois arquivos no mesmo módulo precisam cada um do seu próprio
  `import` antes de poderem usar outro módulo.
- **O padrão é privado.** Funções, constantes, tipos e campos são
  escondidos até serem marcados `pub`, e os campos de uma struct têm sua própria visibilidade
  separada da visibilidade da struct.
- **Pacotes são módulos.** O VPM não introduz um segundo tipo de
  dependência; ele só coloca módulos onde o caminho de busca de imports consegue encontrá-los.
- **`v.mod` descreve o projeto.** Ele nomeia o projeto e lista suas
  dependências; `v.mod.lock` registra as versões resolvidas exatas.

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| Pasta e declaração `module` discordam | `bad module definition` | Faça os nomes coincidirem |
| `v run main.v` com helpers em outro arquivo | `unknown function` | `v run .` |
| Esquecer `pub` | `function ... is private` | Exporte |
| Importar um pacote não instalado | `cannot import module ... (not found)` | `v install PACKAGE` |
| Reutilizar o nome de um módulo da biblioteca padrão | Um conflito de tipo no nível de C | Escolha um nome único |

## Referência

| Comando | Propósito |
|---|---|
| `v run .` | Compila e executa o módulo atual |
| `v run file.v` | Compila e executa um arquivo |
| `v doc MODULE` | Imprime a API pública de um módulo |
| `v install PACKAGE` | Instala um pacote |
| `v search TERM` | Pesquisa no VPM |
| `v mod why MODULE` | Mostra a cadeia de imports de um módulo |

## Exercícios

1. Divida um pequeno programa em `main.v` mais um módulo `tools/` com uma função
   pública e um helper privado.
2. Marque uma struct `pub` mas deixe seus campos privados. De outro módulo, tente
   ler um campo e depois adicione um método público que faz isso por você.
3. Instale um pacote do VPM e importe-o. Depois rode `v list` e `v why` para
   ver como o projeto sabe dele.

## Próximo

[Sistema de Módulos](ch07-01-module-system.md)
