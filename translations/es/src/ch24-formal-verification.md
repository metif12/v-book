# Capítulo 24: Verificación Formal y V

## In this chapter

- [The Idea](ch24-01-the-idea.md)
- [Types and Exhaustiveness](ch24-02-types-and-exhaustiveness.md)
- [Guards and Invariants](ch24-03-guards-and-invariants.md)
- [Designing for Verification](ch24-04-designing-for-verification.md)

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
