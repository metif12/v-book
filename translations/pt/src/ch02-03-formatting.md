# Formatação com v fmt

Formatação deixa de ser estilo quando uma ferramenta a impõe. `v fmt` reescreve um arquivo V na forma canônica, e a toolchain de V espera que todo arquivo esteja nessa forma: o compilador, `v vet` e a biblioteca padrão concordam com ela.

## Executando

`v fmt` lê um arquivo ou diretório e escreve o código formatado na saída padrão. Para alterar os arquivos, passe `-w`:

```bash
cat main.v | v fmt          # from stdin, to stdout
v fmt main.v                # the formatted source on stdout
v fmt -w main.v             # rewrite the file
v fmt -w .                  # every V file in this directory and below
v fmt -diff main.v          # show what would change
```

Para verificar sem tocar em nada — a forma que um job de CI quer — use `-verify`, ou o mais rápido `-c`:

```bash
v fmt -verify .
```

A documentação recomenda configurar seu editor para que `v fmt -w` rode a cada salvamento. Uma execução é barata, geralmente menos de 30 milissegundos, então não há nada a esperar.

## O que ele corrige

Tabs para indentação, espaços em volta de operadores binários, um espaço após a vírgula, e uma linha em branco entre declarações. Um arquivo que falha na verificação é um arquivo que outra pessoa não consegue ler:

```v
struct Config {
mut:
	debug bool
	path  string
}

fn describe(c Config) string {
	return 'debug=${c.debug} path=${c.path}'
}

fn main() {
	c := Config{
		debug: true
		path:  '/tmp/app'
	}
	println(describe(c))
	assert describe(c) == 'debug=true path=/tmp/app'
}
```
```output
debug=true path=/tmp/app
```

## O estilo que V impõe

- A indentação é um tab.
- O alinhamento de campos fica a cargo do `v fmt`: linhas consecutivas da mesma struct se alinham.
- Uma função curta pode manter a chave na mesma linha, desde que o corpo inteiro seja uma instrução que caiba em 100 colunas:
  `fn add(a int, b int) int { return a + b }`.
- Literais de string podem usar aspas simples ou duplas; uma string que contém aspas simples usa aspas duplas.
- Imports são agrupados: biblioteca padrão primeiro, depois terceiros.

```v
fn shout(s string) string {
	return s.to_upper()
}

fn main() {
	println(shout('hello formats'))
}
```
```output
HELLO FORMATS
```

Um bloco que nunca deve ser tocado — uma tabela montada à mão, uma string com espaçamento proposital — é envolvido em comentários:

```v ignore
// vfmt off

some code   that keeps   its shape

// vfmt on
```

`v vet` é um comando separado: ele relata construções suspeitas — uma variável sombreada, um resultado não usado — e trata de correção, não de forma.

## v vet

`v vet` roda as verificações estáticas do próprio compilador sobre um arquivo ou diretório:

```bash
v vet .
```

`v vet` é a verificação a rodar antes de `v test`, porque ele pega a classe de erro que um compilador tem permissão de ignorar.

## Integração com editores

A maioria dos editores formata ao salvar com uma única configuração; a configuração a procurar é `v fmt -w`. A regra que importa é a mesma em todo lugar: nunca formate à mão, e rode `v fmt -verify .` antes de abrir um pull request.

## Exercícios

1. Pegue um arquivo com tabs e espaços misturados e rode `v fmt -w` nele, depois `git diff` no resultado.
2. Rode `v fmt -verify .` no seu próprio projeto e observe a saída.
3. Envolva um bloco em `// vfmt off` e `// vfmt on`, rode `v fmt -w`, e confirme que o bloco manteve sua forma.
4. Rode `v vet` em um arquivo com uma variável não usada e leia o que ele diz.
