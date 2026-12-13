# Sistema de Módulos

Un programa V es un conjunto de módulos. Un módulo es un directorio de archivos `.v` que comparten un espacio de nombres: cada declaración de ese directorio ve a todas las demás, sin importar en qué archivo viva. Las importaciones conectan módulos, y el nombre del módulo es lo que escribes antes del punto.

Ese diseño es por lo que un proyecto V sigue siendo legible mientras crece. Divides el código en carpetas por responsabilidad, cada carpeta obtiene un espacio de nombres, y un archivo solo puede alcanzar otra carpeta mediante un `import` explícito.

## Lo básico

### Un programa es un módulo

Cada archivo `.v` pertenece a un módulo. El punto de entrada es `fn main()` en el módulo `main`, y un archivo sin declaración de módulo forma parte de `main`:

```v
fn main() {
    println('hello from module main')
}
```
```output
hello from module main
```

Escribir la declaración también está permitido, y es útil cuando un archivo no es obviamente el punto de entrada:

```v
module main

fn main() {
    println('explicit module main')
}
```
```output
explicit module main
```

### Importar un módulo

`import` trae otro módulo al archivo. Luego llamas sus declaraciones públicas a través del nombre del módulo:

```v
import math

fn main() {
    println(math.sqrt(16))
    println(math.max(2, 7))
}
```
```output
4.0
7
```

Una importación es por archivo, no por proyecto. Otro archivo del mismo módulo tiene que escribir su propio `import` si también quiere usar `math`.

### Tu propio módulo

Un módulo es solo un directorio junto a tu código:

```
my_project/
├── v.mod
├── main.v
└── calc/
    ├── calc.v
    └── extra.v
```

`calc/calc.v` declara el módulo y marca con `pub` lo que el exterior puede usar:

```v ignore
module calc

pub const version = '1.0'

pub fn add(a int, b int) int {
    return a + b
}

fn secret() int {
    return 42
}
```

`calc/extra.v` es un segundo archivo del mismo módulo. Comparte el espacio de nombres, así que llama `add` y `secret` sin importar nada:

```v ignore
module calc

pub fn double(x int) int {
    return add(x, x)
}

pub fn answer() int {
    return secret()
}
```

`main.v` importa el directorio por su nombre de módulo:

```v ignore
import calc

fn main() {
    println(calc.add(2, 3))
    println(calc.double(4))
    println(calc.answer())
    println(calc.version)
}
```

### Ejecutar un proyecto

Hay dos comandos distintos, y la diferencia importa:

```bash
v run .          # compile every .v file in the main module directory
v run main.v     # compile just this file
```

`v run .` es el comando del proyecto. Si `main.v` llama a un helper que vive en `util.v`, solo `v run .` lo ve; `v run main.v` informa `unknown function: helper`. Usa `v run .` mientras desarrollas un programa de varios archivos.

### Importaciones selectivas y alias

Una importación completa no es la única forma. Las llaves traen nombres específicos al ámbito, y `as` renombra el módulo:

```v
import math as m

fn main() {
    println(m.abs(-3))
}
```
```output
3
```

```v
import math { max, min }

fn main() {
    println(max(2, 7))
    println(min(2, 7))
}
```
```output
7
2
```

Una importación selectiva sigue siendo una importación de módulo - el compilador comprueba que cada nombre que listas exista y sea público.

### Submódulos

Un directorio dentro de un directorio de módulo es un submódulo. Su nombre de módulo es el nombre de su propio directorio, y la ruta de importación los une con un punto:

```
shapes/
├── shapes.v          module shapes
└── circle/
    └── circle.v      module circle
```

```v ignore
// shapes/circle/circle.v
module circle

import math

pub fn area(r f64) f64 {
    return math.pi * r * r
}

pub fn name() string {
    return 'circle'
}
```

```v ignore
// main.v
import shapes.circle

fn main() {
    println(circle.area(2))
    println(circle.name())
}
```

La ruta de importación es `shapes.circle`, pero el nombre que llamas es el último segmento: `circle.area`, no `shapes.circle.area`.

### v.mod

`v.mod` marca la raíz de un proyecto y lo describe:

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

Una compilación simple no lo requiere - `v run .` compila una carpeta sin él - pero VPM, `v link` y la resolución de dependencias lo leen, así que todo proyecto que vaya a compartirse o instalarse debería tenerlo. La lista `dependencies` es lo que instala `v install` sin argumentos.

