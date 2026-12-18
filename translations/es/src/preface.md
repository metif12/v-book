# Prefacio

Este libro enseña el lenguaje de programación V construyendo programas, una idea pequeña a la vez. Está escrito para personas que aprenden haciendo: cada concepto llega con código que puedes ejecutar, y el código de este libro lo prueba el propio compilador de V.

## Para quién es este libro

Dos tipos de lectores:

- **Nuevo en V** - lee los capítulos en orden, ejecuta los ejemplos a medida que aparecen, y en una primera pasada detente antes de las secciones marcadas *Profundizando*.
- **Programador experimentado** - cada página también funciona como referencia. Salta a las tablas, a las secciones *Profundizando* y a los apéndices, y vuelve a los capítulos que sean nuevos para ti.

No se asume ningún conocimiento de V. La experiencia con cualquier otro lenguaje - especialmente Go, C, Rust o Python - hace rápidos los primeros capítulos, pero las reglas del lenguaje se explican desde el principio.

## Cómo leer este libro

El libro tiene cuatro partes:

- **Parte I: Primeros Pasos** - instala V, escribe tu primer programa, y conoce la forma de un proyecto V.
- **Parte II: Conceptos Comunes de Programación** - variables, tipos, funciones, flujo de control, memoria, structs, enums, módulos, colecciones y manejo de errores.
- **Parte III: V Intermedio** - genéricos, pruebas, concurrencia, desarrollo web, interoperabilidad con C, herramientas y proyectos completos.
- **Apéndices** - referencias de palabras clave, operadores y sintaxis, el mapa de la biblioteca estándar, ejercicios y traducciones.

Los capítulos se construyen unos sobre otros, pero cada página se sostiene sola cuando necesitas buscar algo. La [Hoja de Ruta de V](roadmap.md) convierte el libro en un camino: nombra el orden en que leer las cosas y los proyectos que construir en el camino.

Algunas convenciones se repiten en cada capítulo:

- Las **tablas** resumen las reglas que una página acaba de explicar.
- Las secciones **Profundizando** cubren detalles que puedes saltar en una primera lectura.
- Los **Errores comunes** listan los errores que de verdad ocurren, y la solución.
- Los **Ejercicios** al final de una página son práctica opcional.
- **Siguiente** enlaza a la página que sigue.

## Ejemplos de código

Cada bloque de código V de este libro se compila y ejecuta automáticamente en CI:

- los bloques `v` se compilan y ejecutan.
- los bloques `v ignore` no se compilan (pseudocódigo o ejemplos incompletos).
- los bloques `v no_run` se compilan pero no se ejecutan (ejemplos que se bloquearían o necesitarían entrada).
- los bloques `output` muestran exactamente lo que imprime el bloque anterior - y CI falla si el programa y la salida mostrada alguna vez no coinciden.

Los comandos de shell aparecen en bloques `bash`; son para tu terminal, no para la herramienta de pruebas. Para ejecutar un ejemplo tú mismo, ponlo en un archivo y ejecútalo:

```bash
v run main.v
```

## El sitio web

El libro también es un sitio web, generado a partir de este mismo Markdown por un programa escrito en V. La barra lateral izquierda es la tabla de contenidos, `Ctrl`/`Cmd`+`K` (o `/`) abre la búsqueda, y el tema sigue a tu sistema hasta que eliges claro u oscuro. El menú de idioma te mantiene en la misma página cuando existe una traducción, y el sitio funciona sin conexión una vez que lo has abierto.

## Versiones y precisión

Este libro está escrito contra **V 0.5.x** (0.5.3 durante esta revisión). Las características añadidas en la serie 0.5 se marcan como tales. V todavía es pre-1.0, así que los pequeños detalles pueden cambiar: cada afirmación aquí se verificó contra el compilador, y cuando algo se vea distinto en tu máquina, el compilador es la fuente de la verdad.

## Traducciones

Este libro está disponible en 16 idiomas además del inglés. Consulta el [Apéndice F](appendix-f-translations.md) para la lista y el estado de cada uno.

## Contribuir

Este libro es un proyecto comunitario. El código fuente, el gestor de issues y la guía de traducción viven en [el repositorio de GitHub](https://github.com/metif12/v-book). Las correcciones, los ejercicios nuevos y la ayuda con traducciones son bienvenidos.
