# Arrays

Los arrays son la colección caballo de batalla de V. Un array es una secuencia contigua y ampliable de valores de un tipo, escrita `[]T` - y es el tipo que usarás para casi toda lista en un programa. Esta página cubre el array dinámico, el array de tamaño fijo, los slices, y los métodos que los hacen agradables de usar.

## Lo básico

Un literal de array lista sus elementos entre corchetes. `<<` añade, `.len` cuenta, y `[i]` lee un elemento:

```v
fn main() {
    mut names := []string{}
    names << 'Ada'
    names << 'Grace'
    println(names)
    println(names.len)
    println(names[0])
}
```
```output
['Ada', 'Grace']
2
Ada
```

El tipo siempre se puede escribir: `[]int`, `[]string`, `[][]f64` (un array de arrays). El tipo de elemento se infiere del literal o de los valores que añades.

### Crear con un tamaño

`[]T{len: n}` crea `n` valores cero, `init:` los rellena, y `cap:` reserva espacio sin cambiar la longitud:

```v
fn main() {
    zeros := []int{len: 3}
    sevens := []int{len: 3, init: 7}
    roomy := []int{cap: 10}
    println(zeros)
    println(sevens)
    println(roomy.len)
    println(roomy.cap)
}
```
```output
[0, 0, 0]
[7, 7, 7]
0
10
```

### Comprobación de límites

El indexado se comprueba. Leer o escribir más allá del final entra en pánico en lugar de tocar lo que haya en memoria:

```v ignore
fn main() {
    a := [1, 2, 3]
    println(a[3]) // V panic: array.get: index out of range (i,a.len):3, 3
}
```

Ese pánico es el punto: un índice fuera de rango es un bug ruidoso, no uno silencioso.

### Iterar

`for v in a` produce valores, `for i, v in a` produce también el índice, y `for mut v in a` produce una referencia mutable a cada elemento:

```v
fn main() {
    mut nums := [10, 20, 30]
    for n in nums {
        println(n)
    }
    for i, n in nums {
        println('${i}: ${n}')
    }
    for mut n in nums {
        n *= 2
    }
    println(nums)
}
```
```output
10
20
30
0: 10
1: 20
2: 30
[20, 40, 60]
```

## Slices

Un slice es una vista sobre los elementos de un array, escrita con un rango:

```v
fn main() {
    data := [1, 2, 3, 4, 5]
    println(data[1..4])
    println(data[..2])
    println(data[3..])
    println(data[..])
}
```
```output
[2, 3, 4]
[1, 2]
[4, 5]
[1, 2, 3, 4, 5]
```

El inicio es inclusivo y el final exclusivo, así que `data[1..4]` contiene los elementos 1, 2 y 3. `a[n]` descarta los primeros `n` y `..n` se detiene en `n`.

### Índices negativos y la puerta `#`

El indexado simple rechaza números negativos (`error: negative index -1`). Un `#` entre el array y el corchete habilita la forma desde el final:

```v
fn main() {
    a := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]
    println(a#[-1])
    println(a#[-3..])
    println(a#[..-3])
    println(a#[20..30])
}
```
```output
9
[7, 8, 9]
[0, 1, 2, 3, 4, 5, 6]
[]
```

`a#[-1]` es el último elemento, `a#[-3..]` son los últimos tres, y `a#[..-3]` descarta los últimos tres. En un slice la forma `#` también recorta: `a#[20..30]` sobre un array de 10 elementos es un array vacío, no un pánico.

### Los slices comparten memoria

Un slice apunta al buffer del padre. Escribir a través de él escribe en el padre:

```v
fn main() {
    mut a := [1, 2, 3, 4, 5]
    mut s := unsafe { a[1..4] }
    s[0] = 99
    println(a)
    s << 6
    println(a)
    println(s)
}
```
```output
[1, 99, 3, 4, 5]
[1, 99, 3, 4, 5]
[99, 3, 4, 6]
```

`s[0] = 99` cambió `a[1]`. Añadir es distinto: `s << 6` hace crecer el slice, lo que clona primero el almacén de respaldo, así que `a` queda intacto. El bloque `unsafe` está solo para mantener el ejemplo callado - V imprime un aviso cuando se toma un slice de un array mutable (o hacia una variable mutable), porque un append posterior clonará. Usa `.clone()` cuando quieras una copia independiente desde el principio:

```v
fn main() {
    a := [1, 2, 3]
    b := a.clone()
    println(b)
}
```
```output
[1, 2, 3]
```

## Arrays de tamaño fijo

`[N]T` es un array cuya longitud forma parte de su tipo. No crece, y es un valor: asignarlo copia todo el contenido.

```v
fn main() {
    mut f := [3]int{init: 1}
    mut g := f
    g[0] = 9
    println(f)
    println(g)
}
```
```output
[1, 1, 1]
[9, 1, 1]
```

`f` se quedó en `[1, 1, 1]` mientras `g` pasó a `[9, 1, 1]`. Usa un array fijo para un buffer cuyo tamaño forma parte de la especificación - una cabecera de 4 bytes, un triple de color - y `[]T` para todo lo que crece.

Dos detalles son fáciles de tropezar: un array fijo se inicializa con `{}` o `{init: value}`, no con una lista (`[3]int{1, 2, 3}` es un error: `array initializer elements must use square brackets`), y hacer un slice de uno da un array dinámico normal: `f[1..]` es un `[]int`.

## Métodos que vale la pena memorizar

Los métodos de array cubren la mayor parte de lo que un programa hace con una lista:

