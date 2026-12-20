# Capítulo 21: ORM y Bases de Datos

La mayoría de los programas tarde o temprano guardan algo: un usuario, un pedido, una nota. La respuesta habitual es una base de datos relacional, y V incluye un ORM (mapeo objeto-relacional) que te deja escribir consultas en el propio V.

El ORM está en **estado alpha**: funciona, pero espera que cambie.

## En este capítulo

- [Primeros pasos](ch21-01-getting-started.md)
- [Modelos y un ejemplo completo](ch21-02-models-and-a-complete-example.md)
- [Leer resultados y consultas](ch21-03-reading-results-and-queries.md)

## Profundizando

- El ORM traduce tu bloque a SQL en tiempo de compilación: un nombre de campo que no existe en el struct es un error de compilación, no de ejecución.
- La antigua API de llamadas a funciones (`orm.new_query`, `QueryBuilder`) está deprecada y se eliminará después del 2027-08-17; usa la sintaxis `sql db { ... }` para código nuevo.
- La referencia y la lista de drivers viven en `vlib/orm/` y `vlib/db/`.

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| `insert Customer{...} into Customer` | Error de compilación: ORM insert requires a variable | Asigna el struct a una variable primero |
| Sin campo `id` primero | La tabla no tiene clave primaria que el ORM pueda usar | Empieza con `id int @[primary; serial]` |
| Olvidar `!` u `or` | Error de compilación: la consulta devuelve un resultado | Añade `!` o `or { ... }` |
| Tratar un `?string` como `string` | Es un option | Desenvuélvelo con `or { '' }` o match |

## Ejercicios

1. Modela un `Book` con título, autor y año, inserta dos y selecciona los posteriores a 2000.
2. Añade un campo `?string` e imprime las filas donde es `none`.
3. Actualiza una fila y muestra el cambio con un nuevo select.

## Siguiente

[Capítulo 22: Proyecto de I/O: Construyendo una Herramienta CLI](ch22-io-project.md)
