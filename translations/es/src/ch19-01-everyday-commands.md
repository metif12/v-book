# Comandos del día a día

Formatea código fuente V. `v fmt` escribe el fuente formateado a la salida estándar, así que `-w` es lo que cambia el archivo:

```bash
v fmt -w .                  # every V file here and below
v fmt -w main.v             # one file
cat main.v | v fmt          # from stdin, to stdout
v fmt -diff main.v          # show what would change
v fmt -l .                  # list the files that need formatting
v fmt -verify .             # check without writing: the CI form
```

`-verify` y `-c` comprueban ambos, siendo `-c` el más rápido de los dos y `-verify` el más preciso. `-w` es lo que quieres al guardar. Para dejar un bloque de código exactamente como está escrito, envuélvelo en `// vfmt off` y `// vfmt on`.

Por defecto `v fmt` también migra el módulo `json` eliminado a `json2`; pasa `-no-migrate-json2` para dejar las importaciones intactas.

## v vet

Informa construcciones de código sospechosas. Trata de corrección y forma, no de compilación, así que ejecútalo antes de `v test`:

```bash
v vet .                     # report on the whole project
v vet -W .                  # exit 1 even for warnings: use it in CI
v vet -F .                  # also flag empty and very long functions
v vet -I .                  # suggest functions that could be inlined
v vet -r .                  # find repeated pieces of code
```

También señala deslices de estilo como la indentación con espacios, lo que lo hace un segundo par de ojos barato sobre un archivo que aún no pasó por `v fmt`.

## v test

Ejecuta los archivos `_test.v` de un directorio o un archivo:

```bash
v test .
v test mymodule/mymodule_test.v
```

Las funciones `test_` se llaman automáticamente, y `assert` dentro de ellas registra el fallo con su ubicación.

### Ejecutar una prueba específica

`-run-only` acepta un patrón glob, y solo se ejecutan las funciones `test_` que coinciden. Un archivo sin función coincidente se omite:

```bash
v test . -run-only test_parse*
v test . -run-only test_foo,test_bar
```

Los globs soportan `*` y `?` - no son expresiones regulares. Un error de tipeo en el patrón no coincide con nada, y V igual informa éxito, así que revisa el total.

### Más opciones de prueba

```bash
v -stats test .             # per-test timing and assertion counts
VTEST_ONLY=strings v test . # only test files whose path contains "strings"
```

## v doc

Genera la documentación de un módulo a partir de sus comentarios de documentación. Un módulo se nombra en lugar de apuntarse a él:

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs` renderiza la documentación de todos los módulos de la biblioteca estándar a la vez. `-all` incluye declaraciones privadas, `-os cross` documenta los símbolos de cada plataforma, y `-check-examples` compila los ejemplos de los comentarios de documentación sin ejecutarlos.
