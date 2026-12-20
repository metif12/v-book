# Capítulo 13: Verificación Formal y V

## En este capítulo

- [La idea](ch13-01-the-idea.md)
- [Tipos y exhaustividad](ch13-02-types-and-exhaustiveness.md)
- [Guardas e invariantes](ch13-03-guards-and-invariants.md)
- [Diseñar para verificación](ch13-04-designing-for-verification.md)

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

[Capítulo 14: Concurrencia](ch14-concurrency.md)
