# Comentários

O código se explica uma vez, para quem o escreve. Comentários o explicam de novo depois, para alguém que o lê a frio. A sintaxe de comentários de V é mínima, e as convenções abaixo são as que a biblioteca padrão segue.

## Comentários de linha

`//` inicia um comentário que vai até o fim da linha:

```v
fn main() {
	// The discount applies to orders over the threshold.
	threshold := 100
	order := 120
	if order > threshold {
		println('Discount applies')
	}
}
```
```output
Discount applies
```

V não tem comentário de bloco. Um comentário que teria quatro linhas é um sinal de que o código precisa ser renomeado, ou de que a explicação pertence ao README.

## Comentários de documentação

Um comentário `//` colocado diretamente acima de uma declaração é sua documentação. `v doc` e `v missdoc` o leem, e é o que editores mostram ao passar o mouse:

```v
// norm returns the Euclidean length of a point.
fn norm(x f64, y f64) f64 {
	return (x * x + y * y) ** 0.5
}

fn main() {
	println(norm(3, 4))
	assert norm(3, 4) == 5.0
}
```
```output
5.0
```

Comentários de documentação começam com o nome da coisa que documentam, em terceira pessoa do presente: "returns", não "Return". Eles descrevem o que o chamador recebe, não como a função funciona por dentro.

Um módulo tem um comentário de documentação, no topo do arquivo, depois da linha `module`:

```v
// Package shapes is this chapter's example, and it computes areas.
module main

// area returns the area of a circle of radius r.
fn area(r f64) f64 {
	return 3.14159 * r * r
}

fn main() {
	println('${area(2):.2f}')
}
```
```output
12.57
```

O comentário do módulo fica entre a linha `module` e a primeira declaração, e descreve o módulo como um todo em vez de uma função em particular.

> **Nota**
> Em um arquivo `module main` o comentário de documentação acima de `fn main` é a descrição do próprio programa, então mantenha-o em uma frase.

## Marcando trabalho inacabado

Um comentário `TODO` ou `FIXME` é uma nota para o próximo leitor, e editores o sublinham:

```v
fn main() {
	// TODO: move this constant into the config module.
	limit := 50
	// FIXME: overflow for very large batches.
	mut total := 0
	for i in 1 .. limit {
		total += i
	}
	println(total)
}
```
```output
1225
```

Mantenha-os ao lado da linha que descrevem, e inclua um motivo — "TODO: support negative widths (#42)" é uma tarefa, "TODO" é uma decoração.

## Comentários que ganham seu lugar

O comentário útil diz por quê, porque o código já diz o quê:

```v
fn main() {
	// A retry delay that grows with the attempt keeps the service from
	// hammering a dependency that is already struggling.
	for attempt in 1 .. 5 {
		delay_ms := 100 * (1 << (attempt - 1))
		println('attempt ${attempt} waits ${delay_ms} ms')
	}
}
```
```output
attempt 1 waits 100 ms
attempt 2 waits 200 ms
attempt 3 waits 400 ms
attempt 4 waits 800 ms
```

O próximo leitor consegue ver que o atraso dobra. Ele não consegue ver que isso é deliberado.

## Exercícios

1. Pegue um comentário que repete o código (`i++ // increment i`) e apague-o. Repita até que nada repita o código.
2. Escreva um comentário de documentação para uma função que você escreveu antes, no estilo que `v doc` espera.
3. Rode `v doc` em um módulo seu e confira se toda declaração exportada tem um comentário.
