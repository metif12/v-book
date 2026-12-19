# Содержание

[Предисловие](preface.md)

[Введение](ch00-introduction.md)

[Философия и цели V](v-philosophy.md)

[Дорожная карта V](roadmap.md)

# Часть I: Начало работы

- [Глава 1: Начало работы](ch01-getting-started.md)
  - [Установка](ch01-01-installation.md)
  - [Привет, мир!](ch01-02-hello-world.md)
  - [Привет, V!](ch01-03-hello-v.md)
- [Глава 2: Создание проекта](ch02-building-a-project.md)
  - [Структура проекта](ch02-01-project-structure.md)
  - [v.mod](ch02-02-vmod.md)
  - [Форматирование с помощью v fmt](ch02-03-formatting.md)
  - [Тестирование с помощью v test](ch02-04-testing.md)

# Часть II: Общие концепции программирования

- [Глава 3: Общие концепции](ch03-common-concepts.md)
  - [Переменные и изменяемость](ch03-01-variables.md)
  - [Типы данных](ch03-02-data-types.md)
  - [Функции](ch03-03-functions.md)
  - [Комментарии](ch03-04-comments.md)
  - [Управляющие конструкции](ch03-05-control-flow.md)
- [Глава 4: Владение и память](ch04-ownership-and-memory.md)
  - [Стек и куча](ch04-01-stack-and-heap.md)
  - [Сборщик мусора](ch04-02-garbage-collection.md)
  - [Автоосвобождение](ch04-03-autofree.md)
  - [Ссылки](ch04-04-references.md)
- [Глава 5: Структуры](ch05-structs.md)
  - [Определение структур](ch05-01-defining-structs.md)
  - [Методы](ch05-02-methods.md)
  - [Встроенные структуры](ch05-03-embedded-structs.md)
  - [Модификаторы доступа](ch05-04-access-modifiers.md)
  - [Interfaces](ch05-05-interfaces.md)
- [Глава 6: Перечисления и суммирующие типы](ch06-enums-and-sum-types.md)
  - [Перечисления](ch06-01-enums.md)
  - [Суммирующие типы](ch06-02-sum-types.md)
  - [Сопоставление с образцом](ch06-03-pattern-matching.md)
- [Глава 7: Модули и пакеты](ch07-modules-and-packages.md)
  - [Система модулей](ch07-01-module-system.md)
  - [Видимость](ch07-02-visibility.md)
  - [VPM](ch07-03-vpm.md)
- [Глава 8: Коллекции](ch08-collections.md)
  - [Массивы](ch08-01-arrays.md)
  - [Словари](ch08-02-maps.md)
  - [Строки](ch08-03-strings.md)
- [Глава 9: Обработка ошибок](ch09-error-handling.md)
  - [Тип Option](ch09-01-option-type.md)
  - [Тип Result](ch09-02-result-type.md)
  - [Пользовательские ошибки](ch09-03-custom-errors.md)

# Часть III: Продвинутый V

- [Глава 10: Дженерики](ch10-generics.md)
- [Глава 11: Тестирование](ch11-testing.md)
- [Глава 12: Проект ввода-вывода: создание CLI-инструмента](ch12-io-project.md)
- [Глава 13: Функциональные возможности](ch13-functional-features.md)
- [Глава 14: Конкурентность](ch14-concurrency.md)
- [Глава 15: Веб-фреймворк Veb](ch15-veb-web-framework.md)
- [Глава 16: Интероперабельность с C](ch16-c-interop.md)
- [Глава 17: Продвинутые возможности](ch17-advanced-features.md)
- [Глава 18: Углублённое управление памятью](ch18-memory-management.md)
- [Глава 19: Инструменты](ch19-tooling.md)
- [Глава 20: Финальный проект: веб-приложение](ch20-final-project.md)
- [Глава 21: Кросс-компиляция и развёртывание](ch21-cross-compilation-and-deployment.md)
- [Глава 22: Производительность и бенчмаркинг](ch22-performance-and-benchmarking.md)
- [Глава 23: ORM и базы данных](ch23-orm.md)
- [Глава 24: Формальная верификация и V](ch24-formal-verification.md)
- [Chapter 25: Games and Graphics](ch25-game-development.md)
- [Chapter 26: JSON and Data Formats](ch26-json-and-data-formats.md)

# Часть IV: V на примерах

- [Привет, мир!](by-example-01-hello-world.md)
- [Переменные и типы](by-example-02-variables-and-types.md)
- [Управляющие конструкции](by-example-03-flow-of-control.md)
- [Функции и замыкания](by-example-04-functions-and-closures.md)
- [Структуры, перечисления и match](by-example-05-structs-and-enums.md)
- [Коллекции](by-example-06-collections.md)
- [Ошибки: Option и Result](by-example-07-errors.md)
- [Дженерики и время компиляции](by-example-08-generics-and-comptime.md)
- [Конкурентность](by-example-09-concurrency.md)

# Приложения

- [Приложение A: Ключевые слова](appendix-a-keywords.md)
- [Приложение B: Операторы](appendix-b-operators.md)
- [Приложение C: Справочник по синтаксису V](appendix-c-syntax-reference.md)
- [Приложение D: Обзор стандартной библиотеки](appendix-d-stdlib-overview.md)
- [Приложение E: Справочник по интероперабельности V и C](appendix-e-c-interop-reference.md)
- [Приложение F: Переводы](appendix-f-translations.md)
- [Приложение G: Как устроен V](appendix-g-how-v-is-made.md)
- [Приложение H: Упражнения](appendix-h-exercises.md)
- [Приложение I: История V](appendix-i-history.md)
- [Приложение J: Как создаётся эта книга](appendix-j-how-this-book-is-made.md)
- [Appendix K: Contributing to V](appendix-k-contributing-to-v.md)
