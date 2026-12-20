# Olá, Mundo!

Todo programa V começa em algum lugar. Esta página é o ritual inteiro, por
exemplo - veja [Olá, Mundo!](ch01-02-hello-world.md) para a prosa.

## O menor programa

```v
fn main() {
	println('Hello, World!')
}
```
```output
Hello, World!
```

`main` é o ponto de entrada, e `println` escreve uma linha na saída padrão.

## Valores na linha

A interpolação de strings usa `${...}` dentro de aspas simples:

```v
fn main() {
	name := 'V'
	println('Hello, ${name}!')
	println('2 + 3 = ${2 + 3}')
}
```
```output
Hello, V!
2 + 3 = 5
```

## Comentários

```v
// A comment on its own line.
fn main() {
	/* A block comment
	   can span lines. */
	println('still runs') // and one at the end of a line
}
```
```output
still runs
```

## Instruções executam em ordem

Chaves agrupam instruções, não há ponto e vírgula, e `main` as executa de cima
para baixo:

```v
fn main() {
	println('first')
	println('second')
}
```
```output
first
second
```

## Próximo

Continue com [Capítulo 2: Construindo um Projeto](ch02-building-a-project.md), ou
leia [Capítulo 1: Primeiros Passos](ch01-getting-started.md) para a história
completa.
