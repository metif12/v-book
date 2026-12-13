# Estructura del Proyecto

Un proyecto V es un directorio. V compila los archivos `.v` que hay en él, encuentra módulos en sus subdirectorios, y lee un `v.mod` en la raíz cuando necesita saber el nombre y las dependencias del proyecto.

## El proyecto más pequeño

```
my_project/
├── v.mod
└── main.v
```

```v
module main

fn main() {
    println('Hello World!')
}
```
```output
Hello World!
```

`module main` declara este archivo como parte del módulo ejecutable; `fn main()` es el punto de entrada. Desde dentro de la carpeta, `v run .` lo compila y lo ejecuta.

## Los módulos son directorios

Un subdirectorio es un módulo, y `module <name>` debe coincidir con el nombre del directorio:

```
my_project/
├── main.v
├── math/
│   └── vector.v     // module math
└── text/
    └── wrap.v       // module text
```

```v ignore
import math

fn main() {
    println(math.add(2, 3))
}
```

La propia biblioteca estándar de V sigue la misma regla: `vlib/os/` es `module os`. La ruta de búsqueda de módulos es primero la carpeta del proyecto, luego `vlib`, luego las carpetas globales de módulos - por eso un módulo local oculta un paquete instalado con el mismo nombre.

## v.mod

El manifiesto en la raíz. Es opcional para un solo archivo, y útil para cualquier cosa publicada o que dependa de paquetes - consulta [v.mod](ch02-02-vmod.md).

## Las pruebas viven junto al código

Un archivo que termina en `_test.v` pertenece al mismo módulo y lo ejecuta `v test .`:

```
my_project/
├── math/
│   ├── vector.v
│   └── vector_test.v
```

## Creando un proyecto

```bash
v init
```

`v init` genera el esqueleto de un proyecto en el directorio actual (hace algunas preguntas): un `main.v` con Hello World, un `v.mod` con el nombre de la carpeta, y un `.gitignore`. `v new my_project` hace lo mismo en una carpeta nueva. Añade `--agents-md` si también quieres un `AGENTS.md` para agentes de IA que programan.

## Un ejemplo real: este libro

```
v-book/
├── v.mod                # the project manifest
├── src/                 # the book's Markdown pages
├── site/                # the site generator (V)
├── tools/               # CI gates (V scripts)
├── static/              # CSS, JS, images
└── translations/        # 16 translated editions
```

`v run site` ejecuta el generador en `site/`, que es una carpeta con `main.v` como cualquier otro proyecto ejecutable.

## Profundizando

- `v run <dir>` ejecuta el `main.v` de un directorio - `v run .` para el actual.
- Solo los archivos del mismo directorio comparten módulo; las importaciones cruzan directorios.
- El código específico de plataforma vive en archivos `*_windows.v`, `*_linux.v` - V elige los correctos automáticamente.
- Los scripts con extensión `.vsh` son herramientas ejecutables, no módulos de proyecto - así funciona `tools/code_check.vsh`.

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| `module foo` en un directorio llamado `bar` | La importación no resuelve a nada | Renombra el directorio o el módulo |
| Dos funciones `main` en un módulo | Error de compilación | Un punto de entrada por programa |
| Ejecutar `v run` dentro de un subdirectorio | Compila solo esa carpeta y falla si no tiene punto de entrada | Ejecuta desde la raíz del proyecto |

## Ejercicios

1. Crea un proyecto con `v init`, añade un módulo `greet/` e impórtalo desde `main.v`.
2. Ejecuta `v run .` desde la raíz, luego desde dentro de `greet/`, y compara.
3. ¿Dónde busca pruebas `v test .`?

## Siguiente

[v.mod](ch02-02-vmod.md)
