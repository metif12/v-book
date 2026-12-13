# Capítulo 24: Verificação Formal e V

## O que é verificação formal

Testes mostram que uma propriedade vale para os casos que você tentou. Verificação
formal mostra que ela vale para **toda** execução, raciocinando sobre
o programa como um objeto matemático. Os ingredientes usuais são uma
especificação (pré-condições, pós-condições, invariantes), um modelo da
semântica do programa, e uma ferramenta que prova que a especificação decorre -
um verificador de tipos, um model checker, um solver SMT ou um assistente de provas.

## Onde V está

V **não tem verificador formal**: não há contratos `requires`/`ensures`, nem invariantes de laço,
nem integração com SMT, nem assistente de provas. O que ele tem é um conjunto de
verificações que eliminam classes inteiras de bugs em tempo de compilação - verificação
leve que você ganha sem escrever uma prova:

| Garantia | Mecanismo |
|---|---|
| Todo valor tem um tipo | Tipagem estática, sem conversões implícitas |
| Sem desreferência de null | Options `?T` |
| Falhas são tratadas | Results `!T` |
| Conjuntos fechados são tratados | Tipos soma e `match` exaustivo |
| Sem uso depois de move (opt-in) | `-ownership` |
| Código específico de tipo é válido | `$if` com `$compile_error` |
| Invariantes nas fronteiras | `assert` e testes |

## Exaustividade

Um enum mais `match` faz um caso faltante virar erro de compilação:

```v
enum Color {
	red
	green
	blue
}

fn label(c Color) string {
	return match c {
		.red { 'red' }
		.green { 'green' }
		.blue { 'blue' }
	}
}

fn main() {
	println(label(.red))
}
```
```output
red
```

Adicione uma quarta variante e esta função para de compilar até todo `match`
tratá-la. Isso é uma prova por construção: o compilador recusa o
programa incompleto.

## Options em vez de null

O sistema de tipos força o caso faltante a ser tratado:

```v
fn find(items []int, target int) ?int {
	for i, item in items {
		if item == target {
			return i
		}
	}
	return none
}

fn main() {
	idx := find([10, 20, 30], 20) or { -1 }
	println(idx)
	missing := find([10, 20, 30], 99) or { -1 }
	println(missing)
}
```
```output
1
-1
```

Não há como usar o valor sem decidir o que `none` significa.

## Guardas em tempo de compilação

`$if` roda enquanto compila, e `$compile_error` transforma uma condição violada
em uma falha de build - uma forma simples de contrato em código genérico:

```v
fn describe[T]() string {
	$if T is int {
		return 'integer'
	} $else $if T is string {
		return 'string'
	} $else {
		$compile_error('describe supports only int and string')
		return ''
	}
}

fn main() {
	println(describe[int]())
	println(describe[string]())
}
```
```output
integer
string
```

## Invariantes com assert

`assert` declara um invariante que precisa valer onde está escrito. Ele é verificado
em tempo de execução (e removido em builds `-prod`), então documenta e pega bugs
nas fronteiras - ele não prova o invariante.

```v
fn average(xs []int) int {
	assert xs.len > 0
	mut total := 0
	for x in xs {
		total += x
	}
	return total / xs.len
}

fn main() {
	println(average([2, 4, 6]))
}
```
```output
4
```

## Verificação de posse

`v -ownership` é uma análise estática opt-in que rejeita usar um valor depois que
ele foi movido - um use-after-free pego em tempo de compilação:

```v ignore
fn main() {
	s1 := 'hello'.to_owned()
	s2 := s1          // s1 is moved into s2
	println(s1)       // error: use of moved value
}
```

Veja [Coleta de Lixo](ch04-02-garbage-collection.md) para os modos.

## Projetando para verificação

- **Faça estados ilegais inrepresentáveis.** Prefira um tipo soma a uma struct cheia
  de flags que podem se contradizer.
- **Valide na fronteira, depois confie no tipo.** Faça parse da entrada uma vez para
  tipos que não podem estar errados.
- **Assevere o que você acredita.** Um `assert` que nunca dispara é documentação;
  um que dispara é um bug encontrado cedo.
- **Teste propriedades, não só exemplos.** "Para toda lista, ordenar duas vezes é igual
  a ordenar uma vez" pega mais que uma amostra.
- **Ligue os verificadores que você tem** (`-ownership`, `-race` para testes de
  concorrência).

## O que V não consegue provar hoje

- Contratos de função e invariantes de laço.
- A ausência de estouro de inteiro - aritmética dá a volta silenciosamente.
- Ausência de data races - `-race` detecta corridas em tempo de execução, ele não prova
  sua ausência.
- Terminação.

## Referência

| Você quer | V te dá |
|---|---|
| Uma propriedade para todos os valores de um enum | `match` exaustivo |
| Sem crashes de null | `?T` |
| Erros tratados | `!T` |
| Uma pré-condição em tempo de compilação | `$if` + `$compile_error` |
| Um invariante em tempo de execução | `assert` |
| Um move verificado estaticamente | `-ownership` |
| Uma corrida encontrada durante os testes | `-race` |

## Exercícios

1. Escreva um `match` sobre um enum de três formas e adicione uma quarta variante - leia o erro do compilador.
2. Escreva uma função genérica cujo ramo `$else` chama `$compile_error`, e tente instanciá-la com `bool`.
3. Adicione um `assert` a uma função que calcula um máximo, e explique qual entrada o quebraria.

## Próximo

[Apêndice A: Palavras-chave](appendix-a-keywords.md)
