# Probar la herramienta

`assert` es todo el framework de pruebas para una función pequeña:

```v
fn word_count(text string) int {
	return text.fields().len
}

fn main() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
	println('assertions passed')
}
```
```output
assertions passed
```

En un proyecto, cada función `test_` vive en un archivo `_test.v` y `v test .` las ejecuta:

```v ignore
module main

fn test_word_count() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
}
```

Dos detalles importan aquí. El archivo de prueba debe declarar `module main` para ver funciones de los archivos hermanos en esta versión de V - sin la declaración `v test .` informa `unknown function: word_count`. Y un archivo de prueba no tiene `fn main`; `v test` aporta el ejecutor.

```bash
v test .
```
