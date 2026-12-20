# Escribir un test

Una prueba vive en un archivo cuyo nombre termina en `_test.v`, en una función cuyo nombre empieza con `test_`:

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

Ejecuta el archivo, o el directorio:

```bash
v math_test.v
v test .
```

Un archivo `_test.v` se compila como su propio programa, así que no afecta en absoluto a la compilación normal. `v test .` recorre el árbol de directorios y ejecuta cada archivo `_test.v` debajo de él.

## Qué imprime un assert

Un `assert` comprueba que su expresión sea verdadera, y cuando falla el programa aborta. Se imprimen los valores de cada lado de una comparación, así que un valor inesperado se nombra a sí mismo:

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

Eso pasa. Un assert fallido informa la expresión, ambos valores, y tu mensaje. Para `assert i < 1, 'assertion failed for i: ${i}'` con `i = 1`:

```console
FAIL: fn main.main: assert i < 1, 'assertion failed for i: ${i}'
   left value: i = 1
  right value: 1
      message: assertion failed for i: 1
V panic: Assertion failed...
```

El mensaje es cualquier expresión de string, así que puede interpolar la variable del bucle.
