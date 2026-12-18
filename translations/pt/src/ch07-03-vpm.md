# VPM

O VPM é o registro de pacotes de V, e as ferramentas que falam com ele vêm junto com o
compilador. Não há mais nada para instalar: `v install`, `v search`, `v update`
e o resto são subcomandos de `v`. Um pacote é só um módulo, então usar um
parece exatamente importar um módulo da biblioteca padrão.

## O básico

### Instalando

```bash
v install PACKAGE
```

O pacote é baixado para VMODULES - a pasta global de módulos. Rode
`v env` para ver exatamente onde fica; no Windows é sob o seu perfil de usuário
(`...\.vmodules`), e a variável de ambiente `VMODULES` a substitui.

Depois de instalar, importe o módulo pelo nome:

```v ignore
import mypackage

fn main() {
    println(mypackage.hello())
}
```

Nenhum caminho aparece no código-fonte. V resolve o nome através do caminho de busca
de módulos: primeiro a pasta do projeto, depois `vlib`, depois VMODULES.

### Pesquisando

```bash
v search json
```

`v search` consulta o registro e imprime pacotes correspondentes. O catálogo
muda o tempo todo, então pesquise antes de instalar em vez de confiar em um nome que
você lembra.

### Gerenciando o que está instalado

```bash
v list                 # everything installed
v outdated             # installed modules that have newer versions
v show PACKAGE         # details of a package on VPM
v update PACKAGE       # update one
v update               # update all
v upgrade              # upgrade all outdated modules
v remove PACKAGE       # uninstall one
```

`v update` e `v remove` também reescrevem o `v.mod.lock` do projeto quando são
executados dentro de um projeto, para o arquivo de lock ficar consistente com o que está instalado.

### Dependências no v.mod

Um projeto registra o que precisa em `v.mod`:

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

Com pacotes listados ali, `v install` sem argumentos instala todos eles:

```bash
v install
```

Uma string de dependência pode ser uma versão ou um intervalo, e o manifesto pode dizer mais
do que o que instalar:

```v ignore
Module {
    dependencies: ['vsl@^0.1.47', 'nedpals.args@>=0.4.0 <0.6.0']
    dev_dependencies: ['markdown'] // needed by this project, not by its users
    min_v: '0.5.3'                 // refuse to resolve on an older V
}
```

O VPM escolhe uma release com tag que satisfaça todo requisito, e faz backtracking para
releases mais antigas quando elas conflitam. `dependency_overrides` no manifesto raiz
pode forçar a versão de um pacote em todo o grafo.

Commits resolvidos são registrados em `v.mod.lock`, ao lado de `v.mod`. Faça commit do arquivo
de lock quando você quiser que todo checkout do projeto compile com as mesmas
versões de dependências.

## Aprofundando

### Instalações locais

`v install --local` coloca o pacote na pasta de módulos do próprio projeto - a
que contém `v.mod` - em vez de VMODULES:

```bash
v install --local PACKAGE
```

Isso mantém um projeto autocontido e torna a dependência parte do
checkout. `--locked` se recusa a resolver uma dependência de forma diferente de
`v.mod.lock`, que é o que a CI geralmente quer.

Projetos com intervalos têm atualizações mais precisas: `v update -p PACKAGE --precise REF`
seleciona uma referência exata enquanto confere cada restrição, e `v update --latest`
amplia requisitos diretos para intervalos com caret para a release estável mais nova
que puder ser resolvida. `v install --frozen` usa o arquivo de lock sem escrevê-lo. Para ver
*por que* uma versão foi escolhida, `v why PACKAGE` mostra a restrição de cada pai e
`v mod graph` imprime as arestas de dependência com suas versões.

### Vinculando um módulo que você está desenvolvendo

Um módulo que você está editando não é instalado - ele é vinculado. `v link` cria um symlink do
projeto atual em VMODULES, usando o campo `name` do seu `v.mod`:

