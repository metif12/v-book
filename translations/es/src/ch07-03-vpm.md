# VPM

VPM es el registro de paquetes de V, y las herramientas que hablan con él vienen con el compilador. No hay nada más que instalar: `v install`, `v search`, `v update` y el resto son subcomandos de `v`. Un paquete es solo un módulo, así que usar uno se ve exactamente como importar un módulo de la biblioteca estándar.

## Lo básico

### Instalar

```bash
v install PACKAGE
```

El paquete se descarga en VMODULES - la carpeta global de módulos. Ejecuta `v env` para ver exactamente dónde está; en Windows está bajo tu perfil de usuario (`...\.vmodules`), y la variable de entorno `VMODULES` la sobrescribe.

Después de instalar, importa el módulo por nombre:

```v ignore
import mypackage

fn main() {
    println(mypackage.hello())
}
```

Ninguna ruta aparece en el código fuente. V resuelve el nombre por la ruta de búsqueda de módulos: primero la carpeta del proyecto, luego `vlib`, luego VMODULES.

### Buscar

```bash
v search json
```

`v search` consulta el registro e imprime los paquetes que coinciden. El catálogo cambia constantemente, así que busca antes de instalar en lugar de confiar en un nombre que recuerdas.

### Gestionar lo instalado

```bash
v list                 # everything installed
v outdated             # installed modules that have newer versions
v show PACKAGE         # details of a package on VPM
v update PACKAGE       # update one
v update               # update all
v upgrade              # upgrade all outdated modules
v remove PACKAGE       # uninstall one
```

`v update` y `v remove` también reescriben el `v.mod.lock` del proyecto cuando se ejecutan dentro de un proyecto, así que el archivo de bloqueo se mantiene consistente con lo instalado.

### Dependencias en v.mod

Un proyecto registra lo que necesita en `v.mod`:

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

Con paquetes listados ahí, `v install` sin argumentos los instala todos:

```bash
v install
```

Una cadena de dependencia puede ser una versión o un rango, y el manifiesto puede decir más que qué instalar:

```v ignore
Module {
    dependencies: ['vsl@^0.1.47', 'nedpals.args@>=0.4.0 <0.6.0']
    dev_dependencies: ['markdown'] // needed by this project, not by its users
    min_v: '0.5.3'                 // refuse to resolve on an older V
}
```

VPM elige una release etiquetada que satisface cada requisito, y retrocede a releases más antiguas cuando entran en conflicto. `dependency_overrides` en el manifiesto raíz puede forzar la versión de un paquete en todo el grafo.

Los commits resueltos se registran en `v.mod.lock`, junto a `v.mod`. Haz commit del archivo de bloqueo cuando quieras que cada checkout del proyecto compile con las mismas versiones de dependencias.

## Profundizando

### Instalaciones locales

`v install --local` pone el paquete en la carpeta de módulos propia del proyecto - la que contiene `v.mod` - en lugar de VMODULES:

```bash
v install --local PACKAGE
```

Eso mantiene un proyecto autocontenido y hace la dependencia parte del checkout. `--locked` se niega a resolver una dependencia de forma distinta a `v.mod.lock`, que es lo que normalmente quiere CI.

Los proyectos con rangos tienen actualizaciones más precisas: `v update -p PACKAGE --precise REF` selecciona una referencia exacta mientras comprueba cada restricción, y `v update --latest` amplía los requisitos directos a rangos caret para la release estable más nueva que se pueda resolver. `v install --frozen` usa el archivo de bloqueo sin escribirlo. Para ver *por qué* se eligió una versión, `v why PACKAGE` muestra la restricción de cada padre y `v mod graph` imprime las aristas de dependencia con sus versiones.

### Enlazar un módulo que estás desarrollando

Un módulo que estás editando no está instalado - está enlazado. `v link` crea un enlace simbólico del proyecto actual dentro de VMODULES, usando el campo `name` de su `v.mod`:

```bash
cd mymodule
v link
# now other projects can `import mymodule`
v unlink
```

