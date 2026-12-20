# Capítulo 17: Herramientas

El comando `v` es un toolchain, no solo un compilador. Este capítulo cubre los comandos que realmente vas a usar, qué hace cada uno, y qué imprime.


## En este capítulo

- [Comandos del día a día](ch17-01-everyday-commands.md)
- [Depuración y scripts](ch17-02-debugging-and-scripts.md)
- [Volcar una expresión](ch17-03-dumping-an-expression.md)
- [Shaders de GPU](ch17-04-gpu-shaders.md)
- [Working with Coding Agents](ch17-05-working-with-coding-agents.md)

## Paquetes y herramientas

Los módulos se instalan desde [VPM](https://vpm.url4e.com) en `~/.vmodules`:

```bash
v install mymodule
v install --local mymodule              # into the project instead
v list                                  # what is installed
v outdated                              # what has an update
v update mymodule                       # update one
v upgrade                               # update everything
v remove mymodule                       # uninstall
v search mymodule                       # search the registry
v show mymodule                         # details of a published module
v mod why mymodule                      # why a module is in the build graph
```

Las dependencias resueltas para un proyecto se registran en `v.mod.lock`, y `v install --locked` se niega a resolverlas de otra forma.

`v link` crea un enlace simbólico del proyecto actual en `~/.vmodules`, que es como desarrollas un módulo y lo usas a la vez. `v unlink` lo deshace.

`v tool NAME` compila y ejecuta un módulo de herramienta por nombre, como lo resolvería una importación - sin ruta que recordar:

```bash
v tool greet        # run ~/.vmodules/greet, or a checkout beside the project
v tool              # list the tool modules V can see
```

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| Ejecutar `v fmt` y esperar que el archivo cambie | El fuente formateado se imprime | Usa `v fmt -w` |
| Usar `v fmt -c` como única puerta de CI | Es más rápido pero menos preciso que `-verify` | Usa `-verify` en CI |
| Un error de tipeo en `-run-only` | Nada coincide, y V informa éxito con 0 pruebas | Revisa el patrón y el total |
| Esperar que `v -check` atrape errores de C | Solo se parsea y comprueba código V | Haz también una compilación real |
| `v up` dentro de un pipeline de CI | Cambia el compilador bajo la compilación | Fija una versión |
| Leer `v doctor` como opcional en un informe de bug | Lleva las advertencias de desajuste vlib/compilador | Pégalo entero |
| Ejecutar `v watch` en un script | Sigue ejecutándose y se relanza en cada cambio | Ejecútalo en una terminal |
| Reutilizar un directorio de cobertura | Los contadores se añaden, así que el informe está viejo | Bórralo entre ejecuciones |
| Parsear diagnósticos con color en un script | Las secuencias ANSI ensucian el texto | `-nocolor`, o `-json-errors` para estructura |
| Esperar que `v mcp install` necesite un token | La entrada nombra el compilador, nada más | Nada que configurar |

## Referencia

| Comando | Qué responde |
|---|---|
| `v fmt` | ¿Está formateado el fuente? (`-w`, `-diff`, `-l`, `-verify`, `-c`) |
| `v vet` | ¿Hay algo sospechoso? (`-W`, `-F`, `-I`, `-r`, `-p`) |
| `v test` | ¿Pasan las pruebas? (`-run-only`, `-stats`, `VTEST_ONLY`) |
| `v doc` | ¿Qué documenta este módulo? (`-all`, `-f`, `-o`, `-os cross`) |
| `v ast` | ¿Cuál es la forma de este archivo? (`-p` para JSON en stdout) |
| `v where` | ¿Dónde se declara este símbolo? (`-mod`, `-dir`, `-vis`) |
| `v mod why` | ¿Qué importa este módulo? |
| `v reduce` | ¿Cuál es el fuente más pequeño que todavía falla? |
| `v cover` | ¿Qué ejecutó la corrida de pruebas? (`-H`, `--uncovered`, `--lcov`) |
| `v missdoc` | ¿Qué funciones públicas carecen de comentario de documentación? (`-p`, `--verify`) |
| `v check-md` | ¿Compilan los bloques V de este Markdown? |
| `v bump` | Avanza la versión en `v.mod` (`--patch`, `--minor`, `--major`) |
| `v bin2v` | Incrusta estos archivos como constantes V |
| `v time`, `v repeat`, `v retry` | ¿Cuánto tarda, y es inestable? |
| `v mcp` | ¿Cómo habla un agente de código con este compilador? (`serve`, `tools`, `install`) |
| `v skills` | ¿Qué skills de agente incluye este compilador? (`list`, `add`, `update`, `remove`, `path`) |
| `v -check` | ¿Sigue compilando el código V? |
| `v -json-errors`, `v -agent-errors` | ¿Puede una herramienta leer los diagnósticos como JSON? (la forma de agente implica la de JSON) |
| `v -color`, `v -nocolor` | ¿Deben los diagnósticos conservar colores ANSI? |
| `v -profile` | ¿Dónde pasa el tiempo el programa? |
| `v doctor`, `v env` | ¿Qué está haciendo esta instalación? |
| `v up`, `v clean` | Actualiza el compilador, elimina restos de compilación |
| `v install`, `v list`, `v outdated`, `v update`, `v upgrade`, `v remove` | Gestión de paquetes |
| `v link`, `v unlink` | Usa un checkout local como módulo instalado |
| `v tool` | Ejecuta un módulo de herramienta por nombre |

## Ejercicios

1. Ejecuta `v fmt -l .` en un proyecto, formatea un archivo listado con `-w`, y confirma que desaparece de la lista.
2. Añade dos funciones `test_`, haz que una falle, y ejecuta solo la otra con `-run-only`.
3. Compila un programa pequeño con `-profile profile.txt`, luego ordena el informe por tiempo exclusivo y nombra la función más lenta.

## Siguiente

[Capítulo 18: Compilación Cruzada y Despliegue](ch18-cross-compilation-and-deployment.md)
