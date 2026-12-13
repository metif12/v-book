# Capítulo 19: Herramientas

El comando `v` es un toolchain, no solo un compilador. Este capítulo cubre los comandos que realmente vas a usar, qué hace cada uno, y qué imprime.

## Lo básico

### v fmt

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

### v vet

Informa construcciones de código sospechosas. Trata de corrección y forma, no de compilación, así que ejecútalo antes de `v test`:

```bash
v vet .                     # report on the whole project
v vet -W .                  # exit 1 even for warnings: use it in CI
v vet -F .                  # also flag empty and very long functions
v vet -I .                  # suggest functions that could be inlined
v vet -r .                  # find repeated pieces of code
```

También señala deslices de estilo como la indentación con espacios, lo que lo hace un segundo par de ojos barato sobre un archivo que aún no pasó por `v fmt`.

### v test

Ejecuta los archivos `_test.v` de un directorio o un archivo:

```bash
v test .
v test mymodule/mymodule_test.v
```

Las funciones `test_` se llaman automáticamente, y `assert` dentro de ellas registra el fallo con su ubicación.

#### Ejecutar una prueba específica

`-run-only` acepta un patrón glob, y solo se ejecutan las funciones `test_` que coinciden. Un archivo sin función coincidente se omite:

```bash
v test . -run-only test_parse*
v test . -run-only test_foo,test_bar
```

Los globs soportan `*` y `?` - no son expresiones regulares. Un error de tipeo en el patrón no coincide con nada, y V igual informa éxito, así que revisa el total.

#### Más opciones de prueba

```bash
v -stats test .             # per-test timing and assertion counts
VTEST_ONLY=strings v test . # only test files whose path contains "strings"
```

### v doc

