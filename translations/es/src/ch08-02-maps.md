# Maps

Un map es una colección de pares clave/valor: cada clave aparece una vez, y buscar una clave es rápido sin importar cuántas entradas tenga el map. El tipo es `map[K]V`, donde `K` es el tipo de clave y `V` el tipo de valor.

Los maps son la herramienta correcta cuando cuentas cosas, agrupas cosas, o recuerdas algo bajo un nombre. Su orden de iteración es un detalle sobre el que no debes construir, y ese único hecho causa más bugs que todo lo demás sobre ellos junto.

## Lo básico

```v
fn main() {
    mut ages := map[string]int{}
    ages['Ada'] = 36
    ages['Grace'] = 45
    println(ages['Ada'])
    println(ages.len)
    println(ages['Nobody'])
}
```
```output
36
2
0
```

La primera línea crea un map vacío. La asignación inserta o reemplaza, `.len` cuenta entradas, y leer una clave que nunca se asignó devuelve el valor cero de `V` - aquí `0`. Ese último comportamiento es deliberado: permite escribir un contador como `m[k]++` sin comprobar antes.

Un literal llena un map en una expresión:

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    println(prices['book'])
    println(prices.len)
}
```
```output
12
2
```

### ¿Existía la clave?

El valor cero hace indistinguible una clave ausente de un cero guardado. Cuando eso importa, prueba pertenencia con `in`, o lee con `or`:

```v
fn main() {
    ages := {
        'Ada': 36
    }
    println('Ada' in ages)
    println('Alan' in ages)
    println(ages['Alan'] or { -1 })
    println(ages['Ada']!)
}
```
```output
true
false
-1
36
```

`ages['Alan']!` entraría en pánico - `V panic: map key does not exist` - porque `!` afirma que la clave está presente. Usa `or` cuando la ausencia es normal, y `!` solo cuando la ausencia es un bug del que quieres enterarte.

### Escribir

Escribir necesita `mut`. Asignar a una clave existente reemplaza su valor:

```v
fn main() {
    mut capitals := map[string]string{}
    capitals['france'] = 'paris'
    capitals['france'] = 'PARIS'
    println(capitals['france'])

    mut counts := map[string]int{}
    counts['a']++
    counts['a']++
    println(counts['a'])
}
```
```output
PARIS
2
```

### Iterar

Una iteración de map produce una clave y un valor. Debes declarar ambos - usa `_` para el que no necesitas:

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    mut total := 0
    for _, price in prices {
        total += price
    }
    println(total)
}
```
```output
14
```

`for v in m` es un error de compilación: `declare a key and a value variable when ranging a map`.

**No dependas del orden de iteración.** La documentación de V describe actualmente el orden de inserción, pero esa garantía puede cambiar explícitamente, así que nunca construyas lógica sobre qué clave va primero. Cuando la salida deba ser estable, recoge las claves y ordénalas:

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    mut keys := prices.keys()
    keys.sort()
    for key in keys {
        println('${key}: ${prices[key]}')
    }
}
```
```output
book: 12
pencil: 2
```

### Eliminar y limpiar

```v
fn main() {
    mut cache := map[string]int{}
    for i in 0 .. 4 {
        cache['k${i}'] = i
    }
    assert cache.len == 4
    cache.delete('k1')
    assert cache.len == 3
    assert 'k1' !in cache
    cache.clear()
    assert cache.len == 0
}
```

## Valores de cualquier tipo

Un valor de map puede ser a su vez una colección, que es como normalmente se escriben la agrupación y el conteo:

```v
fn main() {
    mut words := map[string][]int{}
    words['a'] << 1
    words['a'] << 2
    println(words['a'])
    println(words.len)
}
```
```output
[1, 2]
1
```

`words['a']` sobre una clave ausente se lee como un array vacío, y `<<` luego lo llena - la entrada se crea con la escritura. Los maps anidados se comportan igual para escrituras:

```v
fn main() {
    mut m := map[string]map[string]int{}
    m['a']['b'] = 1
    println(m['a']['b'])
    println(m.len)
}
```
```output
1
1
```

Una lectura de una clave anidada ausente sigue devolviendo el valor cero, así que `m['missing']['x']` es `0`; solo una escritura crea el map interno.

## Los maps son referencias

Una variable de map apunta a datos compartidos, y V 0.5.3 no te deja copiar esa referencia por asignación:

```v ignore
fn main() {
    m := {
        'a': 1
    }
    n := m // error: cannot copy map: call `move` or `clone` method (or use a reference)
}
```

Usa `.clone()` para una copia independiente, o pasa el map a una función:

```v
fn add(mut m map[string]int) {
    m['x'] = 1
}

