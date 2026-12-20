# Rendimiento y Benchmarking

Optimiza lo que has medido, y detente cuando la medición diga que puedes detenerte. Este capítulo muestra cómo medir un programa V, a qué suelen apuntar los números, y qué cambios casi siempre vale la pena hacer.

Dos reglas lo atraviesan. Primera, un programa más rápido debe seguir calculando la misma respuesta - cada benchmark aquí conserva su aserción. Segunda, un número de una sola ejecución es ruido: los tiempos varían con la máquina, la compilación y el clima, así que el libro nunca te promete una aceleración específica, solo una forma de encontrar la tuya.


## En este capítulo

- [Un micro-benchmark](ch22-01-a-micro-benchmark.md)
- [La compilación y la aserción](ch22-02-the-build-and-the-assertion.md)

## Profundizando

### Dónde suele irse el tiempo

Cuatro cosas explican la mayoría de rutas lentas en un programa V:

1. **Asignación en un bucle.** Cada `s += 'x'`, cada literal de array dentro de un bucle, y las interpolaciones de string que el compilador señala, asignan.
2. **Una copia pasada por error.** Un struct grande pasado sin `&` se copia en cada llamada.
3. **Una búsqueda que es lineal pero podría ser una consulta.** Una clave de map es una búsqueda hash; un escaneo de slice es `O(n)`.
4. **Una colección reconstruida en cada uso.** Ordenar el mismo slice dos veces, reparsear el mismo archivo.

### Strings: `+=` versus `strings.Builder`

`slow += part` puede asignar un buffer nuevo y copiar el contenido viejo en cada iteración. `strings.Builder` hace crecer un único buffer en su lugar:

```v no_run
import strings
import time

fn main() {
	sw := time.new_stopwatch()
	mut slow := ''
	for i in 0 .. 20000 {
		slow += '${i},'
	}
	slow_time := sw.elapsed().nanoseconds()

	sw2 := time.new_stopwatch()
	mut b := strings.new_builder(64)
	for i in 0 .. 20000 {
		b.write_string('${i},')
	}
	fast := b.str()
	fast_time := sw2.elapsed().nanoseconds()

	println('+=      ${slow_time} ns')
	println('builder ${fast_time} ns')
	assert fast.len == slow.len
}
```

`strings.new_builder(cap)` recibe una capacidad inicial, `write_string` añade, y `str()` devuelve el string terminado. La misma forma se aplica a arrays.

### Slices y capacidad

Un array crece reasignando y copiando cuando se le acaba la capacidad. Reservar por adelantado convierte muchas reasignaciones pequeñas en una:

```v
fn main() {
	mut arr := []int{cap: 4}
	println('${arr.len} ${arr.cap}')
	for i in 0 .. 4 {
		arr << i
	}
	println('${arr.len} ${arr.cap}')
	arr << 4
	println('${arr.len} ${arr.cap}')
}
```
```output
0 4
4 4
5 8
```

`len` es cuántos elementos hay guardados; `cap` cuántos caben antes de que el buffer deba crecer. `[]T{cap: n}` reserva sin cambiar `len`. Úsalo cuando el tamaño final se conoce - construir una lista de 10 000 registros debería reservar 10 000.

### Referencias en lugar de copias

Un struct de unas pocas docenas de bytes es barato de copiar; un struct que guarda un array, un map o un string largo no. Pasar una referencia mantiene la llamada barata sin renunciar a la inmutabilidad:

```v
struct Report {
mut:
	lines []string
}

fn (mut r Report) add(line string) {
	r.lines << line
}

fn describe(r &Report) string {
	return '${r.lines.len} lines'
}

fn main() {
	mut r := Report{}
	for i in 0 .. 3 {
		r.add('line ${i}')
	}
	println(describe(&r))
	assert r.lines.len == 3
}
```
```output
3 lines
```

`&Report` es de solo lectura: el receptor no puede cambiar el valor del llamador, así que la copia desaparece sin el riesgo de mutabilidad. Un receptor `mut` es la otra mitad - también se pasa por referencia, por eso `add` no copia el slice en cada llamada.

### Primero el algoritmo

Una búsqueda en map reemplaza a un escaneo lineal cuando la colección es grande:

```v
fn find_linear(haystack []int, needle int) bool {
	for v in haystack {
		if v == needle {
			return true
		}
	}
	return false
}

fn find_map(haystack []int, needle int) bool {
	mut set := map[int]bool{}
	for v in haystack {
		set[v] = true
	}
	return needle in set
}

fn main() {
	data := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
	println(find_linear(data, 8))
	println(find_map(data, 8))
	println(find_linear(data, 99))
	println(find_map(data, 99))
}
```
```output
true
true
false
false
```