Genera la documentación de un módulo a partir de sus comentarios de documentación. Un módulo se nombra en lugar de apuntarse a él:

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs` renderiza la documentación de todos los módulos de la biblioteca estándar a la vez. `-all` incluye declaraciones privadas, `-os cross` documenta los símbolos de cada plataforma, y `-check-examples` compila los ejemplos de los comentarios de documentación sin ejecutarlos.

## Profundizando

### Leer código a través del compilador

Tres comandos responden preguntas sobre un código sin leer cada archivo:

```bash
v ast -p site/main.v        # the AST of one file as JSON
v where fn main -mod main   # where a symbol is declared
v mod why veb               # which import chain pulls in a module
```

`v ast` sin `-p` escribe `site/main.json` en lugar de imprimir. `v where` recibe un tipo (`fn`, `struct`, `method`, `enum`, `const`, ...) y un nombre, y también busca en vlib a menos que `-mod main` lo limite al proyecto. `v mod why` imprime un módulo por línea, desde el proyecto hasta el que preguntaste; para un módulo que nada importa lo dice, que es el caso sobre el que vale la pena actuar.

### Cobertura

La cobertura es un proceso de dos pasos: compila con `-coverage`, ejecuta, y luego lee los contadores.

```bash
v -coverage vcov/ test .    # record what the run entered
v cover vcov/               # a report per file
v cover vcov/ -H            # the hottest lines
v cover vcov/ --uncovered   # functions no run entered
v cover vcov/ --lcov out.info   # the format CI tools read
```

Borra el directorio de cobertura entre ejecuciones: los contadores se añaden, así que uno viejo informa cobertura que ya no existe. A veces hace falta `-no-skip-unused` para que las funciones solo alcanzables por reflexión se compilen y se cuenten.

### Reducir un error del compilador

`v reduce` minimiza un programa que falla al código más pequeño que todavía reproduce el error:

```bash
v reduce -m 'unknown function' bad.v
```

Sin `-m`, solo busca un error de compilación de C, así que un error de un checker necesita su texto pasado. El resultado aterriza en `rpdc_<file>.v` en la carpeta actual. Combínalo con `v bug`, que abre un issue prellenado en GitHub, para que el informe lleve un reproductor mínimo en lugar del archivo que estabas editando por casualidad.

### Higiene del proyecto

```bash
v missdoc src/             # public functions with no documentation comment
v missdoc -p src/          # include private functions
v check-md README.md       # are the ```v blocks in this markdown correct?
v bump --patch             # bump the version in v.mod (--minor, --major)
v git-fmt-hook status      # is the pre-commit format hook installed?
v git-fmt-hook install     # install it
```

`v missdoc --verify` sale con código distinto de cero cuando falta documentación, que es la forma para CI. `v check-md` compila los ejemplos V de un archivo markdown - la misma idea que el propio `tools/code_check.vsh` de este libro - e informa bloques rotos o sin formato. `v bump` encuentra la primera línea con aspecto de versión en `v.mod` (o en los archivos que nombres) y la incrementa.

### Incrustar archivos

`v bin2v` convierte archivos arbitrarios en constantes V, así un programa puede llevar sus imágenes y fuentes en lugar de leerlas del disco:

```bash
v bin2v -m main -w assets.v logo.png font.ttf
```

El archivo generado contiene `logo_png` y `logo_png_len` (constantes privadas, así que genéralo en el módulo que las usa). Sin `-w` el código va a stdout. Para un solo archivo, `$embed_file('logo.png')` hace lo mismo en tiempo de compilación.

### Cronometrar y repetir

```bash
v time CMD              # how long CMD took, and its exit code
v repeat -r 5 "v version"   # repeat and collect statistics
v retry CMD             # rerun until it succeeds (10 retries, 15 minutes)
```

`v time` es la respuesta cuando te preguntas cuál de dos comandos es realmente más barato. `v repeat` ejecuta un comando varias veces e informa una media y dispersión, con `-w` ejecuciones de calentamiento, `-s` series y `-m`/`-f` límites de regresión para CI. `v retry` es para llamadas de red inestables o un puerto ocupado; `-r` y `-t` cambian sus límites, y `--` antes del comando mantiene sus propias banderas fuera del parser de V.

### Hablar con agentes de código: v mcp

V incluye un servidor Model Context Protocol que expone el compilador mismo como herramientas:

```bash
v mcp tools                     # what it offers, and exit
v mcp serve                     # serve over stdio
v mcp install opencode          # write the client configuration
```

Las herramientas responden preguntas que solo el compilador puede responder: qué declara un archivo (`v_symbols`), dónde se usa un símbolo (`v_references`), si el código pasa la comprobación de tipos (`v_check`), cuál es la firma de una función de la biblioteca estándar (`v_stdlib_doc`), más herramientas de formateo, renombrado y edición protegida. `v mcp serve --read-only` no registra ninguna herramienta de escritura, y `v mcp install --print` muestra la entrada sin escribirla. Clientes que conoce: opencode, claude-code, cursor, vscode, zed y gemini.

### Skills incluidas con el compilador

El compilador también lleva skills para agentes - conjuntos cortos de instrucciones para tareas comunes:

```bash
v skills list              # what is bundled and what is installed
v skills add v-tools       # install one for this project
v skills update            # refresh installed skills
v skills remove v-tools    # uninstall one
```

### Comprobar una compilación

`-check` es una bandera de compilación: escanea, parsea y comprueba cada función sin producir un binario.

```bash
v -check .          # the whole project
v -check main.v     # one file
```

Es la respuesta rápida a "¿esto sigue compilando", y es lo que un editor ejecuta al guardar. No atrapa errores que solo aparecen durante la compilación de C o el enlazado - para eso necesitas una compilación real.

### Compilación cruzada

V puede compilar código para otros sistemas operativos y arquitecturas desde una sola máquina:

```bash
v -os windows main.v
v -os linux main.v
v -os macos main.v
v -os linux -arch amd64 main.v
v -os linux -arch arm64 main.v
```

[Compilación Cruzada y Despliegue](ch21-cross-compilation-and-deployment.md) cubre las compilaciones de producción y el pipeline de release.

### Perfilado

El perfilado es una bandera de compilación más que un comando. `-profile` instrumenta el programa, escribe un perfil cuando sale, y `-prof` es la forma corta:

```bash
v -profile profile.txt run main.v   # write the report to profile.txt
v -prof run main.v                  # print the report to standard output
```

El informe tiene cinco columnas: número de llamadas, tiempo total, tiempo exclusivo, tiempo promedio, y el nombre de la función. La columna de tiempo exclusivo es la que muestra dónde pasa realmente el tiempo el programa, y es por la que hay que ordenar:

```bash
sort -n -k3 profile.txt | tail
```

Compañeros útiles:

```bash
v -profile-fns println,main -profile run main.v   # only these functions and what they call
v -profile-no-inline -profile profile.txt run main.v   # leave @[inline] out of the report
v -d no_profile_startup -profile - run main.v     # leave module init out of the report
```

Para una medición rápida, un cronómetro dentro del programa suele bastar - [Rendimiento y Benchmarking](ch22-performance-and-benchmarking.md) tiene el patrón.

### Diagnosticar: v doctor y v env

`v doctor` imprime los detalles que necesita un informe de bug: la versión del compilador, el estado de git, el entorno, y el toolchain de C que encontró. También señala un `vlib` que no pertenece al ejecutable `v`, o un checkout que no está en el commit desde el que se compiló V.

```bash
v doctor
```

`v env` imprime los ajustes que usa el compilador, uno por línea, con el valor al que V recurriría cuando una variable no está definida - `VEXE`, `VROOT`, `VOS`, `VARCH`, `VMODULES`, `VTMP`. Un nombre da solo su valor, que es lo que quiere una sustitución de shell, y `-json` los da todos como un objeto:

```bash
v env
v env VMODULES
v env -json
```

### Mantenerse al día: v up y v clean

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

## Paquetes y herramientas

Los módulos se instalan desde [VPM](https://vpm.url4e.com) en `~/.vmodules`:

```bash
v install mymodule
v install --local mymodule              # into the project instead
v list                                  # what is installed
v outdated                              # what has an update
v update mymodule                       # update one
v upgrade                               # update everything
v remove mymodule                       # uninstall
v search mymodule                       # search the registry
v show mymodule                         # details of a published module
v mod why mymodule                      # why a module is in the build graph
```

Las dependencias resueltas para un proyecto se registran en `v.mod.lock`, y `v install --locked` se niega a resolverlas de otra forma.

`v link` crea un enlace simbólico del proyecto actual en `~/.vmodules`, que es como desarrollas un módulo y lo usas a la vez. `v unlink` lo deshace.

`v tool NAME` compila y ejecuta un módulo de herramienta por nombre, como lo resolvería una importación - sin ruta que recordar:

```bash
v tool greet        # run ~/.vmodules/greet, or a checkout beside the project
v tool              # list the tool modules V can see
```

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| Ejecutar `v fmt` y esperar que el archivo cambie | El fuente formateado se imprime | Usa `v fmt -w` |
| Usar `v fmt -c` como única puerta de CI | Es más rápido pero menos preciso que `-verify` | Usa `-verify` en CI |
| Un error de tipeo en `-run-only` | Nada coincide, y V informa éxito con 0 pruebas | Revisa el patrón y el total |
| Esperar que `v -check` atrape errores de C | Solo se parsea y comprueba código V | Haz también una compilación real |
| `v up` dentro de un pipeline de CI | Cambia el compilador bajo la compilación | Fija una versión |
| Leer `v doctor` como opcional en un informe de bug | Lleva las advertencias de desajuste vlib/compilador | Pégalo entero |
| Ejecutar `v watch` en un script | Sigue ejecutándose y se relanza en cada cambio | Ejecútalo en una terminal |
| Reutilizar un directorio de cobertura | Los contadores se añaden, así que el informe está viejo | Bórralo entre ejecuciones |

## Referencia

| Comando | Qué responde |
|---|---|
| `v fmt` | ¿Está formateado el fuente? (`-w`, `-diff`, `-l`, `-verify`, `-c`) |
| `v vet` | ¿Hay algo sospechoso? (`-W`, `-F`, `-I`, `-r`, `-p`) |
| `v test` | ¿Pasan las pruebas? (`-run-only`, `-stats`, `VTEST_ONLY`) |
| `v doc` | ¿Qué documenta este módulo? (`-all`, `-f`, `-o`, `-os cross`) |
| `v ast` | ¿Cuál es la forma de este archivo? (`-p` para JSON en stdout) |
| `v where` | ¿Dónde se declara este símbolo? (`-mod`, `-dir`, `-vis`) |
| `v mod why` | ¿Qué importa este módulo? |
| `v reduce` | ¿Cuál es el fuente más pequeño que todavía falla? |
| `v cover` | ¿Qué ejecutó la corrida de pruebas? (`-H`, `--uncovered`, `--lcov`) |
| `v missdoc` | ¿Qué funciones públicas carecen de comentario de documentación? (`-p`, `--verify`) |
| `v check-md` | ¿Compilan los bloques V de este Markdown? |
| `v bump` | Avanza la versión en `v.mod` (`--patch`, `--minor`, `--major`) |
| `v bin2v` | Incrusta estos archivos como constantes V |
| `v time`, `v repeat`, `v retry` | ¿Cuánto tarda, y es inestable? |
| `v mcp` | ¿Cómo habla un agente de código con este compilador? (`serve`, `tools`, `install`) |
| `v skills` | ¿Qué skills de agente incluye este compilador? (`list`, `add`, `update`) |
| `v -check` | ¿Sigue compilando el código V? |
| `v -profile` | ¿Dónde pasa el tiempo el programa? |
| `v doctor`, `v env` | ¿Qué está haciendo esta instalación? |
| `v up`, `v clean` | Actualiza el compilador, elimina restos de compilación |
| `v install`, `v list`, `v outdated`, `v update`, `v upgrade`, `v remove` | Gestión de paquetes |
| `v link`, `v unlink` | Usa un checkout local como módulo instalado |
| `v tool` | Ejecuta un módulo de herramienta por nombre |

## Ejercicios

1. Ejecuta `v fmt -l .` en un proyecto, formatea un archivo listado con `-w`, y confirma que desaparece de la lista.
2. Añade dos funciones `test_`, haz que una falle, y ejecuta solo la otra con `-run-only`.
3. Compila un programa pequeño con `-profile profile.txt`, luego ordena el informe por tiempo exclusivo y nombra la función más lenta.

## Siguiente

[Capítulo 20: Proyecto Final: Aplicación Web](ch20-final-project.md)
