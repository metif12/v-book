# Archivos de test y ejecutar tests

Un archivo de prueba normalmente declara el mismo módulo que el código que prueba, así que puede llamar funciones privadas:

```v ignore
// math_test.v
module main

fn test_add() {
    assert add(2, 3) == 5
}
```

Dos funciones se ejecutan alrededor de toda la suite: `testsuite_begin` antes de la primera prueba y `testsuite_end` después de la última - el lugar para abrir un fixture compartido y cerrarlo de nuevo.

Una función de prueba puede devolver un error. Si el error se propaga fuera de la función, la prueba falla, lo que permite probar el camino de fallo sin afirmar sobre el tipo del error:

```v ignore
// suite_test.v
module main

import os

fn test_reads_fixture() ! {
    content := os.read_file('testdata/input.txt')!
    assert content.len > 0
}
```

Una carpeta llamada `testdata` junto a tus archivos `_test.v` es ignorada por el ejecutor de pruebas, así que puede guardar fixtures: archivos de texto para parsear, fuentes V deliberadamente rotas, y cualquier otra cosa que una prueba necesite leer. `@VEXE` guarda la ruta al compilador, así que una prueba puede localizar el toolchain bajo el que se ejecuta:

```v ignore
import os

fn test_compiler_exists() {
    assert os.exists(@VEXE)
}
```

## Ejecutar un subconjunto

```bash
v test .                          # everything below this folder
v test math_test.v                # one file
v -stats test .                   # per-test timing and assertion counts
v test . -run-only test_add       # only the matching glob pattern
```

`-run-only` acepta una lista separada por comas de patrones glob. Sin comodín, un patrón coincide exactamente con un nombre de prueba; `test_add*` coincide con `test_add` y `test_add_negative`. Un archivo `_test.v` sin función coincidente se omite por completo.

`-stats` informa cada prueba por nombre, su tiempo, y cuántas aserciones hizo:

```console
OK    [1/3]     0.000 ms     1 assert | main.test_add()
OK    [2/3]     0.000 ms     1 assert | main.test_add_negative()
FAIL  [3/3]     0.000 ms     1 assert | main.test_fails_on_purpose()
```
