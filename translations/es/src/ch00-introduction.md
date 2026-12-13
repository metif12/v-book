# Introducción

*El Libro del Lenguaje de Programación V* es una guía completa del [lenguaje de programación V](https://vlang.io) — un lenguaje simple, rápido, seguro y compilado para construir software mantenible.

## Qué es V

V es un lenguaje pequeño con tipado estático que compila a binarios nativos a través de C (y a JavaScript o código de máquina nativo con una bandera). Está diseñado para aprenderse en un fin de semana y aun así usarse en sistemas reales: servidores web, herramientas de línea de comandos, compiladores.

- **Simple** - una sola forma de escribir la mayoría de las cosas, sin herencia, mínima ceremonia.
- **Rápido** - el compilador es veloz, y los programas corren tan rápido como su C.
- **Seguro** - sin null por defecto (`?T` y `!T` en su lugar), variables inmutables por defecto, arrays con verificación de límites.
- **Mantenible** - un lenguaje pequeño con una biblioteca estándar rica.

## Para quién es este libro

Para ambos tipos de lectores:

- **Nuevo en programación o en V** - lee los capítulos en orden y detente antes de las secciones *Profundizando*.
- **Programador experimentado** - cada página también es una referencia: salta a las tablas, a las secciones *Profundizando* y a los apéndices.

No se asume ningún conocimiento de V. La experiencia con cualquier otro lenguaje hace rápidos los primeros capítulos.

## Cómo usar este libro

El libro está organizado en partes:

- **Parte I: Primeros Pasos** - instala V, escribe tu primer programa, entiende la estructura de proyectos.
- **Parte II: Conceptos Comunes de Programación** - variables, tipos, funciones, flujo de control, memoria, structs, enums, módulos, colecciones, manejo de errores.
- **Parte III: V Intermedio** - genéricos, pruebas, concurrencia, desarrollo web, interoperabilidad con C, características avanzadas, herramientas y proyectos completos.
- **Apéndices** - referencias de palabras clave, operadores y sintaxis, el mapa de la biblioteca estándar, ejercicios y traducciones.

Cada capítulo se construye sobre los anteriores, pero cada página también se sostiene sola cuando necesitas buscar algo.

## Ejemplos de código

Cada bloque de código V de este libro se compila y ejecuta automáticamente en CI:

- los bloques `v` se compilan y ejecutan.
- los bloques `v ignore` no se compilan (pseudocódigo o ejemplos incompletos).
- los bloques `v no_run` se compilan pero no se ejecutan (ejemplos que se bloquearían o necesitarían entrada).
- los bloques `output` muestran exactamente lo que imprime el bloque anterior - y CI falla si el programa y la salida mostrada alguna vez no coinciden.

## Versiones y precisión

Este libro está escrito contra **V 0.5.x** (0.5.3 durante esta revisión). Las características añadidas en la serie 0.5 se marcan como tales. V todavía es pre-1.0, así que los pequeños detalles pueden cambiar - cada afirmación aquí se verificó contra el compilador, y cuando algo se vea distinto en tu máquina, el compilador es la fuente de la verdad.

## Traducciones

Este libro está disponible en 16 idiomas. Consulta el [Apéndice F](appendix-f-translations.md) para la lista completa.

## Contribuir

Este libro es un proyecto comunitario. Consulta [el repositorio de GitHub](https://github.com/metif12/v-book) para saber cómo contribuir.
