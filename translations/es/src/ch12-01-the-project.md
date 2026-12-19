# The Project

```
wordcount/
  v.mod
  main.v
```

Un archivo basta para una herramienta de este tamaño. `main.v` contiene la lógica de conteo, el parser de argumentos y `fn main`; un archivo de pruebas se sienta al lado más tarde.

## Configuración del proyecto

`v init` crea el archivo de módulo y un `main.v` de hello-world:

```bash
mkdir wordcount
cd wordcount
v init
```

Escribe un `v.mod` con el nombre del proyecto, y un `main.v` que imprime `Hello World!`. De aquí en adelante reemplazamos `main.v` con nuestro propio código y lo ejecutamos con `v run .`.
