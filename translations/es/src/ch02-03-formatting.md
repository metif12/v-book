# Formateo con v fmt

El formato deja de ser estilo cuando una herramienta lo impone. `v fmt` reescribe un archivo V a la forma canónica, y el toolchain de V espera que cada archivo esté en esa forma: el compilador, `v vet` y la biblioteca estándar están de acuerdo en ella.

## Ejecutarlo

`v fmt` lee un archivo o un directorio y escribe el código fuente formateado a la salida estándar. Para cambiar los archivos, pasa `-w`:

```bash
cat main.v | v fmt          # from stdin, to stdout
v fmt main.v                # the formatted source on stdout
v fmt -w main.v             # rewrite the file
v fmt -w .                  # every V file in this directory and below
v fmt -diff main.v          # show what would change
```

Para comprobar sin tocar nada - la forma que quiere un job de CI - usa `-verify`, o el más rápido `-c`:

```bash
v fmt -verify .
```

La documentación recomienda configurar tu editor para que `v fmt -w` se ejecute en cada guardado. Una ejecución es barata, normalmente menos de 30 milisegundos, así que no hay nada que esperar.

## Qué corrige

Tabulaciones para la indentación, espacios alrededor de operadores binarios, un espacio después de una coma, y una línea en blanco entre declaraciones. Un archivo que falla la comprobación es un archivo que otra persona no puede leer:

```v
struct Config {
mut:
	debug bool
	path  string
}

fn describe(c Config) string {
	return 'debug=${c.debug} path=${c.path}'
}

fn main() {
	c := Config{
		debug: true
		path:  '/tmp/app'
	}
	println(describe(c))
	assert describe(c) == 'debug=true path=/tmp/app'
}
```
```output
debug=true path=/tmp/app
```

## El estilo que V impone

- La indentación es una tabulación.
- La alineación de campos se deja a `v fmt`: las líneas consecutivas del mismo struct se alinean.
- Una función corta puede mantener su llave en la misma línea, siempre que todo el cuerpo sea una sentencia que quepa en 100 columnas:
  `fn add(a int, b int) int { return a + b }`.
- Los literales de string pueden usar comillas simples o dobles; un string con una comilla simple dentro usa comillas dobles.
- Las importaciones se agrupan: primero la biblioteca estándar, luego las de terceros.

```v
fn shout(s string) string {
	return s.to_upper()
}

fn main() {
	println(shout('hello formats'))
}
```
```output
HELLO FORMATS
```

Un bloque que nunca debe tocarse - una tabla alineada a mano, un string con espacios deliberados - se envuelve en comentarios:

```v ignore
// vfmt off

some code   that keeps   its shape

// vfmt on
```

`v vet` es un comando aparte: informa construcciones sospechosas - una variable sombreada, un resultado sin usar - y trata de corrección más que de forma.

## v vet

`v vet` ejecuta las comprobaciones estáticas propias del compilador sobre un archivo o directorio:

```bash
v vet .
```

`v vet` es la comprobación que se ejecuta antes de `v test`, porque atrapa la clase de error que un compilador tiene permitido ignorar.

## Integración con el editor

La mayoría de los editores formatean al guardar con un solo ajuste; el ajuste que buscar es `v fmt -w`. La regla que importa es la misma en todas partes: nunca formatees a mano, y ejecuta `v fmt -verify .` antes de abrir un pull request.

## Ejercicios

1. Toma un archivo con tabulaciones y espacios mezclados, ejecuta `v fmt -w` sobre él, y luego `git diff` del resultado.
2. Ejecuta `v fmt -verify .` en tu propio proyecto y anota la salida.
3. Envuelve un bloque en `// vfmt off` y `// vfmt on`, ejecuta `v fmt -w`, y confirma que el bloque mantuvo su forma.
4. Ejecuta `v vet` sobre un archivo con una variable sin usar y lee lo que dice.
