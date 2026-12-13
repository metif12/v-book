# v.mod

Todo proyecto V puede llevar un `v.mod` en su raíz: un manifiesto que nombra el proyecto y registra de qué depende. El compilador y VPM lo leen - tú lo escribes.

## Un archivo mínimo

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

Es sintaxis V normal - un literal de struct `Module` con strings entre comillas simples.

## Campos

| Campo | Significado |
|---|---|
| `name` | El nombre de módulo del proyecto, p. ej. `v_book` |
| `description` | Una línea sobre el proyecto |
| `version` | Versión semántica de tu proyecto |
| `license` | Identificador de licencia |
| `dependencies` | Paquetes VPM que este proyecto importa |

El nombre es la identidad propia del proyecto: no tiene que coincidir exactamente con el nombre de la carpeta (este libro vive en `v-book/` y se llama `v_book`).

## Dependencias

Las dependencias se listan a mano en `dependencies`. Al compilar, V resuelve las importaciones contra tres lugares, en orden: la carpeta del proyecto, `vlib`, y las carpetas globales de módulos. Nada registra cuál de esos usa realmente una compilación, así que una dependencia puede quedarse en `v.mod` mucho después de que el código dejara de importarla.

VPM gestiona los módulos instalados:

| Comando | Hace |
|---|---|
| `v install <pkg>` | Instala un módulo de VPM |
| `v remove <pkg>` | Elimina un módulo instalado |
| `v search <term>` | Busca en VPM |
| `v update <pkg>` | Actualiza un módulo instalado |
| `v list` | Lista los módulos instalados |

Las preguntas sobre dependencias del propio proyecto se responden con:

| Comando | Hace |
|---|---|
| `v mod why <module>` | Imprime la cadena de importaciones que trae un módulo a la compilación |
| `v mod graph` | Muestra el grafo de dependencias |

## ¿Es obligatorio?

Un programa de un solo archivo (`v run main.v`) no lo necesita. Un proyecto con importaciones y paquetes externos se beneficia de tenerlo: VPM y las herramientas lo usan para saber qué es tu proyecto y qué necesita.

## Profundizando

- `v.mod` es código V, así que un error de sintaxis en él se lee como un error de sintaxis en un programa.
- El compilador busca primero la carpeta del proyecto - un módulo local oculta un paquete instalado con el mismo nombre.
- Mantén `dependencies` honesto: ejecuta `v mod why` antes de borrar una entrada que creas que no se usa.

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| Olvidar una dependencia | Error de importación al compilar | Añádela a `dependencies` e instálala |
| Dejar una dependencia obsoleta | `v mod why` muestra que nada la usa | Elimina la entrada |
| Comillas dobles en el archivo | Es sintaxis V - las comillas simples son el estilo | Usa `'name'` |

## Ejercicios

1. Añade un paquete que encuentres con `v search` a un proyecto de prueba e inspecciona el resultado con `v mod graph`.
2. Ejecuta `v mod why` para un módulo que importe este libro y lee la cadena.

## Siguiente

[Formateo con v fmt](ch02-03-formatting.md)