fn main() {
    mut m := map[string]int{}
    add(mut m)
    println(m.len)
    mut c := m.clone()
    c['y'] = 2
    println(m.len)
    println(c.len)
}
```
```output
1
1
2
```

Un map guardado en un struct se comparte con quien lea el campo:

```v
struct Registry {
mut:
    counts map[string]int
}

fn (mut r Registry) add(word string) {
    r.counts[word]++
}

fn main() {
    mut r := Registry{}
    r.add('the')
    r.add('the')
    r.add('cat')
    println(r.counts['the'])
    println(r.counts.len)
}
```
```output
2
2
```

## Claves

Los tipos de clave soportados incluyen strings, enteros, booleanos, runes, enums y flotantes:

```v
enum Color {
    red
    green
}

fn main() {
    mut by_color := map[Color]int{}
    by_color[.red] = 1
    println(by_color[.red])

    mut by_rune := map[rune]int{}
    by_rune[`a`] = 2
    println(by_rune[`a`])

    mut by_bool := map[bool]string{}
    by_bool[true] = 'yes'
    println(by_bool[true])

    mut by_float := map[f64]int{}
    by_float[1.5] = 3
    println(by_float[1.5])
}
```
```output
1
2
yes
3
```

Un struct no es un tipo de clave soportado: `map key type 'Key' not supported`. Los arrays se aceptan como claves en 0.5.3, pero se hashean por identidad y no por contenido - guardar bajo `[1, 2]` y buscar un literal `[1, 2]` nuevo no encuentra la entrada. Usa mejor una clave string, entera o enum.

## Profundizando

- **El orden es un detalle del que no debes depender.** Hoy sigue la inserción, pero la documentación permite que cambie; trata cualquier orden como un accidente.
- **`keys()` y `values()` siguen el orden de iteración del map**, del que no debes fiarte; ordénalos antes de usarlos para salida.
- **La igualdad compara contenido.** `m == n` es verdadero cuando ambos maps tienen las mismas claves y valores, incluidos valores anidados:

  ```v
  fn main() {
      a := {
          'x': 1
      }
      b := {
          'x': 1
      }
      c := {
          'x': 2
      }
      println(a == b)
      println(a == c)
  }
  ```
```output
true
false
```

- **Eliminar o insertar mientras iteras** es fácil de hacer mal. Recoge las claves primero, luego elimina o actualiza.
- **`for k, mut v in m` edita los valores en el sitio**, lo que viene bien para normalizar un map:

  ```v
  fn main() {
      mut m := {
          'a': 1
      }
      for _, mut v in m {
          v += 10
      }
      println(m['a'])
  }
  ```
```output
11
```

- **Una búsqueda en map es una búsqueda hash.** El costo promedio no crece con el número de entradas, por eso los maps superan a escanear un array para pertenencia.

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| `for v in m` | `declare a key and a value variable when ranging a map` | `for k, v in m` o `for _, v in m` |
| `n := m` | `cannot copy map: call move or clone method` | `m.clone()`, o pásalo a una función |
| Depender del orden de iteración del map | La documentación permite que el orden cambie | Ordena las claves primero |
| Tratar una clave ausente como error | Obtienes el valor cero, o un pánico con `!` | Usa `in` u `or` |
| `m['missing']!` | `V panic: map key does not exist` | Usa `or { ... }` |
| Struct como clave | `map key type 'Key' not supported` | Usa un string o un enum |
| Array como clave y esperar igualdad por contenido | La búsqueda es por identidad; un literal nuevo no encuentra | Usa una clave string |
| Escribir en un map sin `mut` | `` `m` is immutable, declare it with `mut` to make it mutable `` | `mut m := ...` |

## Referencia

| Forma | Significado |
|---|---|
| `map[K]V{}` | Map vacío |
| `{'a': 1, 'b': 2}` | Literal (tipo inferido) |
| `m[k]` | Leer, valor cero si falta |
| `m[k] = v` | Insertar o reemplazar (necesita `mut`) |
| `m[k]++` | Incrementar, empezando desde cero |
| `k in m`, `k !in m` | Pertenencia |
| `m[k] or { default }` | Leer con valor de reserva |
| `m[k]!` | Leer, pánico si falta |
| `m.len` | Número de entradas |
| `m.delete(k)`, `m.clear()` | Eliminar una / todas |
| `m.keys()`, `m.values()` | Claves / valores (no dependas del orden) |
| `m.clone()` | Copia independiente |
| `m == n` | Igualdad por contenido |
| `for k, v in m`, `for k, mut v in m` | Iterar (no dependas del orden) |

## Ejercicios

1. Escribe `fn invert(m map[string]int) map[int]string`.
2. Escribe una función que informe la palabra más común en un slice de strings.
3. Predice qué hace `map[[]int]bool` cuando guardas bajo un array y buscas un literal igual, luego verifícalo y explica el resultado.

## Siguiente

[Strings](ch08-03-strings.md)
