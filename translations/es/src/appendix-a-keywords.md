# Apéndice A: Palabras Clave

Estas 48 palabras están reservadas por el compilador de V - no puedes usarlas como nombres de variable, función o tipo. Todo lo demás, incluidas palabras como `string` y `map`, es un identificador ordinario o el nombre de un tipo integrado.

| Palabra clave | Significado |
|---|---|
| `as` | Alias de importación: `import os as system` |
| `asm` | Ensamblador en línea |
| `assert` | Comprueba una condición en tiempo de ejecución |
| `atomic` | Declara una variable atómica para acceso concurrente |
| `break` | Sale de un bucle o `match` |
| `const` | Constante en tiempo de compilación |
| `continue` | Salta a la siguiente iteración del bucle |
| `defer` | Se ejecuta cuando la función retorna |
| `dump` | Imprime una expresión junto con su valor (depuración) |
| `else` | Rama alternativa |
| `enum` | Declaración de enumeración |
| `false` | Booleano falso |
| `fn` | Declaración de función o método |
| `for` | Bucle |
| `global` | La sección de campos `__global` / acceso global |
| `go` | Inicia una función en una nueva goroutine |
| `goto` | Salta a una etiqueta |
| `if` | Condicional |
| `import` | Trae un módulo al archivo |
| `in` | Prueba de pertenencia |
| `interface` | Declaración de interfaz |
| `is` | Comprobación de tipo: `x is Type` |
| `isreftype` | Comprobación `$isreftype(...)` en tiempo de compilación |
| `likely` | Pista de rama: normalmente verdadera |
| `lock` | Bloquea un objeto `shared` para escritura |
| `match` | Pattern matching |
| `module` | Declaración de módulo |
| `mut` | Permite mutación |
| `nil` | El puntero null |
| `none` | El valor option ausente |
| `offsetof` | `__offsetof(Struct, field)` en tiempo de compilación |
| `or` | Maneja un fallo de option o result |
| `pub` | Exporta desde el módulo |
| `return` | Sale de la función, opcionalmente con un valor |
| `rlock` | Bloquea un objeto `shared` para lectura |
| `select` | Espera a varias operaciones de canal |
| `shared` | Datos compartidos entre goroutines |
| `sizeof` | Tamaño de un tipo en bytes |
| `spawn` | Inicia trabajo concurrente (forma antigua; `go` es la actual) |
| `static` | Variable estática - solo en código traducido o `unsafe` |
| `struct` | Declaración de struct |
| `true` | Booleano verdadero |
| `type` | Declaración o alias de tipo |
| `typeof` | `typeof(x)` - el tipo de un valor en tiempo de compilación |
| `union` | Declaración de unión |
| `unlikely` | Pista de rama: raramente verdadera |
| `unsafe` | Renuncia a las comprobaciones de seguridad |
| `volatile` | Memoria que el hardware u otro código puede cambiar |

## Grupos que vale la pena conocer

- **Mutabilidad y visibilidad:** `mut`, `pub`, `const`.
- **Flujo de control:** `if`, `else`, `for`, `match`, `break`, `continue`, `return`, `goto`, `defer`.
- **Concurrencia:** `go`, `spawn`, `shared`, `atomic`, `lock`, `rlock`, `select`.
- **Tipos:** `struct`, `enum`, `union`, `interface`, `type`, `fn`, `module`, `import`, `pub`.
- **Escapatorias de bajo nivel:** `unsafe`, `asm`, `volatile`, `static`, `global`.
- **Tiempo de compilación:** `sizeof`, `typeof`, `offsetof`, `isreftype`, `likely`, `unlikely`.

## No son palabras clave: las formas `$`

Las construcciones de comptime empiezan con `$` y no son palabras reservadas: `$if`, `$else`, `$for`, `$d`, `$embed_file`, `$env`, `$tmpl`, `$isreftype`, `$offsetof`. Están documentadas en [Capítulo 12: Características Avanzadas](ch12-advanced-features.md).

## Siguiente

[Apéndice B: Operadores](appendix-b-operators.md)
