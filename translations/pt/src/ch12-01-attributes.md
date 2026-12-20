# Atributos

Um atributo é uma instrução de compilador escrita em `@[...]` diretamente antes de uma
declaração. Ele se aplica só àquela declaração, e vários podem ser combinados
com `;`.

`@[deprecated]` marca um item como antigo. O compilador avisa onde ele ainda é
usado, e um argumento adiciona o motivo:

```v
@[deprecated]
fn old_add(a int, b int) int {
    return a + b
}

@[deprecated: 'Use old_multiply instead']
fn old_multiply(a int, b int) int {
    return a * b
}

fn main() {
    println(old_add(1, 2))
    println(old_multiply(3, 4))
}
```
```output
3
12
```

Os avisos são mensagens de tempo de compilação no stderr - o programa ainda roda.

`@[inline]` pede ao compilador C que cole uma função pequena em seus locais de chamada,
removendo a sobrecarga de chamada ao custo de um binário maior:

```v
@[inline]
fn square(x int) int {
    return x * x
}

fn main() {
    println(square(5))
}
```
```output
25
```

`@[unsafe]` marca uma função como uma que faz coisas perigosas. Chamadores são
avisados a menos que a chamem dentro de um bloco `unsafe`:

```v
@[unsafe]
fn read_pointer(ptr voidptr) int {
    return unsafe { *(&int(ptr)) }
}

fn main() {
    x := 42
    println(unsafe { read_pointer(&x) })
}
```
```output
42
```
## Atributos que dependem do build

`@[if condition]` compila uma declaração só quando a condição vale, que é
como um helper só-de-debug existe em builds de debug e desaparece em builds de release:

```v
@[if debug]
fn log_debug(msg string) {
    println('debug: ${msg}')
}

fn main() {
    $if debug {
        log_debug('starting')
    }
    println('done')
}
```
```output
done
```

Só funções que não retornam nada podem carregar `@[if]`, porque um chamador não
consegue usar um valor que pode não existir.