```bash
cd mymodule
v link
# now other projects can `import mymodule`
v unlink
```

Este é o fluxo de trabalho para desenvolver uma biblioteca e um consumidor ao mesmo tempo:
edite a biblioteca, rode o consumidor, veja a mudança imediatamente.

### Por que este módulo está aqui?

Dois comandos respondem a perguntas parecidas a partir de fontes diferentes:

```bash
v mod why mymodule    # the import chain that brings it into the build
v mod graph           # dependency edges declared in v.mod
v why                 # the v.mod dependency graph
```

`v mod why` lê as instruções `import` reais, então explica o build.
`v why` lê manifestos `v.mod`, nunca toca a rede, e explica as
dependências declaradas - incluindo as que nada mais importa.

### Intervalos de versão e outras fontes

```bash
v install vsl@^0.1.47            # a version range
v install --git https://example.com/foo.git
v install --once PACKAGE        # only if not already installed
```

Intervalos selecionam tags que satisfazem todo requisito, fazendo backtracking entre releases
quando necessário. Uma resolução falha imprime as cadeias de requisitos antes de mudar
qualquer coisa instalada.

### Executando ferramentas

Um pacote pode ser um programa em vez de uma biblioteca:

```bash
v tool            # list the tool modules that can be seen
v tool greet      # build and run the module named greet
```

`v tool NAME` resolve o nome do jeito que um import faria, então as mesmas regras
de busca se aplicam. Ele compila e executa código a partir do caminho de busca de módulos - a mesma
confiança que você já deposita em um pacote quando o instala.

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| Importar um módulo que não está instalado | `cannot import module "nosuchmodule" (not found)` | `v install PACKAGE` |
| Editar arquivos em VMODULES diretamente | Suas mudanças somem na próxima atualização e não estão no controle de versão | Desenvolva em uma pasta e faça `v link` |
| Esquecer de listar uma dependência em `v.mod` | Outra máquina não consegue reproduzir o build | Adicione-a a `dependencies` e faça commit de `v.mod.lock` |
| Esperar que `v why` leia imports | Ele só lê manifestos `v.mod` | Use `v mod why` |
| Rodar `v update` dentro de um projeto e ignorar o diff do lock | `v.mod.lock` muda com a atualização | Revise e faça commit da mudança do lock |
| Assumir que um nome de pacote está livre | O registro muda; um nome pode estar ocupado | `v search` primeiro |

## Referência

| Comando | Propósito |
|---|---|
| `v install PACKAGE` | Instala um pacote em VMODULES |
| `v install` | Instala tudo em `v.mod` |
| `v install --local PACKAGE` | Instala na pasta do projeto |
| `v search TERM` | Pesquisa no VPM |
| `v list` | Lista os pacotes instalados |
| `v outdated` | Lista pacotes com atualizações |
| `v show PACKAGE` | Mostra os detalhes de um pacote |
| `v update [PACKAGE]` | Atualiza um ou todos |
| `v upgrade` | Atualiza todos os módulos desatualizados |
| `v remove [PACKAGE]` | Remove um ou todos |
| `v link` / `v unlink` | Adiciona / remove o projeto atual em VMODULES |
| `v mod why MODULE` | Mostra a cadeia de imports de um módulo |
| `v why` | Mostra o grafo de dependências do `v.mod` |
| `v tool [NAME]` | Lista ou executa módulos de ferramenta |
| `v env` | Imprime VMODULES, VROOT e caminhos relacionados |

## Exercícios

1. Rode `v search` para um tema que te interessa, instale um pacote, e importe-o
   em um projeto descartável.
2. Adicione uma dependência a `v.mod`, depois rode `v install` sem argumentos e confira que
   `v.mod.lock` aparece.
3. Crie um pequeno módulo, faça `v link` dele em VMODULES, use-o de um segundo
   projeto, depois `v unlink` e observe o import falhar.

## Próximo

[Capítulo 8: Coleções](ch08-collections.md)
