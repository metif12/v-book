# Capítulo 11: Pruebas

El framework de pruebas de V está integrado: un archivo `_test.v`, funciones que empiezan con `test_`, y un comando. No hay un ejecutor de pruebas que instalar, ni una biblioteca de aserciones que elegir, ni dobles de prueba que cablear.

## En este capítulo

- [Escribir un test](ch11-01-writing-a-test.md)
- [Archivos de test y ejecutar tests](ch11-02-test-files-and-running-tests.md)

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
