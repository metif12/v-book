# Capítulo 11: Características Funcionales

V no es un lenguaje funcional, pero toma prestadas las partes que hacen el código más corto: las funciones son valores, se pueden pasar a otras funciones, y pueden llevar variables del ámbito donde se escribieron.

## En este capítulo

- [Funciones como valores](ch11-01-functions-as-values.md)
- [Closures](ch11-02-closures.md)
- [Métodos de arrays y ordenamiento](ch11-03-array-methods-and-sorting.md)
- [Tipos de función](ch11-04-function-types.md)
- [Funciones y Closures](ch11-05-by-example-functions-and-closures.md)

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| Usar una variable externa sin listarla | Error de compilación: must be explicitly listed as inherited variable | Escribe `fn [x] () { ... }` |
| Esperar que una captura escriba de vuelta | La variable externa no cambia | Devuelve el valor, o captura un contenedor compartido |
| Llamar `nums.reduce(...)` | Función desconocida | Usa un bucle |
| El comparador recibe `int` en lugar de `&int` | Incompatibilidad de tipos | Usa `fn (a &int, b &int) int` |

## Referencia

| Forma | Significado |
|---|---|
| `fn (int) int` | Un tipo función |
| `fn (x int) int { ... }` | Una función anónima |
| `fn [x, mut y] () { ... }` | Una closure con capturas |
| `arr.map(fn (x T) U { ... })` | Transforma cada elemento |
| `arr.filter(fn (x T) bool { ... })` | Conserva los elementos que coinciden |
| `arr.any(...)` / `arr.all(...)` | ¿Coincide uno / coinciden todos? |
| `arr.sort_with_compare(fn (a &T, b &T) int)` | Orden personalizado |

## Ejercicios

1. Escribe `fn apply_all(xs []int, f fn (int) int) []int` que aplique `f` sobre el array.
2. Construye una closure contador y explica por qué la variable externa no cambia.
3. Ordena un array de strings por longitud con `sort_with_compare`.

## Siguiente

[Capítulo 12: Características Avanzadas](ch12-advanced-features.md)
