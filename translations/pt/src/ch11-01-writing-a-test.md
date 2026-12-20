# Escrever um teste

Um teste vive em um arquivo cujo nome termina em `_test.v`, em uma função cujo nome
começa com `test_`:

```v ignore
// math_test.v
module main

fn add(a int, b int) int {
    return a + b
}

fn test_add() {
    assert add(2, 3) == 5
    assert add(-1, 1) == 0
}
```

Rode o arquivo, ou o diretório:

```bash
v math_test.v
v test .
```

Um arquivo `_test.v` é compilado como seu próprio programa, então ele não afeta o
build normal de forma alguma. `v test .` percorre a árvore de diretórios e executa todo
arquivo `_test.v` abaixo dela.

## O que um assert imprime

Um `assert` verifica que sua expressão é verdadeira, e quando ela falha o programa
aborta. Os valores de cada lado de uma comparação são impressos, então um valor inesperado
se nomeia:

```v
fn parse_size(text string) int {
    assert text.len > 0, 'the size must not be empty'
    return text.int()
}

fn main() {
    println(parse_size('42'))
    println(parse_size('7'))
}
```
```output
42
7
```

Isso passa. Um assert que falha reporta a expressão, ambos os valores, e sua
mensagem. Para `assert i < 1, 'assertion failed for i: ${i}'` com `i = 1`:

```console
FAIL: fn main.main: assert i < 1, 'assertion failed for i: ${i}'
   left value: i = 1
  right value: 1
      message: assertion failed for i: 1
V panic: Assertion failed...
```

A mensagem é qualquer expressão string, então ela pode interpolar a variável do laço.
