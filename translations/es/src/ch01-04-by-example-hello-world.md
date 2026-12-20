# Hola, Mundo

Todo programa V empieza en algún sitio. Esta página es el ritual completo, con ejemplos - consulta [¡Hola, Mundo!](ch01-02-hello-world.md) para la prosa.

## El programa más pequeño

```v
fn main() {
	println('Hello, World!')
}
```
```output
Hello, World!
```

`main` es el punto de entrada, y `println` escribe una línea en la salida estándar.

## Valores en la línea

La interpolación de strings usa `${...}` dentro de comillas simples:

```v
fn main() {
	name := 'V'
	println('Hello, ${name}!')
	println('2 + 3 = ${2 + 3}')
}
```
```output
Hello, V!
2 + 3 = 5
```

## Comentarios

```v
// A comment on its own line.
fn main() {
	/* A block comment
	   can span lines. */
	println('still runs') // and one at the end of a line
}
```
```output
still runs
```

## Las sentencias se ejecutan en orden

Las llaves agrupan sentencias, no hay punto y coma, y `main` las ejecuta de arriba abajo:

```v
fn main() {
	println('first')
	println('second')
}
```
```output
first
second
```

## Siguiente

Continúa con [Capítulo 2: Construyendo un Proyecto](ch02-building-a-project.md), o lee [Capítulo 1: Primeros Pasos](ch01-getting-started.md) para la historia completa.
