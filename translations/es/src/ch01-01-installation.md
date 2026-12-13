# Instalación

V se instala compilándolo desde el código fuente. El repositorio de V incluye el script de compilación que lo hace, y el resultado es un único ejecutable sin runtime que instalar. Este capítulo sigue las instrucciones oficiales de [el repositorio de V](https://github.com/vlang/v#installing-v-from-source).

## Lo que necesitas

- Un toolchain de C: `make` descarga el Compilador Tiny C por ti, así que normalmente bastan un `git` funcionando y una shell. En Ubuntu y Debian puede que necesites primero las herramientas de compilación:

```bash
sudo apt install git build-essential make
```

- En Windows, ejecuta `makev.bat` en lugar de `make` — en CMD, o `./makev.bat` en PowerShell. `makev.bat -msvc` compila con Visual Studio en su lugar.
- En FreeBSD, OpenBSD, NetBSD, DragonFly y Solaris, instala GNU `make` y ejecútalo como `gmake`.

## Instalando V

El método preferido, tanto en Linux, macOS, Windows, los BSD como en WSL:

```bash
git clone --depth=1 https://github.com/vlang/v
cd v
make
```

Eso tarda unos segundos. Cuando termina, el compilador es el ejecutable `v` en ese directorio, y `[path to V repo]` puede estar en cualquier lugar.

Ejecuta el primer ejemplo, y el compilador habrá demostrado que funciona:

```bash
./v run examples/hello_world.v
```

En Windows, `v run examples/hello_world.v` en una shell CMD, o `.\v run examples/hello_world.v` en PowerShell.

> **Nota**
> Compilar desde el código fuente es el método que recomienda la documentación de V, y el que siempre produce un compilador funcional. El paquete de una distribución — `pkg`, dejando aparte `gmake` — puede ir atrasado, y los problemas que la gente encuentra casi siempre son con un paquete desactualizado más que con la compilación desde el código fuente.

## Poniendo V en tu PATH

Escribir la ruta completa cada vez cansa, así que pon V en el PATH. V incluye un comando para eso: `v symlink`.

En Unix crea un enlace simbólico `v` en `/usr/local/bin`:

```bash
sudo ./v symlink
```

Otro directorio también sirve: `./v symlink ~/.local/bin`.

En Windows, abre una shell como administrador, ve con `cd` al directorio de V y ejecuta:

```bat
v symlink
```

Reinicia tu shell y tu editor después, para que ambos tomen el nuevo PATH. No hace falta ejecutar `v symlink` otra vez — V permanece en el PATH a través de `v up` y de los reinicios. Solo vuelve a ejecutarlo si mueves el repositorio de V.

## Comprobando que funcionó

```bash
v version
```

```console
V 0.5.3
```

`v version` imprime la versión y sale. Si imprime una versión, tanto el compilador como el toolchain de C funcionan.

Para una comprobación más fuerte, `v self` compila el compilador con el compilador que acaba de construir:

```bash
v self
```

## Actualizando V

V se actualiza a menudo. `v up` trae las últimas fuentes y recompila en el sitio, y también refresca los binarios de TCC incluidos:

```bash
v up
```

Después no hace falta cambiar el PATH — el enlace simbólico sigue apuntando al mismo ejecutable.

## Cuando algo sale mal

El equipo de V mantiene un tablero de discusión de [Problemas de Instalación](https://github.com/vlang/v/discussions/categories/installation-issues). Búscalo para tu sistema operativo antes de abrir un hilo, e incluye la salida de `v doctor`, que imprime la versión del compilador, el estado de git y los detalles del toolchain de C que un mantenedor necesita.

## Ejercicios

1. Instala V desde el código fuente, ejecuta `v version`, luego ejecuta `v up` y ejecútalo de nuevo.
2. Ejecuta `sudo ./v symlink` (o `v symlink` en Windows), reinicia tu shell, y comprueba que `v` funciona desde tu directorio home.
3. Compila uno de los ejemplos, `v examples/word_counter/word_counter.v`, y ejecútalo contra su archivo de muestra.
