# Compilar para un objetivo

Sin banderas, `v file.v` escribe un ejecutable junto al fuente, y `-o` dice dónde:

```bash
v main.v               # ./main next to main.v
v -o build/app main.v  # the parent directory is created if needed
v run main.v           # build, run, and delete the binary afterwards
```

Que `-o build/app` cree `build/` no es una suposición: V crea la ruta de salida.

## Elegir un objetivo

`-os` selecciona el sistema operativo y `-arch` la arquitectura de CPU:

```bash
v -os windows -arch amd64 -o app.exe main.v
v -os linux   -arch amd64 -o app-linux main.v
v -os macos   -arch arm64 -o app-macos main.v
```

Los objetivos probados continuamente son `windows`, `linux` y `macos`. `v help build-c` lista el resto - `freebsd`, `openbsd`, `android`, `ios`, `haiku`, `wasm32` y más - pero el soporte cambia con el tiempo, así que la salida de ayuda de tu propio `v` es la autoridad.

Las propias releases de V incluyen binarios nativos de Windows ARM64, así que el compilador también corre nativamente en esa plataforma. La compilación cruzada *hacia* una arquitectura sigue sujeta a las reglas del toolchain del host de abajo.

Lo que realmente ocurre depende del host. Un programa que solo usa V puro no necesita bibliotecas del objetivo para *generar* código, pero el enlazado final igual ejecuta un compilador de C para el objetivo. En un host Windows con el compilador por defecto, un objetivo Linux se detiene en el enlazado:

```text
linking target linux/amd64 from host windows/amd64 is not supported by the
default C compiler; use -o file.c and compile it with a target toolchain
```

El mensaje es la instrucción. Genera C y entrégalo a un toolchain que conozca el objetivo:

```bash
v -os linux -o app.c main.v
```

En un host con el compilador cruzado correspondiente instalado, el mismo comando puede enlazar directamente; `-cc` selecciona el compilador de C, y la variable de entorno `VCROSS_COMPILER_NAME` sobrescribe el compilador cruzado por defecto para una sesión (la ayuda menciona `x86_64-w64-mingw32-gcc` para objetivos Windows y `clang` para objetivos Linux).
