# Apéndice G: Cómo se Hace V

V está escrito en V. El compilador que ejecutas es un programa V que se compila a sí mismo - una propiedad llamada *self-hosting* - y todo el toolchain se distribuye como código fuente que puedes leer.

## El pipeline

Un compilador convierte texto en otro programa. V lo hace en etapas, cada una un directorio bajo `vlib/v/`:

| Etapa | Directorio | Trabajo |
|---|---|---|
| Escaneo | `scanner/`, `token/` | Romper el texto fuente en tokens |
| Parseo | `parser/` | Construir el árbol de sintaxis |
| Comprobación | `checker/` | Comprobar tipos e informar errores |
| Transformación | `transform/`, `markused/` | Reescribir y podar el árbol |
| Generación | `gen/` | Emitir el lenguaje objetivo |

El compilador que ejecuta este pipeline es **V3**, que es el predeterminado desde V 0.5.3. El compilador de compatibilidad más antiguo y su bandera `-new-compiler` se eliminaron en esa release.

La salida va a uno de los backends en `gen/`:

- `gen/c/` - el backend principal de C: el código V se convierte en C, y luego un compilador de C construye el binario.
- `gen/js/` - salida JavaScript para `-b js`.
- `gen/amd64/`, `gen/arm64/` - backends nativos de código de máquina.
- `gen/wasm/` - WebAssembly.
- `gen/v/` - un generador V-a-V.

Por defecto V compila a través de C usando el TCC incluido para compilaciones rápidas; `-cc gcc` o `-cc clang` cambian el compilador de C, y `-b js` o `-b native` cambian el backend.

Puedes ver el C generado tú mismo:

```bash
v -o program.c program.v    # write the C instead of a binary
```

El mismo comando apuntado al código fuente del propio compilador produce el C del compilador - así se hizo el archivo de bootstrap de abajo.

## Bootstrap y v self

`vc/v.c` es una versión C generada del compilador, comprometida en el repositorio. Existe para que V pueda compilarse con un compilador de C simple antes de que exista ningún compilador V:

1. Un compilador de C compila `vc/v.c` en un `v` funcional.
2. Ese `v` compila las fuentes V reales.
3. `./v self` recompila el compilador desde su propio código.

## Las herramientas de línea de comandos

| Directorio | Qué es |
|---|---|
| `cmd/v/` | El front end `v`: parseo y despacho de argumentos |
| `cmd/tools/` | Las herramientas detrás de los subcomandos: `vpm`, `vcreate` (`v new`/`v init`), `vdoc`, y más |
| `vlib/v/driver/` | El driver del compilador: ejecuta el pipeline y los backends |

Las herramientas son programas V ordinarios: `v install` ejecuta la herramienta `vpm`, exactamente como los scripts `tools/` del propio libro.

## La suite de pruebas es la especificación

V todavía no tiene una especificación formal del lenguaje. La referencia es `doc/docs.md` más las pruebas del compilador:

- `vlib/v/tests/` - comportamiento del lenguaje, un programa pequeño por característica.
- `vlib/v/parser/tests/`, `vlib/v/checker/tests/` - diagnósticos esperados.
- `vlib/v/slow_tests/` - casos más grandes y lentos.

Cuando la documentación y la implementación no coinciden, el compilador y sus pruebas son la fuente de la verdad - por eso cada afirmación de este libro se comprobó contra el compilador.

## Leer el código fuente

El compilador es lo bastante pequeño para explorarlo:

1. Empieza por `cmd/v/v.v` - el punto de entrada.
2. Sigue un comando, por ejemplo `v run file.v`, hacia `vlib/v/driver/`.
3. Lee `scanner` → `parser` → `checker` → `gen/c` en ese orden.

Cada módulo bajo `vlib/` sigue las mismas reglas que enseña este libro: un directorio es un módulo, y `module <name>` coincide con él.

## Siguiente

[Apéndice H: Ejercicios](appendix-h-exercises.md)