La versión con map paga por construir el map una vez y luego responde en tiempo constante; la versión lineal paga por consulta. Para una búsqueda gana el escaneo, para muchas gana el map - que es exactamente el tipo de decisión que debe resolver una medición, no una corazonada.

### Deja que el compilador ayude

`-warn-about-allocs` advierte de las asignaciones que el código no muestra: inicialización de arrays, interpolación de strings, concatenación de strings, conversiones a interfaces, y locales movidas al heap porque su dirección escapa:

```bash
v -warn-about-allocs main.v
```

Lee la lista una vez antes de un release; cada advertencia nombra una línea y un tipo (`allocation (array initialization)`, `allocation (string interpolation)`), y muchas son inofensivas. Lo importante es ver las que están dentro de bucles.

`-profile file.txt` escribe un perfil por función después de que el programa se ejecute. Cada línea tiene el número de llamadas, el tiempo total, el promedio por llamada y el nombre de la función, ordenadas por nombre:

```bash
v -profile profile.txt main.v
```

Léelo por tiempo total, no por promedio: la función que consumió más tiempo en conjunto es la que vale trabajar. El perfilador no es thread-safe, así que trata los perfiles de programas concurrentes con sospecha. `-profile -` escribe a stdout, y `-profile-fns a,b` limita el informe a funciones seleccionadas y sus llamadas.

### Atributos que ayudan - con cuidado

Dos atributos vale la pena conocer:

```v
@[inline]
fn add(a int, b int) int {
	return a + b
}

@[direct_array_access]
fn third(arr []int) int {
	return arr[2]
}
```

`@[inline]` pide al compilador que incruste una función pequeña. `@[direct_array_access]` desactiva la comprobación de límites dentro de esa función, por eso solo debería contener código que se queda probadamente en rango. La bandera `-no-bounds-checking` del compilador hace lo mismo globalmente, y el texto de ayuda nota que el impacto de rendimiento de la comprobación de límites normalmente está por debajo del 3% - así que esto es un último recurso después de perfilar, no un primer movimiento.

### Hacer benchmarks con honestidad

- Calienta, luego mide: las primeras iteraciones pagan por cachés y configuración perezosa.
- Fija la entrada; un benchmark que cambia sus datos entre ejecuciones mide los datos.
- Mide el trabajo, no la preparación: inicia el cronómetro después de construir la entrada.
- Compara el mismo modo de compilación y la misma máquina.
- Conserva la aserción en el programa cronometrado.
- Si un cambio no se ve fuera del ruido, no ocurrió.

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| Cronometrar una compilación de depuración | Los números describen el binario equivocado | Compara compilaciones `-prod` |
| Una ejecución, un número | El ruido decide el "ganador" | Ejecuta varias veces, toma el mejor |
| Incluir la preparación en la región cronometrada | El parseo empequeñece el código bajo prueba | Inicia el cronómetro después de la preparación |
| Benchmark sin aserción | Respuestas rápidas y equivocadas | `assert` del resultado |
| `arr.len` usado como capacidad | Reasignaciones que no esperabas | Reserva con `[]T{cap: n}` |
| Optimizar antes de perfilar | Tiempo gastado en código frío | `-profile`, luego trabaja lo de arriba |
| `-prod` con TinyCC | `tcc is not allowed with -prod` | Usa gcc o clang |
| `@[direct_array_access]` en código inseguro | El acceso fuera de rango ya no se atrapa | Verifica tú mismo los índices |

## Referencia

| Elemento | Significado |
|---|---|
| `time.new_stopwatch()` | Inicia un temporizador |
| `sw.elapsed()` | Un `time.Duration` |
| `d.nanoseconds()` / `milliseconds()` | Accesores de duración |
| `strings.new_builder(cap)` | Buffer de string ampliable |
| `b.write_string(s)` / `b.str()` | Añadir / terminar |
| `[]T{cap: n}` | Array con capacidad reservada |
| `-prod` | Compilación de release |
| `-gc none` | Sin recolector de basura |
| `-profile file.txt` | Perfil por función |
| `-profile-fns a,b` | Limita el perfilado a funciones |
| `-warn-about-allocs` | Advierte donde el código asigna |
| `-no-bounds-checking` | Desactiva las comprobaciones de límites globalmente |
| `@[inline]` | Sugiere incrustar |
| `@[direct_array_access]` | Sin comprobaciones de límites en esa función |

## Ejercicios

1. Haz un benchmark de una búsqueda lineal en slice, luego del mismo trabajo con un map, y compara - ¿a qué tamaño de entrada gana el map?
2. Reescribe un bucle `s += part` con `strings.Builder` y confirma que el resultado es idéntico con un `assert`.
3. Ejecuta `v -profile out.txt` sobre un programa tuyo y nombra las tres funciones con mayor tiempo total.
