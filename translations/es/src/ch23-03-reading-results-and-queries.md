# Reading Results and Queries

- `select from Customer` devuelve `[]Customer` - un array tipado que puedes recorrer.
- `select count from Customer` devuelve un `int`.
- `select id, name from Customer` igual devuelve `[]Customer`; los campos que no seleccionaste conservan sus valores cero.
- Un campo opcional se imprime envuelto en `Option(...)` - `Option('uk')` para un valor asignado.

## Referencia de consultas

| Sentencia | Ejemplo |
|---|---|
| Crear una tabla | `create table Customer` |
| Insertar una fila | `insert customer into Customer` |
| Actualizar | `update Customer set nr_orders = nr_orders + 1 where name == 'Bob'` |
| Eliminar | `delete from Customer where name == 'Bob'` |
| Seleccionar todo | `select from Customer` |
| Filtrar y ordenar | `select from Customer where nr_orders > 0 order by id desc limit 10` |
| Contar | `select count from Customer` |
| Algunas columnas | `select id, name from Customer` |

Las condiciones usan operadores de V: `==`, `!=`, `<`, `>`, `&&`, `||`.
