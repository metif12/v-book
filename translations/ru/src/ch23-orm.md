# Глава 23: ORM и базы данных

Большинство программ в конце концов что-то хранят: пользователя, заказ, заметку. Обычный
ответ - реляционная база данных, и V поставляется с ORM (объектно-реляционным
отображением), которое позволяет писать запросы на самом V.

ORM находится в **альфа-состоянии**: он работает, но ожидайте изменений.

## Что даёт ORM

- Один синтаксис для нескольких SQL-баз - сегодня SQLite, MySQL и Postgres.
- Запросы, написанные на V и проверенные компилятором.
- Параметризованные запросы, поэтому пользовательский ввод не может внедрить SQL.
- Результаты в виде типизированных структур - без ручного разбора строк.

## Подключение

```v ignore
import db.sqlite

db := sqlite.connect(':memory:')!   // a database in memory
db2 := sqlite.connect('app.db')!    // or a file
```

`:memory:` идеален для примеров и тестов: база исчезает, когда программа
завершается. Настоящее приложение использует файл.

## Структура - это таблица

Каждое поле - столбец, а имя структуры - имя таблицы:

```v
struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}
```

- Поле `id` целочисленного типа должно быть первым; `@[primary; serial]`
  делает его автоинкрементным первичным ключом.
- `?string` становится столбцом, который может быть `NULL`.
- `@[table: 'customers']` над структурой переименовывает таблицу (по умолчанию
  используется имя структуры с учётом регистра).

## Полный пример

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

Каждый блок `sql db { ... }` - выражение. Добавьте `!`, чтобы распространить ошибку
базы данных (или обработайте её через `or { ... }`).

## Чтение результатов

- `select from Customer` возвращает `[]Customer` - типизированный массив, по которому можно итерировать.
- `select count from Customer` возвращает `int`.
- `select id, name from Customer` всё равно возвращает `[]Customer`; поля, которые вы
  не выбрали, сохраняют нулевые значения.
- Необязательное поле печатается обёрнутым в `Option(...)` - `Option('uk')` для заданного значения.

## Справочник запросов

| Оператор | Пример |
|---|---|
| Создать таблицу | `create table Customer` |
| Вставить строку | `insert customer into Customer` |
| Обновить | `update Customer set nr_orders = nr_orders + 1 where name == 'Bob'` |
| Удалить | `delete from Customer where name == 'Bob'` |
| Выбрать всё | `select from Customer` |
| Фильтр и сортировка | `select from Customer where nr_orders > 0 order by id desc limit 10` |
| Подсчёт | `select count from Customer` |
| Некоторые столбцы | `select id, name from Customer` |

Условия используют операторы V: `==`, `!=`, `<`, `>`, `&&`, `||`.

## Глубже

- ORM переводит ваш блок в SQL во время компиляции: имя поля, которого нет у
  структуры, - ошибка компиляции, а не времени выполнения.
- Старый API вызовов функций (`orm.new_query`, `QueryBuilder`) устарел и
  будет удалён после 2027-08-17; для нового кода используйте синтаксис `sql db { ... }`.
- Справочник и список драйверов живут в `vlib/orm/` и `vlib/db/`.

## Частые ошибки

| Ошибка | Что происходит | Исправление |
|---|---|---|
| `insert Customer{...} into Customer` | Ошибка компиляции: ORM insert требует переменную | Сначала присвойте структуру переменной |
| Нет поля `id` первым | У таблицы нет первичного ключа, который может использовать ORM | Начните с `id int @[primary; serial]` |
| Забыты `!` или `or` | Ошибка компиляции: запрос возвращает result | Добавьте `!` или `or { ... }` |
| `?string` трактуется как `string` | Это option | Разверните через `or { '' }` или match |

## Упражнения

1. Смоделируйте `Book` с заголовком, автором и годом, вставьте две книги и выберите те, что после 2000 года.
2. Добавьте поле `?string` и напечатайте строки, где оно `none`.
3. Обновите строку и покажите изменение новым select.

## Далее

[Глава 24: Формальная верификация и V](ch24-formal-verification.md)
