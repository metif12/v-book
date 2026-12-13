# Pruebas con v test

Las pruebas son documentación ejecutable: muestran lo que el código debe hacer y fallan cuando deja de hacerlo. V incluye un ejecutor de pruebas, así que no hay nada que instalar.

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

## Profundizando

- Las pruebas se ejecutan en paralelo por defecto, así que no deben depender del orden de las demás ni de archivos compartidos.
- Una prueba que devuelve `!` o `?` puede propagar errores en lugar de afirmarlos.
- El capítulo completo - cobertura, benchmarks, atributos de assert, estructura de proyecto - es [Capítulo 11: Pruebas](ch11-testing.md).

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| Función llamada `add_test()` | Nunca se descubre como prueba | Nómbrala `test_add()` |
| Archivo llamado `tests.v` | No se recoge | Renómbralo a `tests_test.v` |
| Función de prueba con parámetros | No se ejecuta | No recibe argumentos |
| Afirmar `assert x = 1` | Asignación, no comparación | Usa `==` |

## Ejercicios

1. Escribe un `div(a int, b int) int` y una prueba para él, incluyendo qué pasa cuando `b` es 0.
2. Rompe una aserción a propósito y lee el informe del fallo.
3. Prueba una función que devuelve `?int`: afirma `none` y un valor real.

## Siguiente

[Capítulo 3: Conceptos Comunes](ch03-common-concepts.md)
