# Capítulo 23: ORM y Bases de Datos

La mayoría de los programas tarde o temprano guardan algo: un usuario, un pedido, una nota. La respuesta habitual es una base de datos relacional, y V incluye un ORM (mapeo objeto-relacional) que te deja escribir consultas en el propio V.

El ORM está en **estado alpha**: funciona, pero espera que cambie.

## Qué te da el ORM

- Una sintaxis para varias bases de datos SQL - SQLite, MySQL y Postgres hoy.
- Consultas escritas en V, comprobadas por el compilador.
- Consultas parametrizadas, así la entrada del usuario no puede inyectar SQL.
- Resultados como structs tipados - sin parseo manual de filas.

## Conectar

```v ignore
import db.sqlite

db := sqlite.connect(':memory:')!   // a database in memory
db2 := sqlite.connect('app.db')!    // or a file
```

`:memory:` es perfecto para ejemplos y pruebas: la base de datos desaparece cuando el programa termina. Una aplicación real usa un archivo.

## Un struct es una tabla

Cada campo es una columna, y el nombre del struct es el nombre de la tabla:

```v
struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}
```

- Un campo llamado `id` de tipo entero debe ser el primer campo; `@[primary; serial]` lo convierte en la clave primaria autoincremental.
- `?string` se convierte en una columna que puede ser `NULL`.
- `@[table: 'customers']` encima del struct renombra la tabla (por defecto es el nombre del struct, sensible a mayúsculas).

## Un ejemplo completo

```v
import db.sqlite

struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}

db := sqlite.connect(':memory:')!

sql db {
	create table Customer
}!

bob := Customer{
	name: 'Bob'
	nr_orders: 10
	country: 'uk'
}

sql db {
	insert bob into Customer
}!

println('inserted ${bob.name}')

sql db {
	update Customer set nr_orders = nr_orders + 1 where name == 'Bob'
}!

nr := sql db {
	select count from Customer
}!

println('customers: ${nr}')

uk := sql db {
	select from Customer where country == 'uk' && nr_orders > 0 order by id desc limit 10
}!

println('uk customers: ${uk.len}')

for c in uk {
	println('${c.id}: ${c.name}')
}

partial := sql db {
	select id, name from Customer
}!

println(partial)

sql db {
	delete from Customer where name == 'Bob'
}!

after := sql db {
	select from Customer
}!

println('after delete: ${after.len}')
```
```output
inserted Bob
customers: 1
uk customers: 1
1: Bob
[Customer{
    id: 1
    name: 'Bob'
    nr_orders: 0
    country: Option(none)
}]
after delete: 0
```

Cada bloque `sql db { ... }` es una expresión. Añade `!` para propagar un error de base de datos (o manéjalo con `or { ... }`).

## Leer los resultados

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

[Capítulo 24: Verificación Formal y V](ch24-formal-verification.md)
