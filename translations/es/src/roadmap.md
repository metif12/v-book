# La Hoja de Ruta de V

Un camino a través de este libro, desde el primer `println` hasta un programa que pondrías delante de otra persona. Cada paso nombra el capítulo que lo enseña, así la hoja de ruta y el libro se pueden leer juntos.

## Lo que construye un desarrollador de V

V es un lenguaje compilado con tipado estático para software mantenible, con una biblioteca estándar que cubre la mayor parte de lo que un programa necesita. Compila a C, así que los binarios son tan rápidos como C y no tienen un runtime que instalar. Los desarrolladores lo usan para herramientas de línea de comandos, servicios web, utilidades multiplataforma y software que tiene que comunicarse con C: controladores, kernels, gráficos, sistemas embebidos.

El rol es en su mayor parte el trabajo de cualquier lenguaje compilado: escribir el código, mantener la estructura simple, probarlo, perfilarlo, entregar un solo binario. Lo que cambia en V es lo poco que hay entre la intención y el código de máquina.

## El camino

Trabaja las etapas en orden. Cada una termina con algo que puedes ejecutar.


```roadmap
Stage 1 — The language
  Install V and run your first program | ch01-01-installation
  Read a program out loud | ch01-02-hello-world
  Set up the workflow: v fmt and v test | ch02-building-a-project
  Learn the core concepts | ch03-common-concepts
  Model data with structs, enums and match | ch05-structs
  Split a program into modules | ch07-modules-and-packages
Stage 2 — Data and errors
  Arrays, maps and the methods that replace loops | ch08-collections
  ?T for a value that may not exist, !T for one that can fail | ch09-error-handling
  Stack, heap and the GC modes | ch04-ownership-and-memory
Stage 3 — Build something a stranger can use
  Tests first: _test.v and assert | ch16-testing
  Ship a command-line tool | ch22-io-project
  Closures, map, filter and sort with a comparator | ch11-functional-features
```


## Elige una ruta

Las etapas anteriores son comunes a todo programa V. Lo que construyas después depende de para qué quieras usar V, y cada ruta reutiliza partes distintas del libro.

```tracks
Web and APIs | Services, APIs and data-backed apps
  Routes, JSON, templates, middleware, static files | ch20-veb-web-framework
  Store data in SQL with the ORM | ch21-orm
  A whole web application | ch23-final-project
  Deploy it | ch18-cross-compilation-and-deployment
CLI tools and automation | Small programs that do one job well
  The toolchain: v -check, v clean, v doctor | ch17-tooling
  Cross-compile and ship one binary | ch18-cross-compilation-and-deployment
  Generics and comptime | ch12-advanced-features
Systems and performance | Memory, C and speed
  Call C, and let C call you | ch15-c-interop
  GC modes, autofree and what a profile says | ch04-ownership-and-memory
  Goroutines, channels and shared state | ch14-concurrency
  Measure: stopwatches and v -profile | ch19-performance-and-benchmarking
Games and graphics | The real-time loop, from first window to 60 fps
  Build the loop, draw, collide and keep entities | ch24-game-development
  Goroutines, channels and shared state | ch14-concurrency
  Measure: stopwatches and v -profile | ch19-performance-and-benchmarking
  Call C, and let C call you | ch15-c-interop
Compilers and metaprogramming | Generics, comptime and correctness
  Generics | ch10-generics
  Comptime, reflection and the AST | ch12-advanced-features
  What the compiler checks, and what it cannot prove | ch13-formal-verification
  The toolchain: v -check, v clean, v doctor | ch17-tooling
```

## Proyectos, en orden de dificultad

1. **Un contador de palabras** — un archivo de entrada, una tabla de salida. Etapa 3.
2. **Una API JSON con veb y SQLite** — rutas, persistencia, manejo de errores.
   Etapa 3.
3. **Un generador de sitios estáticos** — Markdown de entrada, HTML de salida, una CLI alrededor. Este libro es uno.
4. **Un servidor de chat** — goroutines, canales, un puerto.
5. **Un arnés de benchmarks** — cronómetros, `v -profile`, y un informe que mostrarías a alguien. Etapa 4.

## Preguntas frecuentes

**¿V se usa en producción?** V es pre-1.0 y el lenguaje es estable, pero todavía ocurren cambios que rompen compatibilidad antes de la congelación de la 1.0, y la biblioteca estándar crece después sin romper. Fija una versión si dependes de una, y espera tener que leer un changelog.

**¿En qué destaca realmente V?** Programas rápidos con binarios pequeños, código que se mantiene legible, y llamar a C. Si un proyecto es una herramienta de línea de comandos, un servicio, o una pieza de maquinaria que tiene que comunicarse con una biblioteca C existente, V está en su mejor momento ahí.

**¿Puedo usar V para <cosa>?** Existen aplicaciones veb, UIs de terminal, programas de gráficos y componentes de sistemas operativos escritos en V. Lo que todavía no existe es un ecosistema profundo de paquetes: la biblioteca estándar cubre mucho, y VPM es pequeño, así que presupuesta tiempo para el código que de otro modo instalarías.

**¿Cuánto se tarda con este libro?** La documentación de V está diseñada para leerse en un fin de semana; este libro va más lejos, con más ejemplos y el razonamiento detrás de ellos. Leer y ejecutar cada capítulo es trabajo de unas cuantas noches, no de unas horas.
