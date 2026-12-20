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

#### Mantenerse al día: v up y v clean

`v up` actualiza el compilador de V desde GitHub, luego comprueba si hay actualizaciones del TinyCC incluido y limpia cachés viejas cuando algo cambió:

```bash
v up
v up -prod      # build the updated compiler with optimizations
```

Una compilación deja su ejecutable junto a las fuentes, con el nombre de ellas. `v clean` elimina exactamente ese nombre, y nada más:

```bash
v clean .                # remove the binary a `v .` build would write
v clean -n .             # show what it would do
```

Las compilaciones se cachean por módulo por defecto: los módulos sin cambios reutilizan sus declaraciones parseadas y objetos nativos, por eso la segunda compilación de un proyecto es mucho más rápida. `-nocache` desactiva eso para una compilación, y `v wipe-cache` elimina la caché cuando sospechas que está vieja. (La vieja bandera `-usecache` ya no está: el caché simplemente está activo.)

## v doc

Genera la documentación de un módulo a partir de sus comentarios de documentación. Un módulo se nombra en lugar de apuntarse a él:

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs` renderiza la documentación de todos los módulos de la biblioteca estándar a la vez. `-all` incluye declaraciones privadas, `-os cross` documenta los símbolos de cada plataforma, y `-check-examples` compila los ejemplos de los comentarios de documentación sin ejecutarlos.
## Leer código a través del compilador

Tres comandos responden preguntas sobre un código sin leer cada archivo:

```bash
v ast -p site/main.v        # the AST of one file as JSON
v where fn main -mod main   # where a symbol is declared
v mod why veb               # which import chain pulls in a module
```

`v ast` sin `-p` escribe `site/main.json` en lugar de imprimir. `v where` recibe un tipo (`fn`, `struct`, `method`, `enum`, `const`, ...) y un nombre, y también busca en vlib a menos que `-mod main` lo limite al proyecto. `v mod why` imprime un módulo por línea, desde el proyecto hasta el que preguntaste; para un módulo que nada importa lo dice, que es el caso sobre el que vale la pena actuar.

## Higiene del proyecto

```bash
v missdoc src/             # public functions with no documentation comment
v missdoc -p src/          # include private functions
v check-md README.md       # are the ```v blocks in this markdown correct?
v bump --patch             # bump the version in v.mod (--minor, --major)
v git-fmt-hook status      # is the pre-commit format hook installed?
v git-fmt-hook install     # install it
```

`v missdoc --verify` sale con código distinto de cero cuando falta documentación, que es la forma para CI. `v check-md` compila los ejemplos V de un archivo markdown - la misma idea que el propio `tools/code_check.vsh` de este libro - e informa bloques rotos o sin formato. `v bump` encuentra la primera línea con aspecto de versión en `v.mod` (o en los archivos que nombres) y la incrementa.

## Incrustar archivos

`v bin2v` convierte archivos arbitrarios en constantes V, así un programa puede llevar sus imágenes y fuentes en lugar de leerlas del disco:

```bash
v bin2v -m main -w assets.v logo.png font.ttf
```

El archivo generado contiene `logo_png` y `logo_png_len` (constantes privadas, así que genéralo en el módulo que las usa). Sin `-w` el código va a stdout. Para un solo archivo, `$embed_file('logo.png')` hace lo mismo en tiempo de compilación.

## Comprobar una compilación

`-check` es una bandera de compilación: escanea, parsea y comprueba cada función sin producir un binario.

```bash
v -check .          # the whole project
v -check main.v     # one file
```

Es la respuesta rápida a "¿esto sigue compilando", y es lo que un editor ejecuta al guardar. No atrapa errores que solo aparecen durante la compilación de C o el enlazado - para eso necesitas una compilación real.

## Compilación cruzada

V puede compilar código para otros sistemas operativos y arquitecturas desde una sola máquina:

```bash
v -os windows main.v
v -os linux main.v
v -os macos main.v
v -os linux -arch amd64 main.v
v -os linux -arch arm64 main.v
```

[Compilación Cruzada y Despliegue](ch18-cross-compilation-and-deployment.md) cubre las compilaciones de producción y el pipeline de release.

