# Capítulo 3: Conceptos Comunes

Este es el núcleo del lenguaje: los conceptos que usa todo programa V. Cada sección es una página completa, así que puedes leer el capítulo en orden o saltar a un tema.

## Lo que aprenderás

- [Variables y Mutabilidad](ch03-01-variables.md) - `:=`, `mut`, reglas de sombreado, constantes.
- [Tipos de Datos](ch03-02-data-types.md) - enteros, flotantes, booleanos, strings, runes, conversiones.
- [Funciones](ch03-03-functions.md) - parámetros, valores de retorno, variádicas, funciones como valores.
- [Comentarios](ch03-04-comments.md) - comentarios de línea y de bloque.
- [Flujo de Control](ch03-05-control-flow.md) - `if`, `for`, `match`.
- [Variables y Tipos](ch03-06-by-example-variables-and-types.md)
- [Flujo de Control](ch03-07-by-example-flow-of-control.md)

## Una probada

Todo este capítulo aparece en un programa corto: una función, un bucle, una condición e interpolación de strings.

```v
fn classify(n int) string {
    if n < 0 {
        return 'negative'
    }
    if n == 0 {
        return 'zero'
    }
    return 'positive'
}

fn main() {
    for n in [-1, 0, 1] {
        println('${n}: ${classify(n)}')
    }
}
```
```output
-1: negative
0: zero
1: positive
```

## Cómo leer este capítulo

- **Nuevo en V:** lee las páginas en orden. Detente antes de una sección *Profundizando* si se siente pesada y vuelve luego.
- **Buscando algo:** cada página termina con tablas de referencia y una tabla de errores - salta directo a ellas.
- **Avanzado:** las secciones *Profundizando* cubren el comportamiento del compilador, casos límite y rendimiento.

## Resumen

Después de este capítulo puedes leer y escribir programas V pequeños. El siguiente capítulo explica qué ocurre con su memoria.

## Siguiente

[Capítulo 4: Propiedad y Memoria](ch04-ownership-and-memory.md)
