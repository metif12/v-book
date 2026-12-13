# Capítulo 11: Pruebas

El framework de pruebas de V está integrado: un archivo `_test.v`, funciones que empiezan con `test_`, y un comando. No hay un ejecutor de pruebas que instalar, ni una biblioteca de aserciones que elegir, ni dobles de prueba que cablear.

## La forma de una prueba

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

## Archivos de prueba en detalle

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

## Profundizando

**Los asserts pueden seguir.** Mientras prototipas, un assert que aborta oculta todo lo que viene después del primer fallo. Etiqueta la función con `@[assert_continues]` y cada assert fallido imprime y la función continúa:

```v
@[assert_continues]
fn check(values []int) {
    assert values.len > 2
    assert values[0] == 1
}

fn main() {
    check([1, 2, 3])
    println('all checks done')
}
```
```output
all checks done
```

Una ejecución fallida informa cada assert en lugar de detenerse en el primero:

```console
FAIL: fn main.check: assert values.len > 2
   left value: values.len = 2
  right value: 2
FAIL: fn main.check: assert values[0] == 0
   left value: values[0] = 1
  right value: 0
```

El atributo también funciona en funciones de prueba: una prueba fallida con él informa cada assert fallido, no solo el primero.

**Los asserts desaparecen de las compilaciones de producción.** Cada `assert` se elimina cuando el programa se compila con `-prod`. Los asserts documentan un invariante durante el desarrollo; no son una capa de validación. Un programa que confía en un assert para rechazar entrada mala no tiene tal comprobación en producción.

**`-stats` cuenta aserciones por prueba.** El conteo del informe es el número de asserts que se ejecutaron en esa función, lo que es una forma rápida de detectar una prueba que retorna antes de tiempo.

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| Archivo no llamado `_test.v` | `v test` lo ignora | Renómbralo a `name_test.v` |
| Función no llamada `test_` | No se ejecuta | Prefíjala con `test_` |
| `v -assert continues` | Opción desconocida | Usa `@[assert_continues]` |
| Confiar en un assert en producción | `-prod` lo elimina | Valida explícitamente |
| Una prueba que devuelve un error por accidente | La prueba falla con "failed propagation" | Manéjalo, o afirma sobre él |
| Un assert sin mensaje | El informe muestra solo la expresión | Añade `, 'context ${x}'` |

## Referencia

| Forma | Significado |
|---|---|
| `_test.v` | El sufijo que marca un archivo de prueba |
| `fn test_name()` | Una función de prueba |
| `assert cond, 'message'` | Comprueba, aborta si falla |
| `@[assert_continues]` | Informa cada fallo y continúa |
| `testsuite_begin` / `testsuite_end` | Se ejecutan antes/después de la suite |
| `testdata/` | Carpeta de fixtures ignorada por el ejecutor |
| `@VEXE` | Ruta al compilador de V |
| `v test .` | Ejecuta cada prueba debajo de un directorio |
| `v test file_test.v` | Ejecuta un archivo de prueba |
| `v -stats test .` | Tiempos y conteos de aserciones por prueba |
| `v test . -run-only PAT` | Ejecuta solo las pruebas coincidentes |
| `-prod` | Elimina todos los asserts |

## Ejercicios

1. Escribe un archivo `_test.v` para una función que escribiste antes, con una prueba para el camino de éxito y otra para el camino de fallo.
2. Etiqueta una función de prueba con `@[assert_continues]`, dale tres asserts que fallen todos, y lee el informe completo.
3. Añade una carpeta `testdata/` con un archivo fixture, y léelo desde una prueba.
