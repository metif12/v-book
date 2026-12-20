# Чтение результатов и запросы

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
