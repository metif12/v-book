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

## Tu primera prueba

Una prueba vive en un archivo cuyo nombre termina en `_test.v`, junto al código que prueba, y cada prueba es una función cuyo nombre empieza con `test_`:

```v
fn add(a int, b int) int {
    return a + b
}

fn test_add() {
    assert add(2, 3) == 5
    assert add(-1, 1) == 0
}
```

Ejecútala desde la raíz del proyecto:

```bash
v test .
```


## Ejecutando pruebas

| Comando | Ejecuta |
|---|---|
| `v test .` | Cada archivo `_test.v` bajo el directorio actual |
| `v test path/` | Cada prueba en ese árbol de directorios |
| `v path/add_test.v` | Un archivo de prueba directamente (así reproduces un fallo individual) |


## Leyendo un fallo

Cuando una aserción falla, V muestra el archivo, la línea, la función, la expresión y ambos lados:

```text
FAIL  [2/2] ... add_test.v
add_test.v:7: fn test_add
   > assert add(-1, 1) == 1
     Left value (len: 1): `0`
    Right value (len: 1): `1`
```

El valor izquierdo es lo que produjo la expresión (`0`); el derecho es lo que la prueba esperaba (`1`). La solución es el código o la expectativa - aquí la prueba estaba mal: `-1 + 1` es `0`.


## Una ejecución que pasa

```text
---- Testing... ----------------------------------------------------------------
OK      76.210 ms .../add_test.v
--------------------------------------------------------------------------------
Summary for all V _test.v files: 1 passed, 1 total. Elapsed time: 794 ms, on 1 job.
```

Los tiempos cambian en cada ejecución; la línea de resumen - `1 passed, 1 total` - es lo que importa.


## Cómo se encuentran las pruebas

- El archivo debe terminar en `_test.v`.
- La función debe empezar con `test_` y no recibir argumentos.
- Los archivos de prueba pertenecen al mismo módulo que el código de al lado, así que los helpers se pueden llamar directamente, sin importaciones.


## Aserciones

`assert` es el corazón de una prueba: comprueba una expresión y aborta la prueba con un informe cuando es falsa.

```v
fn test_strings() {
    s := 'V book'
    assert s.contains('book')
    assert s.len == 6
}
```

Cualquier cosa que sea `bool` se puede afirmar: comparaciones, pertenencia (`x in arr`), comprobaciones de tipo con `is`, llamadas a funciones que devuelven `bool`.

