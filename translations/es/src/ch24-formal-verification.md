# Capítulo 24: Verificación Formal y V

## Qué es la verificación formal

Las pruebas muestran que una propiedad se cumple para los casos que probaste. La verificación formal muestra que se cumple para **toda** ejecución, razonando sobre el programa como un objeto matemático. Los ingredientes habituales son una especificación (precondiciones, postcondiciones, invariantes), un modelo de la semántica del programa, y una herramienta que demuestra que la especificación se sigue - un comprobador de tipos, un model checker, un solver SMT o un asistente de pruebas.

## Dónde está V

V **no tiene verificador formal**: ni contratos `requires`/`ensures`, ni invariantes de bucle, ni integración con SMT, ni asistente de pruebas. Lo que tiene es un conjunto de comprobaciones que eliminan clases enteras de bugs en tiempo de compilación - verificación ligera que obtienes sin escribir una demostración:

| Garantía | Mecanismo |
|---|---|
| Todo valor tiene un tipo | Tipado estático, sin conversiones implícitas |
| Sin desreferencia de null | Options `?T` |
| Los fallos se manejan | Results `!T` |
| Los conjuntos cerrados se manejan | Tipos suma y `match` exhaustivo |
| Sin uso después de mover (opcional) | `-ownership` |
| El código específico de tipo es válido | `$if` con `$compile_error` |
| Invariantes en las fronteras | `assert` y pruebas |

## Exhaustividad

Un enum más `match` hacen que un caso faltante sea un error de compilación:

```v
enum Color {
	red
	green
	blue
}

fn label(c Color) string {
	return match c {
		.red { 'red' }
		.green { 'green' }
		.blue { 'blue' }
	}
}

fn main() {
	println(label(.red))
}
```
```output
red
```

Añade una cuarta variante y esta función deja de compilar hasta que cada `match` la maneje. Eso es una demostración por construcción: el compilador rechaza el programa incompleto.

## Options en lugar de null

El sistema de tipos obliga a manejar el caso ausente:

```v
fn find(items []int, target int) ?int {
	for i, item in items {
		if item == target {
			return i
		}
	}
	return none
}

fn main() {
	idx := find([10, 20, 30], 20) or { -1 }
	println(idx)
	missing := find([10, 20, 30], 99) or { -1 }
	println(missing)
}
```
```output
1
-1
```

No hay forma de usar el valor sin decidir qué significa `none`.

## Guardas en tiempo de compilación

`$if` se ejecuta mientras se compila, y `$compile_error` convierte una condición violada en un fallo de compilación - una forma simple de contrato sobre código genérico:

```v
fn describe[T]() string {
	$if T is int {
		return 'integer'
	} $else $if T is string {
		return 'string'
	} $else {
		$compile_error('describe supports only int and string')
		return ''
	}
}

fn main() {
	println(describe[int]())
	println(describe[string]())
}
```
```output
integer
string
```

## Invariantes con assert

`assert` enuncia un invariante que debe cumplirse donde se escribe. Se comprueba en tiempo de ejecución (y se elimina en compilaciones `-prod`), así que documenta y atrapa bugs en las fronteras - no demuestra el invariante.

```v
fn average(xs []int) int {
	assert xs.len > 0
	mut total := 0
	for x in xs {
		total += x
	}
	return total / xs.len
}

fn main() {
	println(average([2, 4, 6]))
}
```
```output
4
```

## Comprobación de propiedad

`v -ownership` es un análisis estático opcional que rechaza usar un valor después de haber sido movido - un use-after-free atrapado en tiempo de compilación:

```v ignore
fn main() {
	s1 := 'hello'.to_owned()
	s2 := s1          // s1 is moved into s2
	println(s1)       // error: use of moved value
}
```

Consulta [Recolección de Basura](ch04-02-garbage-collection.md) para los modos.

## Diseñar para la verificación

- **Haz los estados ilegales irrepresentables.** Prefiere un tipo suma a un struct lleno de banderas que pueden contradecirse.
- **Valida en la frontera, luego confía en el tipo.** Parsea la entrada una vez a tipos que no pueden estar mal.
- **Afirma lo que crees.** Un `assert` que nunca dispara es documentación; uno que dispara es un bug encontrado temprano.
- **Prueba propiedades, no solo ejemplos.** "Para toda lista, ordenar dos veces equivale a ordenar una vez" atrapa más que una muestra.
- **Activa los comprobadores que tengas** (`-ownership`, `-race` para pruebas de concurrencia).

## Lo que V no puede demostrar hoy

- Contratos de función e invariantes de bucle.
- La ausencia de desbordamiento de enteros - la aritmética se envuelve en silencio.
- Libertad de carreras de datos - `-race` detecta carreras en tiempo de ejecución, no demuestra su ausencia.
- Terminación.

## Referencia

| Quieres | V te da |
|---|---|
| Una propiedad para todos los valores de un enum | `match` exhaustivo |
| Sin crashes por null | `?T` |
| Errores manejados | `!T` |
| Una precondición en tiempo de compilación | `$if` + `$compile_error` |
| Un invariante en tiempo de ejecución | `assert` |
| Un movimiento comprobado estáticamente | `-ownership` |
| Una carrera encontrada al probar | `-race` |

## Ejercicios

1. Escribe un `match` sobre un enum de tres formas y añade una cuarta variante - lee el error del compilador.
2. Escribe una función genérica cuya rama `$else` llame `$compile_error`, e intenta instanciarla con `bool`.
3. Añade un `assert` a una función que calcula un máximo, y explica qué entrada lo rompería.

## Siguiente

[Apéndice A: Palabras Clave](appendix-a-keywords.md)