```v
fn main() {
    mut nums := [5, 3, 9, 1]
    nums.sort()
    println(nums)
    nums.sort(a > b)
    println(nums)
    println(nums.index(9))
    println(nums.index(42))
    println(nums.contains(3))
    println(nums.filter(it % 2 == 0))
    println(nums.map(it * 2))
    println(nums.any(it == 3))
    println(nums.all(it > 0))
    println(nums.count(it > 3))
    println(['a', 'b'].join('-'))
}
```
```output
[1, 3, 5, 9]
[9, 5, 3, 1]
0
-1
true
[]
[18, 10, 6, 2]
true
true
2
a-b
```

`it` es el elemento actual en `filter`, `map`, `any`, `all` y `count`. `sort()` ordena ascendente y `sort(a > b)` descendente. `index` devuelve `-1` cuando el valor falta.

Insertar y eliminar desplazan los elementos:

```v
fn main() {
    mut a := [3, 1, 2]
    a.insert(1, 9)
    a.prepend(0)
    println(a)
    println(a.pop())
    a.pop_left()
    a.delete(0)
    println(a)
}
```
```output
[0, 3, 9, 1, 2]
2
[9, 1]
```

`pop` elimina el último elemento, `pop_left` el primero, `delete(i)` el elemento en `i`. `reverse()` devuelve una copia invertida y `reverse_in_place()` invierte el array mismo.

## El módulo arrays

El módulo `arrays` de la biblioteca estándar guarda los algoritmos que no pertenecen a todo array: búsqueda, plegado, troceado, operaciones de conjuntos.

```v
import arrays

fn main() {
    println(arrays.sum([1, 2, 3])!)
    println(arrays.max([3, 1, 2])!)
    println(arrays.binary_search([1, 3, 5, 7], 5)!)
}
```
```output
6
3
2
```

Las funciones que pueden fallar devuelven un resultado, así que se desenvuelven con `!`; la lista completa está en `v doc arrays`.

## Profundizando

- **Una variable de array es una cabecera, no los datos.** Guarda un puntero, una longitud y una capacidad. `mut b := a` copia la cabecera, así que `b[0] = 99` también se ve a través de `a`. `.clone()` copia el buffer.
- **Las comprobaciones de propiedad de V frenan el aliasing inseguro.** Copiar un array de una variable inmutable a una `mut` se rechaza: `` `c` aliases mutable data from an immutable value, clone it first (or use `unsafe`) ``.
- **La capacidad crece geométricamente.** Añadir duplica la capacidad cuando el array está lleno (2, 4, 8, 16...), por eso `<<` es barato en promedio:

  ```v
  fn main() {
      mut a := []int{}
      for i in 0 .. 5 {
          a << i
      }
      println(a.len)
      println(a.cap)
  }
  ```
```output
5
8
```

- **Añadir un array añade sus elementos.** `a << b` donde ambos son `[]int` extiende `a` con todo `b`, y `[0, ...a, 5]` esparce un array dentro de un literal:

  ```v
  fn main() {
      mut a := [1, 2]
      b := [3, 4]
      a << b
      println(a)
      println([0, ...a, 5])
  }
  ```
```output
[1, 2, 3, 4]
[0, 1, 2, 3, 4, 5]
```

- **`join` es para strings.** `['a', 'b'].join('-')` funciona porque el tipo de elemento es `string`; `[1, 2].join('-')` es `unknown function: join`. Convierte primero con `.map(it.str())`.

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| Leer `a[a.len]` | `V panic: array.get: index out of range` | Indexa solo `0 .. a.len - 1` |
| `a[-1]` | `error: negative index -1` | Usa `a#[-1]` |
| `[1, 2].join('-')` | `unknown function: join` | Convierte a strings primero |
| Añadir a un array inmutable | `a` is immutable, declare it with `mut` | `mut a := ...` |
| Esperar que `b := a` copie | Ambos nombres comparten el buffer | Usa `a.clone()` |
| Añadir a un slice y esperar que el padre crezca | El slice clona su buffer | Conserva el padre, o usa el resultado del slice |
| `[3]int{1, 2, 3}` | `array initializer elements must use square brackets` | `[3]int{}` y luego asignar, o `{init: 7}` |

## Referencia

| Forma | Significado |
|---|---|
| `[]T{}` / `[]T{len: n}` / `[]T{len: n, init: v}` / `[]T{cap: n}` | Crea un array dinámico |
| `[N]T{}` / `[N]T{init: v}` | Crea un array fijo |
| `a << v` | Añade un elemento (o todos los elementos de un array) |
| `a[i]`, `a[i] = v` | Índice comprobado |
| `a#[-1]` | Índice desde el final |
| `a[1..3]`, `a[..3]`, `a[1..]`, `a[..]` | Slice |
| `a#[..-3]`, `a#[-3..]` | Slice desde el final (recortado) |
| `a.len`, `a.cap` | Longitud y capacidad |
| `a.clone()` | Copia independiente |
| `for v in a`, `for i, v in a`, `for mut v in a` | Iterar |
| `a.sort()`, `a.sort(a > b)` | Ordenar ascendente / con un comparador |
| `a.filter(it > 0)`, `a.map(it * 2)`, `a.any(...)`, `a.all(...)`, `a.count(...)` | Helpers funcionales |
| `a.contains(v)`, `a.index(v)` | Buscar (`index` es `-1` si falta) |
| `a.insert(i, v)`, `a.delete(i)`, `a.prepend(v)`, `a.pop()`, `a.pop_left()` | Modificar por posición |

## Ejercicios

1. Escribe una función que devuelva el elemento más grande de `[]int` sin usar `sort`.
2. Construye una matriz `[][]int` y escribe una función que la transponga.
3. Usando solo `filter` y `map`, convierte `[1, 2, 3, 4, 5]` en `[4, 8]`.

## Siguiente

[Maps](ch08-02-maps.md)