### Inicialización de módulos

Un módulo puede declarar `fn init()`. Se ejecuta una vez cuando se importa el módulo, antes de `main`:

```v ignore
// db/db.v
module db

fn init() {
    println('db ready')
}

pub fn connect() string {
    return 'connected'
}
```

Mantén `init` pequeño. Se ejecuta como efecto secundario de una importación, lo que lo hace un mal lugar para trabajo que el llamador podría no esperar.

## Profundizando

- **Un espacio de nombres por módulo.** Todos los archivos de un directorio lo comparten. El orden de los archivos no importa, y un helper privado en `calc.v` se puede llamar desde `extra.v`.
- **El nombre del módulo debe coincidir con el nombre del directorio.** Un directorio `calc` cuyo archivo dice `module maths` falla con `bad module definition: main.v imports module "calc" but calc/calc.v is defined as module 'maths'`.
- **La ruta de búsqueda** es la carpeta del proyecto, `vlib` (la biblioteca estándar), y las carpetas globales de módulos (VMODULES). Por eso `import math` encuentra la biblioteca estándar mientras `import calc` encuentra tu carpeta.
- **Constantes de ubicación en tiempo de compilación.** `@MOD` es el nombre del módulo actual y `@FILE` la ruta del archivo actual:

  ```v
  fn main() {
      println(@MOD)
  }
  ```
```output
main
```

  En un módulo de biblioteca `@MOD` imprime el nombre de ese módulo; en un programa imprime `main`.
- **La documentación sigue la visibilidad.** `v doc calc` imprime la API pública del módulo - constantes, funciones, tipos y métodos que son `pub` - lo que lo hace una forma rápida de revisar qué expone realmente un módulo.
- **No reutilices un nombre de la biblioteca estándar.** Un módulo local llamado `math` choca con `vlib/math` a nivel de C (`conflicting types for 'math__abs'`). Elige un nombre específico del proyecto.

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| `module maths` en un directorio llamado `calc` | `bad module definition: main.v imports module "calc" but calc/calc.v is defined as module 'maths'` | Haz que el nombre del módulo sea igual al del directorio |
| `v run main.v` mientras un helper vive en `util.v` | `unknown function: helper` | Usa `v run .` |
| Importar un módulo y nunca usarlo | Advertencia: `module 'os' is imported but never used` | Quita la importación, o escribe `import os as _` |
| Nombrar un módulo como uno de la biblioteca estándar | Un conflicto de tipos a nivel de C en tiempo de compilación | Elige un nombre de módulo único |
| Llamar `shapes.circle.area()` para `import shapes.circle` | `unknown function` en `shapes` | Llama `circle.area()` |
| Olvidar `pub` en la función que importas | `function ... is private` | Marca la declaración `pub` |

## Referencia

| Forma | Significado |
|---|---|
| `module name` | Declara el módulo de este archivo (opcional para `main`) |
| `import m` | Importa el módulo `m`, llámalo como `m.fn()` |
| `import m { a, b }` | Importa el módulo `m`, trae `a` y `b` al ámbito |
| `import m as x` | Importa el módulo `m`, llámalo como `x.fn()` |
| `import parent.child` | Importa un submódulo, llámalo como `child.fn()` |
| `pub fn f()` | Exporta una función a otros módulos |
| `pub const c = 1` | Exporta una constante |
| `pub struct S {}` | Exporta un tipo |
| `fn init()` | Se ejecuta una vez cuando se importa el módulo |
| `@MOD` / `@FILE` | Nombre del módulo actual / ruta del archivo |
| `v run .` | Compila y ejecuta el módulo principal en el directorio actual |
| `v run file.v` | Compila y ejecuta un archivo |
| `v doc m` | Imprime la API pública del módulo `m` |

## Ejercicios

1. Crea un módulo `greet` con `pub fn hello(name string) string`, impórtalo desde `main.v`, y ejecuta el proyecto con `v run .`.
2. Divide un programa en dos archivos del mismo módulo: un helper privado en `util.v` usado por `main.v`. Confirma que `v run main.v` falla y `v run .` tiene éxito.
3. Añade un submódulo `shapes/circle` e impórtalo como `shapes.circle`. Explica por qué la llamada es `circle.area(2)` y no `shapes.circle.area(2)`.

## Siguiente

[Visibilidad](ch07-02-visibility.md)