Este es el flujo para desarrollar una biblioteca y un consumidor a la vez: edita la biblioteca, ejecuta el consumidor, ve el cambio de inmediato.

### ¿Por qué está este módulo aquí?

Dos comandos responden preguntas parecidas desde fuentes distintas:

```bash
v mod why mymodule    # the import chain that brings it into the build
v mod graph           # dependency edges declared in v.mod
v why                 # the v.mod dependency graph
```

`v mod why` lee las sentencias `import` reales, así que explica la compilación. `v why` lee los manifiestos `v.mod`, nunca toca la red, y explica las dependencias declaradas - incluidas las que ya nada importa.

### Rangos de versión y otras fuentes

```bash
v install vsl@^0.1.47            # a version range
v install --git https://example.com/foo.git
v install --once PACKAGE        # only if not already installed
```

Los rangos seleccionan etiquetas que satisfacen cada requisito, retrocediendo entre versiones cuando hace falta. Una resolución fallida imprime las cadenas de requisitos antes de cambiar nada instalado.

### Ejecutar herramientas

Un paquete puede ser un programa en lugar de una biblioteca:

```bash
v tool            # list the tool modules that can be seen
v tool greet      # build and run the module named greet
```

`v tool NAME` resuelve el nombre como lo haría una importación, así que aplican las mismas reglas de búsqueda. Compila y ejecuta código de la ruta de búsqueda de módulos - la misma confianza que ya depositas en un paquete cuando lo instalas.

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| Importar un módulo no instalado | `cannot import module "nosuchmodule" (not found)` | `v install PACKAGE` |
| Editar archivos en VMODULES directamente | Tus cambios desaparecen en la próxima actualización y no están en control de versiones | Desarrolla en una carpeta y enlázala con `v link` |
| Olvidar listar una dependencia en `v.mod` | Otra máquina no puede reproducir la compilación | Añádela a `dependencies` y haz commit de `v.mod.lock` |
| Esperar que `v why` lea importaciones | Solo lee manifiestos `v.mod` | Usa `v mod why` |
| Ejecutar `v update` dentro de un proyecto e ignorar el diff del lock | `v.mod.lock` cambia con la actualización | Revisa y haz commit del cambio del lock |
| Asumir que un nombre de paquete está libre | El registro cambia; un nombre puede estar tomado | Busca con `v search` primero |

## Referencia

| Comando | Propósito |
|---|---|
| `v install PACKAGE` | Instala un paquete en VMODULES |
| `v install` | Instala todo lo de `v.mod` |
| `v install --local PACKAGE` | Instala en la carpeta del proyecto |
| `v search TERM` | Busca en VPM |
| `v list` | Lista los paquetes instalados |
| `v outdated` | Lista los paquetes con actualizaciones |
| `v show PACKAGE` | Muestra los detalles de un paquete |
| `v update [PACKAGE]` | Actualiza uno o todos |
| `v upgrade` | Actualiza todos los módulos desactualizados |
| `v remove [PACKAGE]` | Elimina uno o todos |
| `v link` / `v unlink` | Añade / quita el proyecto actual en VMODULES |
| `v mod why MODULE` | Muestra la cadena de importaciones de un módulo |
| `v why` | Muestra el grafo de dependencias de `v.mod` |
| `v tool [NAME]` | Lista o ejecuta módulos de herramientas |
| `v env` | Imprime VMODULES, VROOT y rutas relacionadas |

## Ejercicios

1. Ejecuta `v search` para un tema que te interese, instala un paquete, e impórtalo en un proyecto desechable.
2. Añade una dependencia a `v.mod`, luego ejecuta `v install` a secas y comprueba que aparece `v.mod.lock`.
3. Crea un módulo pequeño, enlázalo con `v link` en VMODULES, úsalo desde un segundo proyecto, luego `v unlink` y observa que la importación falla.

## Siguiente

[Capítulo 8: Colecciones](ch08-collections.md)
