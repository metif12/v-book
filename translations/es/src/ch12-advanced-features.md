# Capítulo 12: Características Avanzadas

La mayor parte de V es código ordinario: valores, funciones, flujo de control. Este capítulo trata de la capa por encima de eso - las partes del lenguaje que se ejecutan mientras el programa todavía se compila. Los atributos le dicen algo al compilador sobre una declaración, `$if` y `$for` deciden qué contendrá el programa, y la sobrecarga de operadores y la reflexión en tiempo de compilación permiten que un tipo se describa a sí mismo. Bien usados, eliminan duplicación y no cuestan nada en tiempo de ejecución.


## En este capítulo

- [Atributos](ch12-01-attributes.md)
- [Condiciones en tiempo de compilación](ch12-02-compile-time-conditions.md)
- [Bucles en tiempo de compilación](ch12-03-compile-time-loops.md)
- [Operator Overloading](ch12-04-operator-overloading.md)

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| `@[if debug]` sobre una función que devuelve un valor | Error de compilación: only functions that do NOT return values can have `@[if debug]` tags | Devuelve por un parámetro, o mueve `$if` al cuerpo |
| `$for x in some_array` | El cuerpo nunca se ejecuta en silencio - `$for` no es un bucle de tiempo de ejecución | Usa un `for` normal para arrays |
| `println('${u.$(field.name)}')` | Error de parseo: unexpected token `${`, expecting name | Léelo en una local: `value := u.$(field.name)` |
| Definir `>` o `!=` | Error de compilación: se generan automáticamente a partir de `==` y `<` | Define `==` y `<` en su lugar |
| Llamar una función `@[unsafe]` fuera de `unsafe` | Advertencia: must be called from an `unsafe` block | Envuelve la llamada en `unsafe { }` |
| `$if sizeof(int) == 1` | Error de compilación: cannot evaluate the condition at compile time | Usa un `if` en tiempo de ejecución, o `$compile_error` dentro de un `$if` soportado |

## Referencia

### Atributos

| Atributo | Efecto |
|---|---|
| `@[deprecated]` | Advierte donde se usa la declaración |
| `@[deprecated: 'reason']` | Lo mismo, con el motivo en la advertencia |
| `@[inline]` / `@[noinline]` | Pide al compilador de C que incruste (o no incruste) una función |
| `@[unsafe]` | Marca una función insegura; se advierte a los llamadores fuera de `unsafe` |
| `@[if flag]` | Compila la declaración solo cuando `flag` se cumple; las funciones no deben devolver nada |
| `@[direct_array_access]` | Confía en los índices de array del programador en la función, saltando la comprobación de límites |
| `@[heap]` | Asigna siempre el struct en el heap (consulta [Capítulo 4](ch04-ownership-and-memory.md)) |
| `@[packed]` | Empaqueta los campos del struct sin relleno (consulta [Capítulo 4](ch04-ownership-and-memory.md)) |

### Formas en tiempo de compilación

| Forma | Significado |
|---|---|
| `$if cond { } $else { }` | Compila solo la rama que coincide |
| `$if flag ? { }` | Rama según una bandera `-d` |
| `$if cond { a } $else { b }` | Lo mismo, como expresión |
| `$for field in T.fields` | Desenrolla sobre campos de struct |
| `$for e in T.values` | Desenrolla sobre valores de enum |
| `$for v in T.variants` | Desenrolla sobre variantes de tipo suma |
| `$for m in T.methods` | Desenrolla sobre métodos |
| `$for a in T.attributes` | Desenrolla sobre atributos de declaración |
| `$for part in 'a/b'.split('/')` | Desenrolla sobre un split de string en tiempo de compilación |
| `$d('name', default)` | Lee el valor de `-d name=value` |
| `$(field.name)` | Accede a un campo por su nombre reflejado |
| `$method(args)` | Llama un método por su nombre reflejado |
| `$embed_file(path)` | Incrusta un archivo en el ejecutable en tiempo de compilación |
| `$compile_error('msg')` / `$compile_warn('msg')` | Detiene / advierte la compilación |

### Condiciones de `$if`

| Condición | Verdadera cuando |
|---|---|
| `windows`, `linux`, `macos` | Se compila para ese SO |
| `x64` | Se compila para un objetivo de 64 bits |
| `debug` | Se compiló con `-g` |
| `test` | Lo compiló `v test` |
| `prealloc` | Se compiló con `-prealloc` |
| `autofree` | Se compiló con `-autofree` |
| `ownership` | Se compiló con `-ownership` |
| `gcboehm` | Se usa el recolector de Boehm |
| `vgc` | Se usa el recolector propio de V |
| `myflag ?` | Se compiló con `-d myflag` |

### Operadores que puedes sobrecargar

| Operador | Forma de método | Notas |
|---|---|---|
| `+ - * / %` | `fn (a T) + (b T) T` | La asignación compuesta se genera |
| `< ==` | `fn (a T) < (b T) bool` | Generan `> <= >=` y `!=` |
| `[]` | `fn (a T) [] (i int) E` | Lectura por índice |
| `[]=` | `fn (mut a T) []= (i int, v E)` | Escritura por índice |

## Ejercicios

1. Escribe un wrapper `@[deprecated: 'use area2']` alrededor de una función, llámalo, y lee la advertencia.
2. Escribe `fn sum[T](values []T) T` que solo compile para `T` numérico usando `$if T is int { ... } $else $if T is f64 { ... }`.
3. Añade un método `validate` que use `$for field in Config.fields` para rechazar strings vacíos, y un atributo `@[json: 'name']` en un campo que el bucle imprima.

## Siguiente

[Capítulo 13: Verificación Formal y V](ch13-formal-verification.md)
